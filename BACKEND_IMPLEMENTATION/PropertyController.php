<?php

namespace App\Http\Controllers;

use App\Models\Property;
use App\Models\User;
use App\Models\Notification;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Facades\Validator;

class PropertyController extends Controller
{
    /**
     * Lister les propriétés avec filtrage selon le type d'utilisateur
     * 
     * - Admin: voit toutes les propriétés
     * - Owner/Agent: voit ses propriétés (tous statuts)
     * - Client: voit SEULEMENT les propriétés validées
     */
    public function index(Request $request)
    {
        $user = $request->user();
        
        if ($user->is_admin) {
            $query = Property::with(['owner', 'agent'])
                ->orderBy('created_at', 'desc');
        } elseif ($user->is_owner || $user->is_agent) {
            $query = Property::with(['owner', 'agent'])
                ->where(function ($q) use ($user) {
                    $q->where('owner_id', $user->id)
                      ->orWhere('agent_id', $user->id);
                })
                ->orderBy('created_at', 'desc');
        } else {
            $query = Property::with(['owner', 'agent'])
                ->where('status', 'validated')
                ->where('is_available', true)
                ->orderBy('created_at', 'desc');
        }

        if ($request->has('city') && $request->city) {
            $query->where('city', 'like', '%' . $request->city . '%');
        }
        if ($request->has('property_type') && $request->property_type) {
            $query->where('property_type', $request->property_type);
        }
        if ($request->has('operation_type') && $request->operation_type) {
            $query->where('operation_type', $request->operation_type);
        }
        if ($request->has('min_price') && $request->min_price) {
            $query->where('price', '>=', $request->min_price);
        }
        if ($request->has('max_price') && $request->max_price) {
            $query->where('price', '<=', $request->max_price);
        }

        $properties = $query->paginate($request->per_page ?? 15);

        return response()->json([
            'success' => true,
            'data' => $properties,
        ]);
    }

    /**
     * Afficher les détails d'une propriété
     */
    public function show($id)
    {
        $property = Property::with(['owner', 'agent'])->findOrFail($id);
        
        $user = request()->user();
        
        if ($property->status === 'rejected') {
            if (!$user->is_admin && 
                $property->owner_id !== $user->id && 
                $property->agent_id !== $user->id) {
                return response()->json([
                    'success' => false,
                    'message' => 'Propriété non trouvée',
                    'error_type' => 'not_found',
                ], 404);
            }
        }

        return response()->json([
            'success' => true,
            'data' => $property,
        ]);
    }

    /**
     * Créer une nouvelle propriété - VALIDATION AUTOMATIQUE
     */
    public function store(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'title' => 'required|string|max:255',
            'description' => 'required|string',
            'catalog_type' => 'required|in:residential,commercial,project', // Ajout requis
            'property_type' => 'required|in:apartment,appartment,house,villa,studio,bureau,land,commercial,local_commercial,garage,duplex',
            'operation_type' => 'required|in:rent,sale,lease,reservation',
            'price' => 'required|numeric|min:0',
            'currency' => 'nullable|string|max:10',
            'condition' => 'nullable|string|in:new,good,average,to_renovate',
            'address' => 'required|string',
            'city' => 'required|string',
            'region' => 'nullable|string',
            'neighborhood' => 'nullable|string',
            'latitude' => 'nullable|numeric',
            'longitude' => 'nullable|numeric',
            'bedrooms' => 'sometimes|integer|min:0',
            'bathrooms' => 'sometimes|integer|min:0',
            'surface_area' => 'sometimes|numeric|min:0',
            'amenities' => 'sometimes|array',
            'owner_matricule' => 'nullable|string',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Erreur de validation',
                'errors' => $validator->errors(),
                'error_type' => 'validation_error',
            ], 422);
        }

        $validated = $validator->validated();

        $user = $request->user();
        $owner_id = $user->id;
        $owner_name = $user->full_name; // Utilisation de l'accessor full_name au lieu de name

        if (!empty($validated['owner_matricule'])) {
            $owner = User::where('matricule', $validated['owner_matricule'])->first();
            if (!$owner) {
                return response()->json([
                    'success' => false,
                    'message' => 'Matricule propriétaire non trouvé',
                    'error_type' => 'owner_not_found',
                ], 422);
            }
            if (!$user->is_admin && $user->user_type !== 'agent') {
                return response()->json([
                    'success' => false,
                    'message' => 'Non autorisé à utiliser ce matricule propriétaire',
                    'error_type' => 'unauthorized_owner',
                ], 403);
            }
            $owner_id = $owner->id;
            $owner_name = $owner->full_name; // Fix: full_name au lieu de name
        }

        // Création avec status = 'validated' (VALIDATION AUTOMATIQUE)
        $property = Property::create([
            'title' => $validated['title'],
            'description' => $validated['description'],
            'catalog_type' => $validated['catalog_type'], // Fix: Champ obligatoire manquant
            'property_type' => $validated['property_type'],
            'operation_type' => $validated['operation_type'],
            'price' => $validated['price'],
            'currency' => $validated['currency'] ?? 'XOF',
            'condition' => $validated['condition'] ?? 'good',
            'address' => $validated['address'],
            'city' => $validated['city'],
            'region' => $validated['region'] ?? '',
            'neighborhood' => $validated['neighborhood'] ?? null,
            'latitude' => $validated['latitude'] ?? null,
            'longitude' => $validated['longitude'] ?? null,
            'bedrooms' => $validated['bedrooms'] ?? 0,
            'bathrooms' => $validated['bathrooms'] ?? 0,
            'surface_area' => $validated['surface_area'] ?? 0,
            'amenities' => $validated['amenities'] ?? [],
            'owner_id' => $owner_id,
            'owner_name' => $owner_name,
            'agent_id' => $user->is_agent ? $user->id : null,
            'status' => 'validated', // ⚡ VALIDATION AUTOMATIQUE
            'was_auto_validated' => true,
            'star_rating' => $this->calculateStarRating($validated),
            'is_available' => true,
        ]);

        // NOTIFIER TOUS LES ADMINS
        $admins = User::where('user_type', 'admin')->get();
        foreach ($admins as $admin) {
            Notification::create([
                'user_id' => $admin->id,
                'type' => 'new_property_created',
                'title' => 'Nouvelle propriété créée',
                'message' => "{$user->full_name} a créé \"{$property->title}\"",
                'data' => [
                    'property_id' => $property->id,
                    'property_title' => $property->title,
                    'owner_name' => $owner_name,
                ],
                'action_route' => "/admin/properties/{$property->id}",
                'is_read' => false,
            ]);
        }

        return response()->json([
            'success' => true,
            'message' => 'Propriété créée et validée automatiquement',
            'data' => $property->fresh()->load(['owner', 'agent']),
        ], 201);
    }

    /**
     * Modifier une propriété
     */
    public function update(Request $request, $id)
    {
        $property = Property::findOrFail($id);
        $user = $request->user();

        if (!$user->is_admin && 
            $property->owner_id !== $user->id && 
            $property->agent_id !== $user->id) {
            return response()->json([
                'success' => false,
                'message' => 'Non autorisé',
                'error_type' => 'unauthorized',
            ], 403);
        }

        $property->update($request->only([
            'title', 'description', 'price', 'address', 'city',
            'bedrooms', 'bathrooms', 'surface_area', 'amenities'
        ]));

        return response()->json([
            'success' => true,
            'message' => 'Propriété mise à jour',
            'data' => $property->fresh(),
        ]);
    }

    /**
     * Supprimer une propriété
     */
    public function destroy(Request $request, $id)
    {
        $property = Property::findOrFail($id);
        $user = $request->user();

        if (!$user->is_admin && 
            $property->owner_id !== $user->id && 
            $property->agent_id !== $user->id) {
            return response()->json([
                'success' => false,
                'message' => 'Non autorisé',
            ], 403);
        }

        if ($property->status === 'rejected') {
            $property->delete();
        } else {
            $property->update([
                'status' => 'rejected',
                'rejection_reason' => 'Supprimée par le propriétaire',
                'is_available' => false,
            ]);
        }

        return response()->json([
            'success' => true,
            'message' => 'Propriété supprimée',
        ]);
    }

    /**
     * Rechercher des propriétés
     */
    public function search(Request $request)
    {
        $query = $request->get('q', '');
        
        $properties = Property::with(['owner', 'agent'])
            ->where('status', 'validated')
            ->where('is_available', true)
            ->where(function ($q) use ($query) {
                $q->where('title', 'like', '%' . $query . '%')
                  ->orWhere('city', 'like', '%' . $query . '%');
            })
            ->paginate($request->per_page ?? 15);

        return response()->json([
            'success' => true,
            'data' => $properties,
        ]);
    }

    /**
     * Marquer une propriété comme occupée
     */
    public function occupy(Request $request, $id)
    {
        $property = Property::findOrFail($id);
        $user = $request->user();

        // Validation simple
        $validator = Validator::make($request->all(), [
            'client_id' => 'required|exists:users,id',
            'contract_url' => 'nullable|string',
            'start_date' => 'nullable|date',
            'end_date' => 'nullable|date',
        ]);

        if ($validator->fails()) {
            return response()->json(['success' => false, 'errors' => $validator->errors()], 422);
        }

        // Vérifier les permissions
        if (!$user->is_admin && 
            $property->owner_id !== $user->id && 
            $property->agent_id !== $user->id) {
            return response()->json(['success' => false, 'message' => 'Non autorisé'], 403);
        }

        $property->update([
            'is_available' => false,
            'status' => 'occupied',
            'current_occupant_id' => $request->client_id,
        ]);

        // Optionnel: Créer un enregistrement dans OccupancyRequest ou Contract si nécessaire
        // Pour l'instant on se contente de mettre à jour la propriété pour satisfaire le frontend

        return response()->json([
            'success' => true,
            'message' => 'Propriété marquée comme occupée',
            'data' => $property
        ]);
    }

    /**
     * Calculer le nombre d'étoiles automatiquement
     */
    private function calculateStarRating(array $data): int
    {
        $score = 0;

        $propertyTypeScores = [
            'villa' => 20,
            'house' => 15,
            'apartment' => 10,
            'duplex' => 12,
            'studio' => 8,
            'bureau' => 5,
            'commercial' => 5,
            'land' => 3,
        ];
        $score += $propertyTypeScores[$data['property_type'] ?? 'apartment'] ?? 10;

        $premiumAmenities = ['pool', 'garage', 'air_conditioning', 'furnished', 'security', 'elevator'];
        foreach ($data['amenities'] ?? [] as $amenity) {
            $score += in_array($amenity, $premiumAmenities) ? 5 : 2;
        }

        $score += (int)($data['bedrooms'] ?? 0) * 5;
        $score += (int)($data['bathrooms'] ?? 0) * 3;

        $surface = (float)($data['surface_area'] ?? 0);
        if ($surface >= 200) $score += 15;
        elseif ($surface >= 100) $score += 10;
        elseif ($surface >= 50) $score += 5;

        if ($score >= 100) return 5;
        if ($score >= 75) return 4;
        if ($score >= 50) return 3;
        if ($score >= 25) return 2;
        return 1;
    }
}

