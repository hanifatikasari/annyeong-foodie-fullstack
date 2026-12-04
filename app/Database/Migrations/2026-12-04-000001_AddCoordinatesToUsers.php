<?php

namespace App\Database\Migrations;

use CodeIgniter\Database\Migration;

class AddCoordinatesToUsers extends Migration
{
    public function up()
    {
        if (! $this->db->fieldExists('latitude', 'users')) {
            $this->forge->addColumn('users', [
                'latitude' => [
                    'type' => 'DECIMAL',
                    'constraint' => '10,7',
                    'null' => true,
                    'after' => 'gmaps',
                ],
            ]);
        }

        if (! $this->db->fieldExists('longitude', 'users')) {
            $this->forge->addColumn('users', [
                'longitude' => [
                    'type' => 'DECIMAL',
                    'constraint' => '10,7',
                    'null' => true,
                    'after' => 'latitude',
                ],
            ]);
        }
    }

    public function down()
    {
        foreach (['longitude', 'latitude'] as $field) {
            if ($this->db->fieldExists($field, 'users')) {
                $this->forge->dropColumn('users', $field);
            }
        }
    }
}
