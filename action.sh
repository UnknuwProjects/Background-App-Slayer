#!/system/bin/sh
MODDIR=${0%/*}
MODEFILE=$MODDIR/config_mode/mode.txt

# Ambil mode dari file
if [ -f "$MODEFILE" ]; then
  MODE=$(cat "$MODEFILE")
else
  MODE="Belum disetel"
fi

case "$MODE" in
  1) MODENAME="Normal" ;;
  2) MODENAME="Aggressive" ;;
  3) MODENAME="Extreme" ;;
  *) MODENAME="TIDAK DIKETAHUI" ;;
esac

echo "======== BACKGROUND APP SLAYER INFO ========"
echo "Mode saat ini : $MODE ($MODENAME)"
echo "Tanggal       : $(date '+%A, %d %B %Y')"
echo "Waktu         : $(date '+%H:%M:%S')"
echo "Device        : $(getprop ro.product.system.device)"
echo "Versi Android : $(getprop ro.build.version.release) (SDK $(getprop ro.build.version.sdk))"
echo "ROM           : $(getprop ro.build.display.id)"
echo "============================================"

ORG_PATH="$PATH"
LINK="https://youtu.be/dQw4w9WgXcQ"
PACKAGE_NAME="com.appslayer.official"
ALAM="https://youtube.com/shorts/DauwniaQIGc"
TMP="/data/adb/modules/appslayer/base.apk"
INSTAL="$TMP"
APK_URL="https://github.com/UNKNUW/App-Slayer/releases/latest/download/base.apk"

download() {
    PATH=/data/adb/magisk:/data/data/com.termux/files/usr/bin:$PATH
    if command -v curl >/dev/null 2>&1; then
        timeout 10 curl -Lso "$TMP" "$APK_URL"
    else
        timeout 10 busybox wget --no-check-certificate -qO "$TMP" "$APK_URL"
    fi
    PATH="$ORG_PATH"
}

get_appslayer() {
    if pm list packages | grep -q "$PACKAGE_NAME"; then
            echo "- MANTAB!!!"
            echo "- Kamu sudah menginstal aplikasi resmi."
            sleep 1
        am start -n "$PACKAGE_NAME"/.MainActivity >/dev/null 2>&1 && echo "- OTW...💃" || echo "- GAGAL, COBA LAGI TAHUN DEPAN!!"
        exit 0
    fi

    echo "- Tekan VOLUME ATAS untuk download & instal App Slayer!"
    echo "- Tekan VOLUME BAWAH untuk batal"
    echo "  "

    COUNT=0
    while [ $COUNT -lt 5 ]; do
        EVENT=""
        for i in $(seq 1 7); do
            LINE=$(timeout 0.2 getevent -qlc 1 2>/dev/null)
            if echo "$LINE" | grep -q 'KEY_VOLUME.*DOWN'; then
                EVENT=$LINE
                break
            fi
        done

        if echo "$EVENT" | grep -q 'KEY_VOLUMEUP'; then
            COUNT=$((COUNT + 1))
            case $COUNT in
                1) echo "- Mendownload Aplikasi..." ;;
                2) echo "- Now Loading..." ;;
                3) echo "- Nungguin yaa...??"
                   sleep 1
                   echo "- wkwkwk.." ;;
                4) echo "- Oke serius, Tekan VOLUME ATAS!!" ;; 
                5) 
                    echo "- Now Loading...⌛"
                    sleep 2
                    ping -c 1 -w 5 github.com >/dev/null 2>&1 || { echo "- Tidak ada koneksi ke GitHub!"; exit 1; }
                    download || { echo "- Gagal download APK."; exit 1; }
                    echo "- Download selesai!"
                    sleep 2
                    echo "- Menginstal Aplikasi..."
                    pm install -r "$INSTAL" && {
                        sleep 1
                        echo "- HOORAY!! INSTALASI SUKSES!!"
                        rm -f "$INSTAL"
                    } || {
                        echo "- Yah GAGAL, Coba lagi ya ☹️"
                        exit 1
                    }
                    am start -n "$PACKAGE_NAME"/.MainActivity >/dev/null 2>&1 && echo "- Gasss!!! 🏎️💨" || echo "- Gagal membuka aplikasi."
                    ;;
            esac
            sleep 1
        elif echo "$EVENT" | grep -q 'KEY_VOLUMEDOWN'; then
            echo "- wkwkwk..."
            am start -a android.intent.action.VIEW -d "$LINK"
            exit 0
        elif [ -z "$EVENT" ]; then
            echo "- Dengerin nih...🎧"
            am start -a android.intent.action.VIEW -d "$ALAM"
            exit 1
        fi
    done
}

get_appslayer