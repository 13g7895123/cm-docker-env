<?php
/**
 * 健康檢查端點
 * 用於 Docker 健康檢查和監控
 */

header('Content-Type: application/json');

$status = [
    'status' => 'healthy',
    'timestamp' => date('Y-m-d H:i:s'),
    'php_version' => PHP_VERSION,
];

// 檢查資料庫連接（可選）
/*
try {
    $db = new PDO(
        'mysql:host=db;dbname=your_database',
        'your_user',
        'your_password'
    );
    $status['database'] = 'connected';
} catch (PDOException $e) {
    $status['status'] = 'unhealthy';
    $status['database'] = 'disconnected';
    http_response_code(503);
}
*/

echo json_encode($status, JSON_PRETTY_PRINT);
