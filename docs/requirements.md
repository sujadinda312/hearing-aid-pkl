# Requirements: Hearing Aid (DRC, Noise Suppression, Feedback Cancellation)

## Asumsi Dasar Uji

- Sampling rate 16 kHz, rentang frekuensi yang diproses 125 Hz sampai 8 kHz.
- Satu audiogram uji tetap (nilainya di `data/audiogram_uji.csv`), dipakai semua tes.
- Satu set rekaman uji tetap di `data/audio_uji/` (ucapan bersih, ucapan + noise pada SNR 0, 5, 10 dB, musik) agar hasil bisa diulang.
- Satu model jalur umpan balik (*feedback path*) tetap untuk uji feedback.

## Tabel Requirements

| ID | Requirement | Metrik | Target (usulan) | Verifikasi | Tugas tracker |
|----|-------------|--------|-----------------|------------|---------------|
| H-01 | Latensi algoritma rendah | Delay masuk-keluar pada simulasi (buffer + filter) | ≤ 10 ms | Skrip ukur delay dengan impuls, tes otomatis | #10, #13 |
| H-02 | Real-time di PC stabil dan latensinya tercatat | Delay putar-balik mic ke headset; buffer underrun/overrun | Delay dicatat dan ≤ 40 ms untuk demo; 0 underrun/overrun selama 5 menit | Uji real-time dengan headset, ukur delay dengan klik/impuls | #30 |
| H-03 | Gain sesuai audiogram uji | Selisih gain hasil vs gain target per frekuensi | ≤ ±3 dB pada 250, 500, 1k, 2k, 4k Hz | Skrip sapuan nada, tabel selisih | #19 |
| H-04 | Kompresi (DRC) satu band dan multi-band berfungsi | Rasio kompresi terukur vs setelan; attack/release; jumlah band | Rasio 2:1 sampai 3:1 (±10%); attack ≤ 10 ms; release 50 sampai 150 ms; multi-band ≥ 4 band dengan kesalahan gain ≤ ±3 dB per band | Tes sinyal berundak (*step*) dan plot input-output | #13, #19 |
| H-05 | Batas keluaran aman, tanpa clipping | Level puncak keluaran | ≤ −3 dBFS untuk semua sinyal uji; 0 sampel clipping | Skrip cek puncak pada seluruh rekaman uji | #13, #19 |
| H-06 | Noise suppression meningkatkan SNR | Peningkatan SNR pada rekaman uji | ≥ 5 dB pada input SNR 0 sampai 10 dB | Hitung SNR sebelum/sesudah pada set uji tetap | #20, #22 |
| H-07 | Kualitas ucapan tidak turun | Metrik kejelasan ucapan objektif (mis. STOI) | Tidak turun dibanding sebelum suppression (Δ ≥ 0) | Skrip metrik objektif pada set uji tetap | #20, #22 |
| H-08 | Margin stabilitas feedback dan konvergensi canceller | *Added stable gain* (ASG); *misalignment* filter adaptif | ASG ≥ 6 dB (target 10 dB); misalignment ≤ −15 dB dalam ≤ 2 detik | Naikkan gain bertahap pada model jalur umpan balik, catat gain saat mulai berosilasi; bandingkan filter adaptif dengan jalur sebenarnya | #29 |
| H-09 | Tidak ada siulan (*howling*) | Osilasi nada tetap pada keluaran | 0 kejadian dalam uji 30 detik pada gain operasi | Spektrogram dan deteksi puncak nada tetap | #29, #30 |
| H-10 | Klasifikasi lingkungan (speech/music/noise) | Akurasi dan waktu keputusan | ≥ 85% akurasi pada set uji terpisah; keputusan ≤ 1 detik | Matriks konfusi pada data yang tidak dipakai melatih | #36, #37 |
| H-11 | Bisa diulang dan terdokumentasi | Tes otomatis di MATLAB bersih; log Gen AI | 100% tes lulus; `docs/genai-log/` terisi | Peninjau menjalankan ulang di MATLAB bersih | #23, #32, #46 |
