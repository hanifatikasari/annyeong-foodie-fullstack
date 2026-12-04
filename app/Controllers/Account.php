<?php

namespace App\Controllers;

use App\Models\PenjualanModel;
use App\Models\ShippingAreaModel;

class Account extends BaseController
{
    // ---------------------------------------------------------------
    // DASHBOARD
    // FIX ISSUE #7: gunakan getOrdersByCustomer() secara konsisten
    // ---------------------------------------------------------------
    public function index()
    {
        if (!$this->auth->loggedIn()) {
            return redirect()->to('auth/login');
        }

        $userId = $this->currentUser->id ?? 0;
        $orders = model('PenjualanModel')->getOrdersByCustomer($userId);
        $recentOrder = model('PenjualanModel')->getLatestOrderByCustomer($userId);

        $pendingCount = 0;
        $completedCount = 0;
        foreach ($orders as $o) {
            $status = $o->order_status ?? '';
            if (in_array($status, ['pending'])) {
                $pendingCount++;
            }
            if ($status === 'completed') {
                $completedCount++;
            }
        }

        $this->data['orders']         = $orders;
        $this->data['recentOrder']    = $recentOrder;
        $this->data['pendingCount']   = $pendingCount;
        $this->data['completedCount'] = $completedCount;
        $this->data['title']          = 'Dashboard Akun';

        return view('themes/indomarket/account/dashboard', $this->data);
    }

    // ---------------------------------------------------------------
    // RIWAYAT PESANAN
    // ---------------------------------------------------------------
    public function orders()
    {
        if (!$this->auth->loggedIn()) {
            return redirect()->to('auth/login');
        }

        $userId = $this->currentUser->id ?? 0;
        $this->data['orders'] = model('PenjualanModel')->getOrdersByCustomer($userId);
        $this->data['title']  = 'Riwayat Pesanan';

        return view('themes/indomarket/account/orders', $this->data);
    }

    // ---------------------------------------------------------------
    // DETAIL PESANAN
    // ---------------------------------------------------------------
    public function orderDetail($id)
    {
        // Pastikan user sudah login
        if (!$this->auth->loggedIn()) {
            return redirect()->to('auth/login');
        }

        // Ambil order + data customer berdasarkan ID
        $order = model('PenjualanModel')->getOrderWithCustomerById((int)$id);


        // Jika order tidak ditemukan
        if (!$order) {
            return redirect()->to('account/orders')
                ->with('error', 'Pesanan tidak ditemukan.');
        }

        // Validasi: pastikan order milik user yang sedang login
        // Kolom yang digunakan adalah customer_id
        if ((int) ($order->customer_id ?? 0) !== (int) $this->currentUser->id) {
            return redirect()->to('account/orders')
                ->with('error', 'Akses ditolak.');
        }

        // Ambil detail item pesanan
        $details = model('PenjualanDetailModel')->getDetailByPenjualan($order->id);

        // Jika pesanan completed, ambil review yang sudah dibuat user untuk produk-produk di pesanan ini
        $existingReviews = [];
        if ($order->order_status === 'completed') {
            $reviewModel = model('ReviewModel');
            $userId = $this->currentUser->id;

            foreach ($details as $d) {
                $review = $reviewModel->getByProductAndUser((int) $d->product_id, (int) $userId);
                if ($review) {
                    $existingReviews[$d->product_id] = $review;
                }
            }
        }

        // Kirim data ke view
        $this->data['order']           = $order;
        $this->data['details']         = $details;
        $this->data['existingReviews'] = $existingReviews;
        $this->data['title']           = 'Detail Pesanan ' . $order->invoice_no;

        // Tampilkan halaman detail pesanan
        return view('themes/indomarket/account/order_detail', $this->data);
    }

    // ---------------------------------------------------------------
    // SUBMIT REVIEW (dari halaman detail pesanan)
    // ---------------------------------------------------------------
    public function submitReview()
    {
        // 1. Cek login
        if (!$this->auth->loggedIn()) {
            return redirect()->to('auth/login')
                ->with('error', 'Login terlebih dahulu untuk memberikan ulasan.');
        }

        $userId    = (int) $this->currentUser->id;
        $productId = (int) $this->request->getPost('product_id');
        $orderId   = (int) $this->request->getPost('order_id');
        $rating    = (int) $this->request->getPost('rating');
        $ulasan    = trim($this->request->getPost('ulasan') ?? '');

        // 2. Validasi rating
        if ($rating < 1 || $rating > 5) {
            return redirect()->back()->with('error', 'Rating harus antara 1 sampai 5.');
        }

        // 3. Validasi komentar
        if (mb_strlen($ulasan) > 1000) {
            return redirect()->back()->with('error', 'Ulasan terlalu panjang (maks 1000 karakter).');
        }

        // 4. Validasi: Pesanan ada dan milik user ini
        $order = model('PenjualanModel')->find($orderId);
        if (!$order) {
            return redirect()->back()->with('error', 'Pesanan tidak ditemukan.');
        }

        if ((int) ($order->customer_id ?? 0) !== $userId) {
            return redirect()->back()->with('error', 'Akses ditolak.');
        }

        // 5. Validasi: Pesanan berstatus completed
        if ($order->order_status !== 'completed') {
            return redirect()->back()->with('error', 'Ulasan hanya dapat diberikan untuk pesanan yang sudah selesai.');
        }

        // 6. Validasi: Produk ada di detail pesanan
        $detail = $this->db->table('t_penjualan_detail')
            ->where('penjualan_id', $orderId)
            ->where('product_id', $productId)
            ->get()
            ->getRow();

        if (!$detail) {
            return redirect()->back()->with('error', 'Produk tidak ditemukan dalam pesanan ini.');
        }

        // 7. Simpan atau update review
        $reviewModel = model('ReviewModel');
        $existing = $reviewModel->getByProductAndUser($productId, $userId);

        if ($existing) {
            // Update review yang sudah ada
            $reviewModel->update($existing->id, [
                'rating'              => $rating,
                'ulasan'              => $ulasan,
                'penjualan_detail_id' => $detail->id,
            ]);
            $msg = 'Ulasan berhasil diperbarui!';
        } else {
            // Buat review baru
            $reviewModel->insert([
                'product_id'          => $productId,
                'user_id'             => $userId,
                'rating'              => $rating,
                'ulasan'              => $ulasan,
                'is_visible'          => 1,
                'penjualan_detail_id' => $detail->id,
            ]);
            $msg = 'Ulasan berhasil dikirim! Terima kasih.';
        }

        return redirect()->to('account/orders/detail/' . $orderId)
            ->with('success', $msg);
    }

    // ---------------------------------------------------------------
    // PROFIL
    // FIX ISSUE #8: ambil data terbaru dari DB, null-safe
    // ---------------------------------------------------------------
    public function profile()
    {
        if (!$this->auth->loggedIn()) {
            return redirect()->to('auth/login');
        }

        $db = \Config\Database::connect();
        // Ambil data terbaru langsung dari DB (bukan dari session Ion Auth)
        $user = $db
            ->table('users')
            ->where('id', $this->currentUser->id)
            ->get()
            ->getRow(); // getRow() → object

             // Ambil area pengiriman yang aktif
        $shippingAreas = model(ShippingAreaModel::class)
            ->where('is_active', 1)
            ->orderBy('area_name', 'ASC')
            ->findAll();

        $this->data['user']  = $user ?? $this->currentUser;
        $this->data['shippingAreas'] = $shippingAreas;
        $this->data['title'] = 'Profil Saya';

         // Pilihan wilayah untuk formulir Batterbit
        $this->data['provinceOptions'] = [
            'Jawa Tengah',
        ];

        $this->data['cityOptions'] = [
            'Batang', 'Pekalongan'
        ];

        // Sesuaikan daftar ini dengan kode pos yang sudah kamu verifikasi
        $this->data['postalCodeOptions'] = [
            '51274','51273', '51271'
        ];

        return view('themes/indomarket/account/profile', $this->data);
    }

    // ---------------------------------------------------------------
    // UPDATE PROFIL
    // ---------------------------------------------------------------
    public function updateProfile()
    {
        if (!$this->auth->loggedIn()) {
            return redirect()->to('auth/login');
        }

        $userId = $this->currentUser->id;

        $provinceOptions = ['Jawa Tengah'];
        $cityOptions = ['Batang', 'Pekalongan'];
        $postalCodeOptions = ['51274','51273', '51271'];
        // Validasi minimal
        $rules = [
            'first_name' => 'required|min_length[2]|max_length[50]',
            'last_name'  => 'permit_empty|max_length[50]',
            'phone'      => 'required|max_length[20]|regex_match[/^[0-9+\-\s()]{8,20}$/]',
            'alamat'     => 'required|min_length[10]|max_length[255]',
            'provinsi'   => 'required|in_list[' . implode(',', $provinceOptions) . ']',
            'kota'       => 'required|in_list[' . implode(',', $cityOptions) . ']',
            'kode_pos'   => 'required|in_list[' . implode(',', $postalCodeOptions) . ']',
            'latitude' => 'required|decimal|greater_than_equal_to[-90]|less_than_equal_to[90]',
            'longitude' => 'required|decimal|greater_than_equal_to[-180]|less_than_equal_to[180]',
        ];

        if (!$this->validate($rules)) {
            return redirect()->back()
                ->withInput()
                ->with('errors', $this->validator->getErrors());
        }

            $db = \Config\Database::connect();

        helper('delivery');
        if (!delivery_valid_coordinates($this->request->getPost('latitude'), $this->request->getPost('longitude'))) {
            return redirect()->back()->withInput()->with('errors', [
                'Tentukan titik lokasi pengiriman pada peta sebelum menyimpan profil.',
            ]);
        }

        // Validasi link Google Maps manual (fallback lokasi)
        helper('delivery');
        $gmapsInput = trim((string) $this->request->getPost('gmaps_link'));
        $gmapsLink  = '';
        if ($gmapsInput !== '') {
            $gmapsLink = delivery_normalize_gmaps_url($gmapsInput);
            if ($gmapsLink === null) {
                return redirect()->back()
                    ->withInput()
                    ->with('errors', [
                        'Link Google Maps tidak valid. Gunakan link dari Google Maps, misalnya https://maps.app.goo.gl/xxxx',
                    ]);
            }
        }

        // FIX #1: Peta nama field form → nama kolom DB aktual
        $updateData = [
            'first_name'  => $this->request->getPost('first_name'),
            'last_name'   => $this->request->getPost('last_name') ?? '',
            'phone'       => $this->request->getPost('phone') ?? '',
            'address'     => $this->request->getPost('alamat') ?? '',
            'latitude'    => (float) $this->request->getPost('latitude'),
            'longitude'   => (float) $this->request->getPost('longitude'),
            'gmaps'       => $gmapsLink, // form: gmaps_link → DB: gmaps (sudah divalidasi)
            'city'        => $this->request->getPost('kota') ?? '',        // form: kota    → DB: city
            'province'    => $this->request->getPost('provinsi') ?? '',    // form: provinsi → DB: province
            'postal_code' => $this->request->getPost('kode_pos') ?? '',   // form: kode_pos → DB: postal_code
        ];

        // Upload avatar (opsional)
        $avatarFile = $this->request->getFile('avatar');
        if ($avatarFile && $avatarFile->isValid() && !$avatarFile->hasMoved()) {
            $allowedTypes = ['image/jpeg', 'image/png', 'image/webp'];

            if (in_array($avatarFile->getMimeType(), $allowedTypes)
                && $avatarFile->getSize() <= 2 * 1024 * 1024) {

                $uploadDir = FCPATH . 'uploads/avatars';
                if (!is_dir($uploadDir)) {
                    mkdir($uploadDir, 0755, true);
                }

                $avatarName = $avatarFile->getRandomName();
                $avatarFile->move($uploadDir, $avatarName);
                $updateData['avatar'] = 'uploads/avatars/' . $avatarName;
            }
        }

        // FIX #1: Gunakan QueryBuilder raw — lebih aman dan langsung
        $result = $db->table('users')
                     ->where('id', $userId)
                     ->update($updateData);

        if ($result === false) {
            return redirect()->back()
                ->withInput()
                ->with('error', 'Gagal menyimpan profil. Silakan coba lagi.');
        }

        return redirect()->to('account/profile')
            ->with('success', 'Profil berhasil diperbarui!');
    }

    /**
     * Semua respons menyertakan token CSRF terbaru karena Config\Security::$regenerate = true
     * (token berubah setelah setiap POST yang lolos filter).
     */
    /**
     * Proxy pencarian alamat Geoapify. API key hanya digunakan di server.
     */
    public function searchAddress()
    {
        if (!$this->auth->loggedIn()) {
            return $this->response->setStatusCode(401)->setJSON(['results' => []]);
        }

        $query = trim((string) $this->request->getGet('q'));
        if (mb_strlen($query) < 3 || mb_strlen($query) > 180) {
            return $this->response->setJSON(['results' => []]);
        }

        $apiKey = trim((string) model('SettingModel')->getValue('delivery_geoapify_api_key', ''));
        if ($apiKey === '') {
            return $this->response->setStatusCode(503)->setJSON([
                'message' => 'Pencarian alamat belum tersedia. Admin perlu mengisi Geoapify API Key.',
                'results' => [],
            ]);
        }

        $url = 'https://api.geoapify.com/v1/geocode/autocomplete?text='
            . rawurlencode($query)
            . '&filter=countrycode:id&limit=5&format=json&apiKey=' . rawurlencode($apiKey);

        try {
            $client = \Config\Services::curlrequest([
                'timeout' => 10,
                'connect_timeout' => 4,
                'http_errors' => false,
            ]);
            $response = $client->get($url, ['headers' => ['Accept' => 'application/json']]);
            if ($response->getStatusCode() !== 200) {
                return $this->response->setStatusCode(502)->setJSON([
                    'message' => 'Pencarian alamat gagal. Coba lagi beberapa saat.',
                    'results' => [],
                ]);
            }

            $payload = json_decode((string) $response->getBody(), true);
            $results = [];
            foreach (($payload['results'] ?? []) as $item) {
                if (!isset($item['lat'], $item['lon']) || !is_numeric($item['lat']) || !is_numeric($item['lon'])) {
                    continue;
                }
                $results[] = [
                    'label' => (string) ($item['formatted'] ?? $item['address_line1'] ?? 'Lokasi ditemukan'),
                    'latitude' => (float) $item['lat'],
                    'longitude' => (float) $item['lon'],
                ];
            }

            return $this->response->setHeader('Cache-Control', 'no-store')->setJSON([
                'results' => $results,
            ]);
        } catch (\Throwable $e) {
            return $this->response->setStatusCode(502)->setJSON([
                'message' => 'Layanan pencarian alamat sedang tidak dapat dihubungi.',
                'results' => [],
            ]);
        }
    }

    private function locationResponse(array $payload, int $status = 200)
    {
        $payload['csrf'] = ['name' => csrf_token(), 'hash' => csrf_hash()];

        return $this->response
            ->setStatusCode($status)
            ->setHeader('Cache-Control', 'no-store')
            ->setJSON($payload);
    }

    // ---------------------------------------------------------------
    // TRACK ORDER (dari halaman akun)
    // ---------------------------------------------------------------
    public function trackOrder(string $invoice)
    {
        if (!$this->auth->loggedIn()) {
            return redirect()->to('auth/login');
        }

        $order = model('PenjualanModel')->getOrderByInvoice($invoice);

        if (!$order || (int) ($order->customer_id ?? 0) !== (int) $this->currentUser->id) {
            return redirect()->to('account/orders');
        }

        $this->data['order']   = $order;
        $this->data['details'] = model('PenjualanDetailModel')->getDetailByPenjualan($order->id);
        $this->data['title']   = 'Lacak Pesanan ' . $invoice;

        return view('themes/indomarket/account/order_detail', $this->data);
    }
}