<?php

namespace App\Libraries;

/**
 * Perhitungan ongkir Smart Delivery Batterbit.
 * Jarak diperoleh dari Geoapify Routing API (mode motorcycle).
 */
class BatterbitDelivery
{
    public function calculate(float $destinationLat, float $destinationLng, object $settings): array
    {
        $originLat = (float) ($settings->origin_latitude ?? 0);
        $originLng = (float) ($settings->origin_longitude ?? 0);
        $apiKey = trim((string) ($settings->api_key ?? ''));

        if ($apiKey === '' || ! $this->validCoordinates($originLat, $originLng)) {
            throw new \RuntimeException('Konfigurasi lokasi produksi atau Geoapify API key belum lengkap.');
        }
        if (! $this->validCoordinates($destinationLat, $destinationLng)) {
            throw new \InvalidArgumentException('Koordinat alamat pelanggan tidak valid.');
        }

        $url = 'https://api.geoapify.com/v1/routing?waypoints='
            . rawurlencode($originLat . ',' . $originLng . '|' . $destinationLat . ',' . $destinationLng)
            . '&mode=motorcycle&apiKey=' . rawurlencode($apiKey);

        $client = \Config\Services::curlrequest([
            'timeout' => 12,
            'connect_timeout' => 5,
            'http_errors' => false,
        ]);

        try {
            $response = $client->get($url, ['headers' => ['Accept' => 'application/json']]);
        } catch (\Throwable $e) {
            throw new \RuntimeException('Layanan penghitungan rute sedang tidak dapat dihubungi. Coba kembali atau pilih Pickup.');
        }

        if ($response->getStatusCode() !== 200) {
            throw new \RuntimeException('Rute pengiriman belum dapat dihitung. Silakan coba kembali atau pilih Pickup.');
        }

        $payload = json_decode((string) $response->getBody(), true);
        $meters = $payload['features'][0]['properties']['distance'] ?? null;
        if (! is_numeric($meters) || (float) $meters <= 0) {
            throw new \RuntimeException('Rute ke alamat tersebut tidak ditemukan. Periksa kembali titik lokasi.');
        }

        $distanceKm = round(((float) $meters) / 1000, 2);
        $freeRadius = max(0, (float) ($settings->free_radius_km ?? 1));
        $maxRadius = max(0, (float) ($settings->max_radius_km ?? 18));
        $longDistance = max(0, (float) ($settings->long_distance_km ?? 6));
        $minimumOrder = max(0, (int) ($settings->minimum_order ?? 30000));

        if ($distanceKm > $maxRadius) {
            throw new \DomainException('Alamat berada di luar jangkauan delivery Batterbit (maksimal ' . $maxRadius . ' km).');
        }

        $efficiency = max(1, (float) ($settings->fuel_efficiency ?? 41));
        $fuelPrice = max(0, (int) ($settings->fuel_price ?? 10000));
        $maintenanceRate = max(0, (int) ($settings->maintenance_per_km ?? 100));
        $rounding = max(1, (int) ($settings->rounding ?? 500));

        $roundTripKm = $distanceKm * 2;
        $fuelCost = (int) ceil(($roundTripKm / $efficiency) * $fuelPrice);
        $operationalCost = (int) ceil($roundTripKm * $maintenanceRate);

        $shippingCost = 0;
        if ($distanceKm > $freeRadius) {
            $rawCost = $fuelCost + $operationalCost;
            $shippingCost = (int) (ceil($rawCost / $rounding) * $rounding);
        }

        return [
            'distance_km' => $distanceKm,
            'shipping_cost' => $shippingCost,
            'fuel_cost' => $distanceKm <= $freeRadius ? 0 : $fuelCost,
            'operational_cost' => $distanceKm <= $freeRadius ? 0 : $operationalCost,
            'requires_minimum_order' => $distanceKm > $longDistance,
            'minimum_order' => $minimumOrder,
            'rate_source' => 'geoapify_motorcycle',
        ];
    }

    private function validCoordinates(float $lat, float $lng): bool
    {
        return $lat >= -90 && $lat <= 90 && $lng >= -180 && $lng <= 180
            && ! ($lat == 0.0 && $lng == 0.0);
    }
}
