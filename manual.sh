#!/system/bin/sh

MODDIR="/data/adb/modules/appslayer"
CONFIG_DIR="$MODDIR/list"
MODE_FILE="$MODDIR/config_mode/mode.txt"
LOG_FILE="$MODDIR/log/appslayer_log.txt"

# Gunakan RAM Disk untuk file temporary agar I/O storage tidak tersiksa
TMP_DIR="/dev/appslayer_tmp"
EXCLUDE_LIST="$TMP_DIR/exclude.txt"

mkdir -p "$(dirname "$LOG_FILE")"
mkdir -p "$TMP_DIR"

# Clean DOS newline untuk mencegah error pembacaan teks
for f in gamelist.txt Extreme.txt whitelist.txt listkill.txt; do
    [ -f "$CONFIG_DIR/$f" ] && dos2unix "$CONFIG_DIR/$f" 2>/dev/null
done

get_current_app() {
    pkg=$(dumpsys window 2>/dev/null | grep -E 'mCurrentFocus' | grep -oE '[a-zA-Z0-9._]+/[a-zA-Z0-9._]+' | cut -d/ -f1)
    if [ -z "$pkg" ]; then
        pkg=$(dumpsys activity activities 2>/dev/null | grep "ResumedActivity" | head -n 1 | grep -oE "[a-zA-Z0-9._]+/[a-zA-Z0-9._]+" | cut -d/ -f1)
    fi
    echo "$pkg"
}

set_governor_all_cores() {
    gov="$1"
    for cpu in /sys/devices/system/cpu/cpu[0-9]*; do
        [ -e "$cpu/online" ] && echo 1 > "$cpu/online" 2>/dev/null
        gov_path="$cpu/cpufreq/scaling_governor"
        avail_path="$cpu/cpufreq/scaling_available_governors"
        if [ -w "$gov_path" ] && grep -qw "$gov" "$avail_path"; then
            echo "$gov" > "$gov_path"
        fi
    done
    echo "[CPU] Governor diset ke '$gov'" >> "$LOG_FILE"
}

# Fungsi frekuensi CPU dioptimasi, tanpa nested loop yang membebani bash
set_userspace_75_percent_freq() {
    freq_file="/sys/devices/system/cpu/cpu0/cpufreq/scaling_available_frequencies"
    if [ -f "$freq_file" ]; then
        freqs=($(cat "$freq_file"))
        total=${#freqs[@]}
        if [ "$total" -gt 0 ]; then
            idx=$(( (total * 75) / 100 ))
            [ "$idx" -ge "$total" ] && idx=$((total - 1))
            target_freq="${freqs[$idx]}"
            
            for core in /sys/devices/system/cpu/cpu[0-9]*; do
                echo 1 > "$core/online" 2>/dev/null
                echo "$target_freq" > "$core/cpufreq/scaling_setspeed" 2>/dev/null
            done
            echo "[CPU] Userspace target 75%: $target_freq Hz" >> "$LOG_FILE"
            return
        fi
    fi
    echo "[WARN] Gagal set frekuensi userspace" >> "$LOG_FILE"
}

# Regex untuk aplikasi sistem
SYS_IGNORE_REGEX="sound|dolby|miui|aosp|systemui|inputmethod|keyboard|telephony|ims|settings|nfc|bluetooth|media|icon|font|clockfont|overlay|documentsui|externalstorage|shell|packageinstaller|telecom|wifi|calllog|downloads|frameworks|contact|calendar|location|camera|permissioncontroller|qti|qualcomm|maps|vendor|lineageos|omnirom|libremobileos"

touch /data/adb/modules/appslayer/.executing_flag

# Deteksi package foreground
current_foreground=$(get_current_app)
if [ -z "$current_foreground" ]; then
    echo "[ERR] Tidak bisa deteksi foreground" >> "$LOG_FILE"
    am broadcast -a com.appslayer.official.SHOW_TOAST --es toast "Gagal deteksi app aktif" >/dev/null 2>&1
    exit 1
fi

FG_PKG="$current_foreground"
echo "==========================================" >> "$LOG_FILE"
echo "[MANUAL TRIGGER] Foreground Package: $FG_PKG" >> "$LOG_FILE"

# Cek mode
MODE=1
[ -f "$MODE_FILE" ] && MODE=$(tr -d '\r\n' < "$MODE_FILE")

case "$MODE" in
    1) MODE_NAME="NORMAL" ;;
    2) MODE_NAME="AGGRESSIVE" ;;
    3) MODE_NAME="EXTREME" ;;
    *) MODE_NAME="NORMAL" ;;
esac

am broadcast -a com.appslayer.official.ACTION_TOAST_MODE \
    --es msg "Mode : $MODE_NAME AKTIF" \
    --es status "Proses : Eksekusi Manual dimulai..." >/dev/null 2>&1
    
sleep 2
am broadcast -a com.appslayer.official.SHOW_TOAST --es toast "Memulai Eksekusi $MODE_NAME" >/dev/null 2>&1
        
# Set governor per mode
case "$MODE" in
    1) set_governor_all_cores "schedutil" ;;
    2)
        if grep -qw "userspace" /sys/devices/system/cpu/cpu0/cpufreq/scaling_available_governors; then
            set_governor_all_cores "userspace"
            set_userspace_75_percent_freq
        else
            set_governor_all_cores "performance"
        fi
        ;;
    3) set_governor_all_cores "performance" ;;
esac

killed=0

# Buat list pengecualian: Hanya whitelist + game yang SEDANG DIBUKA.
if [ "$MODE" -eq 3 ]; then
    cat "$CONFIG_DIR/Extreme.txt" 2>/dev/null > "$EXCLUDE_LIST"
else
    cat "$CONFIG_DIR/whitelist.txt" 2>/dev/null > "$EXCLUDE_LIST"
fi
echo "$FG_PKG" >> "$EXCLUDE_LIST"
sed -i '/^$/d' "$EXCLUDE_LIST"

# 1. Kill Aplikasi User (Pihak Ke-3)
for pkg in $(pm list packages -3 | cut -d: -f2 | grep -vFf "$EXCLUDE_LIST"); do
    am force-stop "$pkg"
    echo "[KILL:$MODE_NAME] $pkg" >> "$LOG_FILE"
    killed=$((killed + 1))
done

# 2. Mode Extreme: Kill App Sistem non-vital (Tanpa rm -rf cache agar bebas lag)
if [ "$MODE" -eq 3 ]; then
    for pkg in $(pm list packages -s | cut -d: -f2 | grep -vFf "$EXCLUDE_LIST" | grep -vE -i "$SYS_IGNORE_REGEX"); do
        am force-stop "$pkg"
        echo "[KILL:SYSTEM] $pkg" >> "$LOG_FILE"
        killed=$((killed + 1))
    done
fi

# 3. Forced Kill List
if [ -f "$CONFIG_DIR/listkill.txt" ]; then
    for forced_pkg in $(cat "$CONFIG_DIR/listkill.txt"); do
        if [ "$forced_pkg" != "$FG_PKG" ]; then
            am force-stop "$forced_pkg"
            echo "[KILL:FORCED] $forced_pkg" >> "$LOG_FILE"
            killed=$((killed + 1))
        fi
    done
fi

# Summary Broadcast
am broadcast -a com.appslayer.official.ACTION_TOAST_MODE \
    --es msg "Mode : $MODE_NAME AKTIF" \
    --es status "Selesai: $killed Apps Dibersihkan ☠️" >/dev/null 2>&1
    
echo "[$(date +'%H:%M:%S')][CLEANUP] Total $killed aplikasi dibersihkan (Manual Trigger)" >> "$LOG_FILE"
echo "==========================================" >> "$LOG_FILE"
        
if [ -f /data/adb/modules/appslayer/.executing_flag ]; then
    rm /data/adb/modules/appslayer/.executing_flag
    
    sleep 2
    am broadcast -a com.appslayer.official.SHOW_TOAST --es toast "Eksekusi Selesai ✅" >/dev/null 2>&1
        
    sleep 5
    am broadcast -a com.appslayer.official.ACTION_TOAST_MODE \
        --es msg "Modul AKTIF | Enjoy Your Gaming 🎮" \
        --es status "" >/dev/null 2>&1
fi
