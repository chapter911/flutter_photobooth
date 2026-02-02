Saya ingin membuat aplikasi Photobooth berbasis Flutter untuk Windows Desktop, dioptimalkan untuk monitor layar sentuh besar. Aplikasi harus berjalan dalam mode Kiosk Fullscreen. Semua konfigurasi (teks, daftar frame) akan di-hardcode dalam aplikasi sebagai data lokal.

Struktur Aplikasi dan Alur Pengguna (User Journey):

Welcome Screen:

Tampilan fullscreen tanpa border (menggunakan window_manager).

Teks sambutan statis (misalnya: "Selamat Datang di Photobooth Kami!").

Satu tombol 'START' besar di tengah layar, mudah diakses dengan sentuhan.

Frame Selection Screen:

Menampilkan daftar pilihan frame (bingkai foto) sebagai thumbnail. Frame ini adalah aset gambar lokal (misal: assets/frames/frame1.png, assets/frames/frame2.png).

Ketika pengguna memilih frame, aplikasi secara otomatis menentukan berapa banyak foto yang perlu diambil untuk frame tersebut (misal: jika frame memiliki 4 area foto, maka 4 jepretan). Ini bisa didefinisikan dalam data lokal untuk setiap frame.

Shooting Session Screen:

Menampilkan preview kamera utama (webcam/kamera USB) secara fullscreen.

Sebelum setiap jepretan, tampilkan countdown visual (misal: 3, 2, 1...) di tengah layar.

Setelah countdown, ambil foto dan tampilkan indikator progres (misal: "Foto 1/4").

Ulangi proses ini hingga semua foto yang dibutuhkan untuk frame terpilih selesai diambil.

Foto-foto hasil jepretan disimpan sementara di memori hingga sesi selesai.

Result Screen:

Secara otomatis gabungkan (compose) semua foto yang diambil ke dalam frame yang dipilih oleh pengguna. Hasil komposit ini adalah satu gambar akhir.

Tampilkan gambar hasil komposit di tengah layar.

Sediakan menu interaktif di bagian bawah atau samping layar:

Tombol 'Download QR': Menampilkan QR Code yang berisi link temporer atau instruksi untuk mendownload foto (contoh: "Scan untuk menyimpan!"). (Jika integrasi backend untuk link terlalu kompleks, bisa diganti dengan 'Simpan ke Galeri PC' atau 'Bagikan via Email' dengan placeholder).

Tombol 'Buat GIF/Boomerang': Menggabungkan semua foto yang diambil menjadi animasi GIF dan menyimpannya secara lokal.

Tombol 'Cetak': Mengirim gambar komposit hasil akhir ke printer default Windows. Layout cetak harus disesuaikan secara otomatis.

End Screen:

Tampilkan teks penutup atau ucapan terima kasih statis.

Setelah 5-10 detik, aplikasi secara otomatis kembali ke 'Welcome Screen' untuk sesi berikutnya.

Kebutuhan Teknis Lanjutan:

Gunakan provider untuk state management yang efektif.

Implementasikan window_manager untuk kontrol penuh atas window aplikasi (fullscreen, kiosk mode, tanpa title bar).

Gunakan camera plugin yang kompatibel dengan Windows untuk akses webcam.

Manfaatkan screenshot package untuk menggabungkan foto dengan frame (image stitching/composition).

Gunakan image package untuk manipulasi gambar dasar (misal: membuat GIF).

Pertimbangkan printing atau pdf package untuk mengirim perintah cetak ke printer Windows.

Pastikan semua interaksi UI dioptimalkan untuk input sentuhan pada layar besar (tombol besar, area sentuh yang jelas).