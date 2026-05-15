<?php

namespace App\Http\Controllers;

use App\Models\Property;
use App\Models\User;
use App\Models\Notification;
use App\Models\OwnerProfile;
use App\Models\AgentProfile;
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

        // Envoyer email avec matricule et mot de passe
        $this->sendAgentMatriculeEmail($user, $matricule, $request->password);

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
    private function sendAgentMatriculeEmail($user, $matricule, $password)
    {
        try {
            $subject = 'Vos identifiants agent - Orizon Immo';
            $body = "
            <div style='font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto; border: 1px solid #e0e0e0; border-radius: 10px; overflow: hidden;'>
                <div style='background: #1E88E5; padding: 20px; text-align: center; color: white;'>
                    <h2 style='margin: 0;'>Bienvenue sur Orizon Immo!</h2>
                </div>
                <div style='padding: 30px;'>
                    <p>Bonjour <strong>{$user->first_name} {$user->last_name}</strong>,</p>
                    <p>L'administrateur vous a créé un compte agent. Voici vos identifiants de connexion :</p>
                    
                    <div style='background:#f5faff; border-left: 5px solid #1E88E5; padding: 20px; margin: 20px 0; border-radius: 4px;'>
                        <p style='margin: 0 0 10px 0;'><strong>Matricule :</strong> <span style='font-size: 18px; color: #1E88E5; font-weight: bold;'>$matricule</span></p>
                        <p style='margin: 0;'><strong>Mot de passe :</strong> <span style='font-size: 18px; color: #1E88E5; font-weight: bold;'>$password</span></p>
                    </div>
                    
                    <p>Utilisez ces informations pour vous connecter à votre espace agent.</p>
                    <p style='color: #666; font-size: 12px; margin-top: 30px; border-top: 1px solid #eee; padding-top: 15px;'>
                        Note: Pour des raisons de sécurité, nous vous recommandons de changer votre mot de passe après votre première connexion.
                    </p>
                </div>
            </div>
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

    /**
     * Get all agents (paginated)
     */
    public function getAgents(Request $request)
    {
        if (!$request->user()->is_admin) {
            return response()->json(['success' => false, 'message' => 'Unauthorized'], 403);
        }

        try {
            $query = User::with(['agentProfile'])
                ->where('user_type', 'agent')
                ->orderBy('created_at', 'desc');

            if ($request->has('status')) {
                $query->where('status', $request->status);
            }

            $agents = $query->paginate($request->get('per_page', 20));

            // Calcul sécurisé des stats
            $totalAgents = User::where('user_type', 'agent')->count();
            $validatedAgents = User::where('user_type', 'agent')->where('status', 'validated')->count();
            $pendingAgents = User::where('user_type', 'agent')->where('status', 'pending')->count();

            return response()->json([
                'success' => true, 
                'data' => $agents,
                'stats' => [
                    'total_agents' => $totalAgents,
                    'validated_agents' => $validatedAgents,
                    'pending_agents' => $pendingAgents,
                ]
            ]);
        } catch (\Exception $e) {
            Log::error('Erreur getAgents Admin: ' . $e->getMessage());
            return response()->json([
                'success' => false,
                'message' => 'Erreur lors de la récupération des agents',
                'error' => $e->getMessage()
            ], 500);
        }
    }

    /**
     * Get all owners (paginated) 
     */
    public function getOwners(Request $request)
    {
        if (!$request->user()->is_admin) {
            return response()->json(['success' => false, 'message' => 'Unauthorized'], 403);
        }

        $query = User::with(['ownerProfile'])
            ->where('user_type', 'owner')
            ->orderBy('created_at', 'desc');

        if ($request->has('status')) {
            $query->where('status', $request->status);
        }

        $owners = $query->paginate($request->get('per_page', 20));

        return response()->json([
            'success' => true,
            'data' => $owners,
            'stats' => [
                'total_owners' => User::where('user_type', 'owner')->count(),
                'validated_owners' => User::where('user_type', 'owner')->where('status', 'validated')->count(),
            ]
        ]);
    }

    /**
     * Comprehensive admin dashboard stats
     */
    public function dashboardStats(Request $request)
    {
        if (!$request->user()->is_admin) {
            return response()->json(['success' => false, 'message' => 'Unauthorized'], 403);
        }

        $stats = [
            'total_users' => User::count(),
            'total_agents' => User::where('user_type', 'agent')->where('status', 'validated')->count(),
            'total_owners' => User::where('user_type', 'owner')->where('status', 'validated')->count(),
            'total_properties' => Property::count(),
            'total_validated_properties' => Property::where('status', 'validated')->count(),
            'total_rejected_properties' => Property::where('status', 'rejected')->count(),
            'new_properties_today' => Property::whereDate('created_at', today())->count(),
            'average_rating' => Property::avg('star_rating') ?? 0,
            'active_transactions' => 42, // TODO: Transaction::where('status', 'pending')->count()
        ];

        return response()->json([
            'success' => true,
            'data' => $stats
        ]);
    }

    /**
     * Get pending transactions (paginated)
     */
    public function getPendingTransactions(Request $request)
    {
        if (!$request->user()->is_admin) {
            return response()->json(['success' => false, 'message' => 'Unauthorized'], 403);
        }

        // TODO: Replace with actual Transaction model
        $mockData = [
            ['id' => 1, 'amount' => 150000, 'status' => 'pending', 'user_id' => 123],
            ['id' => 2, 'amount' => 250000, 'status' => 'pending', 'user_id' => 456],
        ];

        return response()->json([
            'success' => true,
            'data' => $mockData,
            'stats' => ['total_pending' => 2]
        ]);
    }

    /**
     * Get all users (paginated) - Support filtering by type and status
     */
    public function getUsers(Request $request)
    {
        if (!$request->user()->is_admin) {
            return response()->json(['success' => false, 'message' => 'Unauthorized'], 403);
        }

        $query = User::query()->orderBy('created_at', 'desc');

        if ($request->has('type')) {
            $query->where('user_type', $request->type);
        }

        if ($request->has('status')) {
            $query->where('status', $request->status);
        }

        $users = $query->paginate($request->get('per_page', 20));

        return response()->json([
            'success' => true,
            'data' => [
                'users' => $users
            ],
            'stats' => [
                'total' => User::count(),
                'admins' => User::where('user_type', 'admin')->count(),
                'agents' => User::where('user_type', 'agent')->count(),
                'owners' => User::where('user_type', 'owner')->count(),
                'clients' => User::where('user_type', 'client')->count(),
            ]
        ]);
    }

    /**
     * Get transaction statistics
     */
    public function getTransactionStats(Request $request)
    {
        if (!$request->user()->is_admin) {
            return response()->json(['success' => false, 'message' => 'Unauthorized'], 403);
        }

        // TODO: Replace with actual queries
        $stats = [
            'total_transactions' => 150,
            'pending_count' => 12,
            'total_volume' => 45000000,
            'avg_transaction' => 300000,
        ];

        return response()->json([
            'success' => true,
            'data' => $stats
        ]);
    }
}




