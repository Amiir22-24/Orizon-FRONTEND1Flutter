<?php

namespace App\Http\Controllers;

use App\Models\Property;
use App\Models\User;
use App\Models\Notification;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;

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
}

