const TYPE_CONFIG = {
    'classic': {
        label: 'Classic Lattice',
        editorUrl: '/src/engine/classic/classic.php',
        titleKey: 'pmok_classic_current_title',
        icon: `<svg class="db-section-icon" viewBox="0 0 680 680" fill="none" xmlns="http://www.w3.org/2000/svg">
                 <rect fill="currentColor" x="148" y="204" width="384" height="46" rx="23"/>
                 <rect fill="currentColor" x="148" y="430" width="384" height="46" rx="23"/>
                 <rect fill="currentColor" x="148" y="148" width="46" height="384" rx="23"/>
                 <rect fill="currentColor" x="294" y="148" width="46" height="384" rx="23"/>
                 <rect fill="currentColor" x="486" y="148" width="46" height="384" rx="23"/>
               </svg>`,
        newUrl: '/src/engine/classic/classic.php',
    },
    'square': {
        label: 'Square Lattice',
        editorUrl: '/src/engine/square/square.php',
        titleKey: 'pmok_square_current_title',
        icon: `<svg class="db-section-icon" viewBox="0 0 680 680" fill="none" xmlns="http://www.w3.org/2000/svg">
                 <rect fill="currentColor" x="148" y="204" width="384" height="46" rx="23"/>
                 <rect fill="currentColor" x="148" y="430" width="384" height="46" rx="23"/>
                 <rect fill="currentColor" x="204" y="148" width="46" height="384" rx="23"/>
                 <rect fill="currentColor" x="430" y="148" width="46" height="384" rx="23"/>
               </svg>`,
        newUrl: '/src/engine/square/square.php',
    },
    'cross': {
        label: 'Cross Lattice',
        editorUrl: '/src/engine/cross/cross.php',
        titleKey: 'pmok_cross_current_title',
        icon: `<svg class="db-section-icon" viewBox="0 0 680 680" fill="none" xmlns="http://www.w3.org/2000/svg">
                 <g transform="rotate(45 340 340)">
                   <rect fill="currentColor" x="148" y="204" width="384" height="46" rx="23"/>
                   <rect fill="currentColor" x="148" y="430" width="384" height="46" rx="23"/>
                   <rect fill="currentColor" x="204" y="148" width="46" height="384" rx="23"/>
                   <rect fill="currentColor" x="430" y="148" width="46" height="384" rx="23"/>
                 </g>
               </svg>`,
        newUrl: '/src/engine/cross/cross.php',
    },
    'triangle': {
        label: 'Triangle Lattice',
        editorUrl: '/src/engine/triangle/triangle.php',
        titleKey: 'pmok_triangle_current_title',
        icon: `<svg class="db-section-icon" viewBox="0 0 680 680" fill="none" xmlns="http://www.w3.org/2000/svg">
                 <rect fill="currentColor" x="317" y="148" width="46" height="384" rx="23"/>
                 <g transform="rotate(60 340 340)"><rect fill="currentColor" x="317" y="148" width="46" height="384" rx="23"/></g>
                 <g transform="rotate(120 340 340)"><rect fill="currentColor" x="317" y="148" width="46" height="384" rx="23"/></g>
               </svg>`,
        newUrl: '/src/engine/triangle/triangle.php',
    },
    'diamond': {
        label: 'Diamond Lattice',
        editorUrl: '/src/engine/diamond/diamond.php',
        titleKey: 'pmok_diamond_current_title',
        icon: `<svg class="db-section-icon" viewBox="0 0 680 680" fill="none" xmlns="http://www.w3.org/2000/svg">
                 <rect fill="currentColor" x="317" y="148" width="46" height="384" rx="23"/>
                 <rect fill="currentColor" x="148" y="317" width="384" height="46" rx="23"/>
                 <g transform="rotate(45 340 340)"><rect fill="currentColor" x="317" y="148" width="46" height="384" rx="23"/></g>
                 <g transform="rotate(135 340 340)"><rect fill="currentColor" x="317" y="148" width="46" height="384" rx="23"/></g>
               </svg>`,
        newUrl: '/src/engine/diamond/diamond.php',
    },
    'hexagon': {
        label: 'Hexagon Lattice',
        editorUrl: '/src/engine/hexagon/hexagon.php',
        titleKey: 'pmok_hexagon_current_title',
        icon: `<svg class="db-section-icon" viewBox="0 0 680 680" fill="none" xmlns="http://www.w3.org/2000/svg">
                 <polyline points="210,265 340,190 470,265" stroke="currentColor" stroke-width="32" stroke-linejoin="round" stroke-linecap="round"/>
                 <line x1="210" y1="265" x2="210" y2="415" stroke="currentColor" stroke-width="32" stroke-linecap="round"/>
                 <line x1="470" y1="265" x2="470" y2="415" stroke="currentColor" stroke-width="32" stroke-linecap="round"/>
                 <line x1="210" y1="415" x2="340" y2="490" stroke="currentColor" stroke-width="32" stroke-linecap="round"/>
                 <line x1="470" y1="415" x2="340" y2="490" stroke="currentColor" stroke-width="32" stroke-linecap="round"/>
               </svg>`,
        newUrl: '/src/engine/hexagon/hexagon.php',
    },
    'mondrian': {
        label: 'Mondrian',
        editorUrl: '/src/engine/mondrian/mondrian.php',
        titleKey: 'pmok_mondrian_current_title',
        icon: `<svg class="db-section-icon" viewBox="0 0 680 680" fill="none" xmlns="http://www.w3.org/2000/svg">
                 <rect fill="currentColor" x="148" y="148" width="384" height="46" rx="23"/>
                 <rect fill="currentColor" x="148" y="486" width="384" height="46" rx="23"/>
                 <rect fill="currentColor" x="148" y="148" width="46" height="384" rx="23"/>
                 <rect fill="currentColor" x="486" y="148" width="46" height="384" rx="23"/>
                 <rect fill="currentColor" x="308" y="148" width="46" height="384" rx="23"/>
                 <rect fill="currentColor" x="148" y="340" width="384" height="46" rx="23"/>
               </svg>`,
        newUrl: '/src/engine/mondrian/mondrian.php',
    },
};

function fmtDate(ts) {
    const d  = new Date(ts);
    const yy = d.getFullYear();
    const mm = String(d.getMonth() + 1).padStart(2, '0');
    const dd = String(d.getDate()).padStart(2, '0');
    return `${yy}.${mm}.${dd}`;
}

function fmtWorkTime(sec) {
    if (!sec || sec < 60)  return _t('1분 미만');
    const h = Math.floor(sec / 3600);
    const m = Math.floor((sec % 3600) / 60);
    if (h > 0) return m > 0 ? _t('%s시간 %s분', h, m) : _t('%s시간', h);
    return _t('%s분', m);
}

function openDrawing(type, title) {
    const cfg = TYPE_CONFIG[type];
    if (!cfg) return;
    const form = document.createElement('form');
    form.method = 'POST';
    form.action = _lh(cfg.editorUrl);
    const input = document.createElement('input');
    input.type  = 'hidden';
    input.name  = 'drawing';
    input.value = title;
    form.appendChild(input);
    document.body.appendChild(form);
    form.submit();
}

function renderCard(d) {
    const cfg         = TYPE_CONFIG[d.type] || { label: d.type };
    const thumb       = `<div class="db-thumb-placeholder">
             <svg width="48" height="48" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1" stroke-linecap="round" stroke-linejoin="round">
                 <rect x="3" y="3" width="18" height="18" rx="2"/><path d="M3 9h18M9 21V9"/>
             </svg>
           </div>`;
    const orderStatus = ORDER_STATUS_LABELS[d.order_status];
    const lockedBadge = d.locked_at
        ? `<div class="db-quote-badge"><i class="bi bi-lock-fill"></i> ${orderStatus ? escHtml(orderStatus.label) : _t('견적요청중')}</div>`
        : '';
    return `
        <div class="db-card" data-id="${d.id}" onclick="openDrawing('${escAttr(d.type)}', '${escAttr(d.title)}')">
            ${lockedBadge}
            <button class="db-card-copy" onclick="copyDrawing(event,'${escAttr(d.type)}','${escAttr(d.title)}')" title="${_t('복사')}">
                <i class="bi bi-copy"></i>
            </button>
            <button class="db-card-share${d.is_shared ? ' db-card-share-on' : ''}" onclick="openShareModal(event,${d.id},'${escAttr(d.type)}','${escAttr(d.title)}',${d.is_shared ? 'true' : 'false'})" title="${_t('공유')}">
                <i class="bi bi-share-fill"></i>
            </button>
            <button class="db-card-delete" onclick="deleteDrawing(event,'${escAttr(d.type)}','${escAttr(d.title)}')" title="${_t('삭제')}">
                <i class="bi bi-trash"></i>
            </button>
            <div class="db-thumb">${thumb}</div>
            <div class="db-card-body">
                <div class="db-card-title">
                    ${cfg.icon ? `<span class="db-card-engine-icon">${cfg.icon}</span>` : ''}
                    ${escHtml(d.title)}
                </div>
                <div class="db-card-meta">
                    <div class="db-card-meta-row">
                        <i class="bi bi-tag"></i>
                        <select class="db-cat-select" onclick="event.stopPropagation()" onchange="updateCategory(event,${d.id})">
                            <option value="">${_t('분류 없음')}</option>
                            ${_patternCats.map(c => `<option value="${c.id}"${d.pattern_category == c.id ? ' selected' : ''}>${escHtml(c.name)}</option>`).join('')}
                        </select>
                    </div>
                    <div class="db-card-meta-row">
                        <i class="bi bi-folder2"></i>
                        <select class="db-cat-select" onclick="event.stopPropagation()" onchange="updateProject(event,${d.id})">
                            <option value="">${_t('프로젝트 없음')}</option>
                            ${_projects.map(p => `<option value="${p.id}"${d.project_id == p.id ? ' selected' : ''}>${escHtml(p.name)}</option>`).join('')}
                        </select>
                    </div>
                    <div class="db-card-meta-row">
                        <i class="bi bi-layers"></i>
                        <span>ver <strong>${d.version_count || 0}</strong></span>
                    </div>
                    <div class="db-card-meta-row">
                        <i class="bi bi-pencil"></i>
                        <span>${_t('수정')} <strong>${fmtDate(new Date(d.updated_at).getTime())}</strong></span>
                    </div>
                    <div class="db-card-meta-row">
                        <i class="bi bi-clock"></i>
                        <span>${_t('작업')} <strong>${fmtWorkTime(d.work_time_sec)}</strong></span>
                    </div>
                </div>
            </div>
        </div>`;
}

async function lazyLoadThumbnails(drawings) {
    const ids = drawings.map(d => d.id).filter(Boolean);
    if (!ids.length) return;
    try {
        const res  = await fetch('/src/api/drawings/thumbnails.php', {
            method: 'POST',
            headers: _headers(),
            body: JSON.stringify({ ids }),
        });
        if (!res.ok) return;
        const map = await res.json();
        for (const [id, src] of Object.entries(map)) {
            if (!src) continue;
            const card  = document.querySelector(`.db-card[data-id="${id}"]`);
            const thumb = card?.querySelector('.db-thumb');
            if (thumb) thumb.innerHTML = `<img src="${escAttr(src)}" alt="" loading="lazy">`;
        }
    } catch {}
}

function showDeleteModal(desc, onConfirm, { title, confirmText } = {}) {
    const modal   = document.getElementById('dbDeleteModal');
    const descEl  = document.getElementById('dbDeleteModalDesc');
    const confirm = document.getElementById('dbDeleteModalConfirm');
    const cancel  = document.getElementById('dbDeleteModalCancel');

    document.getElementById('dbDeleteModalTitle').textContent = title ?? _t('삭제하시겠습니까?');
    confirm.textContent = confirmText ?? _t('삭제');
    descEl.textContent = desc;
    modal.style.display = 'flex';

    function close() {
        modal.style.display = 'none';
        confirm.removeEventListener('click', handleConfirm);
        cancel.removeEventListener('click', close);
        modal.removeEventListener('click', handleBackdrop);
    }
    function handleConfirm() { close(); onConfirm(); }
    function handleBackdrop(ev) { if (ev.target === modal) close(); }

    confirm.addEventListener('click', handleConfirm);
    cancel.addEventListener('click', close);
    modal.addEventListener('click', handleBackdrop);
}

function showCopyModal(sourceTitle, onConfirm, { desc, initialValue, title, confirmText } = {}) {
    const modal   = document.getElementById('dbCopyModal');
    const input   = document.getElementById('dbCopyModalInput');
    const confirm = document.getElementById('dbCopyModalConfirm');
    const cancel  = document.getElementById('dbCopyModalCancel');
    const closeX  = document.getElementById('dbCopyModalClose');
    document.getElementById('dbCopyModalTitle').textContent = title ?? _t('도면 복사');
    confirm.textContent = confirmText ?? _t('복사');
    document.getElementById('dbCopyModalDesc').textContent = desc ?? _t('"%s" 도면의 마지막 버전을 복사합니다.', sourceTitle);
    input.value = initialValue ?? _t('%s - 복사', sourceTitle);
    modal.style.display = 'flex';
    setTimeout(() => { input.select(); input.focus(); }, 80);

    // 편집 중 실수로 닫히지 않도록 X 버튼/취소 버튼으로만 닫음 (배경 클릭·Esc로는 안 닫힘)
    function close() {
        modal.style.display = 'none';
        confirm.removeEventListener('click', handleConfirm);
        cancel.removeEventListener('click', close);
        closeX.removeEventListener('click', close);
        input.removeEventListener('keydown', handleKey);
    }
    function handleConfirm() {
        const t = input.value.trim();
        if (!t) return;
        close();
        onConfirm(t);
    }
    function handleKey(e) {
        if (e.key === 'Enter') handleConfirm();
    }
    confirm.addEventListener('click', handleConfirm);
    cancel.addEventListener('click', close);
    closeX.addEventListener('click', close);
    input.addEventListener('keydown', handleKey);
}

async function copyDrawing(e, type, title) {
    e.stopPropagation();
    showCopyModal(title, async (newTitle) => {
        try {
            // 원본 마지막 버전 로드
            const loadRes = await fetch('/src/api/drawings/load.php', {
                method: 'POST',
                headers: _headers(),
                body: JSON.stringify({ type, title }),
            });
            const data = await loadRes.json();
            if (!data?.versions?.length) { alert(_t('도면을 불러올 수 없습니다.')); return; }

            const last = data.versions[data.versions.length - 1];
            const now  = Date.now();

            // 새 이름으로 저장
            const saveRes = await fetch('/src/api/drawings/save.php', {
                method: 'POST',
                headers: { 'Content-Type': 'application/json', ..._headers() },
                body: JSON.stringify({
                    type,
                    title:          newTitle,
                    created_at:     now,
                    versions:       [{ savedAt: now, params: last.params }],
                    thumbnail:      null,
                    work_time_sec:  0,
                }),
            });
            const result = await saveRes.json();
            if (saveRes.ok && !result.error) {
                loadDashboard();
            } else {
                alert(result.error || _t('복사에 실패했습니다.'));
            }
        } catch {
            alert(_t('복사 중 오류가 발생했습니다.'));
        }
    });
}

async function deleteDrawing(e, type, title) {
    e.stopPropagation();
    const card = e.target.closest('.db-card');
    showDeleteModal(_t('"%s" 도면을 삭제합니다.\n이 작업은 되돌릴 수 없습니다.', title), async () => {
        const res = await fetch('/src/api/drawings/delete.php', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json', ..._headers() },
            body: JSON.stringify({ type, title }),
        });
        if (res.ok) {
            card.remove();
            const grid = document.querySelector('#dbContent .db-grid');
            if (grid && !grid.children.length) {
                document.getElementById('dbContent').innerHTML = '<div class="db-empty">' + _t('저장된 도면이 없습니다.') + '</div>';
            }
        } else {
            const data = await res.json().catch(() => ({}));
            alert(data.error || _t('삭제에 실패했습니다.'));
        }
    });
}

/* ── 공유 ─────────────────────────────── */
let _shareCtx = null; // { kind: 'drawing'|'render', id, type, title, isShared, card, url, imageUrl }

function _shareUrl() {
    if (_shareCtx.kind === 'render') return _shareCtx.url;
    const cfg = TYPE_CONFIG[_shareCtx.type] || {};
    // 끝의 v= 는 도면 버전(카드 썸네일 이름): 도면이 바뀌면 주소도 달라져 카카오·페이스북이 옛 미리보기를 재사용하지 않는다
    const thumbSrc = _shareCtx.card?.querySelector('.db-thumb img')?.src || '';
    const ver = /\/uploads\/drawing_thumbs\/(\d+_[0-9a-f]{8})/.exec(thumbSrc);
    return location.origin + _lh(cfg.editorUrl || '') + '?drawing_id=' + _shareCtx.id + (ver ? '&v=' + ver[1] : '');
}

function _updateShareModalUI() {
    document.getElementById('dbShareModalId').textContent   = _shareCtx.kind === 'render' ? _shareCtx.title : _t('도면 #%s', _shareCtx.id);
    document.getElementById('dbShareModalLink').value       = _shareUrl();
    document.getElementById('dbShareModalOff').style.display = (_shareCtx.kind !== 'render' && _shareCtx.isShared) ? '' : 'none';
    const card = _shareCtx.card;
    if (card) {
        const btn = card.querySelector('.db-card-share');
        btn?.classList.toggle('db-card-share-on', !!_shareCtx.isShared);
    }
}

async function openShareModal(e, id, type, title, isShared) {
    e.stopPropagation();
    _shareCtx = { kind: 'drawing', id, type, title, isShared, card: e.target.closest('.db-card') };
    document.getElementById('dbShareModalTitle').textContent = _t('"%s" 공유', title);
    _updateShareModalUI();
    document.getElementById('dbShareModal').style.display = 'flex';

    if (!isShared) {
        const res  = await fetch('/src/api/drawings/share.php', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json', ..._headers() },
            body: JSON.stringify({ id, shared: true }),
        });
        const data = await res.json().catch(() => ({}));
        if (!res.ok || !data.ok) { alert(data.error || _t('공유 설정에 실패했습니다.')); document.getElementById('dbShareModal').style.display = 'none'; return; }
        _shareCtx.isShared = true;
        _updateShareModalUI();
    }
}

// 렌더링 이미지는 항상 공개 정적 URL(/uploads/renders/...)이라 on/off 토글 없이 바로 공유
function openRenderShareModal(item) {
    // 공유 링크는 원본 업로드 경로 대신, 파일명에 박힌 랜덤 토큰만 넘기는 전용 페이지로 연결
    // (경로 구조 노출 방지 + 카카오/X/FB에 og:image 붙은 정상 미리보기 카드 제공)
    const fname = item.filepath.split('/').pop().replace(/\.png$/, '');
    const url = location.origin + '/src/renders/view.php?r=' + encodeURIComponent(fname);
    _shareCtx = { kind: 'render', url, imageUrl: location.origin + item.filepath, title: _t('%s 렌더링', TYPE_CONFIG[item.engine]?.label || item.engine), isShared: true, card: null };
    document.getElementById('dbShareModalTitle').textContent = _t('렌더링 이미지 공유');
    _updateShareModalUI();
    document.getElementById('dbShareModal').style.display = 'flex';
}

async function turnShareOffFromDashboard() {
    if (!_shareCtx) return;
    const res  = await fetch('/src/api/drawings/share.php', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json', ..._headers() },
        body: JSON.stringify({ id: _shareCtx.id, shared: false }),
    });
    const data = await res.json().catch(() => ({}));
    if (!res.ok || !data.ok) { alert(data.error || _t('공유 설정에 실패했습니다.')); return; }
    _shareCtx.isShared = false;
    _updateShareModalUI();
}

async function copyShareLinkFromDashboard() {
    const url = _shareUrl();
    if (navigator.clipboard?.writeText) {
        try { await navigator.clipboard.writeText(url); return; }
        catch { /* 권한 거부 등 — 아래 prompt로 대체 */ }
    }
    window.prompt(_t('아래 링크를 복사하세요:'), url);
}

function shareToKakaoFromDashboard() {
    if (!window.Kakao?.isInitialized?.()) { copyShareLinkFromDashboard(); return; }
    const thumbImg = _shareCtx.card?.querySelector('.db-thumb img');
    let shareImg = _shareCtx.imageUrl || thumbImg?.src || (location.origin + '/src/assets/logo.png');
    // 도면 썸네일은 정사각형이라 카카오 카드(가로형)에서 가운데만 잘린다 — 도면 전체가 보이는 가로형 이미지로 바꿔 보낸다
    const og = _shareCtx.kind !== 'render' && /\/uploads\/drawing_thumbs\/(\d+_[0-9a-f]{8})(?:\.png)?(?:\?.*)?$/.exec(shareImg);
    if (og) shareImg = location.origin + '/src/api/drawings/og_image.php?t=' + og[1];
    Kakao.Share.sendDefault({
        objectType: 'feed',
        content: {
            title: _shareCtx.title || _t('평목 도면'),
            description: _shareCtx.kind === 'render' ? _t('워크그룹 평목에서 렌더링한 창호 이미지를 확인해보세요.') : _t('워크그룹 평목에서 설계한 문살 도면을 확인해보세요.'),
            imageUrl: shareImg,
            link: { mobileWebUrl: _shareUrl(), webUrl: _shareUrl() },
        },
    });
}

function shareToFacebookFromDashboard() {
    window.open('https://www.facebook.com/sharer/sharer.php?u=' + encodeURIComponent(_shareUrl()), '_blank', 'noopener,width=600,height=500');
}

function shareToXFromDashboard() {
    window.open('https://twitter.com/intent/tweet?url=' + encodeURIComponent(_shareUrl()) + '&text=' + encodeURIComponent(_shareCtx.title || _t('평목 도면')), '_blank', 'noopener,width=600,height=500');
}

document.getElementById('dbShareModalCopy')?.addEventListener('click', copyShareLinkFromDashboard);
document.getElementById('dbShareModalKakao')?.addEventListener('click', shareToKakaoFromDashboard);
document.getElementById('dbShareModalFb')?.addEventListener('click', shareToFacebookFromDashboard);
document.getElementById('dbShareModalX')?.addEventListener('click', shareToXFromDashboard);
document.getElementById('dbShareModalOff')?.addEventListener('click', turnShareOffFromDashboard);
document.getElementById('dbShareModalDone')?.addEventListener('click', () => { document.getElementById('dbShareModal').style.display = 'none'; });
document.getElementById('dbShareModalClose')?.addEventListener('click', () => { document.getElementById('dbShareModal').style.display = 'none'; });

function escHtml(str) {
    return String(str).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;');
}
function escAttr(str) {
    return String(str).replace(/"/g,'&quot;').replace(/'/g,'&#39;');
}

let _patternCats = [];

async function loadCategories() {
    try {
        const res = await fetch('/src/api/drawings/categories.php', { headers: { 'X-Pmok-Lang': window.PMOK_LANG || 'ko' } });
        _patternCats = (await res.json()).categories || [];
    } catch {}
}

async function updateCategory(e, drawingId) {
    e.stopPropagation();
    const val = e.target.value;
    try {
        await fetch('/src/api/drawings/set_category.php', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json', ..._headers() },
            body: JSON.stringify({ drawing_id: drawingId, pattern_category: val || null }),
        });
    } catch {}
}

let currentTab = 'drawings';

function switchTab(tab) {
    currentTab = tab;
    document.getElementById('tabDrawings').classList.toggle('active', tab === 'drawings');
    document.getElementById('tabBoards').classList.toggle('active', tab === 'boards');
    document.getElementById('tabRenders').classList.toggle('active', tab === 'renders');
    document.getElementById('tabOrders').classList.toggle('active', tab === 'orders');
    document.getElementById('dbContent').style.display        = tab === 'drawings' ? '' : 'none';
    document.getElementById('dbBoardsContent').style.display  = tab === 'boards'   ? '' : 'none';
    document.getElementById('dbRendersContent').style.display = tab === 'renders'  ? '' : 'none';
    document.getElementById('dbOrdersContent').style.display  = tab === 'orders'   ? '' : 'none';
    const searchInput = document.getElementById('dbDrawingsSearch');
    if (searchInput) searchInput.style.display = tab === 'drawings' ? '' : 'none';
    const projectBar = document.getElementById('dbProjectBar');
    if (projectBar) projectBar.style.display = tab === 'drawings' ? '' : 'none';
    if (tab === 'boards')  loadBoards();
    if (tab === 'renders') loadRenders();
    if (tab === 'orders')  loadOrders();
}

function _token() { return localStorage.getItem('pmok_auth_token'); }
function _headers() { return { 'Authorization': 'Bearer ' + _token() }; }

/* ── 도면 페이징 상태 */
let drawingsPage        = 1;
let drawingsHasMore     = true;
let drawingsLoading     = false;
let drawingsObserver    = null;
let drawingsQuery       = '';
let drawingsProject     = '';
let _projects           = [];
let _unassigned         = 0;
let drawingsSearchTimer = null;

function drawingsUrl(page) {
    const params = new URLSearchParams({ page });
    if (drawingsQuery) params.set('q', drawingsQuery);
    if (drawingsProject) params.set('project', drawingsProject);
    return `/src/api/drawings/dashboard.php?${params}`;
}

function onDrawingsSearch(value) {
    clearTimeout(drawingsSearchTimer);
    drawingsSearchTimer = setTimeout(() => {
        drawingsQuery = value.trim();
        loadDrawingsList();
    }, 300);
}

function setDrawingsLoadMore(visible, loading = false) {
    let wrap = document.getElementById('dbLoadMore');
    if (!wrap) return;
    const btn     = wrap.querySelector('.db-loadmore-btn');
    const text    = wrap.querySelector('.db-loadmore-text');
    const spinner = wrap.querySelector('.db-loadmore-spinner');
    wrap.style.display    = visible || loading ? 'block' : 'none';
    btn.disabled          = loading;
    text.style.display    = loading ? 'none' : '';
    spinner.style.display = loading ? 'inline-block' : 'none';
}

function setupDrawingsObserver() {
    drawingsObserver?.disconnect();
    const wrap = document.getElementById('dbLoadMore');
    if (!wrap) return;
    drawingsObserver = new IntersectionObserver(entries => {
        if (entries[0].isIntersecting && drawingsHasMore && !drawingsLoading) loadMoreDrawings();
    }, { rootMargin: '400px' });
    drawingsObserver.observe(wrap);
}

async function loadMoreDrawings() {
    if (drawingsLoading || !drawingsHasMore) return;
    drawingsLoading = true;
    setDrawingsLoadMore(true, true);

    try {
        const res  = await fetch(drawingsUrl(drawingsPage), { headers: _headers() });
        const data = await res.json();

        if (!res.ok || data.error) { drawingsLoading = false; setDrawingsLoadMore(drawingsHasMore); return; }

        const drawings = data.drawings || [];
        drawingsHasMore = !!data.has_more;
        drawingsPage++;

        if (drawings.length) {
            let grid = document.querySelector('#dbContent .db-grid');
            if (!grid) {
                document.getElementById('dbContent').innerHTML = '<div class="db-grid"></div>';
                grid = document.querySelector('#dbContent .db-grid');
            }
            grid.insertAdjacentHTML('beforeend', drawings.map(renderCard).join(''));
            lazyLoadThumbnails(drawings);
        }
    } catch(e) {}

    drawingsLoading = false;
    setDrawingsLoadMore(drawingsHasMore, false);
    if (!drawingsHasMore) drawingsObserver?.disconnect();
}

async function loadDashboard() {
    if (!_token()) {
        document.getElementById('dbAuthWall').style.display = '';
        return;
    }

    document.getElementById('dbPage').style.display = '';
    await loadProjects();
    await loadDrawingsList();
}

async function loadDrawingsList() {
    document.getElementById('dbContent').innerHTML  = '<div class="db-loading">' + _t('불러오는 중…') + '</div>';
    drawingsPage    = 1;
    drawingsHasMore = true;

    try {
        const res  = await fetch(drawingsUrl(1), { headers: _headers() });
        const data = await res.json();

        if (!res.ok || data.error) {
            document.getElementById('dbContent').innerHTML = '<div class="db-loading">' + _t('불러오기 실패') + '</div>';
            return;
        }

        const drawings = data.drawings || [];
        drawingsHasMore = !!data.has_more;
        drawingsPage    = 2;

        const countBadge = document.getElementById('libCountBadge');
        if (countBadge && typeof data.total === 'number') countBadge.textContent = _t('%s개 도면', data.total);

        if (!drawings.length) {
            document.getElementById('dbContent').innerHTML =
                `<div class="db-empty">${drawingsQuery ? _t('검색 결과가 없습니다.') : _t('저장된 도면이 없습니다.')}</div>`;
            return;
        }

        document.getElementById('dbContent').innerHTML =
            `<div class="db-grid">${drawings.map(renderCard).join('')}</div>` +
            `<div id="dbLoadMore" style="display:none;text-align:center;padding:24px 0;">
                <button class="db-loadmore-btn" onclick="loadMoreDrawings()">
                    <span class="db-loadmore-text">${_t('더 보기')}</span>
                    <span class="db-loadmore-spinner" style="display:none;"></span>
                </button>
             </div>`;

        setDrawingsLoadMore(drawingsHasMore);
        setupDrawingsObserver();
        lazyLoadThumbnails(drawings);
    } catch (e) {
        document.getElementById('dbContent').innerHTML = '<div class="db-loading">' + _t('오류가 발생했습니다.') + '</div>';
    }
}

/* ── 보드 ─────────────────────────────── */
let boardsLoaded = false;

async function loadBoards() {
    if (boardsLoaded) return;
    const el = document.getElementById('dbBoardsContent');
    el.innerHTML = '<div class="db-loading">' + _t('불러오는 중…') + '</div>';
    try {
        const res    = await fetch('/src/api/boards/list.php', { headers: _headers() });
        const data   = await res.json();
        const boards = data.boards || [];
        if (!boards.length) {
            el.innerHTML = '<div class="db-empty">' + _t('저장된 보드가 없습니다.') + '<br><small style="font-weight:400;color:#999;">' + _t('컬렉션에서 패턴을 보드에 추가해보세요.') + '</small></div>';
        } else {
            el.innerHTML = `<div class="db-grid">${boards.map(renderBoardCard).join('')}</div>`;
        }
        boardsLoaded = true;
    } catch {
        el.innerHTML = '<div class="db-loading">' + _t('오류가 발생했습니다.') + '</div>';
    }
}

function renderBoardCard(b) {
    const thumb = b.first_image
        ? `<img src="${escAttr(b.first_image)}" alt="${escAttr(b.name)}" loading="lazy">`
        : `<div class="db-thumb-placeholder"><i class="bi bi-collection" style="font-size:36px;color:#ccc;"></i></div>`;
    return `
        <div class="db-card" data-board-id="${b.id}" onclick="openBoard(${b.id},'${escAttr(b.name)}')">
            <button class="db-card-copy" onclick="renameBoard(event,${b.id},'${escAttr(b.name)}')" title="${_t('이름 변경')}">
                <i class="bi bi-pencil"></i>
            </button>
            <button class="db-card-delete" onclick="deleteBoard(event,${b.id},'${escAttr(b.name)}')" title="${_t('삭제')}">
                <i class="bi bi-trash"></i>
            </button>
            <div class="db-thumb db-board-thumb">${thumb}</div>
            <div class="db-card-body">
                <div class="db-card-title">${escHtml(b.name)}</div>
                <div class="db-card-meta">
                    <div class="db-card-meta-row">
                        <i class="bi bi-image"></i>
                        <span>${_t('패턴 %s개', b.item_count)}</span>
                    </div>
                </div>
            </div>
        </div>`;
}

async function openBoard(boardId, boardName) {
    const res   = await fetch('/src/api/boards/items.php', { method: 'POST', headers: _headers(), body: JSON.stringify({ board_id: boardId }) });
    const data  = await res.json();
    const items = data.items || [];
    if (!boardName) boardName = data.board?.name || '';

    const content = items.length
        ? items.map(p => {
            const cfg = p.drawing_id && p.engine ? TYPE_CONFIG[p.engine] : null;
            const clickAttr = cfg
                ? `onclick="openBoardItem(event,${p.drawing_id},'${escAttr(p.engine)}')" style="cursor:pointer;"`
                : '';
            const displayName = p.display_name || p.name_ko || (p.slug || '').toUpperCase();
            return `
            <div class="db-board-item" ${clickAttr}>
                <img src="${escAttr(p.image_path)}" alt="${escAttr(displayName)}" loading="lazy">
                <div class="db-board-item-name">${escHtml(displayName)}</div>
                <button class="db-board-item-remove" onclick="removeBoardItem(event,${boardId},${p.id},this)" title="${_t('제거')}">
                    <i class="bi bi-x"></i>
                </button>
            </div>`;
          }).join('')
        : '<p style="color:#999;padding:20px;">' + _t('패턴이 없습니다.') + '</p>';

    document.getElementById('dbBoardModalTitle').textContent = boardName;
    document.getElementById('dbBoardModalBody').innerHTML    = content;
    document.getElementById('dbBoardModal').style.display    = 'flex';
    document.getElementById('dbBoardModal').dataset.boardId  = boardId;
}

function openBoardItem(e, drawingId, engine) {
    e.stopPropagation();
    const cfg = TYPE_CONFIG[engine];
    if (!cfg || !drawingId) return;
    location.href = `${_lh(cfg.editorUrl)}?drawing_id=${drawingId}`;
}

async function renameBoard(e, boardId, currentName) {
    e.stopPropagation();
    showCopyModal(currentName, async (newName) => {
        const res = await fetch('/src/api/boards/rename.php', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json', ..._headers() },
            body: JSON.stringify({ board_id: boardId, name: newName }),
        });
        if (res.ok) {
            boardsLoaded = false;
            loadBoards();
        } else {
            alert(_t('이름 변경에 실패했습니다.'));
        }
    }, { title: _t('이름 변경'), confirmText: _t('변경'), desc: _t('"%s" 보드 이름을 변경합니다.', currentName), initialValue: currentName });
}

async function removeBoardItem(e, boardId, patternId, btn) {
    e.stopPropagation();
    await fetch('/src/api/boards/remove_item.php', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json', ..._headers() },
        body: JSON.stringify({ board_id: boardId, pattern_id: patternId }),
    });
    btn.closest('.db-board-item').remove();
    boardsLoaded = false;
}

async function deleteBoard(e, boardId, boardName) {
    e.stopPropagation();
    const card = e.target.closest('.db-card');
    showDeleteModal(_t('"%s" 보드를 삭제합니다.\n이 작업은 되돌릴 수 없습니다.', boardName), async () => {
        const res = await fetch('/src/api/boards/delete.php', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json', ..._headers() },
            body: JSON.stringify({ board_id: boardId }),
        });
        if (res.ok) {
            card.remove();
            boardsLoaded = false;
            const grid = document.querySelector('#dbBoardsContent .db-grid');
            if (grid && !grid.children.length) {
                document.getElementById('dbBoardsContent').innerHTML = '<div class="db-empty">' + _t('저장된 보드가 없습니다.') + '</div>';
            }
        }
    });
}

document.addEventListener('DOMContentLoaded', async () => {
    await loadCategories();
    await loadDashboard();
    document.getElementById('dbBoardModal').addEventListener('click', e => {
        if (e.target === e.currentTarget) e.currentTarget.style.display = 'none';
    });
    const boardParam = new URLSearchParams(location.search).get('board');
    if (boardParam && _token()) {
        switchTab('boards');
        await loadBoards();
        const card = document.querySelector(`[data-board-id="${boardParam}"]`);
        if (card) card.click();
        else openBoard(parseInt(boardParam), '');
    }
});

window.addEventListener('pmokAuthChanged', () => {
    document.getElementById('dbAuthWall').style.display = 'none';
    loadDashboard();
});

/* ── 렌더링 탭 (서버 uploads/renders에 저장된 6개 엔진의 렌더링 결과를 엔진 구분 없이 모아 보여줌) ── */
let _renderItemsCache = [];
let _renderLimitCache = 300;

function loadRenders() {
    const el = document.getElementById('dbRendersContent');
    fetch('/src/api/renders/list.php', { headers: { Authorization: 'Bearer ' + _token() } })
        .then(r => r.json())
        .then(data => {
            if (data.error) { el.innerHTML = '<div class="db-empty">' + _t('렌더링 목록을 불러오지 못했습니다. 다시 로그인해주세요.') + '</div>'; return; }
            _renderItemsCache = data.renders || [];
            _renderLimitCache = data.limit || 300;

            let html = '';
            if (_renderItemsCache.length >= _renderLimitCache) {
                html += `<div class="rh-usage-banner"><i class="bi bi-exclamation-triangle-fill"></i> ${_t('저장 가능한 렌더링(%s장)이 가득 찼습니다. 오래된 항목을 삭제해야 새로 렌더링할 수 있어요.', _renderLimitCache)}</div>`;
            }

            if (!_renderItemsCache.length) {
                html += '<div class="db-empty">' + _t('저장된 렌더링이 없습니다.') + '</div>';
                el.innerHTML = html;
                return;
            }

            html += `<div class="rh-count">${_renderItemsCache.length} / ${_renderLimitCache}</div>`;
            html += '<div class="rh-grid">' + _renderItemsCache.map((r, i) => `
                <div class="rh-item" data-idx="${i}">
                    <img src="${r.filepath}" loading="lazy">
                    <span class="rh-item-engine">${(TYPE_CONFIG[r.engine]?.label || r.engine)}</span>
                    <span class="rh-item-share" title="${_t('공유')}" onclick="event.stopPropagation(); openRenderShareModal(_renderItemsCache[${i}])"><i class="bi bi-share-fill"></i></span>
                    <span class="rh-item-del" title="${_t('삭제')}" onclick="event.stopPropagation(); deleteRenderItem(${r.id})"><i class="bi bi-x"></i></span>
                </div>`).join('') + '</div>';
            el.innerHTML = html;

            el.querySelectorAll('.rh-item').forEach(node => {
                node.addEventListener('click', () => openRenderModal(_renderItemsCache[parseInt(node.dataset.idx)]));
            });
        })
        .catch(() => { el.innerHTML = '<div class="db-empty">' + _t('렌더링 목록을 불러오지 못했습니다.') + '</div>'; });
}

function deleteRenderItem(id) {
    fetch('/src/api/renders/delete.php', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json', Authorization: 'Bearer ' + _token() },
        body: JSON.stringify({ id }),
    }).then(() => loadRenders()).catch(() => {});
}

function openRenderModal(item) {
    const modal = document.getElementById('dbRenderModal');
    const date  = item.created_at ? new Date(item.created_at.replace(' ', 'T')) : null;
    const pad   = n => String(n).padStart(2, '0');
    const dateText = date ? `${date.getFullYear()}.${pad(date.getMonth() + 1)}.${pad(date.getDate())} ${pad(date.getHours())}:${pad(date.getMinutes())}` : '';
    const filename = `pmok_${item.engine}_render_${item.id}.png`;

    document.getElementById('dbRenderModalTitle').textContent = `${TYPE_CONFIG[item.engine]?.label || item.engine} · ${dateText}`;
    document.getElementById('dbRenderModalImg').src = item.filepath;
    document.getElementById('dbRenderModalShare').onclick = () => openRenderShareModal(item);
    document.getElementById('dbRenderModalDownload').onclick = () => {
        const link = document.createElement('a');
        link.download = filename;
        link.href = item.filepath;
        link.click();
    };
    document.getElementById('dbRenderModalDelete').onclick = () => {
        deleteRenderItem(item.id);
        modal.style.display = 'none';
    };
    modal.style.display = 'flex';
}

document.getElementById('dbRenderModal')?.addEventListener('click', e => {
    if (e.target === e.currentTarget) e.currentTarget.style.display = 'none';
});

/* ── 주문내역 탭 (라벨/톤은 src/js/order-status-labels.js의 ORDER_STATUS_LABELS 공유) ── */
let _orderItemsCache = [];

function loadOrders() {
    const el = document.getElementById('dbOrdersContent');
    fetch('/src/api/orders/list.php', { headers: { Authorization: 'Bearer ' + _token() } })
        .then(r => r.json())
        .then(data => {
            if (data.error) { el.innerHTML = '<div class="db-empty">' + _t('주문내역을 불러오지 못했습니다. 다시 로그인해주세요.') + '</div>'; return; }
            _orderItemsCache = data.orders || [];

            if (!_orderItemsCache.length) {
                el.innerHTML = '<div class="db-empty">' + _t('주문내역이 없습니다.') + '</div>';
                return;
            }

            el.innerHTML = '<div class="ord-list">' + _orderItemsCache.map((o, i) => {
                const st  = ORDER_STATUS_LABELS[o.status] || { label: o.status, tone: 'wait' };
                const cfg = TYPE_CONFIG[o.engine];
                return `
                <div class="ord-row" data-idx="${i}">
                    ${o.thumbnail ? `<img class="ord-row-thumb" src="${o.thumbnail}" loading="lazy">` : '<div class="ord-row-thumb ord-row-thumb-empty"></div>'}
                    <div class="ord-row-main">
                        <div class="ord-row-title">${_t('주문번호 #%s · %s · %s', o.id, (cfg?.label || o.engine), escHtml(o.title || _t('(제목 없음)')))}</div>
                        <div class="ord-row-sub">${_t('주문일 %s', o.created_at ? o.created_at.slice(0, 10) : '—')}${o.due_date ? _t(' · 납기희망 %s', o.due_date) : ''}</div>
                    </div>
                    ${o.drawing_id && o.title ? `<button class="ord-modal-btn" onclick="event.stopPropagation(); openDrawing('${escAttr(o.engine)}','${escAttr(o.title)}')">${_t('도면 보기')}</button>` : '<span></span>'}
                    <span class="ord-status-pill" data-tone="${st.tone}">${st.label}</span>
                </div>`;
            }).join('') + '</div>';

            el.querySelectorAll('.ord-row').forEach(node => {
                node.addEventListener('click', () => openOrderModal(_orderItemsCache[parseInt(node.dataset.idx)]));
            });
        })
        .catch(() => { el.innerHTML = '<div class="db-empty">' + _t('주문내역을 불러오지 못했습니다.') + '</div>'; });
}

function openOrderModal(o) {
    const st = ORDER_STATUS_LABELS[o.status] || { label: o.status, tone: 'wait' };
    const cfg = TYPE_CONFIG[o.engine];
    document.getElementById('dbOrderModalTitle').textContent = `${fmtOrderCode(o.engine, o.id)} · ${cfg?.label || o.engine} · ${o.title || _t('(제목 없음)')}`;

    let html = `<div style="margin-bottom:14px;"><span class="ord-status-pill" data-tone="${st.tone}">${st.label}</span></div>`;

    if (o.memo) {
        html += `<div class="ord-modal-note"><strong>${_t('요청사항')}</strong><p>${escHtml(o.memo)}</p></div>`;
    }
    if (o.status === 'revision_requested' && o.revision_note) {
        html += `<div class="ord-modal-note"><strong>${_t('수정요청 사유')}</strong><p>${escHtml(o.revision_note)}</p></div>`;
    }
    if (o.status === 'shipped' || o.status === 'delivered') {
        if (o.tracking_carrier || o.tracking_number) {
            html += `<div class="ord-modal-note"><strong>${_t('배송 정보')}</strong><p>${escHtml(o.tracking_carrier || '')} ${escHtml(o.tracking_number || '')}</p></div>`;
        }
    }

    const won = n => Number(n).toLocaleString() + _t('원');
    html += `<div class="ord-modal-meta">
        <div><span>${_t('주문일')}</span>${fmtOrderDatetime(o.created_at)}</div>
        <div><span>${_t('납기희망일')}</span>${o.due_date || '—'}</div>
        <div><span>${_t('최근 처리일')}</span>${fmtOrderDatetime(o.reviewed_at)}</div>
        <div><span>${_t('예상견적')}</span>${o.estimated_price ? won(o.estimated_price) : '—'}</div>
        ${o.final_price ? `<div><span>${_t('확정 가격')}</span>${won(o.final_price)}</div>` : ''}
    </div>`;

    const actions = [];
    if (o.drawing_id && o.title) {
        actions.push(`<button class="ord-modal-btn" onclick="openDrawing('${escAttr(o.engine)}','${escAttr(o.title)}')">${_t('도면 보기')}</button>`);
    }
    if (['pending_review', 'revision_requested'].includes(o.status)) {
        actions.push(`<button class="ord-modal-btn ord-modal-btn-danger" onclick="cancelOrder(${o.id})">${_t('견적요청/주문취소')}</button>`);
    }
    if (actions.length) {
        html += `<div class="ord-modal-actions">${actions.join('')}</div>`;
    }

    document.getElementById('dbOrderModalBody').innerHTML = html;
    document.getElementById('dbOrderModal').style.display = 'flex';
}

function cancelOrder(id) {
    showDeleteModal(
        _t('취소 후에는 되돌릴 수 없습니다.'),
        async () => {
            const res  = await fetch('/src/api/orders/cancel.php', {
                method: 'POST',
                headers: { 'Content-Type': 'application/json', Authorization: 'Bearer ' + _token() },
                body: JSON.stringify({ id }),
            });
            const data = await res.json();
            if (!res.ok) { alert(data.error || _t('취소에 실패했습니다.')); return; }
            document.getElementById('dbOrderModal').style.display = 'none';
            loadOrders();
        },
        { title: _t('견적요청/주문을 취소하시겠습니까?'), confirmText: _t('취소하기') }
    );
}

document.getElementById('dbOrderModal')?.addEventListener('click', e => {
    if (e.target === e.currentTarget) e.currentTarget.style.display = 'none';
});

/* ── 프로젝트 ─────────────────────────── */
async function loadProjects() {
    try {
        const res  = await fetch('/src/api/drawings/projects.php', { headers: _headers() });
        const data = await res.json();
        if (!res.ok) return;
        _projects   = data.projects || [];
        _unassigned = data.unassigned || 0;
        if (drawingsProject && drawingsProject !== 'none' && !_projects.some(p => String(p.id) === drawingsProject)) drawingsProject = '';
    } catch {}
    renderProjectBar();
}

function renderProjectBar() {
    const bar = document.getElementById('dbProjectBar');
    if (!bar) return;
    const total = _projects.reduce((n, p) => n + p.drawing_count, 0) + _unassigned;
    const chip = (key, label, count) =>
        `<button type="button" class="db-proj-chip${drawingsProject === key ? ' active' : ''}" onclick="selectProject('${key}')">${escHtml(label)}<span class="db-proj-count">${count}</span></button>`;
    const current = _projects.find(p => String(p.id) === drawingsProject);
    bar.innerHTML =
        `<div class="db-proj-chips">` +
            chip('', _t('모든 도면'), total) +
            _projects.map(p => chip(String(p.id), p.name, p.drawing_count)).join('') +
            (_projects.length && _unassigned ? chip('none', _t('프로젝트 없음'), _unassigned) : '') +
            `<button type="button" class="db-proj-add" onclick="createProject()"><i class="bi bi-plus-lg"></i> ${_t('새 프로젝트')}</button>` +
        `</div>` +
        (current ? `<div class="db-proj-actions">
            <button type="button" onclick="renameProject(${current.id})"><i class="bi bi-pencil"></i> ${_t('이름 변경')}</button>
            <button type="button" onclick="deleteProject(${current.id})"><i class="bi bi-trash"></i> ${_t('프로젝트 삭제')}</button>
        </div>` : '');
    bar.style.display = currentTab === 'drawings' ? '' : 'none';
}

function selectProject(key) {
    drawingsProject = key;
    renderProjectBar();
    loadDrawingsList();
}

async function projectRequest(payload) {
    const res  = await fetch('/src/api/drawings/projects.php', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json', ..._headers() },
        body: JSON.stringify(payload),
    });
    const data = await res.json().catch(() => ({}));
    if (!res.ok || data.error) { alert(data.error || _t('오류가 발생했습니다.')); return null; }
    return data;
}

function createProject() {
    showCopyModal('', async (name) => {
        const data = await projectRequest({ action: 'create', name });
        if (!data) return;
        drawingsProject = String(data.id);
        await loadProjects();
        loadDrawingsList();
    }, { title: _t('새 프로젝트'), desc: _t('도면을 묶어 둘 프로젝트 이름을 입력하세요.'), initialValue: '', confirmText: _t('만들기') });
}

function renameProject(id) {
    const p = _projects.find(x => x.id === id);
    if (!p) return;
    showCopyModal(p.name, async (name) => {
        if (!await projectRequest({ action: 'rename', id, name })) return;
        await loadProjects();
        loadDrawingsList();
    }, { title: _t('프로젝트 이름 변경'), desc: _t('"%s" 프로젝트의 이름을 바꿉니다.', p.name), initialValue: p.name, confirmText: _t('변경') });
}

function deleteProject(id) {
    const p = _projects.find(x => x.id === id);
    if (!p) return;
    showDeleteModal(_t('"%s" 프로젝트를 삭제합니다.\n안에 있던 도면은 지워지지 않고 프로젝트 없음으로 돌아갑니다.', p.name), async () => {
        if (!await projectRequest({ action: 'delete', id })) return;
        drawingsProject = '';
        await loadProjects();
        loadDrawingsList();
    }, { title: _t('프로젝트를 삭제하시겠습니까?') });
}

async function updateProject(e, drawingId) {
    e.stopPropagation();
    const select = e.target;
    try {
        const res = await fetch('/src/api/drawings/set_project.php', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json', ..._headers() },
            body: JSON.stringify({ drawing_id: drawingId, project_id: select.value ? parseInt(select.value, 10) : null }),
        });
        if (!res.ok) { const d = await res.json().catch(() => ({})); alert(d.error || _t('오류가 발생했습니다.')); return; }
    } catch { return; }
    await loadProjects();
    if (drawingsProject) loadDrawingsList();
}
