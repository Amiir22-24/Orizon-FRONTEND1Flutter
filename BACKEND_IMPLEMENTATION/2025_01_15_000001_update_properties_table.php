<?php

namespace Database\Migrations;

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

class UpdatePropertiesTableForAutoValidation extends Migration
{
    /**
     * Run the migrations.
     * 
     * Cette migration met à jour la table properties pour la validation automatique
     */
    public function up()
    {
        Schema::table('properties', function (Blueprint $table) {
            // Supprimer les colonnes de validation manuelle si elles existent
            if (Schema::hasColumn('properties', 'validation_status')) {
                $table->dropColumn('validation_status');
            }
            if (Schema::hasColumn('properties', 'validation_notes')) {
                $table->dropColumn('validation_notes');
            }
            if (Schema::hasColumn('properties', 'validated_at')) {
                $table->dropColumn('validated_at');
            }
            
            // AJOUTER colonne reason de rejet
            $table->text('rejection_reason')->nullable()->after('status');
            
            // AJOUTER colonne pour tracer la validation automatique
            $table->boolean('was_auto_validated')->default(true)->after('rejection_reason');
            
            // AJOUTER colonnes pour audit du rejet
            $table->unsignedBigInteger('rejected_by_admin_id')->nullable()->after('rejection_reason');
            $table->timestamp('rejected_at')->nullable()->after('rejected_by_admin_id');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down()
    {
        Schema::table('properties', function (Blueprint $table) {
            $table->dropColumn([
                'rejection_reason',
                'was_auto_validated',
                'rejected_by_admin_id',
                'rejected_at',
            ]);
        });
    }
}

