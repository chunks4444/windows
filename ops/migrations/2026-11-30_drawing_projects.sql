-- 내 도면 '프로젝트' (2026-11-30) — 도면을 현장·고객·집 단위로 묶는 폴더. 도면 하나는 프로젝트 하나에만 속하고(NULL=미분류),
-- 프로젝트를 지우면 도면은 지워지지 않고 미분류로 돌아간다(ON DELETE SET NULL).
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

ALTER TABLE drawings
    ADD COLUMN project_id INT UNSIGNED NULL DEFAULT NULL COMMENT '소속 프로젝트 (drawing_projects.id), NULL=미분류' AFTER pattern_category,
    ADD KEY idx_drawings_user_project (user_id, project_id),
    ADD CONSTRAINT fk_drawings_project FOREIGN KEY (project_id) REFERENCES drawing_projects (id) ON DELETE SET NULL;
