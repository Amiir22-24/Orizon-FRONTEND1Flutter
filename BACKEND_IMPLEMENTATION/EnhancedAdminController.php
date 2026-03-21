<?php

namespace App\Http\Controllers;

use App\Models\User;
use App\Models\AgentProfile;
use App\Models\Property;
use App\Models\Notification;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Validator;
use Illuminate\Support\Facades\Mail;

class AdminController extends Controller
{
    // ... existing methods from current AdminController (rejectProperty, getNewProperties, getRejectedProperties, getAllProperties, getPropertyDetail, dashboard, createAgent) ...

    /**
     * List all users with role filtering
     * Artisan: php artisan make:controller Api/AdminController --api
     */
    public function getUsers(Request $request)
    {
        if (!$request->user()->is_admin) {
            return response()->json(['success' => false, 'message' => 'Unauthorized'], 403);
        }

        $query = User::with(['agentProfile', 'ownerProfile']);
        
        if ($request->type) {
            $query->where('user_type', $request->type);
        }
        
        $users = $query->paginate($request->per_page ?? 20);
        
        return response()->json([
            'success' => true,
            'data' => $users,
            'stats' => [
                'total_users' => User::count(),
                'agents' => User::where('user_type', 'agent')->count(),
                'owners' => User::where('user_type', 'owner')->count(),
            ]
        ]);
    }

    /**
     * Update user status (validate/reject/deactivate)
     */
    public function updateUserStatus(Request $request, $id)
    {
        if (!$request->user()->is_admin) {
            return response()->json(['success' => false, 'message' => 'Unauthorized'], 403);
        }

        $validator = Validator::make($request->all(), [
            'status' => 'required|in:validated,rejected,inactive',
            'notes' => 'nullable|string|max:1000',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false, 
                'message' => 'Validation failed',
                'errors' => $validator->errors()
            ], 422);
        }

        $user = User::findOrFail($id);
        $oldStatus = $user->status;
        $user->update([
            'status' => $validator->validated()['status'],
            'validation_notes' => $validator->validated()['notes'],
            'validated_at' => now(),
        ]);

        // Notify user
        Notification::create([
            'user_id' => $user->id,
            'type' => 'account_status_changed',
            'title' => 'Status mis à jour',
            'message' => "Votre compte a été {$user->status}",
            'is_read' => false,
        ]);

        return response()->json([
            'success' => true,
            'message' => 'User status updated',
            'data' => $user->fresh(),
            'change' => ['from' => $oldStatus, 'to' => $user->status]
        ]);
    }

    // Enhanced createAgent (already exists, minor enhancements if needed)
    // ... existing createAgent method ...

    /**
     * List agents with commissions stats
     */
    public function getAgents(Request $request)
    {
        if (!$request->user()->is_admin) {
            return response()->json(['success' => false, 'message' => 'Unauthorized'], 403);
        }

        $agents = User::with(['agentProfile', 'properties', 'commissions'])
            ->where('user_type', 'agent')
            ->paginate($request->per_page ?? 20);

        return response()->json(['success' => true, 'data' => $agents]);
    }

    // Include all existing methods here for complete file...
    // (Full code would paste all existing + new)
}

