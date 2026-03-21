<?php

namespace App\Http\Controllers;

use App\Models\Property;
use App\Models\User;
use App\Models\Notification;
use App\Models\OwnerProfile;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Mail;
use Illuminate\Support\Facades\Log;

class AdminController extends Controller
{
    /**
     * Rejeter une propriété - La propriété sera masquée de tous les utilisateurs
     */
    public function rejectProperty(Request $request, $id)
    {
        $validator = Validator::make($request->all(), [
            'reason' => 'required|string|min:10|max:1000',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Le motif de rejet est obligatoire (min 10 caractères)',
                'errors' => $validator->errors(),
                'error_type' => 'validation_error',
            ], 422);
        }

        $property = Property::with(['owner', 'agent'])->findOrFail($id);
        
        if (!$request->user()->is_admin) {
            return response()->json([
                'success' => false,
                'message' => 'Non autorisé',
                'error_type' => 'unauthorized',
            ], 403);
        }

        if ($property->status === 'rejected') {
            return response()->json([
                'success' => false,
                'message' => 'Déjà rejetée',
            ], 400);
        }

        $property->update([
            'status' => 'rejected',
            'rejection_reason' => $validator->validated()['reason'],
            'was_auto_validated' => false,
            'rejected_by_admin_id' => $request->user()->id,
            'rejected_at' => now(),
            'is_available' => false,
        ]);

        //Notifier le propriétaire
        Notification::create([
            'user_id' => $property->owner_id,
            'type' => 'property_rejected',
            'title' => 'Propriété rejetée',
            'message' => "Votre propriété \"{$property->title}\" a été rejetée",
            'data' => [
                'property_id' => $property->id,
                'rejection_reason' => $validator->validated()['reason'],
            ],
            'action_route' => "/properties/{$property->id}",
            'is_read' => false,
        ]);

        //Notifier l'agent si différent du propriétaire
        if ($property->agent_id && $property->agent_id !== $property->owner_id) {
            Notification::create([
                'user_id' => $property->agent_id,
                'type' => 'property_rejected',
                'title' => 'Propriété rejetée',
                'message' => "La propriété \"{$property->title}\" a été rejetée",
                'data' => ['property_id' => $property->id],
                'action_route' => "/agent/properties/{$property->id}",
                'is_read' => false,
            ]);
        }

        return response()->json([
            'success' => true,
            'message' => 'Propriété rejetée et masquée des utilisateurs',
            'data' => [
                'property_id' => $property->id,
                'status' => 'rejected',
            ],
        ]);
    }

    /**
     * Nouvelles propriétés créées récemment
     */
    public function getNewProperties(Request $request)
    {
        if (!$request->user()->is_admin) {
            return response()->json(['success' => false, 'message' => 'Non autorisé'], 403);
        }

        $days = $request->get('days', 7);
        
        $properties = Property::with(['owner', 'agent'])
            ->where('was_auto_validated', true)
            ->where('status', 'validated')
            ->where('created_at', '>=', now()->subDays($days))
            ->orderBy('created_at', 'desc')
            ->paginate($request->per_page ?? 20);

        return response()->json(['success' => true, 'data' => $properties]);
    }

    /**
     * Propriétés rejetées (audit)
     */
    public function getRejectedProperties(Request $request)
    {
        if (!$request->user()->is_admin) {
            return response()->json(['success' => false, 'message' => 'Non autorisé'], 403);
        }

        $properties = Property::with(['owner', 'agent', 'rejectedByAdmin'])
            ->where('status', 'rejected')
            ->orderBy('rejected_at', 'desc')
            ->paginate($request->per_page ?? 20);

        return response()->json(['success' => true, 'data' => $properties]);
    }

    /**
     * Toutes les propriétés (admin)
     */
    public function getAllProperties(Request $request)
    {
        if (!$request->user()->is_admin) {
            return response()->json(['success' => false, 'message' => 'Non autorisé'], 403);
        }

        $query = Property::with(['owner', 'agent'])->orderBy('created_at', 'desc');

        if ($request->has('status')) {
            $query->where('status', $request->status);
        }

        $properties = $query->paginate($request->per_page ?? 20);
        
        $stats = [
            'total' => Property::count(),
            'validated' => Property::where('status', 'validated')->count(),
            'rejected' => Property::where('status', 'rejected')->count(),
            'new_this_week' => Property::where('created_at', '>=', now()->subWeek())->count(),
        ];

        return response()->json(['success' => true, 'data' => $properties, 'statistics' => $stats]);
    }

    /**
     * Détails propriété (admin)
     */
    public function getPropertyDetail(Request $request, $id)
    {
        if (!$request->user()->is_admin) {
            return response()->json(['success' => false, 'message' => 'Non autorisé'], 403);
        }

        $property = Property::with(['owner', 'agent', 'rejectedByAdmin'])->findOrFail($id);
        return response()->json(['success' => true, 'data' => $property]);
    }

    /**
     * Dashboard admin
     */
    public function dashboard(Request $request)
    {
        if (!$request->user()->is_admin) {
            return response()->json(['success' => false, 'message' => 'Non autorisé'], 403);
        }

        $stats = [
            'total_properties' => Property::count(),
            'validated_properties' => Property::where('status', 'validated')->count(),
            'rejected_properties' => Property::where('status', 'rejected')->count(),
            'new_properties_week' => Property::where('created_at', '>=', now()->subWeek())->count(),
            'total_users' => User::count(),
        ];

        $recentProperties = Property::with(['owner', 'agent'])
            ->where('was_auto_validated', true)
            ->orderBy('created_at', 'desc')
            ->limit(10)
            ->get();

        return response()->json([
            'success' => true,
            'data' => ['statistics' => $stats, 'recent_properties' => $recentProperties],
        ]);
    }

    /**
     * Créer un nouvel agent par l'admin
     * Génère matricule AGT-YYYY-XXXXXX et envoie par email
     */
    public function createAgent(Request $request)
    {
        if (!$request->user()->is_admin) {
            return response()->json([
                'success' => false,
                'message' => 'Non autorisé - Admin seulement',
            ], 403);
        }

        $validator = Validator::make($request->all(), [
            'first_name' => 'required|string|max:255',
            'last_name' => 'required|string|max:255',
            'email' => 'required|email|unique:users,email',
            'phone' => 'required|string|max:20',
            'password' => 'required|string|min:8',
            'commission_rate' => 'nullable|numeric|min:0|max:50',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Validation échouée',
                'errors' => $validator->errors(),
            ], 422);
        }

        // Générer matricule AGT-YYYY-XXXXXX
        $year = date('Y');
        $count = User::whereYear('created_at', $year)
                     ->where('user_type', 'agent')
                     ->count() + 1;
        $matricule = "AGT-{$year}-" . str_pad($count, 6, '0', STR_PAD_LEFT);

        // Créer user
        $user = User::create([
            'first_name' => $request->first_name,
            'last_name' => $request->last_name,
            'email' => $request->email,
            'phone' => $request->phone,
            'password' => Hash::make($request->password),
            'user_type' => 'agent',
            'status' => 'pending', // Admin valide après
            'is_active' => true,
            'matricule' => $matricule, // Stocker aussi sur user pour compat
        ]);

        // Créer agent_profile
        $user->agentProfile()->create([
            'registration_number' => $matricule,
            'commission_rate' => $request->commission_rate ?? 10.0,
            'validation_status' => 'pending',
        ]);

        // Envoyer email avec matricule
        $this->sendAgentMatriculeEmail($user, $matricule);

        return response()->json([
            'success' => true,
            'message' => 'Agent créé avec succès. Matricule envoyé par email.',
            'data' => [
                'user_id' => $user->id,
                'matricule' => $matricule,
                'email_sent' => true,
            ],
        ], 201);
    }

    /**
     * Email matricule agent (privé)
     */
    private function sendAgentMatriculeEmail($user, $matricule)
    {
        try {
            $subject = 'Votre matricule agent - Orizon Immo';
            $body = "
            <h2>Bienvenue sur Orizon Immo!</h2>
            <p>Bonjour <strong>{$user->first_name} {$user->last_name}</strong>,</p>
            <p>L'administrateur vous a créé un compte agent.</p>
            <div style='background:#E3F2FD;border:2px solid #2196F3;padding:20px;border-radius:10px;text-align:center'>
                <h3>Votre matricule agent</h3>
                <p style='font-size:32px;font-weight:bold;color:#2196F3'>$matricule</p>
                <p>Utilisez-le pour vous connecter.</p>
            </div>
            <p>Connectez-vous avec: email + mot de passe + ce matricule.</p>
            ";

            Mail::html($user->email, $subject, $body);
        } catch (\Exception $e) {
            \Log::error('Email matricule agent échoué: ' . $e->getMessage());
        }
    }

    /**
     * Créer un nouveau propriétaire par l'admin
     * Génère matricule PROP-YYYY-XXXXXX et envoie par email
     */
    public function createOwner(Request $request)
    {
        if (!$request->user()->is_admin) {
            return response()->json([
                'success' => false,
                'message' => 'Non autorisé - Admin seulement',
            ], 403);
        }

        $validator = Validator::make($request->all(), [
            'first_name' => 'required|string|max:255',
            'last_name' => 'required|string|max:255',
            'email' => 'required|email|unique:users,email',
            'phone' => 'required|string|max:20',
            'password' => 'required|string|min:8',
            'owner_type' => 'nullable|string|max:100|in:individual,company',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Validation échouée',
                'errors' => $validator->errors(),
            ], 422);
        }

        // Générer matricule PROP-YYYY-XXXXXX
        $year = date('Y');
        $count = User::whereYear('created_at', $year)
                     ->where('user_type', 'owner')
                     ->count() + 1;
        $matricule = "PROP-{$year}-" . str_pad($count, 6, '0', STR_PAD_LEFT);

        // Créer user
        $user = User::create([
            'first_name' => $request->first_name,
            'last_name' => $request->last_name,
            'email' => $request->email,
            'phone' => $request->phone,
            'password' => Hash::make($request->password),
            'user_type' => 'owner',
            'status' => 'validated', // Auto-validé
            'is_active' => true,
            'matricule' => $matricule,
        ]);

        // Créer ownerProfile
        $user->ownerProfile()->create([
            'owner_type' => $request->owner_type ?? 'individual',
        ]);

        // Envoyer email avec matricule
        $this->sendOwnerMatriculeEmail($user, $matricule);

        return response()->json([
            'success' => true,
            'message' => 'Propriétaire créé avec succès. Matricule envoyé par email.',
            'data' => [
                'user_id' => $user->id,
                'matricule' => $matricule,
                'email_sent' => true,
            ],
        ], 201);
    }

    /**
     * Email matricule propriétaire (privé)
     */
    private function sendOwnerMatriculeEmail($user, $matricule)
    {
        try {
            $subject = 'Votre matricule propriétaire - Orizon Immo';
            $body = "
            <h2>Bienvenue sur Orizon Immo!</h2>
            <p>Bonjour <strong>{$user->first_name} {$user->last_name}</strong>,</p>
            <p>L'administrateur vous a créé un compte propriétaire.</p>
            <div style='background:#FFF3E0;border:2px solid #FF9800;padding:20px;border-radius:10px;text-align:center'>
                <h3>Votre matricule propriétaire</h3>
                <p style='font-size:32px;font-weight:bold;color:#FF9800'>$matricule</p>
                <p>Utilisez-le pour créer vos propriétés.</p>
            </div>
            <p>Ce matricule sera requis lors de la création de biens immobiliers.</p>
            ";

            Mail::html($user->email, $subject, $body);
        } catch (\Exception $e) {
            \Log::error('Email matricule propriétaire échoué: ' . $e->getMessage());
        }
    }
}


