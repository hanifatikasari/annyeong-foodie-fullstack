<?php

namespace App\Controllers\Admin;

use App\Controllers\BaseController;
use App\Models\SettingModel;

class SettingsController extends BaseController
{
    protected $settingModel;

    public function __construct()
    {
        $this->settingModel = new SettingModel();
    }

    public function payment()
    {
        $data['title'] = 'Payment Settings';

        $data['currentAdminMenu']    = '';
        $data['currentAdminSubMenu'] = 'payment_setting';

        $data['settings'] = [
            'midtrans' => $this->settingModel->getValue(
                'payment_midtrans_enabled',
                0
            ),

            'transfer' => $this->settingModel->getValue(
                'payment_transfer_enabled',
                0
            ),

            'qris' => $this->settingModel->getValue(
                'payment_qris_enabled',
                0
            ),
            'cash' => $this->settingModel->getValue(
                'payment_cash_enabled',
                1
            ),
        ];

        return view(
            'admin/settings/payment',
            $data
        );
    }

    public function savePayment()
    {
        $this->settingModel->setValue(
            'payment_midtrans_enabled',
            $this->request->getPost('midtrans') ? 1 : 0
        );

        $this->settingModel->setValue(
            'payment_transfer_enabled',
            $this->request->getPost('transfer') ? 1 : 0
        );

        $this->settingModel->setValue(
            'payment_qris_enabled',
            $this->request->getPost('qris') ? 1 : 0
        );

        $this->settingModel->setValue(
            'payment_cash_enabled',
            $this->request->getPost('cash') ? 1 : 0
        );

        return redirect()
            ->back()
            ->with(
                'success',
                'Pengaturan pembayaran berhasil disimpan.'
            );
    }

    public function handlingFee()
    {
        $settingModel=model('SettingModel');

        return view('admin/settings/handling_fee',[
            'title'=>'Handling Fee',
            'currentAdminSubMenu'=>'handling_fee',
            'fee'=>$settingModel->getValue('handling_fee',5000)
        ]);
    }

    public function saveHandlingFee()
    {
        model('SettingModel')->setValue(
            'handling_fee',
            $this->request->getPost('fee')
        );

        return redirect()->back()->with(
            'success',
            'Handling fee berhasil disimpan.'
        );
    }

    public function delivery()
    {
        $keys = [
            'origin_latitude' => 'delivery_origin_latitude',
            'origin_longitude' => 'delivery_origin_longitude',
            'fuel_efficiency' => 'delivery_fuel_efficiency',
            'fuel_price' => 'delivery_fuel_price',
            'free_radius_km' => 'delivery_free_radius_km',
            'max_radius_km' => 'delivery_max_radius_km',
            'long_distance_km' => 'delivery_long_distance_km',
            'minimum_order' => 'delivery_minimum_order',
            'maintenance_per_km' => 'delivery_maintenance_per_km',
            'rounding' => 'delivery_rounding',
            'api_key' => 'delivery_geoapify_api_key',
        ];
        $settings = [];
        foreach ($keys as $field => $key) {
            $settings[$field] = $this->settingModel->getValue($key, '');
        }
        $hasApiKey = trim((string) ($settings['api_key'] ?? '')) !== '';
        $settings['api_key'] = ''; // Jangan pernah mengirim nilai rahasia kembali ke HTML.
        return view('admin/settings/delivery', [
            'title' => 'Smart Delivery',
            'currentAdminSubMenu' => 'delivery_setting',
            'settings' => $settings,
            'hasApiKey' => $hasApiKey,
        ]);
    }

    public function saveDelivery()
    {
        $rules = [
            'origin_latitude' => 'required|decimal|greater_than_equal_to[-90]|less_than_equal_to[90]',
            'origin_longitude' => 'required|decimal|greater_than_equal_to[-180]|less_than_equal_to[180]',
            'fuel_efficiency' => 'required|decimal|greater_than[0]',
            'fuel_price' => 'required|is_natural',
            'free_radius_km' => 'required|decimal|greater_than_equal_to[0]',
            'max_radius_km' => 'required|decimal|greater_than[0]',
            'long_distance_km' => 'required|decimal|greater_than_equal_to[0]',
            'minimum_order' => 'required|is_natural',
            'maintenance_per_km' => 'required|is_natural',
            'rounding' => 'required|is_natural_no_zero',
            'api_key' => 'permit_empty|max_length[200]',
        ];
        if (!$this->validate($rules)) {
            return redirect()->back()->withInput()->with('errors', $this->validator->getErrors());
        }

        $values = [
            'delivery_origin_latitude' => $this->request->getPost('origin_latitude'),
            'delivery_origin_longitude' => $this->request->getPost('origin_longitude'),
            'delivery_fuel_efficiency' => $this->request->getPost('fuel_efficiency'),
            'delivery_fuel_price' => $this->request->getPost('fuel_price'),
            'delivery_free_radius_km' => $this->request->getPost('free_radius_km'),
            'delivery_max_radius_km' => $this->request->getPost('max_radius_km'),
            'delivery_long_distance_km' => $this->request->getPost('long_distance_km'),
            'delivery_minimum_order' => $this->request->getPost('minimum_order'),
            'delivery_maintenance_per_km' => $this->request->getPost('maintenance_per_km'),
            'delivery_rounding' => $this->request->getPost('rounding'),
        ];
        $apiKey = trim((string) $this->request->getPost('api_key'));
        if ($apiKey !== '') {
            $values['delivery_geoapify_api_key'] = $apiKey;
        }
        foreach ($values as $key => $value) {
            $this->settingModel->setValue($key, $value);
        }

        return redirect()->to('admin/settings/delivery')->with('success', 'Pengaturan Smart Delivery berhasil disimpan.');
    }
}