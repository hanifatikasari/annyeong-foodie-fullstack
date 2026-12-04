<?= $this->extend('themes/indomarket/layout') ?>
<?= $this->section('content') ?>

<link rel="stylesheet" href="https://unpkg.com/leaflet@1.9.4/dist/leaflet.css" integrity="sha256-p4NxAoJBhIIN+hmNHrzRCf9tD/miZyoHS5obTRR9BMY=" crossorigin="">

<?php
/**
 * FIX ISSUE #8: Null guards — $user bisa null saat pertama kali
 * Gunakan ?? '' untuk semua property yang opsional
 */
$user = $user ?? $currentUser ?? null;
?>

<section class="py-5 bg-light">
    <div class="container">
        <div class="row">
            <!-- Sidebar Akun -->
            <div class="col-lg-3 mb-4">
                <?= $this->include('themes/indomarket/account/_sidebar') ?>
            </div>

            <!-- Form Profil -->
            <div class="col-lg-9">
                <div class="card shadow-sm border-0">
                    <div class="card-header bg-white border-bottom">
                        <h5 class="mb-0 font-weight-bold">
                            <i class="fa fa-user-circle mr-2 text-primary"></i>Profil Saya
                        </h5>
                    </div>
                    <div class="card-body">

                        <!-- Flash Message -->
                        <?php if ($flashSuccess = session()->getFlashdata('success')): ?>
                            <div class="alert alert-success alert-dismissible fade show">
                                <i class="fa fa-check-circle mr-1"></i> <?= esc($flashSuccess) ?>
                                <button type="button" class="close" data-dismiss="alert"><span>&times;</span></button>
                            </div>
                        <?php endif; ?>

                        <!-- Validation Errors -->
                        <?php if (!empty(session('errors'))): ?>
                            <div class="alert alert-danger alert-dismissible fade show">
                                <?php foreach (session('errors') as $err): ?>
                                    <div><?= esc($err) ?></div>
                                <?php endforeach; ?>
                                <button type="button" class="close" data-dismiss="alert"><span>&times;</span></button>
                            </div>
                        <?php endif; ?>

                        <form action="<?= site_url('account/profile/update') ?>"
                              method="post"
                              enctype="multipart/form-data">
                            <?= csrf_field() ?>

                            <!-- Avatar -->
                            <div class="text-center mb-4">
                                <?php if (!empty($user->avatar)): ?>
                                    <img src="<?= base_url(esc($user->avatar)) ?>"
                                         class="rounded-circle mb-2"
                                         width="90" height="90"
                                         style="object-fit:cover;border:3px solid #e83e8c;">
                                <?php else: ?>
                                    <div class="bg-primary text-white rounded-circle d-flex align-items-center justify-content-center mx-auto mb-2"
                                         style="width:90px;height:90px;font-size:36px;">
                                        <?= strtoupper(substr($user->first_name ?? 'U', 0, 1)) ?>
                                    </div>
                                <?php endif; ?>

                                <div>
                                    <label class="btn btn-outline-secondary btn-sm mt-1">
                                        <i class="fa fa-camera mr-1"></i> Ganti Foto
                                        <input type="file" name="avatar" accept=".jpg,.jpeg,.png"
                                               class="d-none" id="avatarInput">
                                    </label>
                                    <div id="avatarPreview" class="mt-1"></div>
                                    <small class="text-muted d-block">Format: JPG, PNG. Maks. 2MB.</small>
                                </div>
                            </div>

                            <hr>

                            <div class="row">
                                <!-- Nama Depan -->
                                <div class="col-md-6">
                                    <div class="form-group mb-3">
                                        <label for="first_name">Nama Depan <span class="text-danger">*</span></label>
                                        <input type="text"
                                               id="first_name"
                                               name="first_name"
                                               class="form-control"
                                               value="<?= esc(old('first_name', $user->first_name ?? '')) ?>"
                                               required>
                                    </div>
                                </div>

                                <!-- Nama Belakang -->
                                <div class="col-md-6">
                                    <div class="form-group mb-3">
                                        <label for="last_name">Nama Belakang</label>
                                        <input type="text"
                                               id="last_name"
                                               name="last_name"
                                               class="form-control"
                                               value="<?= esc(old('last_name', $user->last_name ?? '')) ?>">
                                    </div>
                                </div>

                                <!-- Email (read-only) -->
                                <div class="col-md-6">
                                    <div class="form-group mb-3">
                                        <label>Email</label>
                                        <input type="email"
                                               class="form-control bg-light"
                                               value="<?= esc($user->email ?? '') ?>"
                                               readonly>
                                        <small class="text-muted">Email tidak dapat diubah.</small>
                                    </div>
                                </div>

                                <!-- No. HP -->
                                <div class="col-md-6">
                                    <div class="form-group mb-3">
                                        <label for="phone">No. HP / WhatsApp</label>
                                        <input type="tel"
                                               id="phone"
                                               name="phone"
                                               class="form-control"
                                               placeholder="08xxxxxxxxxx"
                                               value="<?= esc(old('phone', $user->phone ?? '')) ?>">
                                    </div>
                                </div>

                                <!-- Alamat Lengkap -->
                                <div class="col-12">
                                    <div class="form-group mb-3">
                                        <label for="alamat">Alamat Lengkap</label>
                                        <textarea id="alamat"
                                                  name="alamat"
                                                  class="form-control"
                                                  rows="3"
                                                  placeholder="Jl. ..., RT/RW, Desa/Kelurahan"><?= esc(old('alamat', $user->address ?? '')) ?></textarea>
                                        <small class="text-muted">
                                            Alamat ini akan otomatis terisi saat checkout.
                                        </small>
                                    </div>
                                </div>

                                <!-- Titik lokasi untuk Smart Delivery -->
                                <div class="col-12">
                                    <div class="card border mb-3">
                                        <div class="card-body">
                                            <h6 class="font-weight-bold mb-2"><i class="fa fa-map-marker-alt mr-1"></i> Titik Lokasi Pengiriman <span class="text-danger">*</span></h6>
                                            <p class="small text-muted mb-3">Cari alamat, pilih hasil pencarian, lalu geser pin atau klik peta untuk memastikan titik rumah tepat. Ongkir dihitung berdasarkan rute jalan dari rumah produksi Batterbit.</p>
                                            <div class="input-group mb-2">
                                                <input type="text" id="addressSearch" class="form-control" placeholder="Cari nama jalan, desa, perumahan, atau patokan...">
                                                <div class="input-group-append">
                                                    <button type="button" id="btnSearchAddress" class="btn btn-outline-primary"><i class="fa fa-search"></i> Cari</button>
                                                </div>
                                            </div>
                                            <div class="d-flex flex-wrap align-items-center mb-2" style="gap:8px;">
                                                <button type="button" id="btnCurrentLocation" class="btn btn-sm btn-outline-success">
                                                    <i class="fa fa-crosshairs mr-1"></i> Gunakan Lokasi Saya
                                                </button>
                                                <small class="text-muted">Izinkan akses lokasi pada browser saat diminta.</small>
                                            </div>
                                            <div id="addressSearchStatus" class="small text-muted mb-2" aria-live="polite"></div>
                                            <div id="addressSearchResults" class="list-group mb-3"></div>
                                            <div id="deliveryMap" style="height:350px;width:100%;border-radius:8px;z-index:1;"></div>
                                            <input type="hidden" id="latitude" name="latitude" value="<?= esc(old('latitude', $user->latitude ?? '')) ?>" required>
                                            <input type="hidden" id="longitude" name="longitude" value="<?= esc(old('longitude', $user->longitude ?? '')) ?>" required>
                                            <div class="small mt-2 text-muted" id="selectedCoordinates">
                                                <?php if (!empty($user->latitude) && !empty($user->longitude)): ?>
                                                    Lokasi tersimpan: <?= esc($user->latitude) ?>, <?= esc($user->longitude) ?>
                                                <?php else: ?>
                                                    Belum ada titik lokasi yang dipilih.
                                                <?php endif; ?>
                                            </div>
                                            <small class="text-muted d-block mt-1">Tips: titik pin harus berada di lokasi rumah/penerima, bukan hanya nama desa atau kecamatan.</small>
                                        </div>
                                    </div>
                                </div>



                                <!-- Link Google Maps -->
                                <div class="col-md-6">
                                    <div class="form-group mb-3">
                                        <label for="gmaps_link">Link Google Maps (Opsional)</label>
                                        <input type="url" id="gmaps_link" name="gmaps_link" class="form-control"
                                               placeholder="https://maps.app.goo.gl/xxxx"
                                               value="<?= esc(old('gmaps_link', $user->gmaps ?? '')) ?>">
                                        <small class="text-muted d-block mt-1">
                                            Tempelkan link lokasi rumah untuk memudahkan kurir mengantar pesanan.
                                        </small>
                                    </div>
                                </div>

                               
<!-- Provinsi -->
<div class="col-md-4">
    <div class="form-group">
        <label for="provinsi">Provinsi *</label>

        <select id="provinsi" name="provinsi" class="form-control" required>
            <option value="">-- Pilih Provinsi --</option>

            <?php foreach (($provinceOptions ?? []) as $province): ?>
                <option
                    value="<?= esc($province) ?>"
                    <?= old('provinsi', $user->province ?? '') === $province
                        ? 'selected'
                        : '' ?>
                >
                    <?= esc($province) ?>
                </option>
            <?php endforeach; ?>
        </select>
    </div>
</div>

<!-- Kota / Kabupaten -->
<div class="col-md-4">
    <div class="form-group">
        <label for="kota">Kota / Kabupaten *</label>

        <select id="kota" name="kota" class="form-control" required>
            <option value="">-- Pilih Kota/Kabupaten --</option>

            <?php foreach (($cityOptions ?? []) as $city): ?>
                <option
                    value="<?= esc($city) ?>"
                    <?= old('kota', $user->city ?? '') === $city
                        ? 'selected'
                        : '' ?>
                >
                    <?= esc($city) ?>
                </option>
            <?php endforeach; ?>
        </select>
    </div>
</div>

<!-- Kode Pos -->
<div class="col-md-4">
    <div class="form-group">
        <label for="kode_pos">Kode Pos *</label>

        <select id="kode_pos" name="kode_pos" class="form-control" required>
            <option value="">-- Pilih Kode Pos --</option>

            <?php foreach (($postalCodeOptions ?? []) as $postalCode): ?>
                <option
                    value="<?= esc($postalCode) ?>"
                    <?= old('kode_pos', $user->postal_code ?? '') === $postalCode
                        ? 'selected'
                        : '' ?>
                >
                    <?= esc($postalCode) ?>
                </option>
            <?php endforeach; ?>
        </select>
    </div>
</div>

                            </div>

                            <hr>

                            <div class="d-flex justify-content-between align-items-center">
                                <button type="submit" class="btn btn-primary px-4">
                                    <i class="fa fa-save mr-1"></i> Simpan Perubahan
                                </button>
                                <a href="<?= site_url('account') ?>" class="btn btn-outline-secondary">
                                    Batal
                                </a>
                            </div>
                        </form>
                    </div>
                </div>
            </div>
        </div>
    </div>
</section>

<script>
// Preview avatar sebelum upload
document.getElementById('avatarInput').addEventListener('change', function() {
    var file = this.files[0];
    if (file) {
        var reader = new FileReader();
        reader.onload = function(e) {
            document.getElementById('avatarPreview').innerHTML =
                '<img src="' + e.target.result + '" class="rounded-circle mt-1" width="60" height="60" style="object-fit:cover;">' +
                '<small class="text-success d-block">Foto baru dipilih</small>';
        };
        reader.readAsDataURL(file);
    }
});
</script>


<script src="https://unpkg.com/leaflet@1.9.4/dist/leaflet.js" integrity="sha256-20nQCchB9co0qIjJZRGuk2/Z9VM+kNiyxNV1lvTlZBo=" crossorigin=""></script>
<script>
(function () {
    var mapElement = document.getElementById('deliveryMap');
    if (!mapElement || typeof L === 'undefined') return;

    var latInput = document.getElementById('latitude');
    var lngInput = document.getElementById('longitude');
    var statusEl = document.getElementById('addressSearchStatus');
    var resultsEl = document.getElementById('addressSearchResults');
    var searchInput = document.getElementById('addressSearch');
    var savedLat = parseFloat(latInput.value);
    var savedLng = parseFloat(lngInput.value);
    var hasSaved = Number.isFinite(savedLat) && Number.isFinite(savedLng);
    var initialLat = hasSaved ? savedLat : -7.1007242;
    var initialLng = hasSaved ? savedLng : 109.9178298;

    var map = L.map('deliveryMap').setView([initialLat, initialLng], hasSaved ? 16 : 12);
    L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
        maxZoom: 19,
        attribution: '&copy; OpenStreetMap contributors'
    }).addTo(map);

    var marker = L.marker([initialLat, initialLng], { draggable: true }).addTo(map);

    function setPoint(lat, lng, label) {
        latInput.value = Number(lat).toFixed(7);
        lngInput.value = Number(lng).toFixed(7);
        marker.setLatLng([lat, lng]);
        document.getElementById('selectedCoordinates').textContent =
            (label ? label + ' — ' : 'Titik dipilih: ') +
            Number(lat).toFixed(7) + ', ' + Number(lng).toFixed(7);
    }

    marker.on('dragend', function () {
        var point = marker.getLatLng();
        setPoint(point.lat, point.lng);
    });
    map.on('click', function (event) {
        setPoint(event.latlng.lat, event.latlng.lng);
    });

    function useCurrentLocation() {
        if (!navigator.geolocation) {
            statusEl.textContent = 'Browser ini tidak mendukung fitur lokasi. Silakan cari alamat atau pilih pin secara manual.';
            return;
        }

        var button = document.getElementById('btnCurrentLocation');
        button.disabled = true;
        button.innerHTML = '<i class="fa fa-spinner fa-spin mr-1"></i> Mengambil lokasi...';
        statusEl.textContent = 'Meminta izin lokasi perangkat...';

        navigator.geolocation.getCurrentPosition(function (position) {
            var lat = position.coords.latitude;
            var lng = position.coords.longitude;
            var accuracy = Math.round(position.coords.accuracy || 0);
            setPoint(lat, lng, 'Lokasi perangkat terdeteksi');
            map.setView([lat, lng], 18);
            statusEl.textContent = 'Lokasi berhasil diambil. Perkiraan akurasi ±' + accuracy +
                ' meter. Periksa kembali pin sebelum menyimpan profil.';
            button.disabled = false;
            button.innerHTML = '<i class="fa fa-crosshairs mr-1"></i> Gunakan Lokasi Saya';
        }, function (error) {
            var message = 'Lokasi tidak berhasil diambil.';
            if (error.code === error.PERMISSION_DENIED) {
                message = 'Izin lokasi ditolak. Aktifkan izin lokasi untuk situs ini pada pengaturan browser.';
            } else if (error.code === error.POSITION_UNAVAILABLE) {
                message = 'Lokasi perangkat tidak tersedia. Aktifkan GPS atau coba di luar ruangan.';
            } else if (error.code === error.TIMEOUT) {
                message = 'Permintaan lokasi terlalu lama. Coba tekan tombol lagi.';
            }
            statusEl.textContent = message;
            button.disabled = false;
            button.innerHTML = '<i class="fa fa-crosshairs mr-1"></i> Gunakan Lokasi Saya';
        }, {
            enableHighAccuracy: true,
            timeout: 15000,
            maximumAge: 0
        });
    }

    function renderResults(items) {
        resultsEl.innerHTML = '';
        if (!items || !items.length) {
            statusEl.textContent = 'Tidak ada alamat yang cocok. Coba kata kunci yang lebih spesifik.';
            return;
        }
        statusEl.textContent = 'Pilih salah satu hasil pencarian:';
        items.forEach(function (item) {
            var button = document.createElement('button');
            button.type = 'button';
            button.className = 'list-group-item list-group-item-action text-left';
            button.textContent = item.label;
            button.addEventListener('click', function () {
                setPoint(item.latitude, item.longitude, item.label);
                map.setView([item.latitude, item.longitude], 17);
                resultsEl.innerHTML = '';
                statusEl.textContent = 'Lokasi dipilih. Geser pin jika titik rumah belum tepat.';
            });
            resultsEl.appendChild(button);
        });
    }

    function searchAddress() {
        var query = searchInput.value.trim();
        if (query.length < 3) {
            statusEl.textContent = 'Masukkan minimal 3 karakter untuk mencari alamat.';
            return;
        }
        statusEl.textContent = 'Mencari alamat...';
        resultsEl.innerHTML = '';
        fetch('<?= site_url('account/profile/search-address') ?>?q=' + encodeURIComponent(query), {
            headers: { 'Accept': 'application/json', 'X-Requested-With': 'XMLHttpRequest' },
            credentials: 'same-origin'
        }).then(function (response) {
            return response.json().then(function (data) {
                if (!response.ok) throw new Error(data.message || 'Pencarian alamat gagal.');
                return data;
            });
        }).then(function (data) {
            renderResults(data.results || []);
        }).catch(function (error) {
            statusEl.textContent = error.message || 'Pencarian alamat gagal. Coba lagi.';
        });
    }

    document.getElementById('btnCurrentLocation').addEventListener('click', useCurrentLocation);
    document.getElementById('btnSearchAddress').addEventListener('click', searchAddress);
    searchInput.addEventListener('keydown', function (event) {
        if (event.key === 'Enter') {
            event.preventDefault();
            searchAddress();
        }
    });

    setTimeout(function () { map.invalidateSize(); }, 250);
})();
</script>

<?= $this->endSection() ?>