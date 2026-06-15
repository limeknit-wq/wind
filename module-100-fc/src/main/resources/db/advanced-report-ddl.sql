-- =============================================================================
-- FC AI 고급 보고서 — 설문 응답 + bioAge + 보유보험 요약 → Gemini Pro 3-way 호출 결과 캐시
-- 흐름:
--   1) PlannerInsuranceReport(고급) 진입 시 POST /api/v1/fc/ai/advanced-report (설문토큰 + 입력 컨텍스트)
--   2) 같은 (담당자코드, 설문토큰) row 가 READY 면 캐시 반환
--   3) 없거나 FAILED 면 PENDING INSERT + 비동기 Gemini 3-way 호출 (사주풀이 패턴)
--   4) 완료 시 응답JSON UPDATE + 상태=R, 실패 시 상태=F
-- 격리: 담당자코드 = JWT noEmp. 본인이 발송한 설문지의 보고서만 조회 가능.
-- 응답JSON 구조 (백엔드 → 프론트):
--   { personality, surveySummary, finance, career, family, coreConcern, modelUsed, generatedAt }
-- =============================================================================

CREATE TABLE FC_고급보고서 (
    일련번호       BIGINT IDENTITY(1,1) NOT NULL,
    담당자코드     NVARCHAR(10)  NOT NULL,                  -- JWT noEmp
    설문토큰       NVARCHAR(32)  NOT NULL,                  -- FC_AI사전설문.토큰 (FK 아님, soft reference)
    상태           CHAR(1)       NOT NULL,                  -- 'P'=pending / 'R'=ready / 'F'=failed
    응답JSON       NVARCHAR(MAX) NULL,                      -- Gemini 3-way 합성 결과 (성공 시)
    모델           NVARCHAR(50)  NULL,                      -- 사용 모델명 (gemini-2.5-pro 등)
    실패사유       NVARCHAR(500) NULL,
    등록일시       DATETIME2     NOT NULL DEFAULT SYSDATETIME(),
    수정일시       DATETIME2     NOT NULL DEFAULT SYSDATETIME(),
    CONSTRAINT PK_FC_고급보고서 PRIMARY KEY (일련번호),
    CONSTRAINT UQ_FC_고급보고서_담당_토큰 UNIQUE (담당자코드, 설문토큰),
    CONSTRAINT CK_FC_고급보고서_상태 CHECK (상태 IN ('P', 'R', 'F'))
);

CREATE INDEX idx_FC_고급보고서_담당_등록
    ON FC_고급보고서 (담당자코드, 등록일시 DESC);
