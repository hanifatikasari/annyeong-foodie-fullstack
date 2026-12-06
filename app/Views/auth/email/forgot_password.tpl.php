<!doctype html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Reset Password Batterbit</title>
</head>
<body style="margin:0;padding:24px;background:#fff8f2;font-family:Arial,sans-serif;color:#3f352f;">
    <div style="max-width:560px;margin:0 auto;padding:28px;background:#ffffff;border:1px solid #eaded5;border-radius:12px;">
        <h1 style="margin-top:0;color:#8b5e4b;">Batterbit</h1>
        <h2>Permintaan Reset Password</h2>
        <p>Hai <?= esc($identity) ?>,</p>
        <p>Kami menerima permintaan untuk mengatur ulang password akun Batterbit kamu.</p>
        <p style="margin:28px 0;">
            <a href="<?= esc(site_url('auth/reset_password/' . rawurlencode($forgottenPasswordCode))) ?>"
               style="display:inline-block;padding:12px 20px;background:#8b5e4b;color:#ffffff;text-decoration:none;border-radius:6px;">
                Atur Ulang Password
            </a>
        </p>
        <p>Tautan ini hanya berlaku selama 30 menit dan hanya dapat digunakan satu kali.</p>
        <p>Jika kamu tidak merasa meminta reset password, abaikan email ini. Password akunmu tidak akan berubah.</p>
        <p style="margin-top:28px;">Salam,<br><strong>Tim Batterbit</strong></p>
    </div>
</body>
</html>
