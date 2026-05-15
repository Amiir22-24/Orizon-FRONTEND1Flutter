# Backend Modifications pour Sync Frontend Owner

## Endpoints requis (OwnerController.php)

### 1. Dashboard Stats
```
GET /owner/dashboard/stats
Auth: Bearer token (owner)
Response:
{
  "success": true,
  "data": {
    "my_properties": 5,
    "active_contracts": 3,
    "total_revenue": 1500000
  }
}
```
**Impl**: Count properties WHERE owner_id = auth()->user()->owner_id

### 2. Owner Contracts
```
GET /owner/contracts?page=1&status=active
Response paginé:
{
  "success": true,
  "data": {"current_page":1, "data":[...], "per_page":20}
}
```
**Contract fields**: id, contract_number, property_id, client_id, amount, status, start_date, created_at

### 3. Pending Occupancy Requests
```
GET /owner/occupancy-requests/pending?page=1
Response paginé OccupancyRequest[]
```
**Fields**: id, property_id, client_id, agent_id, status='pending_owner', contract_url, client_name, property_title, client_phone, requested_at

### 4. Approve/Reject Request
```
POST /occupancy-requests/{id}/owner-approve
Body: {"notes": "OK"}
POST /occupancy-requests/{id}/owner-reject  
Body: {"reason": "Refusé"}
```
**Update**: status = 'approved'/'rejected', owner_notes/rejection_reason, owner_reviewed_at

### 5. Owner Occupancy Contracts
```
GET /owner/occupancy-contracts?page=1
Response: OccupancyContract[] paginé
```
**Fields**: id, property_id, client_id, amount, status, contract_url, pdf_url?

### 6. Contract PDF
```
GET /occupancy-contracts/{id}/pdf
Response: {"success":true, "data":{"pdf_url": "storage/xxx.pdf"}}
```

## api_routes.php
```
Route::middleware('auth:sanctum')->group(function () {
  Route::prefix('owner')->group(function () {
    Route::get('dashboard/stats', [OwnerController::class, 'dashboardStats']);
    Route::get('contracts', [OwnerController::class, 'contracts']);
  });
  Route::get('owner/occupancy-requests/pending', [OccupancyController::class, 'ownerPending']);
  Route::post('occupancy-requests/{id}/owner-approve', [OccupancyController::class, 'ownerApprove']);
  Route::post('occupancy-requests/{id}/owner-reject', [OccupancyController::class, 'ownerReject']);
  Route::get('owner/occupancy-contracts', [OccupancyController::class, 'ownerContracts']);
  Route::get('occupancy-contracts/{id}/pdf', [OccupancyController::class, 'contractPdf']);
});
```

## Priorité
1. dashboard/stats
2. owner/contracts  
3. owner/occupancy-requests/pending + approve/reject
4. owner/occupancy-contracts + PDF

**Copier ce document à votre dev backend!**
