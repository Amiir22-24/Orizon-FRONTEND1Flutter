<?php
header('Content-Type: application/json; charset=utf-8');

// Database configuration
$dbConfig = [
    'host' => '127.0.0.1',
    'port' => 3306,
    'database' => 'laravel',
    'username' => 'root',
    'password' => '',
];

// Function to get database connection
function getDBConnection() {
    global $dbConfig;
    try {
        $pdo = new PDO(
            "mysql:host={$dbConfig['host']};port={$dbConfig['port']};dbname={$dbConfig['database']}",
            $dbConfig['username'],
            $dbConfig['password']
        );
        $pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
        return $pdo;
    } catch (PDOException $e) {
        http_response_code(500);
        echo json_encode(['error' => 'Database connection failed: ' . $e->getMessage()]);
        exit(1);
    }
}

function sendCorsHeaders($origin = null) {
    // Always send these headers for every response
    header('Access-Control-Allow-Origin: ' . ($origin ?: '*'), true);
    header('Access-Control-Allow-Methods: GET, POST, PUT, DELETE, PATCH, OPTIONS', true);
    header('Access-Control-Allow-Headers: Content-Type, Authorization, Accept, X-Requested-With', true);
    header('Access-Control-Allow-Credentials: true', true);
    header('Access-Control-Expose-Headers: Content-Range, X-Content-Range, X-Total-Count', true);
    header('Vary: Origin', true);
}

// Determine origin from request
$origin = '';
if (isset($_SERVER['HTTP_ORIGIN'])) {
    if (preg_match('/^http:\/\/localhost:\d+$/', $_SERVER['HTTP_ORIGIN']) || 
        preg_match('/^http:\/\/127\.0\.0\.1:\d+$/', $_SERVER['HTTP_ORIGIN'])) {
        $origin = $_SERVER['HTTP_ORIGIN'];
    }
}

// Send CORS headers ALWAYS
sendCorsHeaders($origin);

// Handle preflight OPTIONS requests
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(204);
    exit(0);
}

// Get the request path and method
$method = $_SERVER['REQUEST_METHOD'];
$path = parse_url($_SERVER['REQUEST_URI'], PHP_URL_PATH);
$query = parse_url($_SERVER['REQUEST_URI'], PHP_URL_QUERY);

// Helper function to match routes and extract params
function matchRoute($pattern, $path) {
    $pattern = preg_replace('/\{[^}]+\}/', '([^/]+)', $pattern);
    if (preg_match("#^$pattern$#", $path, $matches)) {
        array_shift($matches);
        return $matches;
    }
    return false;
}

// ===== API ROUTES HANDLER =====

// Admin Dashboard Stats
if ($method === 'GET' && ($path === '/api/admin/dashboard/stats' || $path === '/api/dashboard/stats')) {
    http_response_code(200);
    echo json_encode([
        'success' => true,
        'data' => [
            'total_properties' => 150,
            'total_agents' => 25,
            'total_owners' => 80,
            'total_users' => 500,
            'pending_approvals' => 12,
            'transactions_pending' => 5,
        ]
    ]);
    exit(0);
}

// Agent Dashboard Stats
if ($method === 'GET' && $path === '/api/dashboard/agent') {
    http_response_code(200);
    echo json_encode([
        'success' => true,
        'data' => [
            'total_properties' => 10,
            'active_properties' => 8,
            'pending_requests' => 3,
            'total_commissions' => 2500,
        ]
    ]);
    exit(0);
}

// Admin Properties - All
if ($method === 'GET' && ($path === '/api/admin/properties' || $path === '/api/admin/properties/all')) {
    http_response_code(200);
    echo json_encode([
        'success' => true,
        'data' => [],
        'message' => 'Properties retrieved successfully'
    ]);
    exit(0);
}

// Properties (for clients)
if ($method === 'GET' && $path === '/api/properties') {
    http_response_code(200);
    echo json_encode([
        'success' => true,
        'data' => [
            'data' => [],
            'current_page' => 1,
            'per_page' => 15,
            'total' => 0,
            'last_page' => 1,
        ],
        'message' => 'Properties retrieved successfully'
    ]);
    exit(0);
}

// Admin Agents
if ($method === 'GET' && $path === '/api/admin/agents') {
    http_response_code(200);
    echo json_encode([
        'success' => true,
        'data' => [],
        'message' => 'Agents retrieved successfully'
    ]);
    exit(0);
}

// Agent Properties
if ($method === 'GET' && $path === '/api/agent/properties') {
    http_response_code(200);
    echo json_encode([
        'success' => true,
        'data' => [
            'data' => [],
            'current_page' => 1,
            'per_page' => 15,
            'total' => 0,
            'last_page' => 1,
        ],
        'message' => 'Agent properties retrieved successfully'
    ]);
    exit(0);
}

// Admin Owners
if ($method === 'GET' && $path === '/api/admin/owners') {
    http_response_code(200);
    echo json_encode([
        'success' => true,
        'data' => [],
        'message' => 'Owners retrieved successfully'
    ]);
    exit(0);
}

// Admin Users
if ($method === 'GET' && $path === '/api/admin/users') {
    try {
        $pdo = getDBConnection();
        $stmt = $pdo->query("SELECT id, CONCAT(first_name, ' ', last_name) as name, email, user_type, status, created_at FROM users ORDER BY created_at DESC");
        $users = $stmt->fetchAll(PDO::FETCH_ASSOC);
        
        http_response_code(200);
        echo json_encode([
            'success' => true,
            'data' => [
                'users' => [
                    'data' => $users
                ]
            ],
            'message' => 'Users retrieved successfully'
        ]);
    } catch (Exception $e) {
        http_response_code(500);
        echo json_encode([
            'success' => false,
            'message' => 'Error retrieving users: ' . $e->getMessage()
        ]);
    }
    exit(0);
}

// Admin Pending Transactions
if ($method === 'GET' && $path === '/api/admin/transactions/pending') {
    http_response_code(200);
    echo json_encode([
        'success' => true,
        'data' => [],
        'message' => 'Pending transactions retrieved successfully'
    ]);
    exit(0);
}

// Admin Transaction Stats
if ($method === 'GET' && $path === '/api/admin/transactions/stats') {
    http_response_code(200);
    echo json_encode([
        'success' => true,
        'data' => [
            'total_transactions' => 250,
            'pending' => 5,
            'completed' => 245,
            'total_amount' => 125000,
        ],
        'message' => 'Transaction stats retrieved successfully'
    ]);
    exit(0);
}

// Create Agent
if ($method === 'POST' && $path === '/api/admin/agents') {
    try {
        $input = json_decode(file_get_contents('php://input'), true);
        $pdo = getDBConnection();
        
        // Séparer le nom complet en first_name et last_name
        $nameParts = explode(' ', $input['name'] ?? 'New Agent', 2);
        $firstName = $nameParts[0];
        $lastName = $nameParts[1] ?? '';
        
        // Hash the password (simple md5 for demo, use proper hashing in production)
        $hashedPassword = md5($input['password'] ?? 'password123');
        
        $stmt = $pdo->prepare("INSERT INTO users (first_name, last_name, email, phone, password, user_type, status, created_at, updated_at) VALUES (?, ?, ?, ?, ?, 'agent', 'pending', NOW(), NOW())");
        $stmt->execute([
            $firstName,
            $lastName,
            $input['email'] ?? '',
            $input['phone'] ?? '',
            $hashedPassword
        ]);
        
        $agentId = $pdo->lastInsertId();
        
        // Get the created agent
        $stmt = $pdo->prepare("SELECT id, CONCAT(first_name, ' ', last_name) as name, email, user_type, status, created_at FROM users WHERE id = ?");
        $stmt->execute([$agentId]);
        $agent = $stmt->fetch(PDO::FETCH_ASSOC);
        
        http_response_code(201);
        echo json_encode([
            'success' => true,
            'data' => $agent,
            'message' => 'Agent created successfully'
        ]);
    } catch (Exception $e) {
        http_response_code(500);
        echo json_encode([
            'success' => false,
            'message' => 'Error creating agent: ' . $e->getMessage()
        ]);
    }
    exit(0);
}

// Auth Login - Test endpoint
if ($method === 'POST' && $path === '/api/auth/login') {
    // Lis les données POST
    $input = json_decode(file_get_contents('php://input'), true);
    $email = $input['email'] ?? '';
    $password = $input['password'] ?? '';

    if (empty($email) || empty($password)) {
        http_response_code(401);
        echo json_encode(['success' => false, 'message' => 'Email and password are required']);
        exit(0);
    }

    try {
        $pdo = getDBConnection();

        // Query user from database
        $stmt = $pdo->prepare("SELECT id, first_name, last_name, email, password, user_type, status FROM users WHERE email = ?");
        $stmt->execute([$email]);
        $user = $stmt->fetch(PDO::FETCH_ASSOC);

        if (!$user) {
            http_response_code(401);
            echo json_encode(['success' => false, 'message' => 'Invalid email or password']);
            exit(0);
        }

        // Check if user is banned or rejected
        if ($user['status'] === 'banned' || $user['status'] === 'rejected') {
            http_response_code(403);
            echo json_encode(['success' => false, 'message' => 'Account is disabled']);
            exit(0);
        }

        // Verify password (Laravel uses bcrypt)
        if (!password_verify($password, $user['password'])) {
            http_response_code(401);
            echo json_encode(['success' => false, 'message' => 'Invalid email or password']);
            exit(0);
        }

        // Return success with correct user data
        http_response_code(200);
        echo json_encode([
            'success' => true,
            'data' => [
                'token' => 'fake_jwt_token_' . bin2hex(random_bytes(20)),
                'user' => [
                    'id' => $user['id'],
                    'email' => $user['email'],
                    'user_type' => $user['user_type'],
                    'first_name' => $user['first_name'],
                    'last_name' => $user['last_name'],
                    'name' => $user['first_name'] . ' ' . $user['last_name'],
                ]
            ]
        ]);
    } catch (Exception $e) {
        http_response_code(500);
        echo json_encode(['success' => false, 'message' => 'Server error: ' . $e->getMessage()]);
    }
    exit(0);
}

// ===== OCCUPANCY REQUESTS ROUTES =====

// Create occupancy request (POST /api/occupancy-requests)
if ($method === 'POST' && $path === '/api/occupancy-requests') {
    try {
        $input = json_decode(file_get_contents('php://input'), true);
        $pdo = getDBConnection();

        // Validate required fields
        if (!isset($input['property_id']) || !isset($input['client_id'])) {
            http_response_code(400);
            echo json_encode(['success' => false, 'message' => 'property_id and client_id are required']);
            exit(0);
        }

        // Get property details
        $stmt = $pdo->prepare("SELECT id, agent_id, owner_id, is_available FROM properties WHERE id = ?");
        $stmt->execute([$input['property_id']]);
        $property = $stmt->fetch(PDO::FETCH_ASSOC);

        if (!$property) {
            http_response_code(404);
            echo json_encode(['success' => false, 'message' => 'Property not found']);
            exit(0);
        }

        if (!$property['is_available']) {
            http_response_code(400);
            echo json_encode(['success' => false, 'message' => 'Property is not available']);
            exit(0);
        }

        // Determine status
        $status = $property['agent_id'] ? 'pending_agent' : 'pending_owner';

        // Insert occupancy request
        $stmt = $pdo->prepare("INSERT INTO occupancy_requests 
            (property_id, client_id, agent_id, owner_id, start_date, end_date, message, status, created_at, updated_at) 
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, NOW(), NOW())");
        
        $startDate = $input['start_date'] ?? date('Y-m-d', strtotime('+1 day'));
        $endDate = $input['end_date'] ?? date('Y-m-d', strtotime('+1 year'));
        
        $stmt->execute([
            $input['property_id'],
            $input['client_id'],
            $property['agent_id'],
            $property['owner_id'],
            $startDate,
            $endDate,
            $input['message'] ?? null,
            $status
        ]);

        $requestId = $pdo->lastInsertId();

        // Get the created request with property and client info
        $stmt = $pdo->prepare("
            SELECT r.*, 
                   p.title as property_title, p.city, p.region,
                   u.first_name, u.last_name, u.email
            FROM occupancy_requests r
            JOIN properties p ON r.property_id = p.id
            JOIN users u ON r.client_id = u.id
            WHERE r.id = ?
        ");
        $stmt->execute([$requestId]);
        $request = $stmt->fetch(PDO::FETCH_ASSOC);

        http_response_code(201);
        echo json_encode([
            'success' => true,
            'message' => 'Occupancy request created successfully',
            'data' => $request
        ]);
    } catch (Exception $e) {
        http_response_code(500);
        echo json_encode(['success' => false, 'message' => 'Error creating occupancy request: ' . $e->getMessage()]);
    }
    exit(0);
}

// Get agent pending requests (GET /api/agent/occupancy-requests/pending)
if ($method === 'GET' && $path === '/api/agent/occupancy-requests/pending') {
    try {
        $agentId = $_GET['agent_id'] ?? null;
        if (!$agentId) {
            http_response_code(400);
            echo json_encode(['success' => false, 'message' => 'agent_id parameter is required']);
            exit(0);
        }

        $pdo = getDBConnection();
        $stmt = $pdo->prepare("
            SELECT r.*, 
                   p.title as property_title, p.city, p.region, p.main_photo_url,
                   u.first_name, u.last_name, u.email
            FROM occupancy_requests r
            JOIN properties p ON r.property_id = p.id
            JOIN users u ON r.client_id = u.id
            WHERE r.agent_id = ? AND r.status = 'pending_agent'
            ORDER BY r.created_at DESC
        ");
        $stmt->execute([$agentId]);
        $requests = $stmt->fetchAll(PDO::FETCH_ASSOC);

        http_response_code(200);
        echo json_encode([
            'success' => true,
            'data' => [
                'data' => $requests,
                'current_page' => 1,
                'per_page' => 20,
                'total' => count($requests),
                'last_page' => 1
            ],
            'count' => count($requests)
        ]);
    } catch (Exception $e) {
        http_response_code(500);
        echo json_encode(['success' => false, 'message' => 'Error fetching agent requests: ' . $e->getMessage()]);
    }
    exit(0);
}

// Get client requests (GET /api/client/occupancy-requests)
if ($method === 'GET' && $path === '/api/client/occupancy-requests') {
    try {
        $clientId = $_GET['client_id'] ?? null;
        if (!$clientId) {
            http_response_code(400);
            echo json_encode(['success' => false, 'message' => 'client_id parameter is required']);
            exit(0);
        }

        $pdo = getDBConnection();
        $stmt = $pdo->prepare("
            SELECT r.*, 
                   p.title as property_title, p.city, p.region, p.main_photo_url,
                   u.first_name, u.last_name, u.email
            FROM occupancy_requests r
            JOIN properties p ON r.property_id = p.id
            JOIN users u ON r.client_id = u.id
            WHERE r.client_id = ?
            ORDER BY r.created_at DESC
        ");
        $stmt->execute([$clientId]);
        $requests = $stmt->fetchAll(PDO::FETCH_ASSOC);

        http_response_code(200);
        echo json_encode([
            'success' => true,
            'data' => [
                'data' => $requests,
                'current_page' => 1,
                'per_page' => 20,
                'total' => count($requests),
                'last_page' => 1
            ]
        ]);
    } catch (Exception $e) {
        http_response_code(500);
        echo json_encode(['success' => false, 'message' => 'Error fetching client requests: ' . $e->getMessage()]);
    }
    exit(0);
}

// Agent approve request (POST /api/occupancy-requests/{id}/agent-approve)
if ($method === 'POST' && preg_match('#^/api/occupancy-requests/(\d+)/agent-approve$#', $path, $matches)) {
    try {
        $requestId = $matches[1];
        $input = json_decode(file_get_contents('php://input'), true);
        
        $pdo = getDBConnection();
        
        // Update request status
        $stmt = $pdo->prepare("UPDATE occupancy_requests 
            SET status = 'pending_owner', agent_notes = ?, agent_validated_at = NOW(), updated_at = NOW() 
            WHERE id = ? AND status = 'pending_agent'");
        
        $stmt->execute([
            $input['notes'] ?? null,
            $requestId
        ]);

        if ($stmt->rowCount() > 0) {
            http_response_code(200);
            echo json_encode(['success' => true, 'message' => 'Request approved by agent']);
        } else {
            http_response_code(404);
            echo json_encode(['success' => false, 'message' => 'Request not found or not in pending_agent status']);
        }
    } catch (Exception $e) {
        http_response_code(500);
        echo json_encode(['success' => false, 'message' => 'Error approving request: ' . $e->getMessage()]);
    }
    exit(0);
}

// Agent reject request (POST /api/occupancy-requests/{id}/agent-reject)
if ($method === 'POST' && preg_match('#^/api/occupancy-requests/(\d+)/agent-reject$#', $path, $matches)) {
    try {
        $requestId = $matches[1];
        $input = json_decode(file_get_contents('php://input'), true);
        
        $pdo = getDBConnection();
        
        // Update request status
        $stmt = $pdo->prepare("UPDATE occupancy_requests 
            SET status = 'rejected', rejection_reason = ?, updated_at = NOW() 
            WHERE id = ? AND status = 'pending_agent'");
        
        $stmt->execute([
            $input['reason'] ?? 'Rejected by agent',
            $requestId
        ]);

        if ($stmt->rowCount() > 0) {
            http_response_code(200);
            echo json_encode(['success' => true, 'message' => 'Request rejected by agent']);
        } else {
            http_response_code(404);
            echo json_encode(['success' => false, 'message' => 'Request not found or not in pending_agent status']);
        }
    } catch (Exception $e) {
        http_response_code(500);
        echo json_encode(['success' => false, 'message' => 'Error rejecting request: ' . $e->getMessage()]);
    }
    exit(0);
}

// Default: Route not found
http_response_code(404);
echo json_encode(['error' => 'Route not found', 'path' => $path, 'method' => $method]);
exit(0);

?>


