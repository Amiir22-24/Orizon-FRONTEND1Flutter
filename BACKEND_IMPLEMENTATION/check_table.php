<?php
try {
    $pdo = new PDO('mysql:host=127.0.0.1;port=3306;dbname=laravel', 'root', '');
    $pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
    
    $stmt = $pdo->query('SHOW TABLES LIKE "occupancy_requests"');
    if ($stmt->rowCount() > 0) {
        echo 'Table exists' . PHP_EOL;
        
        // Check columns
        $stmt = $pdo->query('DESCRIBE occupancy_requests');
        $columns = $stmt->fetchAll(PDO::FETCH_ASSOC);
        echo 'Columns: ' . implode(', ', array_column($columns, 'Field')) . PHP_EOL;
        
        // Check status column type
        foreach ($columns as $col) {
            if ($col['Field'] === 'status') {
                echo 'Status column type: ' . $col['Type'] . PHP_EOL;
                break;
            }
        }
        
        // Check existing records
        $stmt = $pdo->query('SELECT COUNT(*) as count FROM occupancy_requests');
        $result = $stmt->fetch(PDO::FETCH_ASSOC);
        echo 'Total occupancy requests: ' . $result['count'] . PHP_EOL;
        
        if ($result['count'] > 0) {
            $stmt = $pdo->query('SELECT id, property_id, client_id, agent_id, status, created_at FROM occupancy_requests LIMIT 5');
            $requests = $stmt->fetchAll(PDO::FETCH_ASSOC);
            echo 'Sample requests:' . PHP_EOL;
            foreach ($requests as $req) {
                echo 'ID: ' . $req['id'] . ', Status: ' . $req['status'] . ', Agent: ' . ($req['agent_id'] ?? 'null') . PHP_EOL;
            }
        }
    } else {
        echo 'Table does not exist' . PHP_EOL;
    }
} catch (Exception $e) {
    echo 'Error: ' . $e->getMessage() . PHP_EOL;
}
?>