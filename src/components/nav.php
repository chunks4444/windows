<?php
require_once __DIR__ . '/../lib/logger.php';
require_once __DIR__ . '/../lib/meta.php';
require_once __DIR__ . '/../lib/db.php';
require_once __DIR__ . '/../lib/jwt.php';
require_once __DIR__ . '/../lib/i18n.php';

// 로그인/어드민 메뉴는 크롤러가 비로그인 상태에서도 마크업을 그대로 볼 수 없도록
// 서버사이드에서 조건부 렌더링한다 (기존엔 CSS display:none으로만 숨겨 소스에는 항상 노출됨).
$navAuthPayload = jwt_from_request();
$navIsLoggedIn  = (bool) $navAuthPayload;
$navIsAdmin     = $navIsLoggedIn && ($navAuthPayload['role'] ?? null) === 's';

// 상단 네비게이션 공통 컴포넌트
// 포함하는 페이지에서 Bootstrap CSS/JS가 없으면 자동으로 로드합니다.
if (!defined('BOOTSTRAP_LOADED')) {
    define('BOOTSTRAP_LOADED', true);
    echo '<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">';
}
echo '<link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">';
?>
<script>
// .js 파일 안의 문구 번역용. 한글 원문을 키로 찾고, 사전에 없으면 원문을 그대로 돌려준다.
// %s/%d는 인자로 순서대로 치환 — _t('"%s" 보드에 저장됐습니다.', name)
window.PMOK_LANG = <?= json_encode(current_lang()) ?>;
window.PMOK_T = <?= is_en()
    ? json_encode(require __DIR__ . '/../lib/i18n/js.php', JSON_UNESCAPED_UNICODE | JSON_HEX_TAG | JSON_HEX_AMP | JSON_HEX_APOS | JSON_HEX_QUOT)
    : '{}' ?>;
window._t = function (s) {
    var out = (window.PMOK_T && window.PMOK_T[s]) || s;
    for (var i = 1; i < arguments.length; i++) out = out.replace(/%[sd]/, arguments[i]);
    return out;
};
// PHP의 lang_href()와 같은 일을 JS에서 한다. JS가 만들어 붙이는 내부 링크(엔진 에디터 주소 등)에
// en 모드에서 /en/ 접두사를 붙여, 영문 페이지에서 넘어간 화면이 한글로 떨어지지 않게 한다.
window._lh = function (path) {
    if (window.PMOK_LANG !== 'en') return path;
    if (typeof path !== 'string' || path.charAt(0) !== '/') return path;
    if (path === '/en' || path.indexOf('/en/') === 0) return path;
    return '/en' + path;
};
</script>
<?php css_tag('/src/css/tokens.css'); ?>
<?php css_tag('/src/css/common.css'); ?>
<?php css_tag('/src/css/nav.css'); ?>
<?php include __DIR__ . '/topbar_notice.php'; ?>

<?php
// 현재 페이지 파일명으로 active 항목 판별
$currentFile = basename($_SERVER['PHP_SELF']);
$isSquare     = (stripos($_SERVER['PHP_SELF'], '/square/') !== false);
$isCross      = (stripos($_SERVER['PHP_SELF'], '/cross/') !== false);
$isClassic    = (stripos($_SERVER['PHP_SELF'], '/classic/') !== false);
$isDiamond  = (!$isSquare && !$isCross && !$isClassic && stripos($currentFile, 'diamond') !== false);
$isTriangle  = (stripos($currentFile, 'triangle') !== false);
$isHexagon   = (stripos($_SERVER['PHP_SELF'], '/hexagon/') !== false);
$isMondrian  = (stripos($_SERVER['PHP_SELF'], '/mondrian/') !== false);
$isIndex      = ($currentFile === 'index.php' || $_SERVER['PHP_SELF'] === '/');
$isLibrary    = (strpos($_SERVER['PHP_SELF'], '/collection/') !== false);
$isWork       = (strpos($_SERVER['PHP_SELF'], '/portfolio/') !== false);
$isBlog       = (strpos($_SERVER['PHP_SELF'], '/blog/') !== false);
$isGuide      = (strpos($_SERVER['PHP_SELF'], '/guide/') !== false);
$isCompany    = (strpos($_SERVER['PHP_SELF'], '/company/') !== false);
$isNotice     = (strpos($_SERVER['PHP_SELF'], '/company/notice/') !== false);
$isAdminPage  = (strpos($_SERVER['PHP_SELF'], '/src/admin/') !== false);

// Studio 드롭다운: 메인페이지 카드와 동일한 제목/순서를 쓰도록 DB에서 가져온다
try {
    $navStudioCards = db()->query('SELECT engine_key, title FROM studio_cards WHERE is_active=1 ORDER BY sort_order, id')->fetchAll();
} catch (Exception $e) {
    $navStudioCards = [];
}
try {
    $navBlogNewStmt = db()->prepare('SELECT 1 FROM blog_posts WHERE is_active=1 AND created_at >= ? LIMIT 1');
    $navBlogNewStmt->execute([date('Y-m-d H:i:s', time() - 14 * 86400)]);
    $navBlogHasNew = (bool)$navBlogNewStmt->fetchColumn();
} catch (Exception $e) {
    $navBlogHasNew = false;
}
$navStudioDefaults = [
    ['engine_key' => 'classic',  'title' => 'Classic Lattice'],
    ['engine_key' => 'square',   'title' => 'Square Lattice'],
    ['engine_key' => 'cross',    'title' => 'Cross Lattice'],
    ['engine_key' => 'triangle', 'title' => 'Triangle Lattice'],
    ['engine_key' => 'diamond',  'title' => 'Diamond Lattice'],
    ['engine_key' => 'hexagon',  'title' => 'Hexagon Lattice'],
    ['engine_key' => 'mondrian', 'title' => 'Mondrian'],
];
$navStudioItems = !empty($navStudioCards) ? $navStudioCards : $navStudioDefaults;
$navStudioActive = [
    'classic'  => $isClassic,
    'square'   => $isSquare,
    'cross'    => $isCross,
    'diamond'  => $isDiamond,
    'triangle' => $isTriangle,
    'hexagon'  => $isHexagon,
    'mondrian' => $isMondrian,
];
// 패턴별 아이콘 색 — AURO 560/930 팔레트 (메인 index.php의 $eiColors와 같은 값)
$navStudioColors = ['classic'=>'#d46d28', 'square'=>'#A21CAF', 'cross'=>'#228b80', 'triangle'=>'#D61973', 'diamond'=>'#2d80a6', 'hexagon'=>'#860e10', 'mondrian'=>'#115296'];
$navStudioIcons = [
    'classic' => '<svg width="27" height="27" viewBox="0 0 680 680" xmlns="http://www.w3.org/2000/svg">
            <rect fill="currentColor" x="148" y="204" width="384" height="46" rx="23"/>
            <rect fill="currentColor" x="148" y="430" width="384" height="46" rx="23"/>
            <rect fill="currentColor" x="148" y="148" width="46" height="384" rx="23"/>
            <rect fill="currentColor" x="294" y="148" width="46" height="384" rx="23"/>
            <rect fill="currentColor" x="486" y="148" width="46" height="384" rx="23"/>
        </svg>',
    'square' => '<svg width="27" height="27" viewBox="0 0 680 680" xmlns="http://www.w3.org/2000/svg">
            <rect fill="currentColor" x="148" y="204" width="384" height="46" rx="23"/>
            <rect fill="currentColor" x="148" y="430" width="384" height="46" rx="23"/>
            <rect fill="currentColor" x="204" y="148" width="46" height="384" rx="23"/>
            <rect fill="currentColor" x="430" y="148" width="46" height="384" rx="23"/>
        </svg>',
    'cross' => '<svg width="27" height="27" viewBox="0 0 680 680" xmlns="http://www.w3.org/2000/svg">
            <g transform="rotate(45 340 340)">
                <rect fill="currentColor" x="148" y="204" width="384" height="46" rx="23"/>
                <rect fill="currentColor" x="148" y="430" width="384" height="46" rx="23"/>
                <rect fill="currentColor" x="204" y="148" width="46" height="384" rx="23"/>
                <rect fill="currentColor" x="430" y="148" width="46" height="384" rx="23"/>
            </g>
        </svg>',
    'diamond' => '<svg width="27" height="27" viewBox="0 0 680 680" xmlns="http://www.w3.org/2000/svg">
            <rect fill="currentColor" x="317" y="148" width="46" height="384" rx="23"/>
            <rect fill="currentColor" x="148" y="317" width="384" height="46" rx="23"/>
            <g transform="rotate(45 340 340)"><rect fill="currentColor" x="317" y="148" width="46" height="384" rx="23"/></g>
            <g transform="rotate(135 340 340)"><rect fill="currentColor" x="317" y="148" width="46" height="384" rx="23"/></g>
        </svg>',
    'triangle' => '<svg width="27" height="27" viewBox="0 0 680 680" xmlns="http://www.w3.org/2000/svg">
            <rect fill="currentColor" x="317" y="148" width="46" height="384" rx="23"/>
            <g transform="rotate(60 340 340)"><rect fill="currentColor" x="317" y="148" width="46" height="384" rx="23"/></g>
            <g transform="rotate(120 340 340)"><rect fill="currentColor" x="317" y="148" width="46" height="384" rx="23"/></g>
        </svg>',
    'hexagon' => '<svg width="27" height="27" viewBox="0 0 680 680" fill="none" xmlns="http://www.w3.org/2000/svg">
            <polyline points="174,244 340,148 506,244" stroke="currentColor" stroke-width="32" stroke-linejoin="round" stroke-linecap="round"/>
            <line x1="174" y1="244" x2="174" y2="436" stroke="currentColor" stroke-width="32" stroke-linecap="round"/>
            <line x1="506" y1="244" x2="506" y2="436" stroke="currentColor" stroke-width="32" stroke-linecap="round"/>
            <line x1="174" y1="436" x2="340" y2="532" stroke="currentColor" stroke-width="32" stroke-linecap="round"/>
            <line x1="506" y1="436" x2="340" y2="532" stroke="currentColor" stroke-width="32" stroke-linecap="round"/>
        </svg>',
    'mondrian' => '<svg width="27" height="27" viewBox="0 0 680 680" xmlns="http://www.w3.org/2000/svg">
            <rect fill="currentColor" x="148" y="148" width="384" height="46" rx="23"/>
            <rect fill="currentColor" x="148" y="486" width="384" height="46" rx="23"/>
            <rect fill="currentColor" x="148" y="148" width="46" height="384" rx="23"/>
            <rect fill="currentColor" x="486" y="148" width="46" height="384" rx="23"/>
            <rect fill="currentColor" x="308" y="148" width="46" height="384" rx="23"/>
            <rect fill="currentColor" x="148" y="340" width="384" height="46" rx="23"/>
        </svg>',
];
?>
<nav class="pm-navbar navbar navbar-expand-xl fixed-top px-4 py-3">
    <a href="<?= lang_href('/') ?>" class="navbar-brand d-flex align-items-center">
        <img src="/src/assets/logo.svg"
             alt="<?= is_en() ? 'Workgroup Pyeongmok' : '워크그룹 평목' ?>" class="pm-nav-logo">
        <span class="pm-nav-tagline"> </span>
    </a>
    <button class="navbar-toggler border-0" id="pmNavToggler" type="button" aria-expanded="false" aria-label="<?= htmlspecialchars(t('nav_menu_open')) ?>">
        <span class="navbar-toggler-icon"></span>
    </button>
    <?php if (!empty($_engine_nav)): ?>
    <div class="pm-nav-prompt-wrap">
        <div>
            <div class="pm-nav-prompt-box" id="navPromptBox">
                <i class="bi bi-stars pm-nav-prompt-icon"></i>
                <input type="text" id="navPromptInput" class="pm-nav-prompt-input"
                       placeholder="<?= htmlspecialchars(t('nav_engine_prompt_ph')) ?>" autocomplete="off">
                <button id="navPromptSend" class="pm-nav-prompt-btn">
                    <i class="bi bi-send-fill"></i>
                </button>
            </div>
            <div id="navPromptReply" class="pm-nav-prompt-reply" style="display:none;"></div>
        </div>
    </div>
    <?php endif; ?>
    <div class="collapse navbar-collapse justify-content-end" id="pmNavMenu">
        <ul class="navbar-nav gap-3">
            <li class="nav-item dropdown">
                <a href="#" class="nav-link pm-nav-dropdown-toggle" data-bs-toggle="dropdown" aria-expanded="false"><?= htmlspecialchars(t('nav_studio')) ?> <i class="bi bi-chevron-down pm-nav-caret"></i></a>
                <ul class="dropdown-menu">
                    <?php foreach ($navStudioItems as $navItem):
                        $navKey = $navItem['engine_key'];
                    ?>
                    <li><a class="dropdown-item <?= ($navStudioActive[$navKey] ?? false) ? 'active' : '' ?> d-flex align-items-center gap-2"
                           href="<?= lang_href("/src/engine/" . $navKey . "/" . $navKey . ".php") ?>">
                        <span class="nav-eng-ic" style="--ei: <?= $navStudioColors[$navKey] ?? '#6c422b' ?>"><?= $navStudioIcons[$navKey] ?? '' ?></span>
                        <?= htmlspecialchars(term($navItem['title'])) ?>
                    </a></li>
                    <?php endforeach; ?>
                    <li><hr class="dropdown-divider"></li>
                    <li><a class="dropdown-item d-flex align-items-center gap-2" href="<?= lang_href('/mypage/dashboard') ?>">
                        <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.2" stroke-linecap="round" stroke-linejoin="round" xmlns="http://www.w3.org/2000/svg">
                            <rect x="3" y="3" width="8" height="8" rx="1.5"/>
                            <rect x="13" y="3" width="8" height="8" rx="1.5"/>
                            <rect x="3" y="13" width="8" height="8" rx="1.5"/>
                            <rect x="13" y="13" width="8" height="8" rx="1.5"/>
                        </svg>
                        <?= htmlspecialchars(t('nav_drawing_manage')) ?>
                    </a></li>
                </ul>
            </li>
            <li class="nav-item">
                <a href="<?= lang_href('/collection/') ?>" class="nav-link <?= $isLibrary ? 'active' : '' ?>"><?= htmlspecialchars(t('nav_collection')) ?></a>
            </li>
            <li class="nav-item"><a href="<?= lang_href('/portfolio/') ?>" class="nav-link <?= $isWork ? 'active' : '' ?>"><?= htmlspecialchars(t('nav_portfolio')) ?></a></li>
            <li class="nav-item dropdown">
                <a href="<?= lang_href('/guide/') ?>" class="nav-link pm-nav-dropdown-toggle <?= $isGuide ? 'active' : '' ?>" data-bs-toggle="dropdown" aria-expanded="false"><?= htmlspecialchars(t('nav_guide')) ?> <i class="bi bi-chevron-down pm-nav-caret"></i></a>
                <ul class="dropdown-menu">
                    <li><a class="dropdown-item" href="<?= lang_href('/guide/') ?>"><i class="bi bi-book me-2"></i><?= htmlspecialchars(t('nav_guide_home')) ?></a></li>
                    <li><hr class="dropdown-divider"></li>
                    <li><a class="dropdown-item" href="<?= lang_href('/guide/intro') ?>"><i class="bi bi-info-circle me-2"></i><?= htmlspecialchars(t('nav_guide_intro')) ?></a></li>
                    <li><a class="dropdown-item" href="<?= lang_href('/guide/studio-classic') ?>"><i class="bi bi-pencil-square me-2"></i><?= htmlspecialchars(t('nav_guide_studio_usage')) ?></a></li>
                    <li><a class="dropdown-item" href="<?= lang_href('/guide/finish') ?>"><i class="bi bi-palette me-2"></i><?= htmlspecialchars(t('nav_guide_finish')) ?></a></li>
                    <li><a class="dropdown-item" href="<?= lang_href('/guide/drawing') ?>"><i class="bi bi-folder2-open me-2"></i><?= htmlspecialchars(t('nav_drawing_manage')) ?></a></li>
                    <li><a class="dropdown-item" href="<?= lang_href('/guide/render') ?>"><i class="bi bi-stars me-2"></i><?= htmlspecialchars(t('nav_guide_render')) ?></a></li>
                    <li><a class="dropdown-item" href="<?= lang_href('/guide/collection') ?>"><i class="bi bi-collection-fill me-2"></i><?= htmlspecialchars(t('nav_collection')) ?></a></li>
                    <li><a class="dropdown-item" href="<?= lang_href('/guide/account') ?>"><i class="bi bi-person-gear me-2"></i><?= htmlspecialchars(t('nav_guide_account')) ?></a></li>
                    <li><a class="dropdown-item" href="<?= lang_href('/guide/order') ?>"><i class="bi bi-cart-check me-2"></i><?= htmlspecialchars(t('nav_guide_order')) ?></a></li>
                    <li><a class="dropdown-item" href="<?= lang_href('/guide/delivery') ?>"><i class="bi bi-truck me-2"></i><?= htmlspecialchars(t('nav_guide_delivery')) ?></a></li>
                    <li><hr class="dropdown-divider"></li>
                    <li><a class="dropdown-item" href="<?= lang_href('/guide/faq') ?>"><i class="bi bi-question-circle me-2"></i><?= htmlspecialchars(t('nav_guide_faq')) ?></a></li>
                </ul>
            </li>
            <li class="nav-item">
                <a href="<?= lang_href('/blog/') ?>" class="nav-link <?= $isBlog ? 'active' : '' ?>"><?= htmlspecialchars(t('nav_blog')) ?><?php if ($navBlogHasNew): ?><span class="pm-new-dot" role="img" aria-label="<?= htmlspecialchars(t('blog_new')) ?>"></span><?php endif; ?></a>
            </li>
            <li class="nav-item dropdown">
                <a href="<?= lang_href('/company/') ?>" class="nav-link pm-nav-dropdown-toggle <?= $isCompany ? 'active' : '' ?>" data-bs-toggle="dropdown" aria-expanded="false"><?= htmlspecialchars(t('nav_company')) ?> <i class="bi bi-chevron-down pm-nav-caret"></i></a>
                <ul class="dropdown-menu">
                    <li><a class="dropdown-item" href="<?= lang_href('/company/') ?>"><i class="bi bi-info-circle me-2"></i><?= htmlspecialchars(t('nav_company_intro')) ?></a></li>
                    <li><a class="dropdown-item" href="<?= lang_href('/company/#studio') ?>"><i class="bi bi-pencil-square me-2"></i><?= htmlspecialchars(t('nav_company_studio')) ?></a></li>
                    <li><a class="dropdown-item" href="<?= lang_href('/company/#contact') ?>"><i class="bi bi-envelope me-2"></i><?= htmlspecialchars(t('nav_company_contact')) ?></a></li>
                    <li><a class="dropdown-item" href="<?= lang_href('/company/notice/') ?>"><i class="bi bi-megaphone me-2"></i><?= htmlspecialchars(t('notice_title')) ?></a></li>
                </ul>
            </li>
            <li class="nav-item">
                <a href="<?= htmlspecialchars(lang_switch_url(is_en() ? 'ko' : 'en')) ?>" class="nav-link pm-nav-lang" title="<?= htmlspecialchars(t('nav_lang_switch')) ?>" aria-label="<?= htmlspecialchars(t('nav_lang_switch')) ?>"><i class="bi bi-globe2"></i></a>
            </li>
            <?php if (!$navIsLoggedIn): ?>
            <!-- 비로그인 -->
            <li class="nav-item" id="navLoginBtn">
                <a href="#" class="nav-link" data-bs-toggle="modal" data-bs-target="#authModal"><?= htmlspecialchars(t('nav_login')) ?></a>
            </li>
            <?php else: ?>
            <!-- 로그인 후 -->
            <li class="nav-item dropdown" id="navUserMenu">
                <a href="#" class="nav-link pm-nav-dropdown-toggle" data-bs-toggle="dropdown" aria-expanded="false">
                    <i class="bi bi-person-circle"></i> <i class="bi bi-chevron-down pm-nav-caret"></i>
                </a>
                <ul class="dropdown-menu dropdown-menu-end">
                    <li><span class="dropdown-item-text" style="font-size:12px;font-weight:600;color:var(--text);padding:10px 18px 2px;display:flex;align-items:center;gap:6px;"><i class="bi bi-person-circle" style="font-size:16px;"></i><span id="navUserEmail"></span></span></li>
                    <li><span class="dropdown-item-text" style="font-size:11px;color:var(--text-muted);padding:2px 18px 6px;"><?= htmlspecialchars(t('nav_last_login')) ?> <span id="navLastLogin" style="color:var(--text-muted);font-weight:600;">—</span></span></li>
                    <li><hr class="dropdown-divider"></li>
                    <li><a class="dropdown-item" href="<?= lang_href('/mypage/profile') ?>"><i class="bi bi-person me-1"></i><?= htmlspecialchars(t('nav_profile')) ?></a></li>
                    <li><a class="dropdown-item" href="<?= lang_href('/mypage/company') ?>"><i class="bi bi-building me-1"></i><?= htmlspecialchars(t('nav_company_info')) ?></a></li>
                    <li><a class="dropdown-item" href="<?= lang_href('/mypage/dashboard') ?>"><i class="bi bi-grid me-1"></i><?= htmlspecialchars(t('nav_drawing_manage')) ?></a></li>
                    <li><a class="dropdown-item" href="<?= lang_href('/mypage/dashboard#orders') ?>"><i class="bi bi-receipt me-1"></i><?= htmlspecialchars(t('nav_orders')) ?></a></li>
                    <li id="navBoardSection" style="display:none;">
                        <hr class="dropdown-divider">
                        <span class="dropdown-header" style="font-size:10px;letter-spacing:.06em;color:var(--text-muted);padding:4px 16px 2px;"><?= htmlspecialchars(t('nav_my_boards')) ?></span>
                    </li>
                    <div id="navBoardList"></div>
                    <li><hr class="dropdown-divider"></li>
                    <li><a class="dropdown-item" href="#" onclick="authLogout();return false;"><i class="bi bi-box-arrow-right me-1"></i><?= htmlspecialchars(t('nav_logout')) ?></a></li>
                    <?php if ($navIsAdmin): ?>
                    <li><hr class="dropdown-divider"></li>
                    <li><a class="dropdown-item" href="/src/admin/"><i class="bi bi-speedometer2 me-1"></i><?= htmlspecialchars(t('nav_admin')) ?></a></li>
                    <?php endif; ?>
                </ul>
            </li>
            <?php endif; ?>
        </ul>
    </div>
</nav>

<!-- ── 오른쪽 슬라이드 드로어 네비게이션 ──────────────── -->
<div class="pm-nav-drawer-backdrop" id="pmNavDrawerBackdrop"></div>
<div class="pm-nav-drawer" id="pmNavDrawer" aria-hidden="true">
    <div class="pm-dw-head">
        <a href="<?= lang_href('/') ?>" class="navbar-brand d-flex align-items-center">
            <img src="/src/assets/logo.svg"
                 alt="<?= is_en() ? 'Workgroup Pyeongmok' : '워크그룹 평목' ?>" class="pm-nav-logo">
        </a>
        <button class="pm-dw-close" id="pmNavDrawerClose" aria-label="<?= htmlspecialchars(t('nav_drawer_close')) ?>">
            <i class="bi bi-x-lg"></i>
        </button>
    </div>
    <div class="pm-dw-body">

        <!-- 스튜디오 (기본 열림) -->
        <div class="pm-dw-acc open">
            <button class="pm-dw-acc-hd"><span><i class="bi bi-pencil-square pm-dw-acc-icon"></i><?= htmlspecialchars(t('nav_studio')) ?></span><i class="bi bi-chevron-down"></i></button>
            <div class="pm-dw-acc-bd">
                <?php foreach ($navStudioItems as $navItem):
                    $navKey = $navItem['engine_key']; ?>
                <a class="pm-dw-link <?= ($navStudioActive[$navKey] ?? false) ? 'active' : '' ?>"
                   href="<?= lang_href("/src/engine/" . $navKey . "/" . $navKey . ".php") ?>">
                    <span class="nav-eng-ic" style="--ei: <?= $navStudioColors[$navKey] ?? '#6c422b' ?>"><?= $navStudioIcons[$navKey] ?? '' ?></span>
                    <span><?= htmlspecialchars(term($navItem['title'])) ?></span>
                </a>
                <?php endforeach; ?>
                <a class="pm-dw-link" href="<?= lang_href('/mypage/dashboard') ?>">
                    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><rect x="3" y="3" width="8" height="8" rx="1.5"/><rect x="13" y="3" width="8" height="8" rx="1.5"/><rect x="3" y="13" width="8" height="8" rx="1.5"/><rect x="13" y="13" width="8" height="8" rx="1.5"/></svg>
                    <span><?= htmlspecialchars(t('nav_drawing_manage')) ?></span>
                </a>
            </div>
        </div>

        <a class="pm-dw-link-top <?= $isLibrary ? 'active' : '' ?>" href="<?= lang_href('/collection/') ?>"><i class="bi bi-collection pm-dw-acc-icon"></i><?= htmlspecialchars(t('nav_collection')) ?></a>
        <a class="pm-dw-link-top <?= $isWork ? 'active' : '' ?>" href="<?= lang_href('/portfolio/') ?>"><i class="bi bi-images pm-dw-acc-icon"></i><?= htmlspecialchars(t('nav_portfolio')) ?></a>

        <!-- 가이드 -->
        <div class="pm-dw-acc">
            <button class="pm-dw-acc-hd"><span><i class="bi bi-book pm-dw-acc-icon"></i><?= htmlspecialchars(t('nav_guide')) ?></span><i class="bi bi-chevron-down"></i></button>
            <div class="pm-dw-acc-bd">
                <a class="pm-dw-link" href="<?= lang_href('/guide/') ?>"><i class="bi bi-book"></i><span><?= htmlspecialchars(t('nav_guide_home')) ?></span></a>
                <a class="pm-dw-link" href="<?= lang_href('/guide/intro') ?>"><i class="bi bi-info-circle"></i><span><?= htmlspecialchars(t('nav_guide_intro')) ?></span></a>
                <a class="pm-dw-link" href="<?= lang_href('/guide/studio-classic') ?>"><i class="bi bi-pencil-square"></i><span><?= htmlspecialchars(t('nav_guide_studio_usage')) ?></span></a>
                <a class="pm-dw-link" href="<?= lang_href('/guide/finish') ?>"><i class="bi bi-palette"></i><span><?= htmlspecialchars(t('nav_guide_finish')) ?></span></a>
                <a class="pm-dw-link" href="<?= lang_href('/guide/drawing') ?>"><i class="bi bi-folder2-open"></i><span><?= htmlspecialchars(t('nav_drawing_manage')) ?></span></a>
                <a class="pm-dw-link" href="<?= lang_href('/guide/render') ?>"><i class="bi bi-stars"></i><span><?= htmlspecialchars(t('nav_guide_render')) ?></span></a>
                <a class="pm-dw-link" href="<?= lang_href('/guide/faq') ?>"><i class="bi bi-question-circle"></i><span><?= htmlspecialchars(t('nav_guide_faq')) ?></span></a>
            </div>
        </div>

        <a class="pm-dw-link-top <?= $isBlog ? 'active' : '' ?>" href="<?= lang_href('/blog/') ?>"><i class="bi bi-journal-text pm-dw-acc-icon"></i><?= htmlspecialchars(t('nav_blog')) ?><?php if ($navBlogHasNew): ?><span class="pm-new-dot" role="img" aria-label="<?= htmlspecialchars(t('blog_new')) ?>"></span><?php endif; ?></a>

        <div class="pm-dw-acc<?= $isCompany ? ' open' : '' ?>">
            <button class="pm-dw-acc-hd"><span><i class="bi bi-building pm-dw-acc-icon"></i><?= htmlspecialchars(t('nav_company')) ?></span><i class="bi bi-chevron-down"></i></button>
            <div class="pm-dw-acc-bd">
                <a class="pm-dw-link" href="<?= lang_href('/company/') ?>"><i class="bi bi-info-circle"></i><span><?= htmlspecialchars(t('nav_company_intro')) ?></span></a>
                <a class="pm-dw-link" href="<?= lang_href('/company/#studio') ?>"><i class="bi bi-pencil-square"></i><span><?= htmlspecialchars(t('nav_company_studio')) ?></span></a>
                <a class="pm-dw-link" href="<?= lang_href('/company/#contact') ?>"><i class="bi bi-envelope"></i><span><?= htmlspecialchars(t('nav_company_contact')) ?></span></a>
                <a class="pm-dw-link" href="<?= lang_href('/company/notice/') ?>"><i class="bi bi-megaphone"></i><span><?= htmlspecialchars(t('notice_title')) ?></span></a>
            </div>
        </div>

        <a class="pm-dw-link-top <?= $isNotice ? 'active' : '' ?>" href="<?= lang_href('/company/notice/') ?>"><i class="bi bi-megaphone pm-dw-acc-icon"></i><?= htmlspecialchars(t('notice_title')) ?></a>

        <a class="pm-dw-link-top" href="<?= htmlspecialchars(lang_switch_url(is_en() ? 'ko' : 'en')) ?>"><i class="bi bi-translate pm-dw-acc-icon"></i><?= htmlspecialchars(t('nav_lang_switch')) ?></a>

        <div class="pm-dw-divider"></div>

        <!-- 인증 -->
        <?php if (!$navIsLoggedIn): ?>
        <a class="pm-dw-link-top" id="drawerLoginBtn" href="#"
           data-bs-toggle="modal" data-bs-target="#authModal">
            <i class="bi bi-person pm-dw-acc-icon"></i><span><?= htmlspecialchars(t('nav_login')) ?></span>
        </a>
        <?php else: ?>
        <div id="drawerUserMenu">
            <div class="pm-dw-user-row">
                <i class="bi bi-person-circle"></i>
                <span id="drawerUserEmail" class="pm-dw-user-email"></span>
            </div>
            <a class="pm-dw-link" href="<?= lang_href('/mypage/profile') ?>"><i class="bi bi-person"></i><span><?= htmlspecialchars(t('nav_profile')) ?></span></a>
            <a class="pm-dw-link" href="<?= lang_href('/mypage/dashboard') ?>"><i class="bi bi-grid"></i><span><?= htmlspecialchars(t('nav_drawing_manage')) ?></span></a>
            <a class="pm-dw-link" href="<?= lang_href('/mypage/dashboard#orders') ?>"><i class="bi bi-receipt"></i><span><?= htmlspecialchars(t('nav_orders')) ?></span></a>
            <div id="drawerBoardSection" style="display:none;">
                <div class="pm-dw-board-label"><?= htmlspecialchars(t('nav_my_boards')) ?></div>
                <div id="drawerBoardList"></div>
            </div>
            <a class="pm-dw-link" href="#" onclick="authLogout();return false;"><i class="bi bi-box-arrow-right"></i><span><?= htmlspecialchars(t('nav_logout')) ?></span></a>
            <?php if ($navIsAdmin && !$isAdminPage): ?>
            <a class="pm-dw-link" href="/src/admin/" id="drawerAdminLink"><i class="bi bi-speedometer2"></i><span><?= htmlspecialchars(t('nav_admin')) ?></span></a>
            <?php endif; ?>
        </div>
        <?php endif; ?>

        <?php if ($navIsAdmin && $isAdminPage):
            $navAdminSections = require __DIR__ . '/../lib/admin_sidenav_data.php';
            $navAdminCurrent  = basename($_SERVER['PHP_SELF']);
        ?>
        <div class="pm-dw-divider"></div>
        <a class="pm-dw-link-top" href="/src/admin/"><i class="bi bi-speedometer2 pm-dw-acc-icon"></i>어드민 홈</a>
        <?php foreach ($navAdminSections as $navAdmSec):
            $navAdmSecActive = false;
            foreach ($navAdmSec['items'] as $navAdmIt) {
                if ($navAdmIt[0] === $navAdminCurrent) { $navAdmSecActive = true; break; }
            }
        ?>
        <div class="pm-dw-acc<?= $navAdmSecActive ? ' open' : '' ?>">
            <button class="pm-dw-acc-hd"><span><i class="bi bi-folder2 pm-dw-acc-icon"></i><?= htmlspecialchars($navAdmSec['title']) ?></span><i class="bi bi-chevron-down"></i></button>
            <div class="pm-dw-acc-bd">
                <?php foreach ($navAdmSec['items'] as $navAdmIt): ?>
                <a class="pm-dw-link<?= $navAdmIt[0] === $navAdminCurrent ? ' active' : '' ?>" href="/src/admin/<?= $navAdmIt[0] ?>">
                    <i class="bi <?= $navAdmIt[1] ?>"></i><span><?= htmlspecialchars($navAdmIt[2]) ?></span>
                </a>
                <?php endforeach; ?>
            </div>
        </div>
        <?php endforeach; ?>
        <?php endif; ?>

    </div>
</div>
<script>
(function () {
    var toggler  = document.getElementById('pmNavToggler');
    var drawer   = document.getElementById('pmNavDrawer');
    var backdrop = document.getElementById('pmNavDrawerBackdrop');
    var closeBtn = document.getElementById('pmNavDrawerClose');

    function openDrawer() {
        drawer.classList.add('open');
        backdrop.classList.add('open');
        drawer.setAttribute('aria-hidden', 'false');
        document.body.style.overflow = 'hidden';
    }
    function closeDrawer() {
        drawer.classList.remove('open');
        backdrop.classList.remove('open');
        drawer.setAttribute('aria-hidden', 'true');
        document.body.style.overflow = '';
    }

    if (toggler)  toggler.addEventListener('click', openDrawer);
    if (closeBtn) closeBtn.addEventListener('click', closeDrawer);
    if (backdrop) backdrop.addEventListener('click', closeDrawer);
    document.addEventListener('keydown', function (e) { if (e.key === 'Escape') closeDrawer(); });

    // 아코디언 토글
    drawer.querySelectorAll('.pm-dw-acc-hd').forEach(function (btn) {
        btn.addEventListener('click', function () {
            this.closest('.pm-dw-acc').classList.toggle('open');
        });
    });

    // 링크 클릭 시 닫기 (모달 트리거·인페이지 앵커 제외)
    drawer.querySelectorAll('a.pm-dw-link, a.pm-dw-link-top').forEach(function (a) {
        a.addEventListener('click', function () {
            if (this.getAttribute('data-bs-toggle') === 'modal') { closeDrawer(); return; }
            if ((this.getAttribute('href') || '').startsWith('#')) return;
            closeDrawer();
        });
    });
})();
</script>

<?php if (!defined('BOOTSTRAP_JS_LOADED')): define('BOOTSTRAP_JS_LOADED', true); ?>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js" defer></script>
<script src="/src/js/visitor-log.js" defer></script>
<script defer>
// 상단 메뉴는 클릭 대신 마우스 오버로도 서브메뉴가 열리게 (PC 전용 — 모바일은 왼쪽 드로어 사용)
document.addEventListener('DOMContentLoaded', function () {
    document.querySelectorAll('.pm-navbar .nav-item.dropdown').forEach(function (item) {
        const toggle = item.querySelector('[data-bs-toggle="dropdown"]');
        if (!toggle || !window.bootstrap) return;
        const dropdown = bootstrap.Dropdown.getOrCreateInstance(toggle);
        let hideTimer = null;
        item.addEventListener('mouseenter', function () {
            clearTimeout(hideTimer);
            dropdown.show();
            // Bootstrap Dropdown.show()가 토글에 focus()를 호출해서 마우스 오버만 해도
            // 브라우저 기본 포커스 테두리가 보임 — 호버로 열 때는 바로 blur해서 없앤다.
            toggle.blur();
        });
        item.addEventListener('mouseleave', function () {
            hideTimer = setTimeout(function () { dropdown.hide(); }, 150);
        });
    });
});
</script>
<?php endif; ?>
<?php include __DIR__ . '/auth_modal.php'; ?>
