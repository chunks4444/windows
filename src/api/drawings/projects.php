<?php
header('Content-Type: application/json; charset=UTF-8');
require_once __DIR__ . '/../../lib/cors.php';
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') exit;

require_once __DIR__ . '/../../lib/jwt.php';
require_once __DIR__ . '/../../lib/db.php';

$payload = jwt_from_request();
if (!$payload) { http_response_code(401); echo json_encode(['error' => '인증이 필요합니다.']); exit; }

$uid = (int)$payload['sub'];
$pdo = db();
const PROJECT_MAX = 100;

if ($_SERVER['REQUEST_METHOD'] === 'GET') {
    $stmt = $pdo->prepare(
        'SELECT p.id, p.name, COUNT(d.id) AS drawing_count
         FROM drawing_projects p
         LEFT JOIN drawings d ON d.project_id = p.id
         WHERE p.user_id = ?
         GROUP BY p.id, p.name
         ORDER BY p.name'
    );
    $stmt->execute([$uid]);
    $projects = array_map(fn($r) => ['id' => (int)$r['id'], 'name' => $r['name'], 'drawing_count' => (int)$r['drawing_count']], $stmt->fetchAll());
    $stmt = $pdo->prepare('SELECT COUNT(*) FROM drawings WHERE user_id = ? AND project_id IS NULL');
    $stmt->execute([$uid]);
    echo json_encode(['projects' => $projects, 'unassigned' => (int)$stmt->fetchColumn()], JSON_UNESCAPED_UNICODE);
    exit;
}

if ($_SERVER['REQUEST_METHOD'] !== 'POST') { http_response_code(405); echo json_encode(['error' => 'Method not allowed']); exit; }

$body   = json_decode(file_get_contents('php://input'), true) ?? [];
$action = (string)($body['action'] ?? '');
$id     = (int)($body['id'] ?? 0);
$name   = trim(preg_replace('/\s+/u', ' ', (string)($body['name'] ?? '')));

if ($action === 'create' || $action === 'rename') {
    $len = mb_strlen($name);
    if ($len < 1 || $len > 60) { http_response_code(422); echo json_encode(['error' => '프로젝트 이름은 1~60자로 입력해 주세요.'], JSON_UNESCAPED_UNICODE); exit; }
}

try {
    if ($action === 'create') {
        $stmt = $pdo->prepare('SELECT COUNT(*) FROM drawing_projects WHERE user_id = ?');
        $stmt->execute([$uid]);
        if ((int)$stmt->fetchColumn() >= PROJECT_MAX) { http_response_code(422); echo json_encode(['error' => '프로젝트는 ' . PROJECT_MAX . '개까지 만들 수 있습니다.'], JSON_UNESCAPED_UNICODE); exit; }
        $pdo->prepare('INSERT INTO drawing_projects (user_id, name) VALUES (?, ?)')->execute([$uid, $name]);
        echo json_encode(['ok' => true, 'id' => (int)$pdo->lastInsertId(), 'name' => $name], JSON_UNESCAPED_UNICODE);
    } elseif ($action === 'rename') {
        $stmt = $pdo->prepare('UPDATE drawing_projects SET name = ? WHERE id = ? AND user_id = ?');
        $stmt->execute([$name, $id, $uid]);
        $own = $pdo->prepare('SELECT 1 FROM drawing_projects WHERE id = ? AND user_id = ?');
        $own->execute([$id, $uid]);
        if (!$own->fetchColumn()) { http_response_code(404); echo json_encode(['error' => '프로젝트를 찾을 수 없습니다.'], JSON_UNESCAPED_UNICODE); exit; }
        echo json_encode(['ok' => true]);
    } elseif ($action === 'delete') {
        $stmt = $pdo->prepare('DELETE FROM drawing_projects WHERE id = ? AND user_id = ?');
        $stmt->execute([$id, $uid]);
        if ($stmt->rowCount() === 0) { http_response_code(404); echo json_encode(['error' => '프로젝트를 찾을 수 없습니다.'], JSON_UNESCAPED_UNICODE); exit; }
        echo json_encode(['ok' => true]);
    } else {
        http_response_code(422); echo json_encode(['error' => 'action 필수']);
    }
} catch (PDOException $e) {
    if ($e->getCode() === '23000') { http_response_code(409); echo json_encode(['error' => '같은 이름의 프로젝트가 이미 있습니다.'], JSON_UNESCAPED_UNICODE); exit; }
    throw $e;
}
