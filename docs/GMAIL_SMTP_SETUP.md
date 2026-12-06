# Gmail SMTP untuk Reset Password Batterbit

Fitur reset password menggunakan Gmail SMTP melalui CodeIgniter 4 dan IonAuth.

## Pengaturan lokal

Buat atau buka file `.env` di root project. File ini sudah diabaikan oleh Git, jadi jangan pernah commit file tersebut.

Isi nilai berikut dan sesuaikan `app.baseURL` dengan alamat aplikasi yang sedang digunakan:

```ini
app.baseURL = 'http://localhost:8080/'

email.fromEmail = 'hanifatikasari03@gmail.com'
email.fromName = 'Batterbit'
email.protocol = 'smtp'
email.SMTPHost = 'smtp.gmail.com'
email.SMTPUser = 'hanifatikasari03@gmail.com'
email.SMTPPass = 'ISI_GOOGLE_APP_PASSWORD_DI_SINI'
email.SMTPPort = 587
```

Di hosting, ubah `app.baseURL` menjadi URL HTTPS website Batterbit yang sebenarnya. Jangan gunakan URL localhost untuk server produksi.

## Membuat Google App Password

1. Untuk pengujian sementara, masuk ke akun Google `hanifatikasari03@gmail.com`. Setelah akun Gmail Batterbit siap, ganti alamat pengirim dan SMTPUser ke `batterbit@gmail.com`.
2. Aktifkan Verifikasi 2 Langkah.
3. Buat App Password untuk aplikasi website.
4. Masukkan App Password ke `email.SMTPPass` di file `.env` lokal atau konfigurasi environment hosting.
5. Jangan gunakan password login Google biasa.

## Alur fitur

1. Pelanggan membuka halaman Forgot Password.
2. Pelanggan memasukkan email yang terdaftar.
3. IonAuth membuat token reset password dan mengirim tautan melalui Gmail SMTP.
4. Tautan berlaku selama 30 menit.
5. Pelanggan membuat password baru melalui halaman reset.
6. IonAuth memvalidasi token dan menghapus token setelah password berhasil diubah.

## Catatan hosting

Konfigurasi ini ditujukan untuk aplikasi PHP CodeIgniter yang berjalan di hosting seperti InfinityFree. Cloudflare Workers tidak menjalankan aplikasi PHP CI4 secara langsung. Jika Workers hanya menjadi proxy atau lapisan routing ke hosting PHP, proses pengiriman email tetap dilakukan oleh aplikasi CI4 di hosting. Jangan menaruh App Password Gmail di kode frontend atau repository.
