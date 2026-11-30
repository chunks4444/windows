-- ============================================================
-- studio.pyeongmok.com 데이터베이스 스키마
-- ============================================================

-- 누락 인덱스 추가 (아래 두 줄을 DB에 직접 실행)
-- ALTER TABLE drawings ADD KEY idx_drawings_user_updated (user_id, updated_at);
-- ALTER TABLE drawing_versions ADD KEY idx_dv_drawing_saved (drawing_id, saved_at);

-- 기존 DB에 컬럼 추가할 경우 아래 ALTER 실행
-- ALTER TABLE cost_table ADD COLUMN engine       VARCHAR(20)       NULL                COMMENT '엔진명 (classic/square/…, NULL=공통)' AFTER category;
-- ALTER TABLE cost_table ADD COLUMN thickness_mm SMALLINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '부재 두께 mm (문틀만 사용, 살=slatT·울거미=frameW/H)' AFTER weight;
-- ALTER TABLE cost_table ADD COLUMN width_mm     SMALLINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '부재 폭 mm (울거미·살·문틀 공통)' AFTER thickness_mm;
-- 2026-10-16 weight(가중치)는 원가 계산용 승수일 뿐 실제 비중이 아니라서(예: 소나무·홍송 모두 1.35),
-- 무게(kg) 산출엔 못 쓴다 — 실제 비중(g/cm³) 저장용 컬럼을 별도로 추가. glass(유리) 카테고리도 여기서 density·thickness_mm로 관리.
-- ALTER TABLE cost_table ADD COLUMN density DECIMAL(6,4) NULL COMMENT '실제 비중(g/cm³, kg/L) — 무게 산출용. weight(가중치)는 원가 계산용으로 별개' AFTER weight;
-- INSERT INTO cost_table (category, engine, name, unit_price, unit, unit_name, weight, density, thickness_mm, width_mm, work_time_min, coat_count, notes, sort_order, is_active) VALUES
--     ('glass', '', '유리', 0, '', '', 1, 2.5, 5, 0, 0, 1, '', 0, 1);
-- 2026-10-16 표면적·무게·체적(부재목록 안) 열람 권한 — 기존 view_parts와 별개로 어드민에서 개별 승인
-- ALTER TABLE users ADD COLUMN view_physical TINYINT(1) NOT NULL DEFAULT 0 COMMENT '표면적·무게·체적 열람 허용' AFTER view_desc;
-- 2026-07-08 hardware(철물) 카테고리 신설 — 기존 category 값(wood/oil/finish/delivery/labor/overhead)과 나란히 사용, 컬럼 추가 없음
-- INSERT INTO cost_table (category, engine, name, unit_price, unit, unit_name, weight, thickness_mm, width_mm, work_time_min, coat_count, notes, sort_order, is_active) VALUES
--     ('hardware', '', '여닫이 기본철물', 15000, '조', '', 1, 0, 0, 0, 1, '', 0, 1),
--     ('hardware', '', '미서기 기본철물', 25000, '조', '', 1, 0, 0, 0, 1, '', 1, 1);
-- ALTER TABLE drawings ADD COLUMN thumbnail   MEDIUMTEXT   NULL    COMMENT '썸네일 이미지 (data:image/jpeg;base64,…)' AFTER updated_at;
-- ALTER TABLE drawings ADD COLUMN work_time_sec INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '누적 작업 시간(초)' AFTER thumbnail;
-- ALTER TABLE users ADD COLUMN role ENUM('s','m','a','u') NOT NULL DEFAULT 'u' COMMENT '권한: s=슈퍼, m=관리자, a=작가, u=회원' AFTER email;
-- ALTER TABLE users ADD COLUMN last_login_at DATETIME NULL COMMENT '최종 접속일시' AFTER created_at;
-- ALTER TABLE users ADD COLUMN withdrawn_at DATETIME NULL COMMENT '탈퇴일시 (NULL=정상, NOT NULL=탈퇴)' AFTER last_login_at;
-- ALTER TABLE drawings ADD COLUMN locked_at DATETIME NULL COMMENT '잠금일시 (NULL=편집가능, 견적요청 중이면 잠김)' AFTER work_time_sec;
-- 2026-07-08 locked_at 폐지 — 도면 잠금을 orders.status에서 파생시키도록 전환(Drawing::lockedAtExpr 참고), 물리 컬럼 삭제
-- ALTER TABLE drawings DROP COLUMN locked_at;
-- ALTER TABLE drawings ADD COLUMN pattern_category VARCHAR(40) NULL DEFAULT NULL COMMENT '전통 창호 패턴 분류 — pattern_categories.code 참조' AFTER title;
-- pattern_categories 최초 설계는 (code, engine) 복합키였으나 실제로는 id 단일PK로 운영됨(2026-07-08 CREATE TABLE 블록으로 정정, 아래 참고)
-- ALTER TABLE blog_posts ADD COLUMN view_count INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '조회수 (방문자 쿠키 기준 24시간 중복 방지)' AFTER is_active;
-- ALTER TABLE library_patterns ADD COLUMN pattern_category INT UNSIGNED NULL DEFAULT NULL COMMENT '컬렉션 "모양" 필터용 분류 — pattern_categories.id 참조 (연결 도면의 분류와 별개)' AFTER drawing_id;
-- CREATE TABLE blog_series (id INT UNSIGNED NOT NULL AUTO_INCREMENT, name VARCHAR(80) NOT NULL, tagline VARCHAR(200) NOT NULL DEFAULT '', sort_order SMALLINT UNSIGNED NOT NULL DEFAULT 0, PRIMARY KEY (id), UNIQUE KEY uq_series_name (name)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='블로그 시리즈';
-- ALTER TABLE blog_posts ADD COLUMN series_id INT UNSIGNED NULL DEFAULT NULL COMMENT '블로그 시리즈 FK' AFTER slug;
-- ALTER TABLE blog_posts ADD COLUMN series_order SMALLINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '시리즈 내 순서' AFTER series_id;
-- ALTER TABLE blog_posts ADD COLUMN related_drawing_id INT UNSIGNED NULL DEFAULT NULL COMMENT '연관 대표 도면 ID (drawings.id), 딥링크용' AFTER series_order;
-- ALTER TABLE blog_posts ADD COLUMN related_engine VARCHAR(20) NULL DEFAULT NULL COMMENT '연관 엔진 (classic/square/cross/diamond/triangle/hexagon)' AFTER related_drawing_id;
-- ALTER TABLE blog_posts ADD COLUMN question VARCHAR(200) NOT NULL DEFAULT '' COMMENT '질문형 인덱스용 한 줄 질문' AFTER related_engine;
-- ALTER TABLE blog_series ADD COLUMN show_on_home TINYINT(1) NOT NULL DEFAULT 1 COMMENT '홈 인용 배너 노출 여부' AFTER tagline;
-- 2026-07-20 회원가입 약관·개인정보 동의 체크박스 추가에 따른 동의일시 기록 컬럼
-- ALTER TABLE users ADD COLUMN terms_agreed_at DATETIME NULL COMMENT '이용약관·개인정보처리방침 동의일시 (이메일 회원가입 시 체크박스 동의 기록, 소셜 로그인 가입은 NULL)' AFTER created_at;
-- ALTER TABLE users ADD COLUMN view_spec  TINYINT(1) NOT NULL DEFAULT 0 COMMENT '엔진 제작 시방서 열람 허용 (role과 별개, 회원별 개별 승인)' AFTER withdrawn_at;
-- ALTER TABLE users ADD COLUMN view_parts TINYINT(1) NOT NULL DEFAULT 0 COMMENT '엔진 부재목록 열람 허용 (role과 별개, 회원별 개별 승인)' AFTER view_spec;
-- ALTER TABLE users ADD COLUMN view_cost  TINYINT(1) NOT NULL DEFAULT 0 COMMENT '엔진 예산견적 상세내역 열람 허용 (role과 별개, 회원별 개별 승인)' AFTER view_parts;
-- ALTER TABLE users ADD COLUMN view_price    TINYINT(1) NOT NULL DEFAULT 0 COMMENT '엔진 예상가격 총액 열람 허용 (role과 별개, 회원별 개별 승인)' AFTER view_cost;
-- ALTER TABLE users ADD COLUMN view_leadtime TINYINT(1) NOT NULL DEFAULT 0 COMMENT '엔진 최소 납기 열람 허용 (role과 별개, 회원별 개별 승인)' AFTER view_price;
-- ALTER TABLE users ADD COLUMN view_shipping TINYINT(1) NOT NULL DEFAULT 0 COMMENT '엔진 배송비 안내문구 열람 허용 (role과 별개, 회원별 개별 승인)' AFTER view_leadtime;
-- ALTER TABLE users ADD COLUMN view_desc     TINYINT(1) NOT NULL DEFAULT 0 COMMENT '엔진 예상견적 설명(disclaimer) 열람 허용 (role과 별개, 회원별 개별 승인)' AFTER view_shipping;
-- ALTER TABLE users MODIFY COLUMN view_spec TINYINT(1) NOT NULL DEFAULT 1 COMMENT '엔진 제작 시방서 열람 허용 (role과 별개, 회원별 개별 승인) - 임시로 기본 1 (2026-07-07~)'; -- 기존 회원 전체도 UPDATE users SET view_spec=1로 함께 적용
-- ALTER TABLE users ADD COLUMN name_en VARCHAR(100) NULL AFTER name; -- 영문판 표기용 로마자 이름 (블로그 저자 표기 등, 비어 있으면 name으로 폴백) (2026-09-24)

-- 접속 통계 (1년 rolling)
CREATE TABLE IF NOT EXISTS page_views (
    id          INT UNSIGNED NOT NULL AUTO_INCREMENT,
    visited_at  DATETIME     NOT NULL DEFAULT NOW() COMMENT '방문일시',
    page        VARCHAR(120) NOT NULL               COMMENT '페이지 경로',
    user_id     INT UNSIGNED NULL                   COMMENT '로그인 유저 ID (비회원 NULL)',
    ip_hash     CHAR(8)      NOT NULL               COMMENT 'IP MD5 앞 8자 (UV 계산용)',
    ip          VARCHAR(45)  NULL                   COMMENT '방문자 IP',
    ua_hash     CHAR(8)      NULL                   COMMENT 'User-Agent MD5 앞 8자 (동일 IP 내 UA 로테이션 위장 크롤러 탐지용)',
    is_mobile   TINYINT(1)   NOT NULL DEFAULT 0     COMMENT '모바일 여부',
    status_code SMALLINT UNSIGNED NOT NULL DEFAULT 200 COMMENT 'HTTP 응답 코드 (404 등 — 인기 페이지 집계에서 제외용)',
    visitor_type VARCHAR(12) NULL                   COMMENT 'human/search_bot/ai_bot/preview_bot/other_bot, NULL=분류 전 (2026-11-08, ops/migrations/2026-11-08_visitor_type.sql)',
    bot_name    VARCHAR(30)  NULL                   COMMENT '봇 이름 (구글·네이버·Claude …)',
    ref_source  VARCHAR(12)  NULL                   COMMENT '사람의 유입 경로 google/naver/daum/bing/other_search/sns/internal/direct/other',
    js_ok       TINYINT(1)   NOT NULL DEFAULT 0     COMMENT '브라우저가 자바스크립트를 실행해 비콘을 보냈는지',
    PRIMARY KEY (id),
    KEY idx_pv_visited (visited_at),
    KEY idx_pv_date_page (visited_at, page),
    KEY idx_pv_ip_hash_time (ip_hash, visited_at),
    CONSTRAINT fk_pv_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='페이지 방문 통계 (1년 rolling)';
-- ============================================================

-- 2026-07-26 짧은 시간 내 같은 IP에서 UA가 바뀌는 위장 크롤러(UA 로테이션) 탐지용
-- ALTER TABLE page_views ADD COLUMN ua_hash CHAR(8) NULL COMMENT 'User-Agent MD5 앞 8자 (동일 IP 내 UA 로테이션 위장 크롤러 탐지용)' AFTER ip;
-- ALTER TABLE page_views ADD INDEX idx_pv_ip_hash_time (ip_hash, visited_at);

-- 접속통계 화면용 IP 위치 (2026-10-09)
-- 관리자가 접속통계 화면을 열 때 보이는 IP만 ip-api.com(무료)으로 조회해 여기에 저장한다.
-- 한 번 저장된 IP는 다시 외부에 묻지 않음. src/api/admin/ip_geo.php가 처음 호출될 때 자동 생성됨.
CREATE TABLE IF NOT EXISTS ip_geo (
    ip           VARCHAR(45)  NOT NULL COMMENT '방문자 IP',
    country      VARCHAR(80)  NOT NULL DEFAULT '' COMMENT '국가 (영문, ip-api.com 기준)',
    city         VARCHAR(80)  NOT NULL DEFAULT '' COMMENT '도시 (영문, 대략적 위치 — 통신사 장비 위치일 수 있음)',
    looked_up_at DATETIME     NOT NULL DEFAULT NOW() COMMENT '조회한 시각',
    PRIMARY KEY (ip)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='접속통계 화면용 IP 위치 — 한 번 조회한 IP는 다시 외부에 묻지 않음';

-- 사용자 테이블
CREATE TABLE IF NOT EXISTS users (
    id          INT UNSIGNED    NOT NULL AUTO_INCREMENT COMMENT '사용자 고유 ID',
    email         VARCHAR(255)    NOT NULL COMMENT '이메일 (로그인 아이디)',
    role          ENUM('s','m','a','u') NOT NULL DEFAULT 'u' COMMENT '권한: s=슈퍼, m=관리자, a=작가, u=회원',
    name            VARCHAR(100) NULL COMMENT '이름',
    phone           VARCHAR(30)  NULL COMMENT '연락처',
    address         VARCHAR(255) NULL COMMENT '배송지 주소',
    zipcode         VARCHAR(10)  NULL COMMENT '배송지 우편번호',
    address_detail  VARCHAR(100) NULL COMMENT '배송지 상세주소',
    company         VARCHAR(100) NULL COMMENT '(구) 회사명 필드 — company_name으로 대체됨, 하위호환용으로 남아있음',
    password_hash VARCHAR(255)    NOT NULL COMMENT '비밀번호 해시 (bcrypt)',
    created_at    DATETIME        NOT NULL DEFAULT NOW() COMMENT '가입일시',
    terms_agreed_at DATETIME      NULL COMMENT '이용약관·개인정보처리방침 동의일시 (이메일 회원가입 시 체크박스 동의 기록, 소셜 로그인 가입은 NULL)',
    last_login_at DATETIME        NULL COMMENT '최종 접속일시',
    last_login_ip VARCHAR(45)     NULL COMMENT '최종 접속 IP',
    withdrawn_at  DATETIME        NULL COMMENT '탈퇴일시 (NULL=정상, NOT NULL=탈퇴)',
    company_name            VARCHAR(100) NULL COMMENT '회사명',
    company_biz_no          VARCHAR(20)  NULL COMMENT '사업자등록번호',
    company_ceo             VARCHAR(100) NULL COMMENT '대표자명',
    company_phone           VARCHAR(30)  NULL COMMENT '대표 연락처',
    company_zipcode         VARCHAR(10)  NULL COMMENT '회사 우편번호',
    company_address         VARCHAR(255) NULL COMMENT '회사 주소',
    company_address_detail  VARCHAR(100) NULL COMMENT '회사 상세주소',
    company_biz_type        VARCHAR(100) NULL COMMENT '업태',
    company_biz_category    VARCHAR(100) NULL COMMENT '업종',
    view_spec     TINYINT(1)      NOT NULL DEFAULT 1 COMMENT '엔진 제작 시방서 열람 허용 (role과 별개, 회원별 개별 승인) - 임시로 기본 1 (2026-07-07~)',
    view_parts    TINYINT(1)      NOT NULL DEFAULT 0 COMMENT '엔진 부재목록 열람 허용 (role과 별개, 회원별 개별 승인)',
    view_cost     TINYINT(1)      NOT NULL DEFAULT 0 COMMENT '엔진 예산견적 상세내역 열람 허용 (role과 별개, 회원별 개별 승인)',
    view_price    TINYINT(1)      NOT NULL DEFAULT 0 COMMENT '엔진 예상가격 총액 열람 허용 (role과 별개, 회원별 개별 승인)',
    view_leadtime TINYINT(1)      NOT NULL DEFAULT 0 COMMENT '엔진 최소 납기 열람 허용 (role과 별개, 회원별 개별 승인)',
    view_shipping TINYINT(1)      NOT NULL DEFAULT 0 COMMENT '엔진 배송비 안내문구 열람 허용 (role과 별개, 회원별 개별 승인)',
    view_desc     TINYINT(1)      NOT NULL DEFAULT 0 COMMENT '엔진 예상견적 설명(disclaimer) 열람 허용 (role과 별개, 회원별 개별 승인)',
    PRIMARY KEY (id),
    UNIQUE KEY uq_users_email (email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='회원 정보';

-- 도면 테이블 (유저 + 타입 + 제목 단위로 1건)
-- 같은 유저가 같은 타입의 도면을 여러 제목으로 저장 가능
-- 제목(title)은 버전과 독립적으로 수정 가능 (버전 생성 없이 UPDATE)
CREATE TABLE IF NOT EXISTS drawings (
    id          INT UNSIGNED    NOT NULL AUTO_INCREMENT COMMENT '도면 고유 ID',
    user_id     INT UNSIGNED    NOT NULL COMMENT '소유 사용자 ID (users.id FK)',
    type        VARCHAR(64)     NOT NULL COMMENT '도면 종류 (예: classic, square, diamond, cross, triangle)',
    title       VARCHAR(100)    NOT NULL DEFAULT '' COMMENT '도면 제목 (유저가 직접 지정, 버전과 독립 관리)',
    pattern_category VARCHAR(40) NULL DEFAULT NULL COMMENT '전통 창호 패턴 분류 — pattern_categories.id를 문자열로 저장(CAST(... AS UNSIGNED)로 조인)',
    is_shared   TINYINT(1)      NOT NULL DEFAULT 0 COMMENT '공유 링크 on/off — 켜면 로그인 없이 drawing_id로 열람 가능(원본 실시간 반영, 뷰어는 fork로만 저장 가능)',
    created_at  DATETIME        NOT NULL DEFAULT NOW() COMMENT '최초 작성일시',
    updated_at    DATETIME        NOT NULL DEFAULT NOW() ON UPDATE NOW() COMMENT '최종 저장일시',
    thumbnail     MEDIUMTEXT      NULL COMMENT '썸네일 이미지 — 실제로는 base64가 아니라 /uploads/drawing_thumbs/ 아래 저장된 정적 파일의 공개 경로 문자열 (Drawing::persistThumbnail 참고)',
    work_time_sec INT UNSIGNED    NOT NULL DEFAULT 0 COMMENT '누적 작업 시간(초)',
    PRIMARY KEY (id),
    UNIQUE KEY uq_drawings_user_type_title (user_id, type, title),
    KEY idx_drawings_user_type (user_id, type),
    CONSTRAINT fk_drawings_user FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='도면 메타 정보 (제목별로 독립 관리)';

-- 전통 창호 패턴 분류 (정자살/완자살 등). drawings.pattern_category(코드 문자열)가 이 테이블의 id를 참조
-- ALTER TABLE pattern_categories ADD COLUMN code CHAR(3) NULL DEFAULT NULL COMMENT '평목 컬렉션 코드 체계 v1.0 계열 코드 (예: JEO, WAN) — 한글 첫 음절 로마자, library_patterns.slug 생성에 사용. 12계열 외 관리자 자유입력 카테고리는 NULL 허용' AFTER name, ADD UNIQUE KEY uq_pattern_categories_code (code)
-- ALTER TABLE works ADD COLUMN engine_key VARCHAR(20) NULL DEFAULT NULL COMMENT '이 작품에 쓰인 엔진 (classic/square/cross/diamond/triangle/hexagon), NULL=미지정 — 포트폴리오 카드 호버 아이콘에 사용' AFTER desc_color
CREATE TABLE IF NOT EXISTS pattern_categories (
    id         INT UNSIGNED     NOT NULL AUTO_INCREMENT,
    name       VARCHAR(40)      NOT NULL,
    code       CHAR(3)          NULL     DEFAULT NULL COMMENT '평목 컬렉션 코드 체계 v1.0 계열 코드 (예: JEO, WAN) — library_patterns.slug 생성에 사용. NULL이면 코드화 안 된 자유입력 카테고리',
    sort_order TINYINT UNSIGNED NOT NULL DEFAULT 0,
    is_active  TINYINT(1)       NOT NULL DEFAULT 1,
    PRIMARY KEY (id),
    UNIQUE KEY uq_pattern_categories_code (code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='전통 창호 패턴 카테고리';

-- 평목 컬렉션 코드 체계 v1.0 (2026-07-13 확정) — 계열 12종 시드. code(unique)로 매칭되므로 재실행해도 안전(중복 삽입 없음)
INSERT INTO pattern_categories (name, code, sort_order) VALUES
('세살',      'TTI', 1),
('귀갑살',    'GWI', 2),
('정자살',    'JEO', 3),
('범살',      'BEO', 4),
('완자살',    'WAN', 5),
('솟을살',    'SOT', 6),
('아자살',    'AJA', 7),
('숫대살',    'SUT', 8),
('빗살',      'BIT', 9),
('용자살',    'YON', 10),
('꽃살',      'KOT', 11),
('자체 창작', 'PYM', 12)
ON DUPLICATE KEY UPDATE code = VALUES(code);

-- 평목 컬렉션 코드 체계 v1.0 수식어(2자) 목록 — 계열 안에서 세부 구분용 (예: JEO-SE-001).
-- library_patterns 생성 시 어드민이 이 목록 중에서만 고를 수 있다 (자유 입력 아님).
CREATE TABLE IF NOT EXISTS pattern_modifiers (
    id         INT UNSIGNED     NOT NULL AUTO_INCREMENT,
    name       VARCHAR(40)      NOT NULL,
    code       CHAR(2)          NOT NULL COMMENT '한글 첫 음절 로마자 2자 (예: SE=세모, YU=육모)',
    sort_order TINYINT UNSIGNED NOT NULL DEFAULT 0,
    is_active  TINYINT(1)       NOT NULL DEFAULT 1,
    PRIMARY KEY (id),
    UNIQUE KEY uq_pattern_modifiers_code (code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='평목 컬렉션 코드 체계 v1.0 수식어 목록';

INSERT INTO pattern_modifiers (name, code, sort_order) VALUES
('세모', 'SE', 1),
('육모', 'YU', 2),
('새살', 'PM', 3),
('쇼지', 'JS', 4),
('쿠미꼬', 'JK', 5)
ON DUPLICATE KEY UPDATE code = VALUES(code);

-- 문의 메일 발송 이력 (rate limit용)
CREATE TABLE IF NOT EXISTS contact_log (
    id       INT UNSIGNED NOT NULL AUTO_INCREMENT,
    ip_hash  CHAR(8)      NOT NULL,
    name     VARCHAR(50)  NOT NULL DEFAULT '',
    email    VARCHAR(100) NOT NULL DEFAULT '',
    subject  VARCHAR(100) NOT NULL DEFAULT '',
    sent_at  DATETIME     NOT NULL DEFAULT NOW(),
    PRIMARY KEY (id),
    KEY idx_contact_ip_sent (ip_hash, sent_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='문의 메일 발송 이력';

-- blog_posts 테이블은 src/blog/index.php의 CREATE TABLE IF NOT EXISTS로 관리됨.
-- 2026-07-04 시맨틱 URL(slug) 지원 추가 (기존 DB):
-- ALTER TABLE blog_posts ADD COLUMN slug VARCHAR(200) NOT NULL DEFAULT '' AFTER title;
-- (기존 행 slug 백필 후) ALTER TABLE blog_posts ADD UNIQUE KEY uq_blog_posts_slug (slug);
-- 2026-07-04 하단 CTA 문구 (기존 DB):
-- ALTER TABLE blog_posts ADD COLUMN cta_text VARCHAR(200) NOT NULL DEFAULT '' AFTER summary;

-- 배경 이미지 테이블 (엔진별 사용자 업로드 배경)
-- 기존 DB에 컬럼 추가:
-- ALTER TABLE wallpapers ADD COLUMN version_saved_at INT UNSIGNED NULL COMMENT '소속 버전 savedAt (Unix초)' AFTER drawing_id;
-- ALTER TABLE wallpapers ADD KEY idx_wallpapers_version (drawing_id, version_saved_at);
CREATE TABLE IF NOT EXISTS wallpapers (
    id               INT UNSIGNED    NOT NULL AUTO_INCREMENT COMMENT '배경 고유 ID',
    user_id          INT UNSIGNED    NOT NULL COMMENT '소유 사용자 ID (users.id FK)',
    engine           VARCHAR(64)     NOT NULL DEFAULT '' COMMENT '엔진 구분 (예: classic, square, diamond, cross, triangle)',
    drawing_id       INT UNSIGNED    NULL COMMENT '소속 도면 ID (drawings.id FK, nullable)',
    filename         VARCHAR(255)    NOT NULL DEFAULT '' COMMENT '원본 파일명',
    filepath         VARCHAR(500)    NOT NULL DEFAULT '' COMMENT '저장 파일 경로 (/uploads/wallpapers/…)',
    created_at       DATETIME        NOT NULL DEFAULT NOW() COMMENT '업로드 일시',
    PRIMARY KEY (id),
    KEY idx_wallpapers_user_engine (user_id, engine),
    KEY idx_wallpapers_drawing (drawing_id),
    CONSTRAINT fk_wallpapers_user    FOREIGN KEY (user_id)    REFERENCES users(id)    ON DELETE CASCADE,
    CONSTRAINT fk_wallpapers_drawing FOREIGN KEY (drawing_id) REFERENCES drawings(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='엔진 배경 이미지';

CREATE TABLE IF NOT EXISTS renders (
    id         INT UNSIGNED    NOT NULL AUTO_INCREMENT COMMENT '렌더링 고유 ID',
    user_id    INT UNSIGNED    NOT NULL COMMENT '소유 사용자 ID (users.id FK)',
    engine     VARCHAR(20)     NOT NULL COMMENT '엔진 구분 (classic/square/cross/diamond/triangle/hexagon)',
    filepath   VARCHAR(500)    NOT NULL COMMENT '저장 파일 경로 (/uploads/renders/…)',
    created_at DATETIME        NOT NULL DEFAULT NOW() COMMENT '렌더링 완료 일시',
    PRIMARY KEY (id),
    KEY idx_renders_user_created (user_id, created_at),
    CONSTRAINT fk_renders_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='AI 렌더링 결과 이미지 (사용자당 최대 300장)';

-- 페이지 SEO 메타데이터
CREATE TABLE IF NOT EXISTS page_meta (
    id          INT UNSIGNED  NOT NULL AUTO_INCREMENT,
    path        VARCHAR(120)  NOT NULL COMMENT 'URL 경로 (PHP_SELF 기준)',
    title       VARCHAR(200)  NOT NULL DEFAULT '',
    title_en    VARCHAR(255)  NOT NULL DEFAULT '' COMMENT '영문 값. 비어 있으면 화면에서 한글로 자동 폴백(src/lib/i18n.php의 db_field())',
    description VARCHAR(320)  NOT NULL DEFAULT '',
    description_en VARCHAR(500) NOT NULL DEFAULT '' COMMENT '영문 값. 비어 있으면 화면에서 한글로 자동 폴백(src/lib/i18n.php의 db_field())',
    keywords    VARCHAR(500)  NOT NULL DEFAULT '',
    keywords_en VARCHAR(500)  NOT NULL DEFAULT '' COMMENT '영문 값. 비어 있으면 화면에서 한글로 자동 폴백(src/lib/i18n.php의 db_field())',
    og_image    VARCHAR(500)  NOT NULL DEFAULT '',
    updated_at  DATETIME      NOT NULL DEFAULT NOW() ON UPDATE NOW(),
    PRIMARY KEY (id),
    UNIQUE KEY uq_meta_path (path)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='페이지 SEO 메타데이터';

-- 라이브러리 패턴 카드
-- (기존 library_categories 테이블을 대체: RENAME TABLE library_categories TO library_patterns; 후 컬럼 추가)
CREATE TABLE IF NOT EXISTS library_patterns (
    id          INT UNSIGNED      NOT NULL AUTO_INCREMENT,
    slug        VARCHAR(60)       NOT NULL DEFAULT '' COMMENT '시맨틱 URL slug. pattern_category가 코드화된 계열(pattern_categories.code)이면 평목 컬렉션 코드 체계 v1.0 형식으로 생성됨: {계열3자}(-{수식어2자})?-{일련번호3자리} 소문자 (예: jeo-001, wan-gb-002). 미분류거나 코드 없는 카테고리면 랜덤 hex 유지. 생성 시점에 확정, 이후 카테고리/수식어를 바꿔도 재생성 안 함(공유 URL 보존)',
    name_ko     VARCHAR(80)       NOT NULL DEFAULT '' COMMENT '패턴 이름 (예: 정자살)',
    drawing_id  INT UNSIGNED      NULL               COMMENT '연결 도면 (drawings.id FK)',
    pattern_category INT UNSIGNED NULL              COMMENT '컬렉션 "모양" 필터용 분류 — pattern_categories.id 참조',
    image_path  VARCHAR(500)      NOT NULL DEFAULT '' COMMENT '대표 이미지 경로 (/uploads/library/…)',
    sort_order  SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    is_active   TINYINT(1)        NOT NULL DEFAULT 1,
    created_at  DATETIME          NOT NULL DEFAULT NOW(),
    PRIMARY KEY (id),
    UNIQUE KEY uq_cat_slug (slug),
    KEY idx_lp_drawing (drawing_id),
    CONSTRAINT fk_lp_drawing FOREIGN KEY (drawing_id) REFERENCES drawings(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='라이브러리 패턴 카드';

-- 라이브러리 패턴 좋아요 (개인별)
CREATE TABLE IF NOT EXISTS library_likes (
    id         INT UNSIGNED NOT NULL AUTO_INCREMENT,
    user_id    INT UNSIGNED NOT NULL,
    pattern_id INT UNSIGNED NOT NULL,
    created_at DATETIME     NOT NULL DEFAULT NOW(),
    PRIMARY KEY (id),
    UNIQUE KEY uq_like (user_id, pattern_id),
    KEY idx_like_user (user_id),
    CONSTRAINT fk_like_user    FOREIGN KEY (user_id)    REFERENCES users(id)            ON DELETE CASCADE,
    CONSTRAINT fk_like_pattern FOREIGN KEY (pattern_id) REFERENCES library_patterns(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='라이브러리 패턴 좋아요';

-- 라이브러리 패턴 키워드 (검색 + 카테고리 필터 통합)
CREATE TABLE IF NOT EXISTS library_keywords (
    id          INT UNSIGNED NOT NULL AUTO_INCREMENT,
    pattern_id  INT UNSIGNED NOT NULL COMMENT 'library_patterns.id FK',
    keyword     VARCHAR(60)  NOT NULL COMMENT '키워드 하나 (예: 중문, geosil, 현관문)',
    PRIMARY KEY (id),
    KEY idx_lkw_pattern (pattern_id),
    KEY idx_lkw_keyword (keyword),
    CONSTRAINT fk_lkw_pattern FOREIGN KEY (pattern_id) REFERENCES library_patterns(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='라이브러리 패턴 검색/필터 키워드';

-- 사용자 보드 (컬렉션 패턴 모음)
CREATE TABLE IF NOT EXISTS boards (
    id         INT UNSIGNED NOT NULL AUTO_INCREMENT,
    user_id    INT UNSIGNED NOT NULL,
    name       VARCHAR(100) NOT NULL,
    created_at DATETIME     NOT NULL DEFAULT NOW(),
    PRIMARY KEY (id),
    KEY idx_boards_user (user_id),
    CONSTRAINT fk_boards_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='사용자 보드';

-- 보드 패턴 항목
CREATE TABLE IF NOT EXISTS board_items (
    id         INT UNSIGNED NOT NULL AUTO_INCREMENT,
    board_id   INT UNSIGNED NOT NULL,
    pattern_id INT UNSIGNED NOT NULL,
    created_at DATETIME     NOT NULL DEFAULT NOW(),
    PRIMARY KEY (id),
    UNIQUE KEY uq_board_item (board_id, pattern_id),
    KEY idx_bi_board (board_id),
    CONSTRAINT fk_bi_board   FOREIGN KEY (board_id)   REFERENCES boards(id)           ON DELETE CASCADE,
    CONSTRAINT fk_bi_pattern FOREIGN KEY (pattern_id) REFERENCES library_patterns(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='보드 패턴 항목';

-- 메인 페이지 공간 카드
CREATE TABLE IF NOT EXISTS space_cards (
    id               INT UNSIGNED      NOT NULL AUTO_INCREMENT,
    label            VARCHAR(50)       NOT NULL DEFAULT '' COMMENT '카드 라벨 (예: 중문)',
    image_url        VARCHAR(500)      NOT NULL DEFAULT '' COMMENT '이미지 URL 또는 /uploads/ 경로',
    collection_query VARCHAR(100)      NOT NULL DEFAULT '' COMMENT '컬렉션 검색어 (?q=)',
    sort_order       SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    is_active        TINYINT(1)        NOT NULL DEFAULT 1,
    created_at       DATETIME          NOT NULL DEFAULT NOW(),
    PRIMARY KEY (id),
    KEY idx_sc_sort (sort_order, is_active)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='메인 페이지 공간 카드';

INSERT IGNORE INTO space_cards (id, label, image_url, collection_query, sort_order) VALUES
(1,  '중문',   'https://picsum.photos/seed/sp01/600/400', '중문',   0),
(2,  '거실',   'https://picsum.photos/seed/sp02/600/400', '거실',   1),
(3,  '카페',   'https://picsum.photos/seed/sp03/600/400', '카페',   2),
(4,  '침실',   'https://picsum.photos/seed/sp04/600/400', '침실',   3),
(5,  '서재',   'https://picsum.photos/seed/sp05/600/400', '서재',   4),
(6,  '현관',   'https://picsum.photos/seed/sp06/600/400', '현관',   5),
(7,  '다실',   'https://picsum.photos/seed/sp07/600/400', '다실',   6),
(8,  '한옥',   'https://picsum.photos/seed/sp08/600/400', '한옥',   7),
(9,  '주방',   'https://picsum.photos/seed/sp09/600/400', '주방',   8),
(10, '갤러리', 'https://picsum.photos/seed/sp10/600/400', '갤러리', 9);

-- 메인 히어로 캐러셀 슬라이드
CREATE TABLE IF NOT EXISTS hero_slides (
    id        INT UNSIGNED NOT NULL AUTO_INCREMENT,
    title     VARCHAR(120) NOT NULL DEFAULT '',
    title_en  VARCHAR(120) NOT NULL DEFAULT '' COMMENT '영문 값. 비어 있으면 화면에서 한글로 자동 폴백(src/lib/i18n.php의 db_field())',
    subtitle  VARCHAR(255) NOT NULL DEFAULT '',
    subtitle_en VARCHAR(255) NOT NULL DEFAULT '' COMMENT '영문 값. 비어 있으면 화면에서 한글로 자동 폴백(src/lib/i18n.php의 db_field())',
    image_url VARCHAR(512) NOT NULL DEFAULT '',
    sort_order SMALLINT    NOT NULL DEFAULT 0,
    is_active TINYINT(1)   NOT NULL DEFAULT 1,
    PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='메인 페이지 최상단 히어로 캐러셀 슬라이드';

-- 메인 페이지 "스튜디오 소개" 카드 (엔진별 1장, engine_key로 매칭)
CREATE TABLE IF NOT EXISTS studio_cards (
    id          INT          NOT NULL AUTO_INCREMENT,
    engine_key  VARCHAR(20)  NOT NULL COMMENT '엔진명 (classic/square/cross/diamond/triangle/hexagon)',
    title       VARCHAR(100) NOT NULL,
    description TEXT         NULL,
    image_url   VARCHAR(500) NULL,
    sort_order  INT          NOT NULL DEFAULT 0,
    is_active   TINYINT(1)   NOT NULL DEFAULT 1,
    PRIMARY KEY (id),
    UNIQUE KEY engine_key (engine_key)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='메인 페이지 "스튜디오 소개" 6개 엔진 카드 (엔진당 1행, engine_key로 고정 매칭)';

-- 컬렉션 페이지 "공간" 드롭다운 필터는 우리살/새살/일본살 3분류 체계로 대체되어 폐지됨.
-- 기존 collection_space_filters 테이블은 운영 DB에 남아있으나(수동 정리 필요 시 별도 DROP) 신규 설치 시 더는 생성하지 않음.

-- 사이트 설정 (OAuth 키 등)
CREATE TABLE IF NOT EXISTS site_config (
    key_name   VARCHAR(80) NOT NULL,
    value      TEXT        NOT NULL COMMENT 'TEXT 컬럼이라 DEFAULT 지정 불가 (MySQL 제약) — INSERT 시 항상 명시적으로 값을 넣어야 함',
    updated_at DATETIME    NOT NULL DEFAULT NOW() ON UPDATE NOW(),
    PRIMARY KEY (key_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='사이트 설정 (OAuth 키 등)';

-- 범용 key/value 사이트 설정 (site_config와 별도)
CREATE TABLE IF NOT EXISTS site_settings (
    setting_key   VARCHAR(100) NOT NULL,
    setting_value VARCHAR(500) NOT NULL DEFAULT '',
    PRIMARY KEY (setting_key)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='범용 key/value 사이트 설정';

-- SNS OAuth 연결 이력
CREATE TABLE IF NOT EXISTS user_oauth (
    id          INT UNSIGNED NOT NULL AUTO_INCREMENT,
    user_id     INT UNSIGNED NOT NULL,
    provider    VARCHAR(20)  NOT NULL COMMENT 'google|kakao|naver',
    created_at  DATETIME     NOT NULL DEFAULT NOW(),
    PRIMARY KEY (id),
    UNIQUE KEY uq_oauth (user_id, provider),
    KEY idx_oauth_user (user_id),
    CONSTRAINT fk_oauth_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='SNS OAuth 연결 이력';

-- 비밀번호 재설정 토큰
CREATE TABLE IF NOT EXISTS password_resets (
    id         INT UNSIGNED NOT NULL AUTO_INCREMENT,
    token      CHAR(64)     NOT NULL COMMENT 'bin2hex(random_bytes(32))',
    user_id    INT UNSIGNED NOT NULL,
    expires_at DATETIME     NOT NULL,
    created_at DATETIME     NOT NULL DEFAULT NOW(),
    PRIMARY KEY (id),
    UNIQUE KEY uq_pr_token (token),
    KEY idx_pr_user (user_id),
    CONSTRAINT fk_pr_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='비밀번호 재설정 토큰 (1시간 유효)';

-- 도면 버전 테이블 (한 도면의 저장 이력)
CREATE TABLE IF NOT EXISTS drawing_versions (
    id          INT UNSIGNED    NOT NULL AUTO_INCREMENT COMMENT '버전 고유 ID',
    drawing_id  INT UNSIGNED    NOT NULL COMMENT '소속 도면 ID (drawings.id FK)',
    params      JSON            NOT NULL COMMENT '설계 파라미터 (JSON)',
    saved_at    DATETIME        NOT NULL DEFAULT NOW() COMMENT '버전 저장일시',
    PRIMARY KEY (id),
    KEY idx_drawing (drawing_id),
    KEY idx_dv_drawing_saved (drawing_id, saved_at),
    CONSTRAINT fk_drawing_versions_drawing FOREIGN KEY (drawing_id) REFERENCES drawings (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='도면 버전 이력';

-- 도면에 첨부되는 개별 리소스(문양/배경 등 원본 자산). type으로 종류 구분
CREATE TABLE IF NOT EXISTS drawing_assets (
    id         INT UNSIGNED NOT NULL AUTO_INCREMENT,
    drawing_id INT UNSIGNED NOT NULL,
    type       VARCHAR(30)  NOT NULL COMMENT '자산 종류',
    src        MEDIUMTEXT   NOT NULL COMMENT '자산 데이터 (data URI 등)',
    created_at DATETIME     NOT NULL DEFAULT NOW(),
    PRIMARY KEY (id),
    KEY idx_drawing_type (drawing_id, type),
    CONSTRAINT drawing_assets_ibfk_1 FOREIGN KEY (drawing_id) REFERENCES drawings (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='도면에 첨부된 개별 자산(문양/배경 등) — drawing_versions.params의 JSON 스냅샷과 별개로 원본을 보관';

-- 도면 PNG/PDF 내보내기 로그 (mypage 도면관리 "내보내기 내역" 모달에서 조회)
CREATE TABLE IF NOT EXISTS drawing_export_logs (
    id           INT UNSIGNED NOT NULL AUTO_INCREMENT,
    user_id      INT UNSIGNED NOT NULL,
    drawing_id   INT UNSIGNED NULL,
    engine       VARCHAR(20)  NOT NULL DEFAULT '',
    format       ENUM('png','pdf') NOT NULL,
    drawing_name VARCHAR(100) NOT NULL DEFAULT '',
    version      VARCHAR(10)  NOT NULL DEFAULT '',
    created_at   DATETIME     NOT NULL DEFAULT NOW(),
    PRIMARY KEY (id),
    KEY idx_del_user (user_id, created_at),
    KEY idx_del_drawing (drawing_id, created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='도면 PNG/PDF 내보내기 로그';

-- ── 컬러 스와치 ─────────────────────────────────────────────
-- 울거미·살·문틀 색상 팝업(6개 엔진 공통)에 뜨는 색. 어드민 '컬러 팔레트 관리'에서 편집.
-- 2026-09-30 brand 컬럼 추가 (기존 DB):
-- ALTER TABLE color_swatches ADD COLUMN brand VARCHAR(30) NOT NULL DEFAULT '' AFTER group_name;
CREATE TABLE IF NOT EXISTS color_swatches (
    id          INT UNSIGNED NOT NULL AUTO_INCREMENT,
    group_name  VARCHAR(50)  NOT NULL COMMENT '그룹명 = 에디터 색상 팝업의 소제목 (예: AURO 930 유성, 천연오일)',
    brand       VARCHAR(30)  NOT NULL DEFAULT '' COMMENT '제조사 표기 (예: AURO). 에디터 색상 버튼에 "AURO 930-06"처럼 코드 앞에 붙어 고객에게 노출됨. 비우면 코드만 표시',
    sort_order  SMALLINT     NOT NULL DEFAULT 0 COMMENT '그룹 내 정렬 순서',
    code        VARCHAR(20)  NOT NULL COMMENT '색상 코드 (예: 930-00)',
    name        VARCHAR(50)  NOT NULL COMMENT '색상 이름',
    hex         CHAR(7)      NOT NULL COMMENT '헥스 코드 (#rrggbb)',
    is_active   TINYINT(1)   NOT NULL DEFAULT 1,
    PRIMARY KEY (id),
    KEY idx_color_group (group_name, sort_order)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='엔진 공통 컬러 팔레트';

-- 완성 작품 갤러리
-- 2026-07-04 시맨틱 URL(slug) 지원 추가 (기존 DB):
-- ALTER TABLE works ADD COLUMN slug VARCHAR(200) NOT NULL DEFAULT '' AFTER title;
-- (기존 행 slug 백필 후) ALTER TABLE works ADD UNIQUE KEY uq_works_slug (slug);
CREATE TABLE IF NOT EXISTS works (
    id          INT UNSIGNED      NOT NULL AUTO_INCREMENT,
    title       VARCHAR(100)      NOT NULL DEFAULT '',
    title_en    VARCHAR(100)      NOT NULL DEFAULT '' COMMENT '영문 값. 비어 있으면 화면에서 한글로 자동 폴백(src/lib/i18n.php의 db_field())',
    slug        VARCHAR(200)      NOT NULL DEFAULT '',
    description VARCHAR(300)      NOT NULL DEFAULT '',
    description_en VARCHAR(300)   NOT NULL DEFAULT '' COMMENT '영문 값. 비어 있으면 화면에서 한글로 자동 폴백(src/lib/i18n.php의 db_field())',
    alt_text    VARCHAR(200)      NOT NULL DEFAULT '' COMMENT '대표 이미지 설명(img alt) — 검색엔진·화면낭독기가 읽는 글. 비우면 제목을 씀. 예: 정자살 미서기 창호를 단 한옥 거실',
    alt_text_en VARCHAR(200)      NOT NULL DEFAULT '' COMMENT 'alt_text의 영문 값. 비어 있으면 한글로 폴백',
    image_url   VARCHAR(500)      NOT NULL DEFAULT '',
    sort_order  SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    is_active   TINYINT(1)        NOT NULL DEFAULT 1,
    created_at  DATETIME          NOT NULL DEFAULT NOW(),
    panel_bg    VARCHAR(20)       NOT NULL DEFAULT '#111111' COMMENT '카드 배경색',
    title_color VARCHAR(20)       NOT NULL DEFAULT '#ffffff' COMMENT '카드 제목 색상',
    desc_color  VARCHAR(20)       NOT NULL DEFAULT '#888888' COMMENT '카드 설명 색상',
    engine_key  VARCHAR(20)       NULL     DEFAULT NULL COMMENT '이 작품에 쓰인 엔진 (classic/square/cross/diamond/triangle/hexagon), NULL=미지정 — 포트폴리오 카드 호버 아이콘에 사용',
    icon_svg    MEDIUMTEXT        NULL     DEFAULT NULL COMMENT '업로드한 커스텀 아이콘 SVG (살균된 마크업 원문, NULL=없음 — 있으면 카드에 사진 대신 표시, CSS로 색 컨트롤 가능)',
    PRIMARY KEY (id),
    UNIQUE KEY uq_works_slug (slug),
    KEY idx_works_sort (sort_order, is_active)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='완성 작품 갤러리';
-- 2026-10-18 포트폴리오 이미지 설명(alt)을 제목과 분리 — 제목이 '거실'처럼 겹쳐 alt가 반복되던 문제
-- ALTER TABLE works ADD COLUMN alt_text VARCHAR(200) NOT NULL DEFAULT '' COMMENT '대표 이미지 설명(img alt) — 검색엔진·화면낭독기가 읽는 글. 비우면 제목을 씀' AFTER description_en,
--                   ADD COLUMN alt_text_en VARCHAR(200) NOT NULL DEFAULT '' COMMENT 'alt_text의 영문 값. 비어 있으면 한글로 폴백' AFTER alt_text;
-- 2026-08-14 카드 커스텀 아이콘 SVG 업로드 (포트폴리오 디자인 실험용)
-- ALTER TABLE works ADD COLUMN icon_svg MEDIUMTEXT NULL DEFAULT NULL COMMENT '업로드한 커스텀 아이콘 SVG (살균된 마크업 원문, NULL=없음 — 있으면 카드에 사진 대신 표시, CSS로 색 컨트롤 가능)' AFTER engine_key;

-- 작품 상세 이미지 (works.id 참조, FK 제약은 없음 — 애플리케이션 레벨로만 연결)
CREATE TABLE IF NOT EXISTS work_images (
    id         INT UNSIGNED      NOT NULL AUTO_INCREMENT,
    work_id    INT UNSIGNED      NOT NULL,
    image_url  VARCHAR(500)      NOT NULL DEFAULT '',
    sort_order SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    panel_bg   VARCHAR(20)       NULL     DEFAULT NULL COMMENT '이 서브 이미지로 넘어갈 때 적용할 모달 배경색, NULL=작품 대표 panel_bg 사용',
    font_color VARCHAR(20)       NULL     DEFAULT NULL COMMENT '이 서브 이미지로 넘어갈 때 적용할 제목/설명 글자색(공통), NULL=작품 대표 title_color/desc_color 사용',
    PRIMARY KEY (id),
    KEY idx_work_images_work (work_id, sort_order)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='작품 상세 페이지에 나열되는 추가 이미지 (works.image_url은 대표 이미지 1장, 이 테이블은 상세 갤러리)';
-- 2026-08-15 서브 이미지별 모달 배경색 (디테일뷰에서 썸네일 넘길 때 배경도 같이 전환)
-- ALTER TABLE work_images ADD COLUMN panel_bg VARCHAR(20) NULL DEFAULT NULL COMMENT '이 서브 이미지로 넘어갈 때 적용할 모달 배경색, NULL=작품 대표 panel_bg 사용' AFTER sort_order;
-- 2026-08-15 서브 이미지별 글자색(제목/설명 공통 하나로)
-- ALTER TABLE work_images ADD COLUMN font_color VARCHAR(20) NULL DEFAULT NULL COMMENT '이 서브 이미지로 넘어갈 때 적용할 제목/설명 글자색(공통), NULL=작품 대표 title_color/desc_color 사용' AFTER panel_bg;

-- 작품 태그 목록. src/api/admin/work_tags.php가 자체적으로 CREATE TABLE IF NOT EXISTS를 실행해 부트스트랩하므로
-- 여기 없어도 동작하지만, DB 전체 구조 문서화를 위해 함께 기록
CREATE TABLE IF NOT EXISTS work_tags (
    id         INT UNSIGNED      NOT NULL AUTO_INCREMENT,
    name       VARCHAR(50)       NOT NULL DEFAULT '',
    sort_order SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    is_active  TINYINT(1)        NOT NULL DEFAULT 1,
    created_at DATETIME          NOT NULL DEFAULT NOW(),
    PRIMARY KEY (id),
    KEY idx_wt_sort (sort_order, is_active)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='작품 갤러리 필터용 태그 목록 (works와 직접 FK 연결 없이 어드민 화면 필터 UI용으로만 존재)';

-- FAQ
CREATE TABLE IF NOT EXISTS faqs (
    id          INT UNSIGNED      NOT NULL AUTO_INCREMENT,
    question    VARCHAR(255)      NOT NULL DEFAULT '' COMMENT '질문',
    answer      TEXT              NOT NULL COMMENT '답변',
    sort_order  SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    is_active   TINYINT(1)        NOT NULL DEFAULT 1,
    show_on_main TINYINT(1)       NOT NULL DEFAULT 0 COMMENT '메인페이지 노출',
    created_at  DATETIME          NOT NULL DEFAULT NOW(),
    PRIMARY KEY (id),
    KEY idx_faqs_sort (sort_order, is_active)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='자주 묻는 질문';

-- 초기 데이터 — AURO COLOURS FOR LIFE Holzlasur Nr. 560 (수성) 65색, 2026-09-30 auro.de/colours-for-life 기준.
-- hex는 AURO 사이트의 공식 표시색. 560은 색마다 숫자코드가 없고 AURO 주문번호가 "5600000 PG1 valentine 0.75 Liter"처럼
-- 제품번호+색이름이라 code를 "560 색이름"으로 둠 (투명만 공식 번호 560-01). 65색 전부 가격그룹 PG1.
INSERT IGNORE INTO color_swatches (group_name, brand, sort_order, code, name, hex) VALUES
('AURO 560 수성', 'AURO', 1, '560 valentine', '발렌타인', '#983b12'),
('AURO 560 수성', 'AURO', 2, '560 mahogany', '마호가니', '#884220'),
('AURO 560 수성', 'AURO', 3, '560 wine', '와인', '#83381e'),
('AURO 560 수성', 'AURO', 4, '560 lava', '용암', '#d46d28'),
('AURO 560 수성', 'AURO', 5, '560 pumpkin', '호박', '#d6911d'),
('AURO 560 수성', 'AURO', 6, '560 melon ice', '멜론 아이스', '#eeaa63'),
('AURO 560 수성', 'AURO', 7, '560 carrot', '당근', '#fea235'),
('AURO 560 수성', 'AURO', 8, '560 goldfish', '금붕어', '#da7c29'),
('AURO 560 수성', 'AURO', 9, '560 bumblebee', '호박벌', '#fbd10e'),
('AURO 560 수성', 'AURO', 10, '560 banana', '바나나', '#fce30e'),
('AURO 560 수성', 'AURO', 11, '560 lemonade', '레모네이드', '#ffe87b'),
('AURO 560 수성', 'AURO', 12, '560 deep forest', '깊은 숲', '#24755b'),
('AURO 560 수성', 'AURO', 13, '560 greenland', '그린란드', '#5e945b'),
('AURO 560 수성', 'AURO', 14, '560 basil leaf', '바질잎', '#9aa642'),
('AURO 560 수성', 'AURO', 15, '560 avocado', '아보카도', '#8e9931'),
('AURO 560 수성', 'AURO', 16, '560 grasshopper', '메뚜기', '#bbd58c'),
('AURO 560 수성', 'AURO', 17, '560 hemp', '대마', '#7a9d36'),
('AURO 560 수성', 'AURO', 18, '560 palm tree', '야자수', '#4b6c31'),
('AURO 560 수성', 'AURO', 19, '560 midnight green', '한밤 초록', '#516833'),
('AURO 560 수성', 'AURO', 20, '560 jungle', '정글', '#5f6032'),
('AURO 560 수성', 'AURO', 21, '560 botany', '보타니', '#706941'),
('AURO 560 수성', 'AURO', 22, '560 matcha', '말차', '#d7de42'),
('AURO 560 수성', 'AURO', 23, '560 earth', '어스', '#96cddf'),
('AURO 560 수성', 'AURO', 24, '560 water bubble', '물방울', '#b3cee1'),
('AURO 560 수성', 'AURO', 25, '560 pigeon', '비둘기', '#629aa1'),
('AURO 560 수성', 'AURO', 26, '560 mystic', '미스틱', '#2d80a6'),
('AURO 560 수성', 'AURO', 27, '560 navy', '네이비', '#115296'),
('AURO 560 수성', 'AURO', 28, '560 denim', '데님', '#228b80'),
('AURO 560 수성', 'AURO', 29, '560 royal blue', '로열 블루', '#67a7a6'),
('AURO 560 수성', 'AURO', 30, '560 light blue', '연하늘', '#c8f3e9'),
('AURO 560 수성', 'AURO', 31, '560 turquoise', '터키석', '#2fbda3'),
('AURO 560 수성', 'AURO', 32, '560 yacht', '요트', '#95bbac'),
('AURO 560 수성', 'AURO', 33, '560 purple', '보라', '#ab899f'),
('AURO 560 수성', 'AURO', 34, '560 cherry blossom', '벚꽃', '#b88581'),
('AURO 560 수성', 'AURO', 35, '560 cotton candy', '솜사탕', '#ebc6f2'),
('AURO 560 수성', 'AURO', 36, '560 flowerista', '플라워리스타', '#c8c6e0'),
('AURO 560 수성', 'AURO', 37, '560 palisander', '자단', '#564023'),
('AURO 560 수성', 'AURO', 38, '560 iced coffee', '아이스커피', '#6a4f38'),
('AURO 560 수성', 'AURO', 39, '560 bear', '곰', '#6c422b'),
('AURO 560 수성', 'AURO', 40, '560 brunette', '브루넷', '#934b1b'),
('AURO 560 수성', 'AURO', 41, '560 peanut butter', '땅콩버터', '#a7743e'),
('AURO 560 수성', 'AURO', 42, '560 umbra', '엄버', '#936732'),
('AURO 560 수성', 'AURO', 43, '560 bangkirai', '방킬라이', '#9a6527'),
('AURO 560 수성', 'AURO', 44, '560 walnut', '호두', '#a86b1d'),
('AURO 560 수성', 'AURO', 45, '560 chestnut', '밤나무', '#c77c11'),
('AURO 560 수성', 'AURO', 46, '560 teak', '티크', '#c88019'),
('AURO 560 수성', 'AURO', 47, '560 caramel', '캐러멜', '#c98720'),
('AURO 560 수성', 'AURO', 48, '560 larch', '낙엽송', '#c28a31'),
('AURO 560 수성', 'AURO', 49, '560 oak', '참나무', '#a6782a'),
('AURO 560 수성', 'AURO', 50, '560 pine', '소나무', '#ba8327'),
('AURO 560 수성', 'AURO', 51, '560 light oak', '밝은 참나무', '#cc8712'),
('AURO 560 수성', 'AURO', 52, '560 fossil', '화석', '#aeaeb0'),
('AURO 560 수성', 'AURO', 53, '560 thunder', '천둥', '#909298'),
('AURO 560 수성', 'AURO', 54, '560 metallic', '메탈릭', '#7c7879'),
('AURO 560 수성', 'AURO', 55, '560 dark night', '어두운 밤', '#4d4543'),
('AURO 560 수성', 'AURO', 56, '560 space grey', '스페이스 그레이', '#474747'),
('AURO 560 수성', 'AURO', 57, '560 classic', '클래식', '#d7d2d6'),
('AURO 560 수성', 'AURO', 58, '560 moon rock', '월석', '#babdcc'),
('AURO 560 수성', 'AURO', 59, '560 copper grey', '구리 회색', '#bbb9c6'),
('AURO 560 수성', 'AURO', 60, '560 desert grey', '사막 회색', '#b9afaa'),
('AURO 560 수성', 'AURO', 61, '560 gold grey', '금빛 회색', '#91826d'),
('AURO 560 수성', 'AURO', 62, '560 iron', '철', '#928e83'),
('AURO 560 수성', 'AURO', 63, '560-01', '투명', '#ebeadf'),
('AURO 560 수성', 'AURO', 64, '560 feather', '깃털', '#ffffff'),
('AURO 560 수성', 'AURO', 65, '560 coconut', '코코넛', '#f7f4d3');

-- 초기 데이터 — AURO Holzlasur Classic Nr. 930 (유성) 컬러차트 기준 (Stand 05_2020).
-- hex는 AURO 공식 PDF 컬러차트의 나무결 스와치 평균색을 추출한 값 (실물 도장색과 다를 수 있음)
-- 930-08(녹색)은 현행 차트에 없어 운영DB에선 is_active=0으로 남겨둠
INSERT IGNORE INTO color_swatches (group_name, brand, sort_order, code, name, hex) VALUES
('AURO 930 유성', 'AURO', 1,  '930-00', '투명',      '#edc887'),
('AURO 930 유성', 'AURO', 2,  '930-23', '흰색',      '#eddfd2'),
('AURO 930 유성', 'AURO', 3,  '930-01', '황토노랑',  '#c98c08'),
('AURO 930 유성', 'AURO', 4,  '930-02', '오렌지',    '#ce721c'),
('AURO 930 유성', 'AURO', 5,  '930-32', '밝은 갈색', '#8b601a'),
('AURO 930 유성', 'AURO', 6,  '930-05', '황토갈색',  '#723c09'),
('AURO 930 유성', 'AURO', 7,  '930-33', '엄버',      '#6a4113'),
('AURO 930 유성', 'AURO', 8,  '930-04', '적갈색',    '#8e3a21'),
('AURO 930 유성', 'AURO', 9,  '930-34', '갈색',      '#773724'),
('AURO 930 유성', 'AURO', 10, '930-20', '진한 빨강', '#860e10'),
('AURO 930 유성', 'AURO', 11, '930-06', '중간 갈색', '#4f2b13'),
('AURO 930 유성', 'AURO', 12, '930-22', '진한 갈색', '#4f2312'),
('AURO 930 유성', 'AURO', 13, '930-11', '회색',      '#7b776c'),
('AURO 930 유성', 'AURO', 14, '930-10', '검정',      '#272726');
INSERT IGNORE INTO color_swatches (group_name, sort_order, code, name, hex) VALUES
-- 천연오일
('천연오일', 1, 'NO-01', '자연',    '#e2c98a'),
('천연오일', 2, 'NO-02', '소나무',  '#c8952a'),
('천연오일', 3, 'NO-03', '참나무',  '#a06828'),
('천연오일', 4, 'NO-04', '느티나무','#8c4e22'),
('천연오일', 5, 'NO-05', '호두',    '#6a3518'),
('천연오일', 6, 'NO-06', '체리',    '#7a2e18'),
('천연오일', 7, 'NO-07', '황칠',    '#b8880a'),
('천연오일', 8, 'NO-08', '옻칠',    '#1c0c06'),
('천연오일', 9, 'NO-09', '먹',      '#28241e');

-- 기존 DB에 컬럼 추가할 경우 아래 ALTER 실행 (orders 테이블에 납기/배송/썸네일/버전 필드 추가)
-- ALTER TABLE orders ADD COLUMN version_label       VARCHAR(50)  NULL COMMENT '주문 시점 도면 버전 표시 텍스트' AFTER title;
-- ALTER TABLE orders ADD COLUMN thumbnail            MEDIUMTEXT   NULL COMMENT '주문 시점 도면 썸네일 (data:image/jpeg;base64,…)' AFTER version_label;
-- ALTER TABLE orders ADD COLUMN due_date             DATE         NULL COMMENT '납기 희망일' AFTER company_name;
-- ALTER TABLE orders ADD COLUMN ship_zipcode         VARCHAR(10)  NULL COMMENT '배송지 우편번호' AFTER due_date;
-- ALTER TABLE orders ADD COLUMN ship_address         VARCHAR(255) NULL COMMENT '배송지 주소' AFTER ship_zipcode;
-- ALTER TABLE orders ADD COLUMN ship_address_detail  VARCHAR(100) NULL COMMENT '배송지 상세주소' AFTER ship_address;
-- ALTER TABLE orders ADD COLUMN ship_phone           VARCHAR(30)  NULL COMMENT '배송지 연락처' AFTER ship_address_detail;
-- ALTER TABLE orders ADD COLUMN estimated_price       DECIMAL(12,2) NULL COMMENT '주문 시점 클라이언트 실시간 추정가 (참고용)' AFTER spec_json;
-- ALTER TABLE orders ADD COLUMN final_price           DECIMAL(12,2) NULL COMMENT '서버가 계산/확정한 공식 가격' AFTER estimated_price;
-- ALTER TABLE orders ADD COLUMN price_breakdown       MEDIUMTEXT    NULL COMMENT '항목별 가격 산출 내역 (JSON)' AFTER final_price;
-- ALTER TABLE orders ADD COLUMN price_formula_version VARCHAR(20)   NULL COMMENT '계산에 사용된 가격 공식 버전' AFTER price_breakdown;
-- 2026-07-08 가격 자동계산 공식 확정 전까지, 관리자가 고객과 협의해 확정한 가격을 수기로 입력하는 용도
-- ALTER TABLE orders ADD COLUMN price_note TEXT NULL COMMENT '가격 협의 메모(관리자가 고객과 협의한 확정가격 근거)' AFTER final_price;
-- 2026-07-08 주문 상태 모델 확장(견적검토~배송완료 9단계) — 도면 잠금은 status에서 파생(src/lib/drawing.php 참고)
-- ALTER TABLE orders MODIFY COLUMN status ENUM(
--     'pending_review','revision_requested','approved','quote_finalized',
--     'deposit_paid','in_production','production_done','shipped','delivered','cancelled'
-- ) NOT NULL DEFAULT 'pending_review' COMMENT '처리 상태';
-- ALTER TABLE orders ADD COLUMN reviewed_by      INT UNSIGNED NULL COMMENT '검토한 관리자 user_id' AFTER status;
-- ALTER TABLE orders ADD COLUMN reviewed_at      DATETIME     NULL COMMENT '검토 시각' AFTER reviewed_by;
-- ALTER TABLE orders ADD COLUMN revision_note    TEXT         NULL COMMENT '수정요청 사유(관리자->고객)' AFTER reviewed_at;
-- ALTER TABLE orders ADD COLUMN tracking_carrier VARCHAR(50)  NULL COMMENT '택배사' AFTER revision_note;
-- ALTER TABLE orders ADD COLUMN tracking_number  VARCHAR(50)  NULL COMMENT '운송장번호' AFTER tracking_carrier;
-- ALTER TABLE orders ADD COLUMN shipped_at       DATETIME     NULL COMMENT '발송 시각' AFTER tracking_number;
-- ALTER TABLE orders ADD COLUMN delivered_at     DATETIME     NULL COMMENT '배송완료 시각' AFTER shipped_at;
-- 2026-07-11 도면 공유 링크 기능 — 소유자가 켜면 로그인 없이 drawing_id로 열람 가능(뷰어는 캔버스 편집 가능하나 서버엔 저장 못하고, 저장하려면 로그인 후 새 도면으로 fork됨)
-- ALTER TABLE drawings ADD COLUMN is_shared TINYINT(1) NOT NULL DEFAULT 0 COMMENT '공유 링크 on/off — 켜면 로그인 없이 drawing_id로 열람 가능(원본 실시간 반영, 뷰어는 fork로만 저장 가능)' AFTER pattern_category;

-- 제작 주문 (엔진 페이지의 "주문" 버튼에서 생성)
-- customer_name/customer_phone/company_name은 주문 시점 users 테이블 값의 스냅샷
-- (이후 프로필이 바뀌어도 주문 당시 정보가 보존되도록)
CREATE TABLE IF NOT EXISTS orders (
    id                  INT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '주문 고유 ID',
    user_id             INT UNSIGNED NOT NULL COMMENT '주문자 user_id (users.id FK)',
    drawing_id          INT UNSIGNED NULL COMMENT '연결된 도면 ID (drawings.id FK, 저장 전 도면이면 NULL)',
    engine              VARCHAR(64)  NOT NULL COMMENT '엔진 종류 (square/classic/cross/diamond/triangle/hexagon)',
    title               VARCHAR(100) NOT NULL DEFAULT '' COMMENT '주문 시점 도면 제목',
    version_label       VARCHAR(50)  NULL COMMENT '주문 시점 도면 버전 표시 텍스트',
    thumbnail           MEDIUMTEXT   NULL COMMENT '주문 시점 도면 썸네일 (data:image/jpeg;base64,…)',
    customer_name       VARCHAR(100) NOT NULL COMMENT '주문 시점 이름 (스냅샷)',
    customer_phone      VARCHAR(30)  NOT NULL COMMENT '주문 시점 연락처 (스냅샷)',
    company_name        VARCHAR(100) NULL COMMENT '주문 시점 회사명 (스냅샷)',
    due_date            DATE         NULL COMMENT '납기 희망일',
    ship_zipcode        VARCHAR(10)  NULL COMMENT '배송지 우편번호',
    ship_address        VARCHAR(255) NULL COMMENT '배송지 주소',
    ship_address_detail VARCHAR(100) NULL COMMENT '배송지 상세주소',
    ship_phone          VARCHAR(30)  NULL COMMENT '배송지 연락처',
    memo                TEXT         NULL COMMENT '요청사항',
    spec_json           MEDIUMTEXT   NULL COMMENT '주문 시점 도면 사양 스냅샷 (JSON)',
    estimated_price     DECIMAL(12,2) NULL COMMENT '주문 시점 클라이언트 실시간 추정가 (참고용)',
    final_price         DECIMAL(12,2) NULL COMMENT '서버가 계산/확정한 공식 가격',
    price_note          TEXT         NULL COMMENT '가격 협의 메모(관리자가 고객과 협의한 확정가격 근거)',
    price_breakdown     MEDIUMTEXT   NULL COMMENT '항목별 가격 산출 내역 (JSON)',
    price_formula_version VARCHAR(20) NULL COMMENT '계산에 사용된 가격 공식 버전',
    status              ENUM(
        'pending_review','revision_requested','approved','quote_finalized',
        'deposit_paid','in_production','production_done','shipped','delivered','cancelled'
    ) NOT NULL DEFAULT 'pending_review' COMMENT '처리 상태 (도면 잠금은 이 값에서 파생됨, src/lib/drawing.php)',
    reviewed_by         INT UNSIGNED NULL COMMENT '검토한 관리자 user_id',
    reviewed_at         DATETIME     NULL COMMENT '검토 시각',
    revision_note       TEXT         NULL COMMENT '수정요청 사유(관리자->고객)',
    tracking_carrier    VARCHAR(50)  NULL COMMENT '택배사',
    tracking_number     VARCHAR(50)  NULL COMMENT '운송장번호',
    shipped_at          DATETIME     NULL COMMENT '발송 시각',
    delivered_at        DATETIME     NULL COMMENT '배송완료 시각',
    created_at          DATETIME     NOT NULL DEFAULT NOW() COMMENT '주문 접수일시',
    PRIMARY KEY (id),
    KEY idx_orders_user (user_id),
    KEY idx_orders_status_created (status, created_at),
    CONSTRAINT fk_orders_user     FOREIGN KEY (user_id)    REFERENCES users (id)    ON DELETE CASCADE,
    CONSTRAINT fk_orders_drawing FOREIGN KEY (drawing_id) REFERENCES drawings (id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='제작 주문';

-- 2026-11-04 견적서 발행 모듈 — 관리자가 어드민 '견적서' 메뉴(src/admin/quotes.php)에서 발행하는 견적서.
-- 견적요청(주문)에서 작성하거나, 견적요청 없이 직접 작성(order_id NULL)할 수 있다.
-- 고객은 웹에서 볼 수 없고(관리자 전용 화면 src/quote/view.php), 관리자가 검토 후 '발신'하면 견적서 전문을 메일 본문 + PDF 첨부로 받는다.
-- 재발행하면 같은 base_no(견적 묶음 번호)로 revision을 올려 새 행이 쌓이고 이전 차수는 보관된다.
-- 주문 견적서를 발행하면 orders.final_price = 이 견적의 공급가액(부가세 제외).
-- src/lib/quote.php quote_ensure_table()이 자동으로 만들고, 예전 구조(주문 전용)면 ALTER로 맞춘다(아래 정의와 같아야 함).
CREATE TABLE IF NOT EXISTS quotes (
    id              INT UNSIGNED  NOT NULL AUTO_INCREMENT COMMENT '견적서 고유 ID',
    order_id        INT UNSIGNED  NULL COMMENT '어느 주문의 견적서인지 (orders.id) — 견적요청 없이 직접 작성한 견적서는 NULL',
    base_no         VARCHAR(40)   NOT NULL COMMENT '견적 묶음 번호 — 주문 견적서는 주문코드(SQ-1024), 직접 작성은 PM-yymmdd-NN. 차수는 이 번호별로 센다',
    revision        SMALLINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '차수 — 같은 묶음에 재발행할 때마다 1씩 올라감, 이전 차수는 보관',
    quote_no        VARCHAR(40)   NOT NULL COMMENT '견적번호 = base_no + -Q차수 (예: SQ-1024-Q2, PM-261104-01-Q1)',
    title           VARCHAR(100)  NULL COMMENT '건명 (예: 거실 중문) — 견적서 본문·메일 제목에 표시, 주문 견적서는 기본값이 도면명',
    issued_at       DATETIME      NOT NULL COMMENT '발행일시',
    issued_by       INT UNSIGNED  NULL COMMENT '발행한 관리자 user_id',
    valid_until     DATE          NULL COMMENT '견적 유효기한',
    lead_time       VARCHAR(100)  NULL COMMENT '납기 안내 문구 (예: 주문 확정 후 약 21일)',
    items_json      TEXT          NOT NULL COMMENT '품목 행 [{name, spec, qty, unit_price, amount}] — 관리자가 발행 때 확정한 값',
    supply_amount   BIGINT        NOT NULL COMMENT '공급가액 (원, 부가세 제외)',
    vat_amount      BIGINT        NOT NULL COMMENT '세액 (원, 공급가액의 10% 절사)',
    total_amount    BIGINT        NOT NULL COMMENT '합계금액 (원, 공급가액+세액)',
    note            TEXT          NULL COMMENT '비고 (고객에게 보이는 문구 — 결제조건·별도 항목 등)',
    customer_json   TEXT          NOT NULL COMMENT '수신자(고객) 정보 스냅샷 — 이름·회사·사업자번호·주소 등, 발행 뒤 회원정보가 바뀌어도 그대로',
    supplier_json   TEXT          NOT NULL COMMENT '공급자(평목) 정보 스냅샷 — 상호·사업자번호·대표자·주소 등',
    emailed_to      VARCHAR(255)  NULL COMMENT '견적서 메일을 보낸 주소 (안 보냈으면 NULL)',
    emailed_at      DATETIME      NULL COMMENT '마지막 메일 발송 시각',
    PRIMARY KEY (id),
    UNIQUE KEY uk_quotes_base_rev (base_no, revision),
    KEY idx_quotes_order (order_id),
    CONSTRAINT fk_quotes_order FOREIGN KEY (order_id) REFERENCES orders (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='발행된 견적서 (견적 묶음별 차수 보관)';
-- ============================================================

-- 원가/가격 산출 기준 데이터. src/lib/engine_settings.php의 compute_price_estimate()가 참조.
-- category: wood(목재)/oil(오일마감)/finish(마감)/delivery(배송)/labor(인건비)/overhead(간접비·이윤)/hardware(철물)
-- 이 CREATE TABLE은 2026-07-08에 기존 운영 DB 구조를 그대로 문서화한 것 — 위쪽 ALTER 이력과 함께 참고
CREATE TABLE IF NOT EXISTS cost_table (
    id            INT UNSIGNED      NOT NULL AUTO_INCREMENT,
    category      VARCHAR(50)       NOT NULL DEFAULT '' COMMENT '원가 대분류 — wood(목재)/oil(오일마감)/finish(마감)/delivery(배송)/labor(인건비)/overhead(간접비·이윤)/hardware(철물)',
    engine        VARCHAR(20)       NULL COMMENT '엔진명 (classic/square/…, NULL=공통)',
    name          VARCHAR(100)      NOT NULL DEFAULT '',
    unit_price    DECIMAL(12,2)     NOT NULL DEFAULT 0.00 COMMENT '원/사이',
    unit          VARCHAR(30)       NOT NULL DEFAULT '' COMMENT '단위',
    unit_name     VARCHAR(50)       NOT NULL DEFAULT '' COMMENT '단위명',
    weight        DECIMAL(8,4)      NOT NULL DEFAULT 1.0000 COMMENT '가중치',
    thickness_mm  SMALLINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '부재 두께 mm (문틀만 사용, 살=slatT·울거미=frameW/H)',
    width_mm      SMALLINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '부재 폭 mm (울거미·살·문틀 공통)',
    work_time_min SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    coat_count    TINYINT UNSIGNED  NOT NULL DEFAULT 1,
    notes         VARCHAR(500)      NOT NULL DEFAULT '' COMMENT '메모',
    sort_order    SMALLINT          NOT NULL DEFAULT 0,
    is_active     TINYINT(1)        NOT NULL DEFAULT 1,
    PRIMARY KEY (id),
    KEY idx_ct_engine (engine)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='목재 단가';
-- ============================================================

-- 엔진별 기본 설정값 (좌측 패널 슬라이더 기본값 + gap/basePadding 같은 레이아웃 상수)
-- 어드민에서 관리. 행이 없으면 src/lib/engine_settings.php의 하드코딩 fallback 값 사용
CREATE TABLE IF NOT EXISTS engine_settings (
    engine        VARCHAR(20)  NOT NULL COMMENT '엔진명 (classic/square/cross/diamond/triangle/hexagon)',
    setting_key   VARCHAR(40)  NOT NULL COMMENT '설정 키 (예: W, H, cols, gap, basePadding)',
    setting_value VARCHAR(255) NOT NULL COMMENT '설정 값',
    updated_at    DATETIME     NOT NULL DEFAULT NOW() ON UPDATE NOW() COMMENT '수정일시',
    PRIMARY KEY (engine, setting_key)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='엔진별 기본 설정값';

-- 문 높이(outerH, 문짝 외경 세로)에 따라 울거미 두께·나비가 몇 단계로 달라져야 하는지 — 장기인 『창호』의
-- "울거미는 문 치수에 따라 표로 정한다" 원칙을 디비화한 것(2026-10-20, 어드민 '울거미 단계표'에서 관리,
-- 7개 엔진 전부 공용 — 패턴과 무관하게 문 높이·문 종류로만 정해짐).
-- frame_width(나비) = 정면에서 보이는 폭(좌우/상하 울거미 frame·frameH) 추천값이자 최소값 — 정책이
--   "min_only"면 슬라이더 min만 이 값으로 올리고(더 넓게는 자유), "overwrite"면 매번 이 값으로 덮어씀.
--   정책은 engine_settings의 frameSizePolicy 키(엔진별)로 어드민이 고른다.
-- frame_thickness(두께) = 옆에서 본 단면 깊이 — 도면에는 안 보이고 부재목록 목재량·원가 계산에만 쓰는 값
--   (기존 engine_settings의 고정 ulgeomiW=33 하나를 대신해 문 높이·문 종류별로 달라지게 한다).
-- height_max NULL = 그 door_type의 마지막 단계(상한 없음, "이 키 이상이면 전부 이 값").
-- 나비는 여닫이 두께 ×1(2026-10-20, 단계마다 여닫이 두께와 같은 값). 미서기는 두께 33 고정이라 2단부터
-- 나비가 두께보다 넓다(33×75까지 허용, 사장님 확인). 문 높이 경계·여닫이 두께는 아직 임시값 —
-- 어드민 화면에서 실측치로 교체할 것을 전제로 한다.
CREATE TABLE IF NOT EXISTS frame_size_steps (
    id              INT UNSIGNED           NOT NULL AUTO_INCREMENT,
    door_type       ENUM('swing','slide')  NOT NULL COMMENT '여닫이(swing)/미서기(slide) — 문 종류별로 표가 따로 있음',
    stage_order     TINYINT UNSIGNED       NOT NULL COMMENT '같은 door_type 안에서의 단계 순서(1부터, 오름차순)',
    height_max      INT UNSIGNED           NULL     DEFAULT NULL COMMENT '이 단계가 적용되는 문 높이(outerH, mm) 상한. NULL=마지막 단계(상한 없음)',
    frame_thickness SMALLINT UNSIGNED      NOT NULL COMMENT '울거미 두께(mm) — 옆에서 본 단면 깊이, 부재목록 목재량·원가 계산 전용, 도면에는 안 보임',
    frame_width     SMALLINT UNSIGNED      NOT NULL COMMENT '울거미 나비(mm) 추천값 — 정면에 보이는 frame/frameH 슬라이더의 기본값이자 최소값',
    is_active       TINYINT(1)             NOT NULL DEFAULT 1,
    PRIMARY KEY (id),
    KEY idx_fss_lookup (door_type, stage_order)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='문 높이별 울거미 두께·나비 단계표 (여닫이/미서기 별도, 7개 엔진 공용, 어드민 관리)';

INSERT IGNORE INTO frame_size_steps (door_type, stage_order, height_max, frame_thickness, frame_width) VALUES
('swing', 1, 600,  36, 36),
('swing', 2, 1200, 45, 45),
('swing', 3, 1800, 54, 54),
('swing', 4, 2400, 60, 60),
('swing', 5, NULL, 75, 75),
('slide', 1, 600,  33, 36),
('slide', 2, 1200, 33, 45),
('slide', 3, 1800, 33, 54),
('slide', 4, 2400, 33, 60),
('slide', 5, NULL, 33, 75);


-- AI 렌더링 재질/조명 프리셋 (엔진 사이드바 선택 박스, 어드민에서 편집)
CREATE TABLE IF NOT EXISTS render_presets (
    id          INT UNSIGNED      NOT NULL AUTO_INCREMENT,
    label       VARCHAR(50)       NOT NULL DEFAULT '' COMMENT '선택 박스에 표시될 이름 (예: 형광등 조명)',
    prompt_text VARCHAR(500)      NOT NULL DEFAULT '' COMMENT 'AI 렌더링에 실제로 전달할 프롬프트',
    sort_order  SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    is_active   TINYINT(1)        NOT NULL DEFAULT 1,
    PRIMARY KEY (id),
    KEY idx_render_presets_sort (sort_order, is_active)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='AI 렌더링 재질/조명 프리셋';

-- AI 대화 히스토리 + 엔진 사용 통계
CREATE TABLE IF NOT EXISTS ai_chat_history (
    id         BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id    INT UNSIGNED    NULL     COMMENT '로그인 사용자 (NULL=비회원)',
    session_key VARCHAR(64)   NOT NULL  COMMENT '비회원용 세션 키',
    engine     VARCHAR(20)    NOT NULL  COMMENT '사용 엔진',
    message    TEXT           NOT NULL  COMMENT '사용자 입력',
    reply      TEXT           NULL      COMMENT 'AI 응답 텍스트',
    params_out JSON           NULL      COMMENT 'AI가 반환한 파라미터',
    created_at TIMESTAMP      NOT NULL  DEFAULT CURRENT_TIMESTAMP,
    KEY idx_user_created    (user_id,     created_at),
    KEY idx_session_created (session_key, created_at),
    KEY idx_engine_created  (engine,      created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='AI 설계 도우미 대화 히스토리';
-- ============================================================

-- 엔진 "문양 삽입" 기능에서 고르는 어드민 등록 SVG 라이브러리 (사용자 개인 업로드는 별도, uploads/svg_insert/{userId}에 파일로만 저장됨)
CREATE TABLE IF NOT EXISTS svg_motifs (
    id         INT UNSIGNED      NOT NULL AUTO_INCREMENT,
    name       VARCHAR(100)      NOT NULL DEFAULT '' COMMENT '문양 이름 (관리자 표시용)',
    svg_url    VARCHAR(500)      NOT NULL DEFAULT '' COMMENT '/uploads/svg_motifs/ 아래 파일 경로',
    category   VARCHAR(50)       NOT NULL DEFAULT '' COMMENT '분류 태그 (예: 꽃살, 기하학)',
    sort_order SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    is_active  TINYINT(1)        NOT NULL DEFAULT 1,
    created_at DATETIME          NOT NULL DEFAULT NOW(),
    PRIMARY KEY (id),
    KEY idx_svg_motifs_sort (sort_order, is_active)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='어드민 등록 SVG 문양 라이브러리 (엔진 문양 삽입 패널에서 선택)';

-- 블로그 시리즈 (연재 묶음). blog_posts.series_id가 이 테이블을 참조하며, 홈 화면 인용 배너에 노출할 시리즈를 show_on_home으로 고름
CREATE TABLE IF NOT EXISTS blog_series (
    id           INT UNSIGNED      NOT NULL AUTO_INCREMENT,
    name         VARCHAR(80)       NOT NULL COMMENT '시리즈명',
    tagline      VARCHAR(200)      NOT NULL DEFAULT '' COMMENT '시리즈 한줄 소개',
    show_on_home TINYINT(1)        NOT NULL DEFAULT 1 COMMENT '홈 화면 인용 배너 노출 여부',
    is_completed TINYINT(1)        NOT NULL DEFAULT 0 COMMENT '연재 완결 여부 (0=연재중, 1=완결)',
    sort_order   SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (id),
    UNIQUE KEY uq_series_name (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='블로그 시리즈 (연재 묶음)';

-- 2026-07-27 시리즈 연재중/완결 상태 표시
-- ALTER TABLE blog_series ADD COLUMN is_completed TINYINT(1) NOT NULL DEFAULT 0 COMMENT '연재 완결 여부 (0=연재중, 1=완결)' AFTER show_on_home;

-- 블로그 글. 시리즈에 속하거나(series_id) 독립 글일 수 있고, related_drawing_id/related_engine으로 특정 엔진·도면과 양방향 링크됨
-- (엔진 페이지 → 관련 블로그 글, 블로그 글 → "이 엔진으로 만들어보기" 딥링크)
CREATE TABLE IF NOT EXISTS blog_posts (
    id                 INT UNSIGNED      NOT NULL AUTO_INCREMENT,
    author_id          INT UNSIGNED      NULL     COMMENT '작성자 (users.id FK, NULL=미지정 - 과거 글)',
    title              VARCHAR(150)      NOT NULL DEFAULT '',
    slug               VARCHAR(200)      NULL     DEFAULT NULL COMMENT '시맨틱 URL slug (/blog/{slug}). NULL=아직 공개(보기) 전이라 slug 미생성',
    series_id          INT UNSIGNED      NULL     COMMENT '소속 시리즈 (blog_series.id FK, 독립 글이면 NULL)',
    series_order       SMALLINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '시리즈 내 순서',
    related_drawing_id INT UNSIGNED      NULL     COMMENT '연관 대표 도면 ID (drawings.id), 글 상단 썸네일/딥링크용',
    related_engine     VARCHAR(20)       NULL     COMMENT '연관 엔진 (classic/square/cross/diamond/triangle/hexagon)',
    question           VARCHAR(200)      NOT NULL DEFAULT '' COMMENT '질문형 인덱스 목록에 쓰이는 한 줄 질문 (예: "정자살과 완자살, 뭐가 다른가요?")',
    summary            VARCHAR(300)      NOT NULL DEFAULT '' COMMENT '목록/카드에 노출되는 요약',
    cta_text           VARCHAR(200)      NOT NULL DEFAULT '' COMMENT '글 하단 행동유도 문구',
    source_text        TEXT              NULL     DEFAULT NULL COMMENT '이 글이 참고한 출처 (줄바꿈으로 여러 개 구분, 있으면 하단에 노출)',
    content            TEXT              NOT NULL COMMENT '본문 (HTML)',
    thumbnail_url      VARCHAR(500)      NOT NULL DEFAULT '',
    sort_order         DECIMAL(12,1)     NOT NULL DEFAULT 0 COMMENT '정렬 순서 (관리자가 직접 입력, 소수점 한 자리 허용 — 두 글 사이에 끼워 넣을 때 소수점 값 사용, 예: 1과 2 사이는 1.5)',
    is_active          TINYINT(1)        NOT NULL DEFAULT 1,
    is_featured        TINYINT(1)        NOT NULL DEFAULT 0 COMMENT '히어로 캐로셀 노출 여부 (관리자가 직접 선택, 날짜 무관)',
    view_count         INT UNSIGNED      NOT NULL DEFAULT 0 COMMENT '조회수 (방문자 쿠키 기준 24시간 중복 방지)',
    created_at         DATETIME          NOT NULL DEFAULT NOW(),
    PRIMARY KEY (id),
    UNIQUE KEY uq_blog_posts_slug (slug),
    KEY idx_blog_posts_sort (sort_order, is_active)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='블로그 글 (창호 이야기)';
-- 2026-08-15 정렬 순서를 드래그 대신 직접 숫자 입력으로 변경, 소수점 허용(끼워넣기 편의)
-- ALTER TABLE blog_posts MODIFY COLUMN sort_order DECIMAL(12,1) NOT NULL DEFAULT 0 COMMENT '정렬 순서 (관리자가 직접 입력, 소수점 한 자리 허용 — 두 글 사이에 끼워 넣을 때 소수점 값 사용, 예: 1과 2 사이는 1.5)';

-- 2026-07-22 글 출처 표기 (있으면 상세 페이지 하단에 노출)
-- ALTER TABLE blog_posts ADD COLUMN source_text VARCHAR(300) NULL DEFAULT NULL COMMENT '이 글이 참고한 출처 (있으면 하단에 노출)' AFTER cta_text;
-- 2026-08-11 글쓴이 구분 (users.id FK, 실제 FK 제약은 없음 — 다른 blog_posts 참조 컬럼과 동일한 방식)
-- ALTER TABLE blog_posts ADD COLUMN author_id INT UNSIGNED NULL DEFAULT NULL COMMENT '작성자 (users.id FK, NULL=미지정 - 과거 글)' AFTER id;
-- 2026-07-23 출처 여러 개(줄바꿈 구분) 지원을 위해 VARCHAR(300) → TEXT로 확장
-- ALTER TABLE blog_posts MODIFY COLUMN source_text TEXT NULL DEFAULT NULL COMMENT '이 글이 참고한 출처 (줄바꿈으로 여러 개 구분, 있으면 하단에 노출)';
-- 2026-07-27 히어로 캐로셀 노출 글을 관리자가 직접 선택하도록 (기존엔 썸네일 있는 글 자동 선정)
-- ALTER TABLE blog_posts ADD COLUMN is_featured TINYINT(1) NOT NULL DEFAULT 0 COMMENT '히어로 캐로셀 노출 여부 (관리자가 직접 선택, 날짜 무관)' AFTER is_active;

-- 2026-07-19 인기 페이지 집계에서 404(스캐너가 찌른 존재하지 않는 경로) 제외용
-- ALTER TABLE page_views ADD COLUMN status_code SMALLINT UNSIGNED NOT NULL DEFAULT 200 COMMENT 'HTTP 응답 코드 (404 등 — 인기 페이지 집계에서 제외용)';

-- 2026-07-19 어드민에서 직접 IP를 차단하는 기능 — src/lib/ip_block.php가 매 요청마다 조회해 403 처리
CREATE TABLE IF NOT EXISTS blocked_ips (
    ip         VARCHAR(45) NOT NULL,
    reason     VARCHAR(255) NOT NULL DEFAULT '',
    blocked_by INT UNSIGNED NULL,
    blocked_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (ip)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='어드민이 수동으로 차단한 IP 목록';

-- 2026-08-08 IP 화이트리스트 — ip_block.php의 수동/자동 차단보다 항상 먼저 확인됨.
-- 관리자 본인이 취약점 경로(.env 등)를 직접 점검하다 자동 차단에 스스로 걸려 사이트 전체가
-- 403 나는 사고가 있었음 — 관리자 본인 IP 같은 걸 등록해서 그런 자기차단을 막는 용도.
CREATE TABLE IF NOT EXISTS allowed_ips (
    ip       VARCHAR(45)  NOT NULL,
    note     VARCHAR(255) NOT NULL DEFAULT '',
    added_by INT UNSIGNED NULL,
    added_at DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (ip)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='IP 화이트리스트 (차단 로직 예외)';

-- 2026-08-08 관리자 회원계정 대리 로그인(강제 로그인) 이력 — 지원 목적으로 회원 계정에
-- 직접 로그인해 확인할 때 사용. 감사 추적용으로 누가 누구 계정에 언제 들어갔는지 기록.
CREATE TABLE IF NOT EXISTS admin_impersonation_log (
    id              INT UNSIGNED NOT NULL AUTO_INCREMENT,
    admin_id        INT UNSIGNED NOT NULL,
    target_user_id  INT UNSIGNED NOT NULL,
    ip              VARCHAR(45)  NOT NULL DEFAULT '',
    created_at      DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    KEY idx_admin (admin_id),
    KEY idx_target (target_user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='관리자의 회원계정 대리 로그인 이력';

-- 2026-07-26 블로그 전체 조회수 총합 일별 스냅샷 — 어드민에서 추이(홍보/광고 효과 측정용)로 확인
CREATE TABLE IF NOT EXISTS blog_view_snapshots (
    id            INT UNSIGNED NOT NULL AUTO_INCREMENT,
    snapshot_date DATE         NOT NULL,
    total_views   INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '스냅샷 시점 blog_posts.view_count 총합 (is_active=1)',
    PRIMARY KEY (id),
    UNIQUE KEY uq_bvs_date (snapshot_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='블로그 전체 조회수 총합 일별 스냅샷 (추이 확인용)';

-- 2026-07-28 스냅샷 기록을 요청 트리거 방식(그날 첫 방문 때)에서 MySQL EVENT 배치로 전환.
-- 트래픽에 따라 스냅샷 시각이 들쭉날쭉해서 일별 차트 날짜 라벨이 밀려 보이는 버그가 있었음
-- (event_scheduler가 꺼져 있으면 스냅샷이 안 쌓이니 SHOW VARIABLES LIKE 'event_scheduler'로 확인)
-- CREATE EVENT IF NOT EXISTS ev_blog_view_daily_snapshot
-- ON SCHEDULE EVERY 1 DAY STARTS (DATE_ADD(CURRENT_DATE, INTERVAL 1 DAY))
-- DO
--   INSERT IGNORE INTO blog_view_snapshots (snapshot_date, total_views)
--   SELECT CURDATE(), COALESCE(SUM(view_count), 0) FROM blog_posts WHERE is_active = 1;

-- 2026-09-22 영문(en) 사이트용 창호 전문 용어집 — 코드 파일(src/lib/i18n/terms.php)에 하드코딩해
-- 관리하던 것을 DB로 옮김. 배포 없이 어드민(src/admin/i18n_terms.php)에서 바로 추가/수정 가능.
-- src/lib/i18n.php term()이 이 테이블을 조회한다. "로마자 표기 (영문 설명)" 형태 권장이나 강제하지 않음.
CREATE TABLE IF NOT EXISTS i18n_terms (
    id         INT UNSIGNED      NOT NULL AUTO_INCREMENT,
    korean     VARCHAR(60)       NOT NULL COMMENT '원문 그대로 매칭되는 한글 키 (term() 호출 인자)',
    english    VARCHAR(160)      NOT NULL,
    category   VARCHAR(20)       NOT NULL DEFAULT 'general' COMMENT '문살/형식/일반/공간 등 — 어드민 화면 그룹핑용, 조회 로직과 무관',
    sort_order SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    updated_at TIMESTAMP         NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uq_i18n_terms_korean (korean)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='영문 사이트 창호 용어집 (한글→영문 치환)';

-- 기존 src/lib/i18n/terms.php에 있던 항목 시드 — korean(unique)로 매칭되므로 재실행해도 안전
INSERT INTO i18n_terms (korean, english, category, sort_order) VALUES
('정자살',     'Jeongja-sal (Grid Lattice)',                  'lattice', 1),
('완자살',     'Wanja-sal (Swastika-motif Lattice)',          'lattice', 2),
('교살',       'Gyo-sal (Diagonal Cross Lattice)',            'lattice', 3),
('세모솟을살', 'Semo-sotgeul-sal (Triangle Raised Lattice)',  'lattice', 4),
('육모솟을살', 'Yukmo-sotgeul-sal (Hexagon Raised Lattice)',  'lattice', 5),
('어금육모',   'Eogeum-yukmo (Offset Hexagon Lattice)',       'lattice', 6),
('마름모살',   'Mareummo-sal (Diamond Lattice)',              'lattice', 7),
('세살',       'Se-sal (Fine-Slat Lattice)',                  'lattice', 8),
('솟을살',     'Sotgeul-sal (Raised-joint Lattice)',          'lattice', 9),
('빗살',       'Bit-sal (Diagonal Lattice)',                  'lattice', 10),
('격자빗살',   'Gyeokja-bit-sal (Grid-and-Diagonal Lattice)', 'lattice', 11),
('아자살',     'Aja-sal (Ah-character Lattice)',              'lattice', 12),
('숫대살',     'Sutdae-sal (Bold Grid Lattice)',              'lattice', 13),
('용자살',     'Yongja-sal (Yong-character Lattice)',         'lattice', 14),
('귀갑살',     'Gwigap-sal (Tortoise-shell Lattice)',         'lattice', 15),
('밀이',       'mili (a decorative moulding planed along the slat face)', 'lattice', 16),
('범살장지',   'Beomsal-jangji (Wide-bar Lattice Door)',      'lattice', 16),
('여닫이',     'hinged',                                      'door_type', 1),
('미서기',     'sliding',                                     'door_type', 2),
('미닫이',     'sliding',                                     'door_type', 3),
('들어열개',   'lift-and-fold',                               'door_type', 4),
('중문',       'Partition door',                              'door_type', 5),
('창호',       'windows & doors',                             'general', 1),
('한식 창호',  'traditional Korean windows & doors',          'general', 2),
('목창호',     'wood windows & doors',                        'general', 3),
('살창',       'lattice window',                              'general', 4),
('문살',       'lattice pattern',                             'general', 5),
('파티션',     'Partition',                                   'general', 6),
('도면',       'drawing',                                     'general', 7),
('공방',       'workshop',                                    'general', 8),
('한옥',       'Hanok',                                       'general', 9),
('전체',       'All',                                         'space', 1),
('거실',       'Living room',                                 'space', 2),
('카페',       'Café',                                        'space', 3),
('서재',       'Study',                                       'space', 4),
('현관',       'Entrance',                                    'space', 5),
('다실',       'Tea room',                                    'space', 6),
('침실',       'Bedroom',                                     'space', 7),
('갤러리',     'Gallery',                                     'space', 8)
ON DUPLICATE KEY UPDATE english = VALUES(english);

-- 2026-09-22 studio_cards(홈·회사소개 "6개 스튜디오" 카드)는 title/description이 자유서술형 긴 글이라
-- i18n_terms 용어집으로는 처리 불가 — 카드별 영문 컬럼을 따로 둔다. NULL이면 표시할 때 한글로 폴백.
-- ALTER TABLE studio_cards ADD COLUMN title_en       VARCHAR(80) NULL     COMMENT '영문 제목 (NULL이면 en 모드에서도 한글 title로 폴백)' AFTER title;
-- ALTER TABLE studio_cards ADD COLUMN description_en TEXT        NULL     COMMENT '영문 설명 — <br> 태그 포함 형식은 description과 동일' AFTER description;

-- 2026-09-22 FAQ·블로그도 studio_cards와 같은 방식(자유서술형 콘텐츠라 용어집 대신 컬럼 분리)으로
-- 영문 컬럼 추가. src/lib/i18n.php db_field($row, 'question') 같은 식으로 조회.
-- ALTER TABLE faqs ADD COLUMN question_en VARCHAR(255) NULL COMMENT '영문 질문' AFTER question;
-- ALTER TABLE faqs ADD COLUMN answer_en   TEXT         NULL COMMENT '영문 답변' AFTER answer;
-- ALTER TABLE blog_posts ADD COLUMN title_en       VARCHAR(255) NULL COMMENT '영문 제목' AFTER title;
-- ALTER TABLE blog_posts ADD COLUMN summary_en     VARCHAR(500) NULL COMMENT '영문 요약' AFTER summary;
-- ALTER TABLE blog_posts ADD COLUMN question_en    VARCHAR(255) NULL COMMENT '영문 질문(FAQ 스키마용)' AFTER question;
-- ALTER TABLE blog_posts ADD COLUMN cta_text_en    VARCHAR(255) NULL COMMENT '영문 CTA 문구' AFTER cta_text;
-- ALTER TABLE blog_posts ADD COLUMN source_text_en TEXT         NULL COMMENT '영문 출처 목록' AFTER source_text;
-- ALTER TABLE blog_posts ADD COLUMN content_en     LONGTEXT     NULL COMMENT '영문 본문' AFTER content;

-- 2026-09-22 블로그 시리즈명/태그라인도 영문 컬럼 추가 (blog_posts와 같은 패턴)
-- ALTER TABLE blog_series ADD COLUMN name_en    VARCHAR(80)  NULL COMMENT '영문 시리즈명' AFTER name;
-- ALTER TABLE blog_series ADD COLUMN tagline_en VARCHAR(200) NULL COMMENT '영문 태그라인' AFTER tagline;

-- 2026-09-23 사이트 전체 번역 점검에서 남아 있던 세 군데에 영문 컬럼 추가 (studio_cards·blog_posts와 같은 패턴).
-- works/hero_slides는 작품명·캐러셀 문구가 자유서술형이라 용어집(i18n_terms)으로 못 다루고,
-- page_meta는 값이 전부 한글이라 영문 페이지의 <title>/description까지 한글로 나가고 있었다.
-- 빈 문자열이면 db_field()가 한글 컬럼으로 폴백하므로, 영문을 안 채운 행이 있어도 화면은 깨지지 않는다.
-- ALTER TABLE works       ADD COLUMN title_en       VARCHAR(100) NOT NULL DEFAULT '' AFTER title;
-- ALTER TABLE works       ADD COLUMN description_en VARCHAR(300) NOT NULL DEFAULT '' AFTER description;
-- ALTER TABLE hero_slides ADD COLUMN title_en       VARCHAR(120) NOT NULL DEFAULT '' AFTER title;
-- ALTER TABLE hero_slides ADD COLUMN subtitle_en    VARCHAR(255) NOT NULL DEFAULT '' AFTER subtitle;
-- ALTER TABLE page_meta   ADD COLUMN title_en       VARCHAR(255) NOT NULL DEFAULT '' AFTER title;
-- ALTER TABLE page_meta   ADD COLUMN description_en VARCHAR(500) NOT NULL DEFAULT '' AFTER description;
-- ALTER TABLE page_meta   ADD COLUMN keywords_en    VARCHAR(500) NOT NULL DEFAULT '' AFTER keywords;

-- 2026-10-09 블로그 글 수정일. 사이트맵 lastmod가 작성일(created_at)만 써서 글을 고치거나 영문 번역을
-- 넣어도 구글이 바뀐 줄 몰랐다 → 수정일 칸 추가. ON UPDATE CURRENT_TIMESTAMP는 쓰지 않는다:
-- 조회수(view_count)·정렬·별표 토글도 같은 행을 UPDATE하므로 글을 볼 때마다 수정일이 바뀌어 버린다.
-- 대신 src/api/admin/blog.php 저장 시 제목·요약·본문 등(한·영) 내용이 실제로 달라졌을 때만 NOW()로 갱신.
-- ALTER TABLE blog_posts ADD COLUMN updated_at DATETIME NULL DEFAULT NULL COMMENT '본문 마지막 수정 시각 (관리자 저장 시 내용이 실제로 바뀐 경우만 갱신, 조회수 증가·정렬·별표로는 안 바뀜). 사이트맵 lastmod용, NULL이면 created_at 사용' AFTER created_at;

-- 홍보메일 발송 대상 회사 (어드민 > 홍보메일 발신 관리). api/admin/promo_companies.php가 없으면 자동 생성
CREATE TABLE IF NOT EXISTS promo_companies (
    id         INT UNSIGNED NOT NULL AUTO_INCREMENT,
    name       VARCHAR(100) NOT NULL,
    email      VARCHAR(190) NOT NULL,
    phone      VARCHAR(30)  NOT NULL DEFAULT '',
    address    VARCHAR(255) NOT NULL DEFAULT '',
    website    VARCHAR(255) NOT NULL DEFAULT '' COMMENT '홈페이지 주소',
    industry   VARCHAR(20)  NOT NULL DEFAULT '' COMMENT '인테리어/건축사무소/건설사',
    opt_out    TINYINT(1)   NOT NULL DEFAULT 0 COMMENT '수신거부(발송 제외)',
    created_at DATETIME     NOT NULL DEFAULT NOW(),
    updated_at DATETIME     NOT NULL DEFAULT NOW() ON UPDATE NOW(),
    PRIMARY KEY (id),
    UNIQUE KEY uq_pc_email (email),
    KEY idx_pc_industry (industry)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='홍보메일 발송 대상 회사';

-- 홍보메일 캠페인/발송 이력 (어드민 > 홍보메일 발송). lib/promo_mail.php의 promo_ensure_tables()가 없으면 자동 생성
CREATE TABLE IF NOT EXISTS promo_campaigns (
    id           INT UNSIGNED NOT NULL AUTO_INCREMENT,
    title        VARCHAR(150) NOT NULL DEFAULT '' COMMENT '관리용 이름',
    subject      VARCHAR(200) NOT NULL DEFAULT '' COMMENT '제목 ((광고) 접두사는 발송 때 자동)',
    html_body    MEDIUMTEXT   NULL COMMENT '홍보문구 HTML. {{회사명}} {{수신거부링크}} 치환',
    industries   VARCHAR(100) NOT NULL DEFAULT '' COMMENT '대상 업종(쉼표 구분), 빈 값=전체',
    company_ids  TEXT         NULL COMMENT '직접 고른 대상 회사 id(쉼표). 비면 업종 기준',
    work_ids     VARCHAR(255) NOT NULL DEFAULT '' COMMENT '(미사용) 예전 포트폴리오 카드 방식. 지금은 PDF 첨부를 쓴다',
    attachment_path VARCHAR(255) NOT NULL DEFAULT '' COMMENT '첨부 PDF 저장 경로(/uploads/promo/...)',
    attachment_name VARCHAR(200) NOT NULL DEFAULT '' COMMENT '받는 사람에게 보일 PDF 파일명',
    attachment_size INT UNSIGNED NOT NULL DEFAULT 0,
    status       VARCHAR(12)  NOT NULL DEFAULT 'draft' COMMENT 'draft/scheduled/sending/done/canceled',
    scheduled_at DATETIME     NULL,
    started_at   DATETIME     NULL,
    finished_at  DATETIME     NULL,
    created_at   DATETIME     NOT NULL DEFAULT NOW(),
    updated_at   DATETIME     NOT NULL DEFAULT NOW() ON UPDATE NOW(),
    PRIMARY KEY (id),
    KEY idx_pcamp_status (status, scheduled_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='홍보메일 캠페인';

CREATE TABLE IF NOT EXISTS promo_logs (
    id          INT UNSIGNED NOT NULL AUTO_INCREMENT,
    campaign_id INT UNSIGNED NOT NULL,
    company_id  INT UNSIGNED NULL,
    name        VARCHAR(100) NOT NULL DEFAULT '',
    email       VARCHAR(190) NOT NULL,
    status      VARCHAR(10)  NOT NULL DEFAULT 'pending' COMMENT 'pending/sending/sent/failed',
    error       VARCHAR(255) NOT NULL DEFAULT '',
    sent_at     DATETIME     NULL,
    PRIMARY KEY (id),
    KEY idx_plog_campaign (campaign_id, status),
    KEY idx_plog_sent (sent_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='홍보메일 발송 이력(수신자별)';

-- 홍보메일 문구 템플릿(제목+본문 HTML+첨부 PDF). 첨부 PDF는 캠페인과 같은 파일을 공유한다
CREATE TABLE IF NOT EXISTS promo_templates (
    id         INT UNSIGNED NOT NULL AUTO_INCREMENT,
    name       VARCHAR(100) NOT NULL COMMENT '템플릿 이름(관리용)',
    subject    VARCHAR(200) NOT NULL DEFAULT '',
    html_body  MEDIUMTEXT   NULL,
    attachment_path VARCHAR(255) NOT NULL DEFAULT '' COMMENT '첨부 PDF(캠페인과 같은 파일을 공유)',
    attachment_name VARCHAR(200) NOT NULL DEFAULT '',
    attachment_size INT UNSIGNED NOT NULL DEFAULT 0,
    created_at DATETIME     NOT NULL DEFAULT NOW(),
    updated_at DATETIME     NOT NULL DEFAULT NOW() ON UPDATE NOW(),
    PRIMARY KEY (id),
    UNIQUE KEY uq_ptpl_name (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='홍보메일 문구 템플릿(제목+본문 HTML+첨부 PDF), 캠페인에서 불러와 재사용';

-- 회원별 활동 단계 — 어드민 '가입자 활동' (2026-11-09, ops/migrations/2026-11-09_user_milestones.sql과 같은 내용)
CREATE TABLE IF NOT EXISTS user_milestones (
    user_id          INT UNSIGNED NOT NULL COMMENT '회원 ID (users.id)',
    first_studio_at  DATETIME NULL COMMENT '처음 스튜디오(설계 엔진 페이지)를 연 시각',
    first_drawing_at DATETIME NULL COMMENT '처음 도면을 저장한 시각',
    first_export_at  DATETIME NULL COMMENT '처음 PNG/PDF로 내보낸 시각',
    first_render_at  DATETIME NULL COMMENT '처음 AI 렌더링을 한 시각',
    first_order_at   DATETIME NULL COMMENT '처음 견적요청(주문)을 한 시각',
    last_seen_at     DATETIME NULL COMMENT '마지막 접속 시각 (2분 단위로 갱신, 관리자 포함)',
    updated_at       DATETIME NOT NULL DEFAULT NOW() ON UPDATE NOW(),
    PRIMARY KEY (user_id),
    KEY idx_um_last_seen (last_seen_at),
    CONSTRAINT fk_um_user FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='회원별 활동 단계(처음 한 시각) — 어드민 가입자 활동 화면';

-- 공지 글 (공개 페이지 /notice/). 게시일이 미래이면 그 시각까지 숨김(예약), is_pinned는 목록 맨 위 고정. 코드(lib/notices.php)가 처음 쓸 때 만들기도 한다.
CREATE TABLE IF NOT EXISTS notices (
    id           INT UNSIGNED NOT NULL AUTO_INCREMENT,
    title        VARCHAR(200) NOT NULL,
    title_en     VARCHAR(200) NULL,
    label        VARCHAR(30)  NULL,
    label_en     VARCHAR(30)  NULL,
    body         MEDIUMTEXT   NOT NULL,
    body_en      MEDIUMTEXT   NULL,
    cta_text     VARCHAR(60)  NULL,
    cta_text_en  VARCHAR(60)  NULL,
    cta_url      VARCHAR(300) NULL,
    is_pinned    TINYINT(1)   NOT NULL DEFAULT 0,
    is_active    TINYINT(1)   NOT NULL DEFAULT 1,
    published_at DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_at   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    KEY idx_notice_list (is_active, is_pinned, published_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 내 도면 프로젝트(도면 묶음 폴더) (2026-11-30). 도면 하나는 한 프로젝트에만 속하고 NULL=미분류, 프로젝트를 지우면 도면은 미분류로 돌아간다.
CREATE TABLE IF NOT EXISTS drawing_projects (
    id         INT UNSIGNED NOT NULL AUTO_INCREMENT,
    user_id    INT UNSIGNED NOT NULL COMMENT '소유 회원 (users.id)',
    name       VARCHAR(60)  NOT NULL COMMENT '프로젝트 이름 (회원 안에서 중복 불가)',
    created_at DATETIME     NOT NULL DEFAULT NOW(),
    updated_at DATETIME     NOT NULL DEFAULT NOW() ON UPDATE NOW(),
    PRIMARY KEY (id),
    UNIQUE KEY uq_dp_user_name (user_id, name),
    CONSTRAINT fk_dp_user FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='내 도면 프로젝트(도면 묶음 폴더)';
-- ALTER TABLE drawings ADD COLUMN project_id INT UNSIGNED NULL DEFAULT NULL COMMENT '소속 프로젝트 (drawing_projects.id), NULL=미분류' AFTER pattern_category, ADD KEY idx_drawings_user_project (user_id, project_id), ADD CONSTRAINT fk_drawings_project FOREIGN KEY (project_id) REFERENCES drawing_projects (id) ON DELETE SET NULL;
