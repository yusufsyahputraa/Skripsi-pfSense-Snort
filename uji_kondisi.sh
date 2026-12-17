#!/usr/bin/env bash
KONDISI=$1
if [ -z "$KONDISI" ]; then
    echo "Penggunaan: bash ~/hasil_skripsi/uji_kondisi.sh K3"
    exit 1
fi

JUMLAH_SESI=10
DURASI=60
JEDA=30
DIR_HASIL=~/hasil_skripsi
LOG_CSV="$DIR_HASIL/hasil_${KONDISI}.csv"

mkdir -p "$DIR_HASIL"
echo "Sesi,Waktu_Mulai,R_total,R_berhasil,R_gagal,Availability_Persen,D_total_Bytes,Throughput_bps,Wrk_Requests,Wrk_Req_Per_Sec" > "$LOG_CSV"

for SESI in $(seq 1 $JUMLAH_SESI); do
    WAKTU_MULAI=$(date "+%Y-%m-%d %H:%M:%S.%3N")
    echo "============================================================"
    echo " Memulai Kondisi $KONDISI - Sesi $SESI dari $JUMLAH_SESI (Tepat $DURASI detik)"
    echo " Waktu Mulai: $WAKTU_MULAI"
    echo "============================================================"

    {
        wrk -t2 -c50 -d5s --timeout 2s http://192.168.20.10/
        wrk -t2 -c400 -d55s -s ~/hasil_skripsi/flood_close.lua --timeout 2s http://192.168.20.10/
    } > /tmp/wrk_out.txt 2>&1 &
    PID_WRK=$!

    R_TOTAL=0
    R_BERHASIL=0
    R_GAGAL=0
    D_TOTAL=0

    START_EPOCH=$(date +%s)
    END_EPOCH=$((START_EPOCH + DURASI))

    while [ $(date +%s) -lt $END_EPOCH ]; do
        OUT_AB=$(timeout 2 ab -n 2 -c 1 -B 192.168.10.20 -s 2 http://192.168.20.10/ 2>/dev/null)
        if echo "$OUT_AB" | grep -q "Complete requests:"; then
            COMP=$(echo "$OUT_AB" | awk '/Complete requests:/ {print $3}')
            FAIL=$(echo "$OUT_AB" | awk '/Failed requests:/ {print $3}')
            HTML_BYTES=$(echo "$OUT_AB" | awk '/HTML transferred:/ {print $3}')
            COMP=${COMP:-0}
            FAIL=${FAIL:-0}
            HTML_BYTES=${HTML_BYTES:-0}
            SUKSES=$((COMP - FAIL))
            if [ $SUKSES -lt 0 ]; then SUKSES=0; fi
            R_TOTAL=$((R_TOTAL + COMP))
            R_BERHASIL=$((R_BERHASIL + SUKSES))
            R_GAGAL=$((R_GAGAL + FAIL))
            D_TOTAL=$((D_TOTAL + HTML_BYTES))
        else
            R_TOTAL=$((R_TOTAL + 2))
            R_GAGAL=$((R_GAGAL + 2))
        fi
        sleep 1
    done

    wait $PID_WRK 2>/dev/null

    if [ $R_TOTAL -gt 0 ]; then
        AVAIL=$(awk "BEGIN {printf \"%.2f\", ($R_BERHASIL / $R_TOTAL) * 100}")
    else
        AVAIL="0.00"
    fi

    D_BIT=$((D_TOTAL * 8))
    THROUGHPUT=$(awk "BEGIN {printf \"%.2f\", $D_BIT / $DURASI}")

    WRK_REQ=$(awk '/requests in/ {sum += $1} END {print sum+0}' /tmp/wrk_out.txt)
    WRK_RPS=$(awk -v d="$DURASI" '/requests in/ {sum += $1} END {printf "%.2f", (sum+0)/d}' /tmp/wrk_out.txt)

    echo " HASIL SESI $SESI ($KONDISI):"
    echo "- R_total (Normal)     : $R_TOTAL request"
    echo "- R_berhasil (Normal)  : $R_BERHASIL request (Gagal: $R_GAGAL)"
    echo "- Availability         : $AVAIL %"
    echo "- D_total              : $D_TOTAL bytes ($D_BIT bit)"
    echo "- Throughput           : $THROUGHPUT bit/s"
    echo "- Serangan wrk         : $WRK_REQ request ($WRK_RPS req/sec)"

    echo "$SESI,$WAKTU_MULAI,$R_TOTAL,$R_BERHASIL,$R_GAGAL,$AVAIL,$D_TOTAL,$THROUGHPUT,$WRK_REQ,$WRK_RPS" >> "$LOG_CSV"

    if [ "$KONDISI" = "K3" ] && [ $SESI -lt $JUMLAH_SESI ]; then
        echo " >>> SEGERA KLIK [CLEAR] DI TAB SERVICES > SNORT > BLOCKED PFSENSE! <<<"
    fi

    if [ $SESI -lt $JUMLAH_SESI ]; then
        echo " Menunggu jeda pendinginan $JEDA detik sebelum Sesi $((SESI + 1))..."
        sleep $JEDA
    fi
done

echo "============================================================"
echo " PENGUJIAN KONDISI $KONDISI SELESAI!"
echo " Data tersimpan di: $LOG_CSV"
echo "============================================================"
