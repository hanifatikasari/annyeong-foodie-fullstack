<?php

namespace App\Database\Migrations;

use CodeIgniter\Database\Migration;

/**
 * Smart Delivery Batterbit: tarif berbasis rute dan snapshot biaya per pesanan.
 */
class AddSmartDeliverySettingsAndSnapshot extends Migration
{
    public function up()
    {
        $settings = [
            ['setting_key'=>'delivery_origin_latitude','setting_value'=>'-7.1007242','setting_group'=>'delivery','label'=>'Latitude lokasi produksi'],
            ['setting_key'=>'delivery_origin_longitude','setting_value'=>'109.9178298','setting_group'=>'delivery','label'=>'Longitude lokasi produksi'],
            ['setting_key'=>'delivery_fuel_efficiency','setting_value'=>'41','setting_group'=>'delivery','label'=>'Konsumsi kendaraan (km/liter)'],
            ['setting_key'=>'delivery_fuel_price','setting_value'=>'10000','setting_group'=>'delivery','label'=>'Harga bensin per liter (Rp)'],
            ['setting_key'=>'delivery_free_radius_km','setting_value'=>'1','setting_group'=>'delivery','label'=>'Radius gratis (km)'],
            ['setting_key'=>'delivery_max_radius_km','setting_value'=>'18','setting_group'=>'delivery','label'=>'Radius maksimum (km)'],
            ['setting_key'=>'delivery_long_distance_km','setting_value'=>'6','setting_group'=>'delivery','label'=>'Ambang minimum belanja (km)'],
            ['setting_key'=>'delivery_minimum_order','setting_value'=>'30000','setting_group'=>'delivery','label'=>'Minimum belanja jarak jauh (Rp)'],
            ['setting_key'=>'delivery_maintenance_per_km','setting_value'=>'100','setting_group'=>'delivery','label'=>'Cadangan perawatan per km PP (Rp)'],
            ['setting_key'=>'delivery_rounding','setting_value'=>'500','setting_group'=>'delivery','label'=>'Pembulatan ongkir (Rp)'],
            ['setting_key'=>'delivery_geoapify_api_key','setting_value'=>'','setting_group'=>'delivery','label'=>'Geoapify API key'],
        ];

        $builder = $this->db->table('settings');
        foreach ($settings as $row) {
            $exists = $builder->where('setting_key', $row['setting_key'])->countAllResults();
            if (!$exists) {
                $this->db->table('settings')->insert($row);
            }
        }

        $fields = [
            'shipping_distance_km' => ['type'=>'DECIMAL','constraint'=>'8,2','null'=>true],
            'shipping_fuel_cost' => ['type'=>'INT','constraint'=>10,'unsigned'=>true,'null'=>true],
            'shipping_operational_cost' => ['type'=>'INT','constraint'=>10,'unsigned'=>true,'null'=>true],
            'shipping_rate_source' => ['type'=>'VARCHAR','constraint'=>30,'null'=>true],
        ];
        foreach ($fields as $name=>$definition) {
            if (!$this->db->fieldExists($name, 't_penjualan')) {
                $this->forge->addColumn('t_penjualan', [$name=>$definition]);
            }
        }
    }

    public function down()
    {
        foreach (['shipping_distance_km','shipping_fuel_cost','shipping_operational_cost','shipping_rate_source'] as $field) {
            if ($this->db->fieldExists($field, 't_penjualan')) {
                $this->forge->dropColumn('t_penjualan', $field);
            }
        }
        $this->db->table('settings')->whereIn('setting_key', [
            'delivery_origin_latitude','delivery_origin_longitude','delivery_fuel_efficiency',
            'delivery_fuel_price','delivery_free_radius_km','delivery_max_radius_km',
            'delivery_long_distance_km','delivery_minimum_order','delivery_maintenance_per_km',
            'delivery_rounding','delivery_geoapify_api_key'
        ])->delete();
    }
}
