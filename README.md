# Analisis Performa IPS Snort Terintegrasi pfSense untuk Mitigasi Serangan DoS Berbasis HTTP Flood terhadap Nginx

Repositori ini berisi seluruh skrip pengujian otomatis, pencatatan permintaan per-*request*, dan pengolahan 7 parameter evaluasi yang digunakan dalam penelitian skripsi:

- **Judul**: Analisis Performa IPS Snort Terintegrasi pfSense untuk Mitigasi Serangan DoS Berbasis HTTP Flood terhadap Nginx
- **Penulis**: Muhammad Yusuf Syahputra (NIM `2311102441213`)
- **Program Studi**: S1 Teknik Informatika, Fakultas Sains dan Teknologi, Universitas Muhammadiyah Kalimantan Timur (UMKT)

## Daftar Berkas

| Nama Berkas | Fungsi | Lampiran Skripsi |
| --- | --- | --- |
| `uji_kondisi.sh` | Skrip pengujian 10 sesi untuk kondisi **K1** (Baseline tanpa Snort) | Lampiran 5 |
| `flood_close.lua` | Skrip Lua pendamping `wrk` untuk pembangkitan serangan HTTP flood pada kondisi **K1** | Lampiran 5 |
| `uji_10sesi.sh` | Skrip pengujian 10 sesi dengan pencatatan per-permintaan untuk kondisi **K2** (Mode Deteksi/IDS) dan **K3** (Mode Pemblokiran/IPS) | Lampiran 5 |
| `log_serangan.lua` | Skrip Lua pendamping `wrk` untuk pencatatan *timestamp* mikrodetik setiap permintaan serangan pada **K2** dan **K3** | Lampiran 6 |
| `hitung_7parameter.py` | Skrip Python untuk audit *confusion matrix* (`TP`, `FN`, `FP`, `TN`) dan perhitungan 7 parameter evaluasi (Akurasi, Precision, Recall, F1-Score, Waktu Deteksi, Availability, Throughput) | Lampiran 7 |

## Lingkungan Pengujian

- **Hypervisor**: Oracle VirtualBox 7.2.8
- **Target Web Server**: Ubuntu Server 24.04 LTS + Nginx 1.24.0 (`192.168.20.10/24`)
- **Gateway & IPS**: pfSense 2.9.0-RELEASE + Snort 4.1.10 (`WAN em0: 192.168.10.1/24`, `LAN em1: 192.168.20.1/24`)
- **Klien & Penyerang**: Kali Linux 2026.2 (`192.168.10.10/24` penyerang `wrk`, `192.168.10.20/24` klien sah `ab`)

## Cara Menjalankan

Letakkan seluruh skrip pada direktori `~/hasil_skripsi/` di mesin Kali Linux:

```bash
mkdir -p ~/hasil_skripsi
cp uji_kondisi.sh flood_close.lua uji_10sesi.sh log_serangan.lua hitung_7parameter.py ~/hasil_skripsi/
chmod +x ~/hasil_skripsi/*.sh ~/hasil_skripsi/hitung_7parameter.py
```

1. **Pengujian Kondisi K1 (Baseline)**:
   ```bash
   bash ~/hasil_skripsi/uji_kondisi.sh K1
   ```
2. **Pengujian Kondisi K2 (IDS / Mode Deteksi)**:
   ```bash
   bash ~/hasil_skripsi/uji_10sesi.sh K2
   ```
3. **Pengujian Kondisi K3 (IPS / Mode Pemblokiran)**:
   ```bash
   bash ~/hasil_skripsi/uji_10sesi.sh K3
   ```
4. **Audit Per-Request & Perhitungan 7 Parameter (K2 / K3)**:
   ```bash
   python3 ~/hasil_skripsi/hitung_7parameter.py K2 dt1,dt2,dt3,dt4,dt5,dt6,dt7,dt8,dt9,dt10
   ```
   *(Ganti `K2` dengan `K3` dan masukkan nilai waktu deteksi `dt` per sesi dari hasil analisis `pcap` / alert Snort).*
