<?php

namespace App\Controllers;

use App\Models\PenjualanModel;
use App\Models\PenjualanDetailModel;

class Checkout extends BaseController
{
    public function __construct()
    {
        helper('cart_helper');
    }

    // ---------------------------------------------------------------
    // CHECKOUT FORM
    // ---------------------------------------------------------------
    public function index()
    {
        if (!$this->auth->loggedIn()) {
            session()->set('redirect_url', current_url());
            return redirect()->to('auth/login');
        }

        $buyNow = session()->get('buy_now');
        if ($buyNow) {
             $product = model('ProductModel')->find($buyNow['product_id']);
            if (!$product) {
                session()->remove('buy_now');
                return redirect()->to('products'); 
            }
           $cart = [
                $buyNow['product_id'] => [
                    'product_id' => $buyNow['product_id'],
                    'name'       => $buyNow['name'],
                    'price'      => $buyNow['price'],
                    'qty'        => $buyNow['qty'],
                    'sku'        => $buyNow['sku'],
                    'image'      => $buyNow['image'],
                ]
            ];
        } else {
            $cart = get_selected_cart();
        }
        if (empty($cart)) {
            if (!empty(get_cart())) {
                return redirect()->to('cart')->with('error', 'Silakan pilih (centang) produk di keranjang yang ingin Anda checkout.');
            }
            return redirect()->to('cart')->with('error', 'Keranjang Anda kosong.');
        }


        // Ambil data user terbaru dari DB (bukan session)
        $user = \Config\Database::connect()
            ->table('users')
            ->where('id', $this->currentUser->id)
            ->get()
            ->getRow();

        $this->data['cart'] = $cart;
        $total = 0;
        foreach($cart as $item){
            $total += $item['price'] * $item['qty'];
        }
        $this->data['total'] = $total;
        
        $promo = model('PromoModel')->getAutomaticPromo((int) $total);
        $this->data['promo'] = $promo;
        $this->data['diskon'] = $promo
            ? (int) $promo->diskon_aktual
            : 0;

        // Info tingkatan & progres promo (tampilan saja).
        // Diskon yang dipakai tetap hasil getAutomaticPromo() di atas.
        $promoModel               = model('PromoModel');
        $promoTiers               = $promoModel->getAutomaticTiers();
        $promoNext                = $promoModel->getNextTier($promoTiers, (int) $total);
        $this->data['promoTiers'] = $promoTiers;
        $this->data['promoNext']  = $promoNext;
        $this->data['promoKurang'] = $promoNext
            ? (int) $promoNext->min_subtotal - (int) $total
            : 0;

        $this->data['user']  = $user ?? $this->currentUser;
        $this->data['title'] = 'Checkout';

        $settingModel = model('SettingModel');
        $this->data['handlingFee'] = (int) $settingModel->getValue(
            'handling_fee',
            0
        );

        $this->data['shippingAreas'] = model('ShippingAreaModel')
            ->where('is_active', 1)
            ->orderBy('area_name', 'ASC')
            ->findAll();

        // Autofill checkout dari profil (nama/HP penerima tetap bisa diedit di form)
        helper('delivery');
        $this->data['profileMissing'] = delivery_profile_missing($user);
        $this->data['recipientName']  = trim(($user->first_name ?? '') . ' ' . ($user->last_name ?? ''));
        $this->data['recipientPhone'] = $user->phone ?? '';
        $this->data['savedAreaId']    = null;
        foreach ($this->data['shippingAreas'] as $area) {
            if ((string) $area->id === (string) ($user->shipping_area_id ?? '')) {
                $this->data['savedAreaId'] = $area->id; // hanya terisi bila area masih aktif
                break;
            }
        }  

        // Preview ongkir di halaman checkout menggunakan sumber hitung yang sama dengan process().
        $this->data['deliveryPreview'] = null;
        $this->data['deliveryPreviewError'] = null;
        if (delivery_valid_coordinates($user->latitude ?? null, $user->longitude ?? null)) {
            $deliverySettings = (object) [
                'origin_latitude' => $settingModel->getValue('delivery_origin_latitude', '-7.1007242'),
                'origin_longitude' => $settingModel->getValue('delivery_origin_longitude', '109.9178298'),
                'fuel_efficiency' => $settingModel->getValue('delivery_fuel_efficiency', 41),
                'fuel_price' => $settingModel->getValue('delivery_fuel_price', 10000),
                'free_radius_km' => $settingModel->getValue('delivery_free_radius_km', 1),
                'max_radius_km' => $settingModel->getValue('delivery_max_radius_km', 18),
                'long_distance_km' => $settingModel->getValue('delivery_long_distance_km', 6),
                'minimum_order' => $settingModel->getValue('delivery_minimum_order', 30000),
                'maintenance_per_km' => $settingModel->getValue('delivery_maintenance_per_km', 100),
                'rounding' => $settingModel->getValue('delivery_rounding', 500),
                'api_key' => $settingModel->getValue('delivery_geoapify_api_key', ''),
            ];
            try {
                $this->data['deliveryPreview'] = (new \App\Libraries\BatterbitDelivery())->calculate(
                    (float) $user->latitude,
                    (float) $user->longitude,
                    $deliverySettings
                );
            } catch (\Throwable $e) {
                $this->data['deliveryPreviewError'] = $e->getMessage();
            }
        }

        //settingan disable/enable metode pembayaran
        $this->data['enableMidtrans'] =
            (bool) $settingModel->getValue(
                'payment_midtrans_enabled',
                0
            );

        $this->data['enableTransfer'] =
            (bool) $settingModel->getValue(
                'payment_transfer_enabled',
                0
            );

        $this->data['enableQris'] =
            (bool) $settingModel->getValue(
                'payment_qris_enabled',
                0
            );

        if (
            !$this->data['enableMidtrans']
            && !$this->data['enableTransfer']
            && !$this->data['enableQris']
        ) {
            return redirect()->to('/')
                ->with(
                    'error',
                    'Saat ini pembayaran sedang tidak tersedia.'
                );
        }
        return view('themes/indomarket/pages/checkout', $this->data);
    }

    // ---------------------------------------------------------------
    // PROCESS ORDER
    // Menangani semua metode pembayaran: QRIS, Transfer, Midtrans
    // ---------------------------------------------------------------
    public function process()
    {
        helper('delivery');
        $buyNow = session()->get('buy_now');
        if ($buyNow) {
            $product = model('ProductModel')->find($buyNow['product_id']);
            if (!$product) {
                session()->remove('buy_now');
                return redirect()->to('products');
            }
            $cart = [
                $product->id => [
                    'product_id' => $product->id,
                    'name'       => $product->name,
                    'price'      => $product->price,
                    'qty'        => $buyNow['qty']
                ]
            ];
        } else {
            $cart = get_selected_cart();
        }

        if (empty($cart)) {
            if (!empty(get_cart())) {
                return redirect()->to('cart')->with('error', 'Silakan pilih (centang) produk di keranjang yang ingin Anda checkout.');
            }
            return redirect()->to('cart')->with('error', 'Keranjang Anda kosong.');
        }


        // ========================================
        // Ambil input terlebih dahulu
        // ========================================
        $deliveryType = $this->request->getPost('delivery_type');
        $pembayaran   = $this->request->getPost('pembayaran');

        // ========================================
        // VALIDASI
        // ========================================
        $rules = [
            'delivery_type' => ['rules' => 'required|in_list[pickup,delivery]','label' => 'Metode Pengiriman'],
            'nama_penerima' => ['rules' => 'required|min_length[3]|max_length[100]','label' => 'Nama Penerima'],
            'no_hp_penerima' => ['rules' => 'required|regex_match[/^[0-9+\-\s()]{6,20}$/]','label' => 'Nomor HP'],
            'pembayaran' => ['rules' => 'required|in_list[QRIS,Transfer,Midtrans]','label' => 'Metode Pembayaran']
        ];

        // Tambahkan validasi khusus DELIVERY
        if ($deliveryType === 'delivery') {
            $rules['alamat_pengiriman'] = [
                'rules' => 'required|min_length[10]|max_length[500]',
                'label' => 'Alamat Pengiriman'
            ];
        }

        if (!$this->validate($rules)) {
            return redirect()->back()
                ->withInput()
                ->with('errors', $this->validator->getErrors());
        }

        // ========================================
        // Setting
        // ========================================
        $settingModel = model('SettingModel');

        $handlingFee = (int) $settingModel->getValue(
            'handling_fee',
            0
        );
        $shippingAreaId = null;
        $shippingCost = 0;
        $deliveryQuote = null;

        // Subtotal dihitung di server sebelum validasi minimum belanja jarak jauh.
        $subtotal = 0;
        foreach ($cart as $item) {
            $subtotal += (int) $item['price'] * (int) $item['qty'];
        }

        if ($deliveryType === 'delivery') {
            $deliverySettings = (object) [
                'origin_latitude' => $settingModel->getValue('delivery_origin_latitude', '-7.1007242'),
                'origin_longitude' => $settingModel->getValue('delivery_origin_longitude', '109.9178298'),
                'fuel_efficiency' => $settingModel->getValue('delivery_fuel_efficiency', 41),
                'fuel_price' => $settingModel->getValue('delivery_fuel_price', 10000),
                'free_radius_km' => $settingModel->getValue('delivery_free_radius_km', 1),
                'max_radius_km' => $settingModel->getValue('delivery_max_radius_km', 18),
                'long_distance_km' => $settingModel->getValue('delivery_long_distance_km', 6),
                'minimum_order' => $settingModel->getValue('delivery_minimum_order', 30000),
                'maintenance_per_km' => $settingModel->getValue('delivery_maintenance_per_km', 100),
                'rounding' => $settingModel->getValue('delivery_rounding', 500),
                'api_key' => $settingModel->getValue('delivery_geoapify_api_key', ''),
            ];

            $userForRoute = \Config\Database::connect()->table('users')
                ->where('id', $this->currentUser->id)->get()->getRow();

            if (!$userForRoute || !delivery_valid_coordinates($userForRoute->latitude ?? null, $userForRoute->longitude ?? null)) {
                return redirect()->back()->withInput()->with('error',
                    'Titik lokasi pengiriman belum tersimpan. Lengkapi koordinat alamat di profil sebelum memilih Delivery.');
            }

            try {
                $deliveryQuote = (new \App\Libraries\BatterbitDelivery())->calculate(
                    (float) $userForRoute->latitude,
                    (float) $userForRoute->longitude,
                    $deliverySettings
                );
            } catch (\DomainException | \InvalidArgumentException | \RuntimeException $e) {
                return redirect()->back()->withInput()->with('error', $e->getMessage());
            }

            if ($deliveryQuote['requires_minimum_order'] && $subtotal < $deliveryQuote['minimum_order']) {
                return redirect()->back()->withInput()->with('error',
                    'Untuk pengiriman lebih dari 6 km, minimum belanja produk adalah Rp'
                    . number_format($deliveryQuote['minimum_order'], 0, ',', '.') . '. Subtotal Anda Rp'
                    . number_format($subtotal, 0, ',', '.') . '.');
            }

            $shippingCost = (int) $deliveryQuote['shipping_cost'];
            // shipping_area_id dipertahankan nullable untuk kompatibilitas data transaksi lama.
        }

        $enableMidtrans =
            (bool) $settingModel->getValue(
                'payment_midtrans_enabled',
                0
            );

        $enableTransfer =
            (bool) $settingModel->getValue(
                'payment_transfer_enabled',
                0
            );

        $enableQris =
            (bool) $settingModel->getValue(
                'payment_qris_enabled',
                0
            );

            if (
                $pembayaran === 'Midtrans'
                && !$enableMidtrans
            ) {
                return redirect()->back()
                    ->withInput()
                    ->with('error',
                        'Pembayaran Midtrans sedang dinonaktifkan.'
                    );
            }

            if (
                $pembayaran === 'Transfer'
                && !$enableTransfer
            ) {
                return redirect()->back()
                    ->withInput()
                    ->with('error',
                        'Transfer Bank sedang dinonaktifkan.'
                    );
            }

            if (
                $pembayaran === 'QRIS'
                && !$enableQris
            ) {
                return redirect()->back()
                    ->withInput()
                    ->with('error',
                        'Pembayaran QRIS sedang dinonaktifkan.'
                    );
            }

            $db = \Config\Database::connect();
            $user = $db->table('users')
                ->where('id', $this->currentUser->id)
                ->get()
                ->getRow();
       
        // Snapshot data pengiriman untuk order ini. Wilayah & lokasi diambil dari profil di DB
        // (bukan dari POST) supaya tidak bisa dimanipulasi dari browser.
        $recipientName  = trim(strip_tags((string) $this->request->getPost('nama_penerima')));
        $recipientPhone = trim(strip_tags((string) $this->request->getPost('no_hp_penerima')));

        $snapshot = [
            'shipping_recipient_name'  => $recipientName,
            'shipping_recipient_phone' => $recipientPhone,
            'shipping_area_name'       => null,
            'shipping_province'        => null,
            'shipping_city'            => null,
            'shipping_postal_code'     => null,
            'shipping_latitude'        => null,
            'shipping_longitude'       => null,
            'shipping_gmaps_link'      => null,
            'shipping_distance_km'     => $deliveryQuote['distance_km'] ?? null,
            'shipping_fuel_cost'       => $deliveryQuote['fuel_cost'] ?? null,
            'shipping_operational_cost' => $deliveryQuote['operational_cost'] ?? null,
            'shipping_rate_source'     => $deliveryQuote['rate_source'] ?? null,
        ];

        if ($deliveryType === 'delivery') {
            $missing = [];
            if (trim((string) ($user->province ?? '')) === '') {
                $missing[] = 'Provinsi';
            }
            if (trim((string) ($user->city ?? '')) === '') {
                $missing[] = 'Kota/Kabupaten';
            }
            if (trim((string) ($user->postal_code ?? '')) === '') {
                $missing[] = 'Kode pos';
            }

            if ($missing !== []) {
                return redirect()->back()
                    ->withInput()
                    ->with('error', 'Lengkapi data pengiriman di profil Anda terlebih dahulu: '
                        . implode(', ', $missing) . '.');
            }

            $hasCoords = delivery_valid_coordinates($user->latitude ?? null, $user->longitude ?? null);

            // Alamat dan koordinat harus berasal dari profil yang sama agar snapshot transaksi konsisten.
            $shippingAddress = trim(strip_tags((string) ($user->address ?? '')));

            $snapshot['shipping_area_name']   = null;
            $snapshot['shipping_province']    = $user->province;
            $snapshot['shipping_city']        = $user->city;
            $snapshot['shipping_postal_code'] = $user->postal_code;
            $snapshot['shipping_latitude']    = $hasCoords ? round((float) $user->latitude, 7) : null;
            $snapshot['shipping_longitude']   = $hasCoords ? round((float) $user->longitude, 7) : null;
            $snapshot['shipping_gmaps_link']  = delivery_normalize_gmaps_url($user->gmaps ?? null);
        } else {
            // Pickup: tanpa alamat/area/lokasi. Ongkir tetap 0 (shippingCost sudah 0 di atas).
            $shippingAddress = 'Pickup di toko';
        }

        // Hitung ulang promo di server.
        // Jangan mengambil nilai diskon dari browser.
        $promo = model('PromoModel')->getAutomaticPromo((int) $subtotal);

        $diskon = $promo
            ? (int) $promo->diskon_aktual
            : 0;

        $promoId = $promo ? (int) $promo->id : null;

        $totalHarga =
            $subtotal
            + $handlingFee
            + $shippingCost
            - $diskon;

        $db = \Config\Database::connect();
        $db->transStart();

        try {
            $penjualanModel = new PenjualanModel();
            $detailModel    = new PenjualanDetailModel();

            // Gunakan invoice yang sudah digenerate (jika Midtrans)
            // atau generate baru (jika manual)
            $invoiceNo = $penjualanModel->generateOnlineInvoice();
            $midtransOrderId = $invoiceNo . '-' . strtoupper(bin2hex(random_bytes(3)));

            // *** Simpan header order ***
            $orderId = $penjualanModel->insert([
                'invoice_no'       => $invoiceNo,
                'midtrans_order_id' => $midtransOrderId,
                'customer_id'      => $this->currentUser->id,
                'kasir_id'         => $this->currentUser->id,
                'shipping_area_id' => $shippingAreaId,
                'subtotal_produk'  => $subtotal,
                'handling_fee'     => $handlingFee,
                'shipping_cost'    => $shippingCost,
                'diskon'           => $diskon,
                'promo_id'         => $promoId,
                'kode_promo'       => null,
                'grand_total'      => $totalHarga,
                'pembayaran'       => $pembayaran,
                'uang_diterima'    => 0,
                'order_status'     => 'pending',
                'payment_status'   => 'unpaid',
                'shipping_address' => $shippingAddress,
                                ...$snapshot,
                'catatan_customer' => $this->request->getPost('catatan_customer') ?? '',
                'snap_token'       => null, 
                'delivery_type'    => $deliveryType,
            ], true);


            if (!$orderId) {
                throw new \Exception('Gagal membuat order. Coba lagi.');
            }
            // =====================================================
            // Generate Snap Token SETELAH order berhasil dibuat
            // =====================================================
            if ($pembayaran === 'Midtrans') {
                try {
                    $this->_initMidtrans();
                    $snapToken = $this->_generateSnapToken(
                        $midtransOrderId,
                         $invoiceNo,
                         $cart,
                         //$totalHarga,
                         $subtotal,
                         $shippingCost,
                         $handlingFee,
                         $diskon
                    );

                    $penjualanModel->update($orderId, [
                        'snap_token' => $snapToken
                    ]);

                } catch (\Exception $e) {
                    throw new \Exception(
                        'Gagal membuat pembayaran Midtrans: '
                        . $e->getMessage()
                    );
                }
            }

            
                // *** Simpan detail item + kurangi stok secara atomik ***
                foreach ($cart as $item) {
                    $productId = (int) $item['product_id'];
                    $qty       = (int) $item['qty'];
                    $price     = (int) $item['price'];

                    // Validasi jumlah pembelian
                    if ($productId <= 0 || $qty <= 0) {
                        throw new \Exception(
                            'Data produk atau jumlah pembelian tidak valid.'
                        );
                    }

                    // ==========================================
                    // 1. KURANGI STOK SECARA ATOMIK
                    // ==========================================

                    $stockUpdated = $db->table('product_inventories')
                        ->set('qty', 'qty - ' . $qty, false)
                        ->where('product_id', $productId)
                        ->where('qty >=', $qty)
                        ->update();

                    // Periksa apakah tepat satu baris stok berhasil diperbarui
                    if (!$stockUpdated || $db->affectedRows() !== 1) {
                        throw new \Exception(
                            'Stok produk ' . ($item['name'] ?? 'tersebut')
                            . ' tidak mencukupi atau sudah habis. '
                            . 'Silakan periksa kembali keranjang Anda.'
                        );
                    }

                    // ==========================================
                    // 2. AMBIL DATA PRODUK TERBARU
                    // ==========================================

                    $product = model('ProductModel')->find($productId);

                    if (!$product) {
                        throw new \Exception(
                            'Produk tidak ditemukan.'
                        );
                    }
                    $hpp = (int) ($product->hpp_total ?? 0);

                    // ==========================================
                    // 3. SIMPAN DETAIL PENJUALAN
                    // ==========================================
                    $detailInserted = $detailModel->insert([
                        'penjualan_id'  => $orderId,
                        'product_id'    => $productId,
                        'qty'           => $qty,
                        'selling_price' => $price,
                        'subtotal'      => $price * $qty,
                        'hpp_price'     => $hpp,
                    ]);

                    if (!$detailInserted) {
                        throw new \Exception(
                            'Gagal menyimpan detail produk pesanan.'
                        );
                    }
                }


            // =====================================================
            // CREATE NOTIFICATIONS FOR ADMIN/OWNER
            // =====================================================
            $adminUsers = $db->table('users_groups')
                ->join('groups', 'groups.id = users_groups.group_id')
                ->whereIn('groups.name', ['admin', 'owner', 'penjualan'])
                ->select('users_groups.user_id')
                ->get()
                ->getResult();

            $notifData = [];
            foreach ($adminUsers as $admin) {
                $notifData[] = [
                    'user_id'      => $admin->user_id,
                    'type'         => 'new_order',
                    'reference_id' => $orderId,
                    'title'        => 'Pesanan Baru: ' . $invoiceNo,
                    'message'      => 'Pesanan baru dari ' . ($this->currentUser->first_name ?? 'Pelanggan') . ' senilai Rp ' . number_format($totalHarga, 0, ',', '.'),
                    'is_read'      => 0,
                    'created_at'   => date('Y-m-d H:i:s'),
                    'updated_at'   => date('Y-m-d H:i:s'),
                ];
            }
            if (!empty($notifData)) {
                $db->table('notifications')->insertBatch($notifData);
            }

            //notif customer
            $db->table('notifications')->insert([
                'user_id'      => $this->currentUser->id,
                'type'         => 'order_created',
                'reference_id' => (string) $orderId,
                'title'        => 'Pesanan Berhasil Dibuat',
                'message'      => 'Pesanan ' . $invoiceNo .
                                ' berhasil dibuat. Silakan selesaikan pembayaran.',
                'is_read'      => 0,
                'created_at'   => date('Y-m-d H:i:s'),
                'updated_at'   => date('Y-m-d H:i:s'),
            ]);

            // =====================================================
            // CATAT PEMAKAIAN PROMO
            // Masih di dalam transaksi database.
            // Jika gagal, seluruh transaksi checkout ikut dibatalkan.
            // =====================================================
            if ($promoId !== null) {
                $promoRecorded = model('PromoModel')->recordUsage($promoId);

                if (!$promoRecorded) {
                    throw new \Exception(
                        'Kuota promo sudah habis. Silakan ulangi checkout.'
                    );
                }
            }

            // Catat audit trail dalam transaksi (tanpa data token pembayaran sensitif)
            $activityLogger = new \App\Libraries\ActivityLogger();
            $activityLogger->logInTransaction(
                $db,
                'create',
                'order',
                "Pesanan online $invoiceNo dibuat oleh pelanggan (Total: Rp " . number_format($totalHarga, 0, ',', '.') . ", Pembayaran: $pembayaran, Tipe: $deliveryType).",
                null,
                [
                    'invoice_no'       => $invoiceNo,
                    'grand_total'      => $totalHarga,
                    'subtotal_produk'  => $subtotal,
                    'shipping_cost'    => $shippingCost,
                    'handling_fee'     => $handlingFee,
                    'diskon'           => $diskon,
                    'pembayaran'       => $pembayaran,
                    'delivery_type'    => $deliveryType,
                    'order_status'     => 'pending',
                    'payment_status'   => 'unpaid',
                    'total_item'       => count($cart),
                ],
                'order',
                (int) $orderId
            );

            $db->transComplete();

            if ($db->transStatus() === false) {
                throw new \Exception('Transaksi database gagal. Silakan coba lagi.');
            }

            // =====================================================
            // HAPUS PRODUK YANG BERHASIL DI-CHECKOUT
            // =====================================================
            if (session()->has('buy_now')) {
                // Buy Now tidak menggunakan keranjang utama
                session()->remove('buy_now');
            } else {
                // Hapus produk terpilih dari session cart
                remove_selected_from_cart();

                // Hapus produk terpilih dari database cart user
                $productIds = array_map(
                    'intval',
                    array_column(array_values($cart), 'product_id')
                );

                if (!empty($productIds)) {
                    $db->table('user_cart_items')
                        ->where('user_id', $this->currentUser->id)
                        ->whereIn('product_id', $productIds)
                        ->delete();
                }
            }

            // ============================================================
            // ROUTING BERDASARKAN METODE PEMBAYARAN:
            // - Midtrans → ke halaman Snap payment
            // - QRIS/Transfer → ke halaman sukses (upload bukti)
            // ============================================================
            if ($pembayaran === 'Midtrans') {
                return redirect()->to('checkout/pay/' . $invoiceNo);
            }
            // Manual payment (QRIS / Transfer)
            return redirect()->to('checkout/success/' . $invoiceNo);

        } catch (\Exception $e) {
            $db->transRollback();
            log_message('error', '[Checkout::process] ' . $e->getMessage());

            return redirect()->back()
                ->withInput()
                ->with('error', 'Gagal memproses pesanan: ' . $e->getMessage());
        }
    }

    // ---------------------------------------------------------------
    // MIDTRANS PAYMENT PAGE
    // Menampilkan halaman Snap modal untuk Midtrans
    // ---------------------------------------------------------------
    public function pay(string $invoice)
    {
        if (!$this->auth->loggedIn()) {
            return redirect()->to('auth/login');
        }

        $order = model('PenjualanModel')->getOrderByInvoice($invoice);

        // Validasi order: harus ada, milik user ini, dan Midtrans payment
        if (!$order
            || (int) ($order->customer_id ?? 0) !== (int) $this->currentUser->id
            || $order->pembayaran !== 'Midtrans'
        ) {
            return redirect()->to('account/orders')
                ->with('error', 'Halaman tidak ditemukan.');
        }

        // Jika sudah dibayar, langsung ke success
        if (in_array($order->order_status, ['processing', 'shipped', 'completed'])) {
            return redirect()->to('checkout/success/' . $invoice)
                ->with('success', 'Pembayaran Anda sudah berhasil diproses!');
        }

        // Jika snap_token kosong atau expired, generate ulang
        if (empty($order->snap_token)) {
            try {
                $this->_initMidtrans();

                // Rebuild cart dari detail order untuk regenerate token
                $details = model('PenjualanDetailModel')->getDetailByPenjualan($order->id);
                $cartForToken = [];
                foreach ($details as $d) {
                    $cartForToken[$d->product_id] = [
                        'product_id' => $d->product_id,
                        'name'       => $d->product_name,
                        'price'      => $d->selling_price,
                        'qty'        => $d->qty,
                    ];
                }

                $snapToken = $this->_generateSnapToken(
                    $order->midtrans_order_id,
                    $order->invoice_no,
                    $cartForToken,
                    (int)$order->subtotal_produk,
                    (int)$order->shipping_cost,
                    (int)$order->handling_fee,
                    (int)$order->diskon,
                    //(int)$order->grand_total,
                    );
                model('PenjualanModel')->update($order->id, ['snap_token' => $snapToken]);
                $order->snap_token = $snapToken;

            } catch (\Exception $e) {
                log_message('error', '[Checkout::pay] Gagal regenerate token: ' . $e->getMessage());
                return redirect()->to('account/orders')
                    ->with('error', 'Gagal memuat halaman pembayaran. Hubungi kami untuk bantuan. Invoice: ' . $invoice);
            }
        }

        $this->data['order']             = $order;
        $this->data['title']             = 'Selesaikan Pembayaran';
        $this->data['midtransClientKey'] = env('MIDTRANS_CLIENT_KEY');
        $this->data['isProduction']      = (bool) env('MIDTRANS_IS_PRODUCTION', false);

        return view('themes/indomarket/pages/checkout_pay', $this->data);
    }

    // ---------------------------------------------------------------
    // MIDTRANS RETURN — dipanggil setelah user selesai di Snap
    // (via JavaScript redirect dari snap.pay() callbacks)
    // ---------------------------------------------------------------
    public function midtransReturn(string $invoice)
    {
        if (!$this->auth->loggedIn()) {
            return redirect()->to('auth/login');
        }

        // Beri waktu webhook Midtrans untuk memperbarui status
        // (dalam kasus race condition antara redirect dan webhook)
        sleep(1);

        $order = model('PenjualanModel')->getOrderByInvoice($invoice);

        if (!$order || (int) ($order->customer_id ?? 0) !== (int) $this->currentUser->id) {
            return redirect()->to('account/orders');
        }

        // Arahkan berdasarkan status terkini
        if (in_array($order->order_status, ['processing', 'shipped', 'completed'])) {
            return redirect()->to('checkout/success/' . $invoice)
                ->with('success', 'Pembayaran berhasil! Pesanan Anda sedang diproses.');
        }

        if ($order->order_status === 'cancelled') {
            return redirect()->to('account/orders')
                ->with('error', 'Pembayaran gagal atau kadaluarsa. Silakan buat pesanan baru.');
        }

        // Masih pending (belum ada konfirmasi dari Midtrans)
        return redirect()->to('checkout/success/' . $invoice)
            ->with('info', 'Pembayaran Anda sedang diverifikasi. Kami akan memberitahu Anda melalui email setelah dikonfirmasi.');
    }

    // ---------------------------------------------------------------
    // SUCCESS PAGE
    // Handle kedua flow: manual payment dan Midtrans
    // ---------------------------------------------------------------
    public function success(string $invoice)
    {
        // Halaman success bisa diakses tanpa login untuk lacak order
        // tapi jika login, pastikan order milik user
        $order = model('PenjualanModel')->getOrderByInvoice($invoice);

        if (!$order) {
            return redirect()->to('/');
        }

        // Jika user login, pastikan order miliknya
        if ($this->auth->loggedIn()
            && !empty($order->customer_id)
            && (int) $order->customer_id !== (int) $this->currentUser->id
        ) {
            return redirect()->to('account/orders');
        }

        $this->data['order'] = $order;
        $this->data['title'] = 'Pesanan Berhasil Dibuat!';

        return view('themes/indomarket/pages/checkout_success', $this->data);
    }

    // ---------------------------------------------------------------
    // UPLOAD FORM (Manual payment: QRIS/Transfer)
    // ---------------------------------------------------------------
    public function uploadForm(string $invoice)
    {
        $order = model('PenjualanModel')->getOrderByInvoice($invoice);

        if (!$order || (int) ($order->customer_id ?? 0) !== (int) $this->currentUser->id) {
            return redirect()->to('/');
        }

        $this->data['order'] = $order;
        $this->data['title'] = 'Upload Bukti Pembayaran';
        
        return view('themes/indomarket/pages/upload_bukti', $this->data);
    }

    // ---------------------------------------------------------------
    // UPLOAD BUKTI BAYAR (Manual payment: QRIS/Transfer)
    // ---------------------------------------------------------------
    public function uploadBukti(string $invoice)
    {
        $order = model('PenjualanModel')->getOrderByInvoice($invoice);

        if (!$order || (int) ($order->customer_id ?? 0) !== (int) $this->currentUser->id) {
            return redirect()->to('/');
        }

        $file = $this->request->getFile('bukti_bayar');

        if (!$file || !$file->isValid()) {
            return redirect()->back()->with('error', 'File tidak valid. Silakan upload ulang.');
        }

        $allowedExt = ['jpg', 'jpeg', 'png', 'pdf'];
        if (!in_array(strtolower($file->getExtension()), $allowedExt)) {
            return redirect()->back()
                ->with('error', 'Format file tidak didukung. Gunakan JPG, PNG, atau PDF.');
        }

        if ($file->getSize() > 5 * 1024 * 1024) {
            return redirect()->back()->with('error', 'Ukuran file maksimal 5MB.');
        }

        $uploadDir = FCPATH . 'uploads/bukti_bayar';
        if (!is_dir($uploadDir)) {
            mkdir($uploadDir, 0755, true);
        }

        $fileName = $file->getRandomName();
        $file->move($uploadDir, $fileName);

        model('PenjualanModel')->update($order->id, [
            'payment_proof'  => 'uploads/bukti_bayar/' . $fileName,
            'order_status'   => 'pending',
            'payment_status' => 'pending_verification',
        ]);

        //agar user tidak bisa akses checkout/upload/nomor invoice
       
        return redirect()->to('account/orders/detail/' . $order->id)
            ->with('success', 'Bukti pembayaran berhasil diupload! Menunggu verifikasi dari tim kami.');
    }

    // ================================================================
    // PRIVATE HELPER METHODS
    // ================================================================

    /**
     * Inisialisasi konfigurasi Midtrans dari .env
     */
    private function _initMidtrans(): void
    {
        $serverKey = env('MIDTRANS_SERVER_KEY');

        if (empty($serverKey)) {
            throw new \Exception('MIDTRANS_SERVER_KEY belum dikonfigurasi di .env');
        }

        \Midtrans\Config::$serverKey    = $serverKey;
        \Midtrans\Config::$isProduction = (bool) env('MIDTRANS_IS_PRODUCTION', false);
        \Midtrans\Config::$isSanitized  = true; // Bersihkan input sebelum dikirim
        \Midtrans\Config::$is3ds        = true; // Wajibkan 3DS untuk kartu kredit
    }

    /**
     * Generate Snap Token dari Midtrans API
     *
     * @param string $orderId  Nomor invoice kita (jadi order_id di Midtrans)
     * @param array  $cart       Data keranjang belanja
     * @param int    $totalAmount Total pembayaran dalam Rupiah
     * @return string Snap token
     * @throws \Exception Jika Midtrans API gagal
     */
    private function _generateSnapToken(
        string $midtransOrderId,
        string $invoiceNo,
        array $cart,
        int $subtotal,
        int $shippingCost,
        int $handlingFee,
        int $diskon
        ): string
    {
        $totalAmount = $subtotal + $shippingCost + $handlingFee - $diskon;
        // Build item details (Midtrans requires this match gross_amount)
        $itemDetails = [];
        foreach ($cart as $item) {
            $itemDetails[] = [
                'id'       => 'PROD-' . ($item['product_id'] ?? 0),
                'price'    => (int) $item['price'],
                'quantity' => (int) $item['qty'],
                // Midtrans max 50 karakter untuk nama item
                'name'     => mb_substr($item['name'] ?? 'Produk', 0, 50),
            ];
        }

        if ($handlingFee > 0) {
            $itemDetails[] = [
                'id'       => 'HANDLING',
                'price'    => $handlingFee,
                'quantity' => 1,
                'name'     => 'Biaya Penanganan'
            ];
        }

        if ($shippingCost > 0) {
            $itemDetails[] = [
                'id'       => 'SHIPPING',
                'price'    => $shippingCost,
                'quantity' => 1,
                'name'     => 'Biaya Pengiriman'
            ];
        }

        if ($diskon > 0) {
            $itemDetails[] = [
                'id'       => 'DISCOUNT',
                'price'    => -$diskon,
                'quantity' => 1,
                'name'     => 'Diskon'
            ];
        }

        // Data customer dari user yang sedang login
        $customerDetails = [
            'first_name' => $this->currentUser->first_name ?? 'Pelanggan',
            'last_name'  => $this->currentUser->last_name  ?? '',
            'email'      => $this->currentUser->email      ?? '',
            'phone'      => $this->request->getPost('no_hp_penerima')
                            ?? $this->currentUser->phone
                            ?? '',
        ];

        $params = [
            'transaction_details' => [
                'order_id'     => $midtransOrderId,     // Harus unik & match dengan invoice kita
                'gross_amount' => $totalAmount,   // Total dalam Rupiah (integer)
            ],
            'customer_details' => $customerDetails,
            'item_details'     => $itemDetails,

            // URL callbacks setelah pembayaran
            'callbacks' => [
                'finish' => site_url('checkout/midtransReturn/' . $invoiceNo),
            ],

            // Expiry: order expired setelah 24 jam jika belum dibayar
            'expiry' => [
                'start_time' => date('Y-m-d H:i:s O'),
                'unit'       => 'hours',
                'duration'   => 24,
            ],
        ];

        // Panggil Midtrans API
        return \Midtrans\Snap::getSnapToken($params);
    }
}