<?php
header('Content-Type: text/html; charset=UTF-8');
require_once __DIR__ . '/../lib/db.php';
require_once __DIR__ . '/../lib/i18n.php';
require_once __DIR__ . '/../lib/meta.php';
require_once __DIR__ . '/../lib/jwt.php';

// 제목 개정/슬러그 길이 제한(20자→14자) 축소로 슬러그가 바뀐 글의 구주소 → 신주소 301 리다이렉트 (SEO 보존)
$legacySlugRedirects = [
    '벽사辟邪-1-인간의-안녕을-향한-거대한-투쟁' => '벽사辟邪-1-귀신을-발명한',
    // 2026-07-08 슬러그 길이 제한 20자 → 14자 축소에 따른 일괄 단축
    '공간-신분학-2-문짝-하나에-담긴-시대의-욕망' => '공간-신분학-2-문짝-하나',
    '표기와-의미-솟을창인가-소슬창인가-올바른-표기와-어원' => '표기와-의미-솟을창인가-소',
    '공간-신분학-1-조선이-비단-벽지와-이중문을-단속한-이유' => '공간-신분학-1-조선이-비',
    '벽사辟邪-1-귀신을-발명한-뇌' => '벽사辟邪-1-귀신을-발명한',
    '벽사辟邪-2-위태로운-선線-문짝-안전과-공포가-교차하는-경계' => '벽사辟邪-2-위태로운-선線',
    '벽사辟邪-3-요괴-도깨비-그리고-치우천황' => '벽사辟邪-3-요괴-도깨비',
    '벽사辟邪-4-사방에-깔린-결계-그리고-현대의-벽사' => '벽사辟邪-4-사방에-깔린',
    '한일-창호-5-한일-공간을-다루는-방식' => '한일-창호-5-한일-공간을',
    '한일-창호-4-문살의-여유로운-비례-vs-선과-면의-엄격한-분할' => '한일-창호-4-문살의-여유',
    '한일-창호-3-쿠미코組子에-대한-오해' => '한일-창호-3-쿠미코組子에',
    '한일-창호-2-한일-창호의-구조적-반전과-기후-환경' => '한일-창호-2-한일-창호의',
    '한일-창호-1-일본의-문을-열기-전-우리가-와비사비를-먼저-말해야-하는-이유' => '한일-창호-1-일본의-문을',
    '오늘도-짭니다-1-부처님-손바닥' => '오늘도-짭니다-1-부처님',
    '오늘도-짭니다-2-오늘도-짭니다' => '오늘도-짭니다-2-오늘도',
    '표기와-의미-2-도깨비는-뿔이-없다' => '표기와-의미-도깨비는-뿔이',
    // 2026-10-18 「오늘도 짭니다」 7화 제목 개정(평균이 없는 일 → 손바닥도 눈입니다)에 맞춰 슬러그 변경
    '평균이-없는-일' => '손바닥도-눈입니다',
    // 2026-10-18 내용이 「따져 봅니다」 8화로 대체된 옛 글(비공개) — 예전 링크는 새 글로
    '장기인-창호-빗살이-두-개' => '장기인-창호-어긋나는-자리',
    // 2026-11-17 「오늘도 짭니다」 10화 제목 개정(→ 창호의 매력은 문양의 의미일까 | 기호학과 창호)에 맞춰 슬러그 변경
    '기호학과-창호-왜-갑자기' => '창호의-매력은-문양의-의미',
];

$id   = (int)($_GET['id'] ?? 0);
$slug = trim($_GET['slug'] ?? '');
if (isset($legacySlugRedirects[$slug])) {
    header('Location: ' . lang_href('/blog/' . rawurlencode($legacySlugRedirects[$slug])), true, 301);
    exit;
}
$post = null;
$prev = null;
$next = null;
$nextSeries     = null;
$seriesInfo     = null;
$seriesEpisodes = [];
try {
    $pdo = db();
    $relatedDrawingJoin = 'SELECT p.*, lp.name_ko AS related_pattern_name, lp.slug AS related_pattern_slug,
            pc.id AS related_category_id, pc.name AS related_category_name, d.type AS related_drawing_engine,
            u.name AS author_name, u.name_en AS author_name_en
        FROM blog_posts p
        LEFT JOIN library_patterns lp ON lp.drawing_id = p.related_drawing_id AND lp.is_active = 1
        LEFT JOIN pattern_categories pc ON pc.id = lp.pattern_category
        LEFT JOIN drawings d ON d.id = p.related_drawing_id
        LEFT JOIN users u ON u.id = p.author_id';
    if ($slug !== '') {
        $stmt = $pdo->prepare($relatedDrawingJoin . ' WHERE p.slug=? AND p.is_active=1');
        $stmt->execute([$slug]);
        $post = $stmt->fetch();
    } elseif ($id) {
        // 예전 ?id= 링크 호환 — 새 슬러그 주소로 301 리다이렉트 (SEO 중복 콘텐츠 방지)
        $stmt = $pdo->prepare($relatedDrawingJoin . ' WHERE p.id=? AND p.is_active=1');
        $stmt->execute([$id]);
        $post = $stmt->fetch();
        if ($post) { header('Location: ' . lang_href('/blog/' . rawurlencode($post['slug'])), true, 301); exit; }
    }
    if ($post && $post['series_id']) {
        // 시리즈 내 이전/다음 (시간순이 아니라 읽는 순서 기준)
        $prev = $pdo->prepare('SELECT id,title,title_en,slug FROM blog_posts WHERE is_active=1 AND series_id=? AND series_order<? ORDER BY series_order DESC LIMIT 1');
        $prev->execute([$post['series_id'], $post['series_order']]);
        $prev = $prev->fetch();

        $next = $pdo->prepare('SELECT id,title,title_en,slug FROM blog_posts WHERE is_active=1 AND series_id=? AND series_order>? ORDER BY series_order ASC LIMIT 1');
        $next->execute([$post['series_id'], $post['series_order']]);
        $next = $next->fetch();

        $si = $pdo->prepare('SELECT id,name,name_en,tagline,tagline_en,sort_order,is_completed FROM blog_series WHERE id=?');
        $si->execute([$post['series_id']]);
        $seriesInfo = $si->fetch();

        $eps = $pdo->prepare('SELECT id,title,title_en,slug,series_order FROM blog_posts WHERE is_active=1 AND series_id=? ORDER BY series_order');
        $eps->execute([$post['series_id']]);
        $seriesEpisodes = $eps->fetchAll();

        if (!$next && $seriesInfo) {
            // 마지막 편이면 다음 시리즈의 1편으로 안내
            $ns = $pdo->prepare("
                SELECT p.id, p.title, p.title_en, p.slug, s.name AS series_name, s.name_en AS series_name_en
                FROM blog_posts p JOIN blog_series s ON s.id = p.series_id
                WHERE p.is_active=1 AND p.series_order=1 AND s.sort_order > ?
                ORDER BY s.sort_order LIMIT 1
            ");
            $ns->execute([$seriesInfo['sort_order']]);
            $nextSeries = $ns->fetch();
        }
    } elseif ($post) {
        // 시리즈 미지정 글 — 기존 시간순 방식 유지
        $prev = $pdo->prepare('SELECT id,title,title_en,slug FROM blog_posts WHERE is_active=1 AND (sort_order < ? OR (sort_order=? AND id<?)) ORDER BY sort_order DESC, id DESC LIMIT 1');
        $prev->execute([$post['sort_order'], $post['sort_order'], $post['id']]);
        $prev = $prev->fetch();

        $next = $pdo->prepare('SELECT id,title,title_en,slug FROM blog_posts WHERE is_active=1 AND (sort_order > ? OR (sort_order=? AND id>?)) ORDER BY sort_order ASC, id ASC LIMIT 1');
        $next->execute([$post['sort_order'], $post['sort_order'], $post['id']]);
        $next = $next->fetch();
    }
} catch (Throwable $e) {
    $post = null;
}
// 존재하지 않는 슬러그는 목록으로 302 리다이렉트하면 검색엔진이 200으로 착각해 색인할
// 수 있는 soft-404가 된다 — 실제 404 상태코드로 응답해야 한다.
if (!$post) { http_response_code(404); include __DIR__ . '/../../404.php'; exit; }

// 함께 읽으면 좋은 글 3개 — 글 끝에서 목록으로 나가지 않고 다른 글로 이어지게 한다.
// 점수: 같은 시리즈 +3, 같은 연결 엔진 +2, 같은 문양 분류 +2. 동점이면 많이 읽힌 글(조회수) 순.
// 현재 글과, 아래 이전·다음 글 이동줄에 이미 나오는 글(이전/다음/다음 시리즈 1편)은 뺀다.
// 실패해도 글 본문은 그대로 보여야 하므로 따로 try로 감싼다.
$relatedPosts = [];
try {
    $rxExclude = [(int)$post['id']];
    foreach ([$prev, $next, $nextSeries] as $rxP) { if ($rxP) $rxExclude[] = (int)$rxP['id']; }
    $rxEngine = $post['related_engine'] ?: $post['related_drawing_engine'];
    $rxIn = implode(',', array_fill(0, count($rxExclude), '?'));
    $rxStmt = $pdo->prepare("SELECT p.id, p.title, p.title_en, p.slug, p.thumbnail_url,
            (CASE WHEN p.series_id = ? THEN 3 ELSE 0 END
           + CASE WHEN COALESCE(NULLIF(p.related_engine, ''), d.type) = ? THEN 2 ELSE 0 END
           + CASE WHEN pc.id = ? THEN 2 ELSE 0 END) AS score
        FROM blog_posts p
        LEFT JOIN library_patterns lp ON lp.drawing_id = p.related_drawing_id AND lp.is_active = 1
        LEFT JOIN pattern_categories pc ON pc.id = lp.pattern_category
        LEFT JOIN drawings d ON d.id = p.related_drawing_id
        WHERE p.is_active = 1 AND p.slug IS NOT NULL AND p.slug <> '' AND p.id NOT IN ($rxIn)
        ORDER BY score DESC, p.view_count DESC, p.id DESC LIMIT 3");
    $rxStmt->execute(array_merge([$post['series_id'], $rxEngine, $post['related_category_id']], $rxExclude));
    $relatedPosts = $rxStmt->fetchAll();
} catch (Throwable $e) {
    $relatedPosts = [];
}

require_once __DIR__ . '/../lib/engine_icons.php';
$engineLabels = [];
foreach (ENGINE_LABELS as $engineKey => $engineLabel) {
    // 영문판은 용어집 표기(예: Yukmo-sotgeul-sal (Hexagon Raised Lattice))로 — 한글 살 이름이 그대로 노출되지 않게
    $engineLabels[$engineKey] = is_en() ? term($engineLabel) : $engineLabel . '(' . ucfirst($engineKey) . ' Lattice)';
}

// 조회수 집계 — 방문자당 24시간에 1회만 카운트 (쿠키 기반 중복 방지), 관리자 본인 조회·봇은 제외
$viewCookie = 'blog_view_' . $post['id'];
$isAdminViewer = false;
$isSuperViewer = false; // 블로그 관리(어드민)는 role='s' 전용이라 편집 링크는 이 조건으로만 노출
try {
    $viewerPayload = jwt_from_request();
    $isAdminViewer = $viewerPayload && in_array($viewerPayload['role'] ?? '', ['s', 'm'], true);
    $isSuperViewer = $viewerPayload && ($viewerPayload['role'] ?? '') === 's';
} catch (Throwable $e) {}
$viewerUa = $_SERVER['HTTP_USER_AGENT'] ?? '';
$isBotViewer = $viewerUa === '' || preg_match(
    '/bot|crawl|spider|slurp|facebookexternalhit|preview|whatsapp|telegram|discordbot|' .
    'yeti|daumoa|petalbot|semrush|ahrefs|mj12bot|dotbot|python-requests|curl|wget|headless/i',
    $viewerUa
);
// UA 위장 크롤러 탐지: 같은 IP가 짧은 시간 안에 서로 다른 UA로 여러 번 찍히면
// (실제 사람은 한 세션 내내 브라우저가 바뀌지 않음) 봇으로 간주해 카운트에서 제외
$isUaRotationBot = false;
if (!$isAdminViewer && !$isBotViewer) {
    try {
        $viewerIp = '-';
        foreach (['HTTP_CF_CONNECTING_IP', 'HTTP_X_REAL_IP', 'HTTP_X_FORWARDED_FOR', 'REMOTE_ADDR'] as $k) {
            if (!empty($_SERVER[$k])) {
                $cand = trim(explode(',', $_SERVER[$k])[0]);
                if (filter_var($cand, FILTER_VALIDATE_IP)) { $viewerIp = $cand; break; }
            }
        }
        $viewerIpHash = substr(md5($viewerIp), 0, 8);
        $viewerUaHash = substr(md5($viewerUa), 0, 8);
        $otherUas = $pdo->prepare(
            'SELECT COUNT(DISTINCT ua_hash) FROM page_views
             WHERE ip_hash = ? AND ua_hash IS NOT NULL AND ua_hash <> ?
               AND visited_at > DATE_SUB(NOW(), INTERVAL 30 SECOND)'
        );
        $otherUas->execute([$viewerIpHash, $viewerUaHash]);
        $isUaRotationBot = (int)$otherUas->fetchColumn() >= 1;
    } catch (Throwable $e) {}
}

// UA 지문 스크래퍼 탐지: 로테이팅 프록시로 IP만 바꿔가며 같은 UA로 같은 글을 반복 조회하는
// 패턴(예: 매번 다른 IP지만 전부 "macOS Chrome 142"로 동일) — IP당 1회뿐이라 위 로테이션
// 탐지로는 못 잡으므로, 같은 글에 같은 UA가 서로 다른 IP 3개 이상에서 찍히면 봇으로 간주
$isUaFingerprintBot = false;
if (!$isAdminViewer && !$isBotViewer && !$isUaRotationBot) {
    try {
        $currentPage = $_SERVER['REQUEST_URI'] ?? '';
        $fpStmt = $pdo->prepare(
            'SELECT COUNT(DISTINCT ip_hash) FROM page_views
             WHERE page = ? AND ua_hash = ?
               AND visited_at > DATE_SUB(NOW(), INTERVAL 1 DAY)'
        );
        $fpStmt->execute([$currentPage, $viewerUaHash]);
        $isUaFingerprintBot = (int)$fpStmt->fetchColumn() >= 10;
    } catch (Throwable $e) {}
}

// 브라우저 흉내 스크립트 탐지 (2026-11-16): 2026-11-14 밤 한 IP가 "Windows Chrome 130" UA로 1시간 동안 블로그 글 221번을
// 열어 조회수가 하루 ~100 → 546으로 튀었다. 쿠키를 안 받는 스크립트라 24시간 쿠키 중복 방지가 매번 통과됐고,
// UA도 하나라 위 두 탐지에도 안 걸렸다. 그 요청들의 공통점 두 가지로 거른다.
//  1) Accept-Language 헤더가 없음 — 실제 브라우저(앱 내 브라우저 포함)는 항상 보낸다
//  2) 같은 IP가 최근 10분 동안 서로 다른 블로그 글을 15개 넘게 열었음 — 사람이 읽는 속도가 아니다
$isScriptViewer = false;
if (!$isAdminViewer && !$isBotViewer && !$isUaRotationBot && !$isUaFingerprintBot) {
    if (trim($_SERVER['HTTP_ACCEPT_LANGUAGE'] ?? '') === '') {
        $isScriptViewer = true;
    } elseif (isset($viewerIpHash)) {
        try {
            $burst = $pdo->prepare(
                "SELECT COUNT(DISTINCT page) FROM page_views
                 WHERE ip_hash = ? AND page LIKE '/blog/_%'
                   AND visited_at > DATE_SUB(NOW(), INTERVAL 10 MINUTE)"
            );
            $burst->execute([$viewerIpHash]);
            $isScriptViewer = (int)$burst->fetchColumn() > 15;
        } catch (Throwable $e) {}
    }
}

if (!$isAdminViewer && !$isBotViewer && !$isUaRotationBot && !$isUaFingerprintBot && !$isScriptViewer && empty($_COOKIE[$viewCookie])) {
    try {
        $pdo->prepare('UPDATE blog_posts SET view_count = view_count + 1 WHERE id=?')->execute([$post['id']]);
    } catch (Throwable $e) {}
    setcookie($viewCookie, '1', time() + 86400, '/');
}

// summary가 비어 있으면 본문 첫 문단(<p>)을 메타 설명으로 씀 — 문단 경계 없이 전체를 자르면
// 여러 문단이 뒤섞여 문장이 끊길 수 있어 첫 문단만 뽑는다
$metaDesc = db_field($post, 'summary');
if (!$metaDesc) {
    $metaDesc = '';
    if (preg_match_all('/<p[^>]*>(.*?)<\/p>/is', db_field($post, 'content'), $bdParaMatches)) {
        foreach ($bdParaMatches[1] as $bdPara) {
            // 문단 전체가 <strong>...</strong>로만 감싸진 경우는 소제목이라 건너뜀
            if (preg_match('/^<strong[^>]*>.*<\/strong>$/is', trim($bdPara))) continue;
            $bdParaText = trim(html_entity_decode(strip_tags($bdPara), ENT_QUOTES, 'UTF-8'));
            if ($bdParaText !== '') { $metaDesc = $bdParaText; break; }
        }
    }
    if ($metaDesc === '') $metaDesc = strip_tags(db_field($post, 'content'));
    // 길이는 아래 공통 처리(160자 안 마지막 문장 끝)에서 자른다 — 여기서 120자로 먼저 자르면 문장 중간에서 끊겼다
}
// summary는 여러 문단·300자 넘게 쓰인 글이 많은데, 검색결과 스니펫은 155자 안팎에서 잘린다.
// 원문(summary)은 목록 카드에서도 쓰이니 건드리지 않고, 메타 태그용으로만 줄바꿈을 펴고
// 160자를 넘으면 그 안의 마지막 문장 끝까지만 쓴다. 그러면 100자도 안 남는 경우(둘째 문장이 긴 글)엔
// 너무 짧아지므로 대신 160자 안의 마지막 단어 경계에서 자르고 …를 붙인다.
// 첫 줄이 마침표 없는 소제목인 summary가 있어서, 줄 끝에 문장부호가 없으면 마침표를 붙여 이어 붙인다.
// (마지막 줄은 그대로 — 한 줄짜리 summary에 없던 마침표가 생기지 않게)
$bdLines = array_values(array_filter(array_map('trim', preg_split('/\R+/u', $metaDesc)), 'strlen'));
foreach ($bdLines as $bdIdx => $bdLine) {
    if ($bdIdx < count($bdLines) - 1 && !preg_match('/[.!?。…:;"\'”’)]$/u', $bdLine)) $bdLines[$bdIdx] .= '.';
}
$metaDesc = implode(' ', $bdLines);
$metaDesc = trim(preg_replace('/\s+/u', ' ', $metaDesc));
$metaDesc = preg_replace('/^[—–\-\s]+/u', '', $metaDesc); // '— 부제'처럼 줄표로 시작하는 summary — 검색결과 첫 글자가 줄표가 되지 않게
if (mb_strlen($metaDesc) > 160) {
    $bdCut = mb_substr($metaDesc, 0, 160);
    if (preg_match('/^(.{100,}[.!?。]["\'”’)]*)\s/us', $bdCut . ' ', $bdSentence)) {
        $metaDesc = $bdSentence[1];
    } else {
        $bdSpace  = mb_strrpos($bdCut, ' ');
        $metaDesc = rtrim(mb_substr($bdCut, 0, $bdSpace ?: 159), ' ,;:—-') . '…';
    }
}
// og:image는 절대 URL이어야 카톡·페이스북 공유 카드가 정상 노출됨 (thumbnail_url은 /uploads/... 상대경로로 저장됨)
$metaImage = $post['thumbnail_url']
    ? (strpos($post['thumbnail_url'], 'http') === 0 ? $post['thumbnail_url'] : SITE_URL . $post['thumbnail_url'])
    : SITE_DEFAULT_IMAGE;

// SEO 키워드: 글마다 DB에 별도로 입력받지 않고, 이미 있는 필드(제목·질문·시리즈명·연관엔진)에서
// 자동으로 뽑아서 "이 글 고유 문화 키워드"와 "평목 상품 브릿지 키워드"를 항상 함께 노출한다.
// 문화 콘텐츠로 유입된 검색엔진 트래픽이 제품 키워드와도 매칭되도록 하기 위함 — 새 글을 써도 자동 적용됨.
$metaKeywords = implode(', ', array_unique(array_filter([
    preg_replace('/^\[.*?\]\s*/', '', db_field($post, 'title')),
    $seriesInfo ? db_field($seriesInfo, 'name') : null,
    db_field($post, 'question') ?: null,
    ($post['related_engine'] && isset($engineLabels[$post['related_engine']])) ? term_short($engineLabels[$post['related_engine']]) : null,
])));
// 브랜드 키워드는 언어별로 따로 둔다 — 영문 페이지에 한글 키워드가 섞이면 검색엔진이 언어를 헷갈린다
$metaKeywords = trim($metaKeywords . ', ' . t('meta_brand_keywords'), ', ');
?>
<!DOCTYPE html>
<html lang="<?= is_en() ? 'en' : 'ko' ?>">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><?= htmlspecialchars(db_field($post, 'title')) ?> — <?= htmlspecialchars(t('bd_title_suffix')) ?></title>
    <meta name="description" content="<?= htmlspecialchars($metaDesc) ?>">
    <meta name="keywords" content="<?= htmlspecialchars($metaKeywords) ?>">
    <meta name="robots" content="max-image-preview:large">
    <?php require_once __DIR__ . '/../lib/meta.php'; ?>
    <link rel="icon" type="image/svg+xml" href="/src/assets/favicon.svg">
    <link rel="alternate icon" href="/src/assets/favicon.png">
    <link rel="apple-touch-icon" href="/src/assets/apple-touch-icon.png">
    <?php
    // 번역이 없는 글(title_en 미입력)은 /en/ 주소로 들어와도 한글 본문을 그대로 보여주므로(db_field 폴백),
    // canonical도 영문 주소 자신이 아니라 한글 원본을 가리켜야 한다 — hreflang_tags()와 같은 기준.
    $bdBlogPath = '/blog/' . rawurlencode($post['slug']);
    $bdCanonPath = (is_en() && empty($post['title_en'])) ? $bdBlogPath : lang_href($bdBlogPath);
    ?>
    <link rel="canonical" href="<?= htmlspecialchars(SITE_URL . $bdCanonPath) ?>">
    <?php hreflang_tags($bdBlogPath, !empty($post['title_en'])); ?>
    <meta property="og:title" content="<?= htmlspecialchars(db_field($post, 'title')) ?>">
    <meta property="og:description" content="<?= htmlspecialchars($metaDesc) ?>">
    <meta property="og:image" content="<?= htmlspecialchars($metaImage) ?>">
    <?php article_jsonld($post, SITE_URL . $bdCanonPath, $metaImage, $metaDesc); ?>
    <?php define('BOOTSTRAP_LOADED', true); ?>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <?php if ($kakaoJsKey = kakao_js_key()): ?>
    <script src="https://t1.kakaocdn.net/kakao_js_sdk/2.7.4/kakao.min.js"></script>
    <script>if (window.Kakao && !Kakao.isInitialized()) Kakao.init('<?= addslashes($kakaoJsKey) ?>');</script>
    <?php endif; ?>
<?php css_tag('/src/css/blog-detail.css'); ?>
</head>
<body>
<?php include __DIR__ . '/../components/nav.php'; ?>

<div class="bd-page">
    <article class="bd-article" data-post-id="<?= (int)$post['id'] ?>">
        <header class="bd-header">
            <a href="<?= lang_href('/blog/') ?>" class="bd-back"><i class="bi bi-arrow-left"></i> <?= htmlspecialchars(t('bd_back')) ?></a>
            <h1 class="bd-title"><?= htmlspecialchars(db_field($post, 'title')) ?></h1>
            <?php if ($seriesInfo && db_field($seriesInfo, 'name') !== ''): ?>
            <p class="bd-series-kicker"><?= htmlspecialchars(db_field($seriesInfo, 'name')) ?></p>
            <?php endif; ?>
        </header>

        <?php if (!empty($post['thumbnail_url'])): ?>
        <figure class="bd-hero-img">
            <img src="<?= htmlspecialchars($post['thumbnail_url']) ?>" alt="<?= htmlspecialchars(db_field($post, 'title')) ?>">
        </figure>
        <?php endif; ?>

        <div class="bd-meta">
            <div class="bd-byline"><?php $bdAuthor = db_field($post, 'author_name'); ?><?= $bdAuthor ? '<span class="bd-by">' . (is_en() ? 'By' : '글') . '</span> <strong>' . htmlspecialchars($bdAuthor) . '</strong> <span class="bd-sep">·</span> ' : '' ?><time class="bd-date" datetime="<?= date('Y-m-d', strtotime($post['created_at'])) ?>"><?= date('Y.m.d', strtotime($post['created_at'])) ?></time></div>
            <div class="bd-share-row">
                <button id="btnShare" type="button" class="bd-share-btn" title="<?= htmlspecialchars(t('share_title')) ?>"><i class="bi bi-share"></i></button>
                <button id="btnShareKakao" type="button" class="bd-share-btn" title="<?= htmlspecialchars(t('share_kakao_aria')) ?>">
                    <svg width="15" height="15" viewBox="0 0 24 24" fill="currentColor"><path d="M12 3C6.5 3 2 6.6 2 11c0 2.8 1.8 5.3 4.6 6.7-.2.7-.7 2.6-.8 3-.1.5.2.5.4.4.2-.1 2.6-1.8 3.6-2.5.7.1 1.4.2 2.2.2 5.5 0 10-3.6 10-8 0-4.4-4.5-7.8-10-7.8z"/></svg>
                </button>
                <button id="btnShareFb" type="button" class="bd-share-btn" title="<?= htmlspecialchars(t('share_fb_aria')) ?>">
                    <svg width="14" height="14" viewBox="0 0 24 24" fill="currentColor"><path d="M13.5 21v-7.9h2.7l.4-3.1h-3.1V8.1c0-.9.3-1.5 1.6-1.5h1.7V3.8C15.9 3.7 14.8 3.6 13.6 3.6c-2.5 0-4.2 1.5-4.2 4.3v2.1H6.7v3.1h2.7V21h4.1z"/></svg>
                </button>
                <a id="btnShareX" class="bd-share-btn" href="#" target="_blank" rel="noopener" title="<?= htmlspecialchars(t('bd_share_x_aria')) ?>"><i class="bi bi-twitter-x"></i></a>
                <a id="btnShareThreads" class="bd-share-btn" href="#" target="_blank" rel="noopener" title="<?= htmlspecialchars(t('share_threads_aria')) ?>"><i class="bi bi-threads"></i></a>
                <?php if ($isSuperViewer): ?>
                <a class="bd-share-btn" href="/src/admin/blog.php?edit=<?= (int)$post['id'] ?>" title="<?= htmlspecialchars(t('blog_edit_post')) ?>"><i class="bi bi-pencil-fill"></i></a>
                <?php endif; ?>
            </div>
        </div>
        <hr class="bd-divider">


        <?php if (is_en() && !empty($post['content_en'])): ?>
        <div class="bd-ai-translation-notice" style="font-size:12px;color:var(--text-muted);margin:20px 0 28px;">
            <p style="margin:0;">
                Originally written in Korean and translated into English with the help of AI.
                <a href="<?= htmlspecialchars('/blog/' . rawurlencode($post['slug'])) ?>">Read the original</a>
            </p>
        </div>
        <?php endif; ?>

        <div class="bd-body"><?= db_field($post, 'content') ?></div>

        <?php $bdGlossary = (is_en() && !empty($post['content_en'])) ? glossary_terms_in($post['title_en'] . ' ' . $post['content_en']) : []; ?>
        <?php if ($bdGlossary): ?>
        <aside class="bd-glossary">
            <p class="bd-glossary-title"><?= htmlspecialchars(t('bd_glossary_title')) ?></p>
            <dl class="bd-glossary-list">
                <?php foreach ($bdGlossary as $g): ?>
                <div><dt><?= htmlspecialchars($g['term']) ?></dt><dd><?= htmlspecialchars($g['desc']) ?></dd></div>
                <?php endforeach; ?>
            </dl>
        </aside>
        <?php endif; ?>

        <?php
        $bdSourceLines = array_values(array_filter(array_map('trim', preg_split('/\r\n|\r|\n/', db_field($post, 'source_text') ?? ''))));
        ?>
        <div class="bd-source-notice">
            <?php if (count($bdSourceLines) === 1): ?>
            <p class="bd-source-text"><?= htmlspecialchars(sprintf(t('bd_source_prefix'), $bdSourceLines[0])) ?></p>
            <hr class="bd-divider bd-divider-source">
            <?php elseif (count($bdSourceLines) > 1): ?>
            <p class="bd-source-text"><?= htmlspecialchars(t('bd_source')) ?></p>
            <ul class="bd-source-list">
                <?php foreach ($bdSourceLines as $bdSourceLine): ?>
                <li><?= htmlspecialchars($bdSourceLine) ?></li>
                <?php endforeach; ?>
            </ul>
            <hr class="bd-divider bd-divider-source">
            <?php endif; ?>
            <p class="bd-source-license"><?= htmlspecialchars(t('bd_license')) ?></p>
            <p class="bd-source-license bd-feedback"><?= sprintf(htmlspecialchars(t('bd_feedback')), '<button type="button" class="bd-feedback-email" data-bs-toggle="modal" data-bs-target="#contactModal">pyeongmok@gmail.com</button>') ?></p>
        </div>

        <?php if ($seriesInfo): ?>
        <div class="bd-series-box">
            <p class="bd-series-box-label"><?= htmlspecialchars(t('bd_series_label')) ?><br><?= htmlspecialchars(db_field($seriesInfo, 'name')) ?><?= $post['series_order'] ? ' · ' . htmlspecialchars(sprintf(t('bd_series_episode'), (int)$post['series_order'])) : '' ?> <span class="bd-series-box-total"><?= htmlspecialchars(sprintf(t('bd_series_total'), count($seriesEpisodes))) ?></span> <span class="bd-series-box-status <?= $seriesInfo['is_completed'] ? 'is-completed' : 'is-ongoing' ?>"><?= htmlspecialchars($seriesInfo['is_completed'] ? t('bd_series_completed') : t('bd_series_ongoing')) ?></span></p>
            <?php if ($seriesInfo['tagline']): ?>
            <p class="bd-series-box-tagline">"<?= htmlspecialchars(db_field($seriesInfo, 'tagline')) ?>"</p>
            <?php endif; ?>
            <ol class="bd-series-box-list">
                <?php foreach ($seriesEpisodes as $ep): ?>
                <li class="<?= $ep['id'] === $post['id'] ? 'current' : '' ?>">
                    <?php if ($ep['id'] === $post['id']): ?>
                    <span><?= $ep['series_order'] ? htmlspecialchars(sprintf(t('bd_series_episode'), $ep['series_order'])) . ' ' : '' ?><?= htmlspecialchars(db_field($ep, 'title')) ?></span>
                    <?php else: ?>
                    <a href="<?= lang_href('/blog/' . rawurlencode($ep['slug'])) ?>"><?= $ep['series_order'] ? htmlspecialchars(sprintf(t('bd_series_episode'), $ep['series_order'])) . ' ' : '' ?><?= htmlspecialchars(db_field($ep, 'title')) ?></a>
                    <?php endif; ?>
                </li>
                <?php endforeach; ?>
            </ol>
        </div>
        <?php endif; ?>

        <?php
        // 연관 엔진을 관리자가 비워두고 연관 도면만 지정한 경우, 도면 자체의 타입으로 보완
        $bdEngineKey = $post['related_engine'] ?: $post['related_drawing_engine'];
        ?>
        <?php if ($bdEngineKey && isset($engineLabels[$bdEngineKey])): ?>
        <div class="bd-engine-box">
            <p class="bd-engine-box-title"><?= htmlspecialchars(t('bd_engine_box_title')) ?></p>
            <p class="bd-engine-box-desc"><?= htmlspecialchars(sprintf(t('bd_engine_box_desc'), $post['related_category_name'] ? term($post['related_category_name']) : $engineLabels[$bdEngineKey])) ?></p>
            <?php
            $bdEngineUrl = lang_href('/src/engine/' . $bdEngineKey . '/' . $bdEngineKey . '.php')
                . ($post['related_drawing_id'] ? '?drawing_id=' . (int)$post['related_drawing_id'] : '');
            ?>
            <a class="bd-engine-box-btn"
               href="<?= htmlspecialchars($bdEngineUrl) ?>"
               <?= $post['related_drawing_id'] ? "onclick=\"return openCollectionEditor(event,'" . htmlspecialchars($bdEngineUrl, ENT_QUOTES) . "')\"" : '' ?>>
                <?= htmlspecialchars(t('bd_open_in_studio')) ?> <i class="bi bi-arrow-right"></i>
            </a>
        </div>
        <?php endif; ?>

        <?php if ($post['related_category_name'] && $post['related_category_id']):
            $bdCatName = term($post['related_category_name']);
        ?>
        <div class="bd-cta">
            <p class="bd-cta-title"><?= htmlspecialchars(sprintf(t('bd_cta_category'), $bdCatName)) ?></p>
            <a href="<?= lang_href('/collection/?category=' . (int)$post['related_category_id']) ?>" class="bd-cta-btn"><?= htmlspecialchars(sprintf(t('bd_cta_category_btn'), $bdCatName)) ?> <i class="bi bi-arrow-right"></i></a>
        </div>
        <?php else: ?>
        <div class="bd-cta">
            <p class="bd-cta-title"><?= htmlspecialchars(db_field($post, 'cta_text') ?: t('bd_cta_default')) ?></p>
            <a href="<?= lang_href('/collection/') ?>" class="bd-cta-btn"><?= htmlspecialchars(t('bd_go_collection')) ?> <i class="bi bi-arrow-right"></i></a>
        </div>
        <?php endif; ?>

    </article>

    <?php if ($relatedPosts): ?>
    <section class="bd-related" aria-labelledby="bdRelatedTitle">
        <h2 class="bd-related-title" id="bdRelatedTitle"><?= htmlspecialchars(t('bd_related_title')) ?></h2>
        <div class="bd-related-grid">
            <?php foreach ($relatedPosts as $rp): ?>
            <a class="bd-related-card" href="<?= lang_href('/blog/' . rawurlencode($rp['slug'])) ?>">
                <?php if (!empty($rp['thumbnail_url'])): ?>
                <span class="bd-related-thumb"><img src="<?= htmlspecialchars($rp['thumbnail_url']) ?>" alt="" loading="lazy"></span>
                <?php endif; ?>
                <span class="bd-related-name"><?= htmlspecialchars(db_field($rp, 'title')) ?></span>
            </a>
            <?php endforeach; ?>
        </div>
    </section>
    <?php endif; ?>

    <nav class="bd-pager">
        <div class="bd-pager-grid">
            <?php if ($prev): ?>
            <a class="bd-pager-link bd-pager-prev" href="<?= lang_href('/blog/' . rawurlencode($prev['slug'])) ?>">
                <span class="bd-pager-label"><?= htmlspecialchars(t('bd_pager_prev')) ?></span>
                <span class="bd-pager-title"><?= htmlspecialchars(db_field($prev, 'title')) ?></span>
            </a>
            <?php else: ?><span></span><?php endif; ?>
            <a href="<?= lang_href('/blog/') ?>" class="bd-pager-link bd-pager-list">
                <span class="bd-pager-label"><?= htmlspecialchars(t('bd_back')) ?></span>
                <span class="bd-pager-title"><?= htmlspecialchars(t('bd_pager_all')) ?></span>
            </a>
            <?php if ($next): ?>
            <a class="bd-pager-link bd-pager-next" href="<?= lang_href('/blog/' . rawurlencode($next['slug'])) ?>">
                <span class="bd-pager-label"><?= htmlspecialchars(t('bd_pager_next')) ?></span>
                <span class="bd-pager-title"><?= htmlspecialchars(db_field($next, 'title')) ?></span>
            </a>
            <?php elseif ($nextSeries): ?>
            <a class="bd-pager-link bd-pager-next" href="<?= lang_href('/blog/' . rawurlencode($nextSeries['slug'])) ?>">
                <span class="bd-pager-label"><?= htmlspecialchars(t('bd_next_series')) ?> · <?= htmlspecialchars(db_field($nextSeries, 'series_name')) ?> · <?= htmlspecialchars(sprintf(t('bd_series_episode'), 1)) ?></span>
                <span class="bd-pager-title"><?= htmlspecialchars(db_field($nextSeries, 'title')) ?></span>
            </a>
            <?php else: ?><span></span><?php endif; ?>
        </div>
    </nav>
</div>

<div id="bdToast" class="bd-toast"></div>

<script>
(function () {
    const shareUrl   = <?= json_encode(SITE_URL . lang_href('/blog/' . rawurlencode($post['slug']))) ?>;
    const shareTitle = <?= json_encode(db_field($post, 'title')) ?>;
    const shareImage = <?= json_encode($metaImage) ?>;
    const BD_T = <?= json_encode([
        'linkCopied'     => t('bd_link_copied'),
        'linkCopyFailed' => t('bd_link_copy_failed'),
        'kakaoDesc'      => t('bd_kakao_desc'),
    ], JSON_UNESCAPED_UNICODE | JSON_HEX_TAG | JSON_HEX_AMP | JSON_HEX_APOS | JSON_HEX_QUOT) ?>;

    function showToast(msg) {
        const t = document.getElementById('bdToast');
        t.textContent = msg;
        t.classList.add('visible');
        setTimeout(() => t.classList.remove('visible'), 2400);
    }

    // 구형 브라우저·Clipboard API 권한 차단 등으로 navigator.clipboard가 실패하는 경우를 대비한
    // execCommand 폴백 — textarea에 담아 선택 후 복사하는 구식 방식이지만 대부분 환경에서 동작한다.
    function legacyCopy(text) {
        const ta = document.createElement('textarea');
        ta.value = text;
        ta.style.position = 'fixed';
        ta.style.opacity = '0';
        document.body.appendChild(ta);
        ta.focus();
        ta.select();
        let ok = false;
        try { ok = document.execCommand('copy'); } catch (e) { ok = false; }
        document.body.removeChild(ta);
        return ok;
    }

    async function copyShareUrl() {
        try {
            if (navigator.clipboard?.writeText) {
                await navigator.clipboard.writeText(shareUrl);
                showToast(BD_T.linkCopied);
                return;
            }
        } catch (e) { /* 아래 폴백으로 이어감 */ }
        showToast(legacyCopy(shareUrl) ? BD_T.linkCopied : BD_T.linkCopyFailed);
    }

    document.getElementById('btnShare').addEventListener('click', async () => {
        if (navigator.share) {
            try { await navigator.share({ title: shareTitle, text: shareTitle, url: shareUrl }); }
            catch (e) { /* 사용자가 공유 취소한 경우 등 — 무시 */ }
            return;
        }
        await copyShareUrl();
    });

    document.getElementById('btnShareX').href =
        'https://twitter.com/intent/tweet?url=' + encodeURIComponent(shareUrl) + '&text=' + encodeURIComponent(shareTitle);
    document.getElementById('btnShareThreads').href =
        'https://www.threads.net/intent/post?text=' + encodeURIComponent(shareTitle + ' ' + shareUrl);

    document.getElementById('btnShareKakao').addEventListener('click', async () => {
        if (!window.Kakao?.isInitialized?.()) {
            await copyShareUrl();
            return;
        }
        Kakao.Share.sendDefault({
            objectType: 'feed',
            content: {
                title: shareTitle,
                description: BD_T.kakaoDesc,
                imageUrl: shareImage,
                link: { mobileWebUrl: shareUrl, webUrl: shareUrl },
            },
        });
    });
    document.getElementById('btnShareFb').addEventListener('click', () => {
        window.open('https://www.facebook.com/sharer/sharer.php?u=' + encodeURIComponent(shareUrl), '_blank', 'noopener,width=600,height=500');
    });
})();
</script>

<script src="/src/js/collection-share.js?v=<?= md5_file(__DIR__ . '/../js/collection-share.js') ?>"></script>

<?php include __DIR__ . '/../components/footer.php'; ?>
<?php include __DIR__ . '/../components/contact_modal.php'; ?>
</body>
</html>
