<?php
header('Content-Type: application/json; charset=UTF-8');
require_once __DIR__ . '/../../lib/cors.php';
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') exit;

require_once __DIR__ . '/../../lib/jwt.php';
require_once __DIR__ . '/../../lib/db.php';

$payload = jwt_from_request();
if (!$payload) { http_response_code(401); echo json_encode(['error' => '인증이 필요합니다.']); exit; }

$body      = json_decode(file_get_contents('php://input'), true) ?? [];
$drawingId = (int)($body['drawing_id'] ?? 0);
$projectId = (int)($body['project_id'] ?? 0);
if (!$drawingId) { http_response_code(422); echo json_encode(['error' => 'drawing_id 필수']); exit; }

$pdo = db();
$uid = (int)$payload['sub'];

if ($projectId) {
    $stmt = $pdo->prepare('SELECT 1 FROM drawing_projects WHERE id = ? AND user_id = ?');
    $stmt->execute([$projectId, $uid]);
    if (!$stmt->fetchColumn()) { http_response_code(404); echo json_encode(['error' => '프로젝트를 찾을 수 없습니다.'], JSON_UNESCAPED_UNICODE); exit; }
}

$stmt = $pdo->prepare('UPDATE drawings SET project_id = ?, updated_at = updated_at WHERE id = ? AND user_id = ?');
$stmt->execute([$projectId ?: null, $drawingId, $uid]);

$own = $pdo->prepare('SELECT 1 FROM drawings WHERE id = ? AND user_id = ?');
$own->execute([$drawingId, $uid]);
if (!$own->fetchColumn()) { http_response_code(404); echo json_encode(['error' => '도면을 찾을 수 없습니다.'], JSON_UNESCAPED_UNICODE); exit; }

echo json_encode(['ok' => true]);
