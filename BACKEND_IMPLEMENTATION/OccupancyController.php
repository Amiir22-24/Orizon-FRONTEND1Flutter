<?php

namespace App\Http\Controllers;

use App\Models\OccupancyRequest;
use App\Models\OccupancyContract;
use App\Models\Property;
use App\Models\Notification;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;

class OccupancyController extends Controller
{
    /**
     * Artisan: php artisan make:controller Api/OccupancyController --api
     * Create occupancy request (client -> property owner/agent)
     */
    public function storeRequest(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'property_id' => 'required|exists:properties,id',
            'message'     => 'nullable|string|max:1000',
            'start_date'  => 'nullable|date',
            'end_date'    => 'nullable|date|after:start_date',
            'contract_file' => 'nullable|file|mimes:pdf,jpg,jpeg,png|max:10240',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'errors'  => $validator->errors()
            ], 422);
        }

        $property = Property::findOrFail($request->property_id);
        if (!$property->is_available) {
            return response()->json([
                'success'    => false,
                'message'    => 'Propriété non disponible',
                'error_type' => 'property_unavailable'
            ], 400);
        }

        // Upload contract file if present
        $contractUrl = null;
        if ($request->hasFile('contract_file')) {
            $file = $request->file('contract_file');
            $path = $file->store('contracts', 'public');
            $contractUrl = \Storage::url($path);
        }

        $occupancyRequest = OccupancyRequest::create([
            'property_id'  => $request->property_id,
            'client_id'    => $request->user()->id,
            'agent_id'     => $property->agent_id,
            'owner_id'     => $property->owner_id,
            'status'       => $property->agent_id ? 'pending_agent' : 'pending_owner',
            'message'      => $request->message,
            'rent_amount'  => $property->price, // Added to fix SQL error
            'start_date'   => $request->start_date ?? now()->addDay(),
            'end_date'     => $request->end_date ?? now()->addYear(),
            'contract_url' => $contractUrl,
        ]);

        // Notify agent if assigned
        if ($property->agent_id) {
            Notification::create([
                'user_id' => $property->agent_id,
                'type'    => 'occupancy_request_agent',
                'title'   => 'Nouvelle demande d\'occupation',
                'message' => "Le client a soumis une demande pour la propriété: {$property->title}",
                'data'    => ['request_id' => $occupancyRequest->id, 'property_id' => $property->id],
                'is_read' => false,
            ]);
        }

        // Notify owner
        Notification::create([
            'user_id' => $property->owner_id,
            'type'    => 'occupancy_request',
            'title'   => 'Nouvelle demande d\'occupation',
            'message' => "Un client a demandé à occuper votre propriété: {$property->title}",
            'data'    => ['request_id' => $occupancyRequest->id],
            'is_read' => false,
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Demande créée',
            'data'    => $occupancyRequest->load(['property', 'client'])
        ], 201);
    }

    /**
     * List occupancy requests with filtering
     */
    public function index(Request $request)
    {
        $user = $request->user();
        $query = OccupancyRequest::with(['property', 'client']);

        if ($request->has('client_id')) {
            $query->where('client_id', $request->client_id);
        } elseif ($request->has('agent_id')) {
            $query->where('agent_id', $request->agent_id);
        } elseif ($request->has('owner_id')) {
            $query->where('owner_id', $request->owner_id);
        } else {
            // Default: user's relevant requests
            $query->where(function($q) use ($user) {
                $q->where('client_id', $user->id)
                  ->orWhere('agent_id', $user->id)
                  ->orWhere('owner_id', $user->id);
            });
        }

        if ($request->has('status')) {
            $query->where('status', $request->status);
        }

        return response()->json([
            'success' => true,
            'data'    => $query->orderBy('created_at', 'desc')->paginate($request->get('per_page', 20))
        ]);
    }

    /**
     * Agent pending requests - demandes en attente de validation par l'agent
     */
    public function agentPendingIndex(Request $request)
    {
        $user = $request->user();
        $agentId = $request->get('agent_id', $user->id);

        $requests = OccupancyRequest::with(['property', 'client'])
            ->where('agent_id', $agentId)
            ->where('status', 'pending_agent')
            ->orderBy('created_at', 'desc')
            ->paginate($request->get('per_page', 20));

        return response()->json([
            'success' => true,
            'data'    => $requests,
            'count'   => $requests->total(),
        ]);
    }

    /**
     * Owner pending requests - demandes en attente de validation par le propriétaire
     */
    public function ownerPendingIndex(Request $request)
    {
        $user = $request->user();
        $ownerId = $request->get('owner_id', $user->id);

        $requests = OccupancyRequest::with(['property', 'client'])
            ->where('owner_id', $ownerId)
            ->where('status', 'pending_owner')
            ->orderBy('created_at', 'desc')
            ->paginate($request->get('per_page', 20));

        return response()->json([
            'success' => true,
            'data'    => $requests,
            'count'   => $requests->total(),
        ]);
    }

    /**
     * Show single request
     */
    public function show($id)
    {
        $request = OccupancyRequest::with(['property', 'client'])->findOrFail($id);
        return response()->json(['success' => true, 'data' => $request]);
    }

    /**
     * Agent approve request
     */
    public function agentApprove(Request $request, $id)
    {
        $occRequest = OccupancyRequest::findOrFail($id);
        
        // Logic: move to owner-pending or just approve if agent has power
        $occRequest->update([
            'status' => 'pending_owner', // Or 'approved' depending on business rules
            'agent_notes' => $request->notes,
            'agent_validated_at' => now(),
        ]);

        return response()->json(['success' => true, 'message' => 'Demande validée par l\'agent']);
    }

    /**
     * Agent reject request
     */
    public function agentReject(Request $request, $id)
    {
        $occRequest = OccupancyRequest::findOrFail($id);
        $occRequest->update([
            'status' => 'rejected',
            'rejection_reason' => $request->reason,
            'rejected_by' => $request->user()->id,
        ]);

        return response()->json(['success' => true, 'message' => 'Demande rejetée par l\'agent']);
    }

    /**
     * Owner approve request -> creates contract
     */
    public function ownerApprove(Request $request, $id)
    {
        return $this->approveRequest($request, $id);
    }

    /**
     * Owner reject request
     */
    public function ownerReject(Request $request, $id)
    {
        return $this->agentReject($request, $id);
    }

    /**
     * Cancel request
     */
    public function cancel(Request $request, $id)
    {
        $occRequest = OccupancyRequest::findOrFail($id);
        if ($occRequest->client_id !== $request->user()->id) {
            return response()->json(['success' => false, 'message' => 'Non autorisé'], 403);
        }

        $occRequest->update(['status' => 'cancelled']);
        return response()->json(['success' => true, 'message' => 'Demande annulée']);
    }

    /**
     * Approve request logic -> creates contract and marks property
     */
    public function approveRequest(Request $request, $requestId)
    {
        $user = $request->user();
        $occupancyRequest = OccupancyRequest::with('property')->findOrFail($requestId);

        if (!$user->is_admin && $occupancyRequest->property->owner_id !== $user->id) {
            return response()->json(['success' => false, 'message' => 'Non autorisé'], 403);
        }

        $contract = OccupancyContract::create([
            'occupancy_request_id' => $requestId,
            'property_id' => $occupancyRequest->property_id,
            'tenant_id' => $occupancyRequest->client_id,
            'owner_id' => $occupancyRequest->property->owner_id,
            'agent_id' => $occupancyRequest->property->agent_id,
            'start_date' => $occupancyRequest->start_date ?? now(),
            'end_date' => $occupancyRequest->end_date ?? now()->addYear(),
            'status' => 'active',
            'monthly_rent' => $occupancyRequest->property->price,
        ]);

        $occupancyRequest->update(['status' => 'approved']);
        
        // Mark property as occupied
        $occupancyRequest->property->update([
            'is_available' => false,
            'status' => 'occupied'
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Demande approuvée et contrat créé',
            'data' => $contract
        ]);
    }
}

