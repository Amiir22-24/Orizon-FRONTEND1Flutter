<?php

namespace App\Http\Controllers;

use App\\Models\\User;
use App\\Models\\Property;
use App\\Models\\OccupancyContract;
use Illuminate\\Http\\Request;

class OwnerController extends Controller
{
    /**
     * Get owner's properties
     */
    public function myProperties(Request $request)
    {
        $user = $request->user();
        if (!$user->is_owner) {
            return response()->json([
                'success' => false, 
                'message' => 'Accès propriétaire seulement'
            ], 403);
        }

        $properties = Property::where('owner_id', $user->id)
            ->with(['agent', 'occupancyContracts.tenant'])
            ->orderBy('created_at', 'desc')
            ->paginate($request->per_page ?? 20);

        return response()->json([
            'success' => true,
            'data' => $properties
        ]);
    }

    /**
     * Owner dashboard stats
     */
    public function dashboardStats(Request $request)
    {
        $user = $request->user();
        if (!$user->is_owner) {
            return response()->json([
                'success' => false, 
                'message' => 'Accès propriétaire seulement'
            ], 403);
        }

        $stats = [
            'total_properties' => Property::where('owner_id', $user->id)->count(),
            'available_properties' => Property::where('owner_id', $user->id)
                ->whereNull('occupied_by_user_id')
                ->whereDoesntHave('occupancyContracts', function ($q) {
                    $q->where('is_active', true);
                })->count(),
            'active_contracts' => OccupancyContract::where('owner_id', $user->id)->where('is_active', true)->count(),
            'pending_requests' => OccupancyRequest::whereHas('property', function ($q) use ($user) {
                $q->where('owner_id', $user->id);
            })->where('status', 'pending')->count(),
        ];

        return response()->json([
            'success' => true,
            'data' => $stats
        ]);
    }
}

