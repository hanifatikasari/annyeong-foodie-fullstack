<?= $this->extend('admin/layout') ?>
<?= $this->section('content') ?>

<section class="content">
    <div class="container-fluid">
        <?php if ($msg = session()->getFlashdata('success')): ?>
            <div class="alert alert-success"><?= esc($msg) ?></div>
        <?php endif; ?>
        <?php if ($errors = session()->getFlashdata('errors')): ?>
            <div class="alert alert-danger"><?php foreach ($errors as $error): ?><div><?= esc($error) ?></div><?php endforeach; ?></div>
        <?php endif; ?>

        <div class="card card-outline card-primary">
            <div class="card-header"><h3 class="card-title">Smart Delivery Batterbit</h3></div>
            <form action="<?= site_url('admin/settings/delivery/save') ?>" method="post">
                <?= csrf_field() ?>
                <div class="card-body">
                    <p class="text-muted">Ongkir dihitung server berdasarkan jarak rute pulang-pergi. API key disimpan di server dan tidak dikirim ke browser.</p>
                    <div class="row">
                        <?php
                        $fields = [
                            ['origin_latitude','Latitude lokasi produksi','text'],
                            ['origin_longitude','Longitude lokasi produksi','text'],
                            ['fuel_efficiency','Konsumsi kendaraan (km/liter)','number'],
                            ['fuel_price','Harga bensin per liter (Rp)','number'],
                            ['free_radius_km','Radius gratis (km)','number'],
                            ['max_radius_km','Radius maksimum (km)','number'],
                            ['long_distance_km','Ambang minimum belanja (km)','number'],
                            ['minimum_order','Minimum belanja jarak jauh (Rp)','number'],
                            ['maintenance_per_km','Cadangan perawatan per km PP (Rp)','number'],
                            ['rounding','Pembulatan ongkir (Rp)','number'],
                        ];
                        foreach ($fields as [$key,$label,$type]):
                        ?>
                        <div class="col-md-6 form-group">
                            <label for="<?= esc($key) ?>"><?= esc($label) ?></label>
                            <input class="form-control" type="<?= esc($type) ?>" step="any" min="0"
                                   id="<?= esc($key) ?>" name="<?= esc($key) ?>"
                                   value="<?= esc($settings[$key] ?? '') ?>" required>
                        </div>
                        <?php endforeach; ?>
                        <div class="col-12 form-group">
                            <label for="api_key">Geoapify API Key</label>
                            <input class="form-control" type="password" id="api_key" name="api_key"
                                   value="<?= esc($settings['api_key'] ?? '') ?>" autocomplete="new-password"
                                   placeholder="<?= !empty($hasApiKey) ? 'API key sudah tersimpan. Isi hanya jika ingin menggantinya.' : 'Masukkan API key Geoapify' ?>">
                            <small class="text-muted">Buat API key di Geoapify. Key digunakan hanya oleh backend untuk menghitung rute. Kosongkan jika tidak ingin mengganti key yang sudah tersimpan.</small>
                        </div>
                    </div>
                    <div class="alert alert-info mb-0">
                        Kebijakan: gratis sampai 1 km; lebih dari 6 km wajib subtotal produk minimal Rp30.000; lebih dari 18 km tidak dilayani. Handling fee tetap mengikuti pengaturan terpisah.
                    </div>
                </div>
                <div class="card-footer"><button class="btn btn-primary" type="submit">Simpan Pengaturan Pengiriman</button></div>
            </form>
        </div>
    </div>
</section>

<?= $this->endSection() ?>
