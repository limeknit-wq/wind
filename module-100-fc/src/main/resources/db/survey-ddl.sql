-- =============================================================================
-- FC AI 사전 설문지 — 알림톡으로 고객에게 발송 → 고객이 공개 URL에서 응답 작성
-- 흐름:
--   1) FC가 PlannerInsuranceDesign 의 "설문지 작성하기" 모달에서 발송 → 상태='S'(발송) INSERT
--   2) 알림톡 본문 #{설문링크} = 토큰. 고객이 https://sbt-root.com/survey/{token} 진입
--   3) 고객이 10문항 + 필수 동의 작성 후 제출 → 응답JSON UPDATE + 상태='C'(완료)
--   4) 만료(7일) 지나면 스케줄러가 상태='E'(만료) 로 일괄 처리
-- 격리:
--   - 담당자코드 = 발송한 FC 의 JWT noEmp
--   - 한 고객에게 여러 번 발송 가능 → 여러 row (불러오기 시 사용자가 선택)
-- 매칭(불러오기):
--   - 담당자코드 = 본인 + 고객명 + 휴대전화(숫자만) 정확 일치 + 상태='C' + 삭제='F'
-- =============================================================================

CREATE TABLE FC_AI사전설문 (
    일련번호       BIGINT IDENTITY(1,1) NOT NULL,
    담당자코드     NVARCHAR(10)  NOT NULL,                  -- 발송한 FC (JWT noEmp)
    토큰           NVARCHAR(32)  NOT NULL,                  -- UUID v4 hex 32자 (대시 제거)
    고객명         NVARCHAR(50)  NOT NULL,                  -- 발송 입력값 스냅샷
    휴대전화       NVARCHAR(20)  NOT NULL,                  -- 숫자만 스냅샷 (매칭 키)
    생년월일       NVARCHAR(10)  NULL,                      -- YYYYMMDD 8자리 (옵셔널)
    상태           CHAR(1)       NOT NULL,                  -- 'S'=sent / 'C'=completed / 'E'=expired
    발송일시       DATETIME2     NOT NULL DEFAULT SYSDATETIME(),
    만료일시       DATETIME2     NOT NULL,                  -- 발송일시 + 7일
    완료일시       DATETIME2     NULL,
    응답JSON       NVARCHAR(MAX) NULL,                      -- 10문항 + 인증/동의 (아래 스키마)
    동의여부       NCHAR(1)      NOT NULL DEFAULT 'F',      -- ③ 개인정보 수집·이용 (필수 동의), 'T'/'F'
    알림톡요청ID   NVARCHAR(100) NULL,                      -- NCP 응답 requestId (디버깅)
    알림톡상태     NVARCHAR(20)  NULL,                      -- 'SENT'/'FAILED'/'SMS_FALLBACK'
    알림톡오류     NVARCHAR(500) NULL,                      -- 실패 사유 원문
    등록일시       DATETIME2     NOT NULL DEFAULT SYSDATETIME(),
    수정일시       DATETIME2     NOT NULL DEFAULT SYSDATETIME(),
    삭제여부       NCHAR(1)      NOT NULL DEFAULT 'F',
    CONSTRAINT PK_FC_AI사전설문 PRIMARY KEY (일련번호),
    CONSTRAINT UQ_FC_AI사전설문_토큰 UNIQUE (토큰),
    CONSTRAINT CK_FC_AI사전설문_상태 CHECK (상태 IN ('S', 'C', 'E'))
);

-- 불러오기 매칭 (담당자 + 이름 + 휴대전화, 완료만)
CREATE INDEX idx_FC_AI사전설문_담당자_고객
    ON FC_AI사전설문 (담당자코드, 고객명, 휴대전화, 발송일시 DESC)
    WHERE 삭제여부 = 'F' AND 상태 = 'C';

-- 만료 스케줄러용
CREATE INDEX idx_FC_AI사전설문_만료
    ON FC_AI사전설문 (상태, 만료일시)
    WHERE 삭제여부 = 'F';

-- =============================================================================
-- 응답JSON 스키마 (NVARCHAR(MAX) 안에 직렬화)
-- =============================================================================
-- {
--   "customer": { "name": "홍길동", "birthDate": "19850506", "phone": "01012345678" },
--   "answers": {
--     "q1_job":          { "options": ["사무직/회사원"], "custom": "회사명 자유입력" },
--     "q2_personality":  { "options": ["외향적/적극적", "계획적/분석적"], "custom": "" },
--     "q3_income":       { "options": ["500~700만 원"], "custom": "" },
--     "q4_savings":      { "options": ["약 30~50% 저축 중"], "custom": "" },
--     "q5_assets":       { "options": ["예금/적금", "주식·펀드·ETF"], "custom": "" },
--     "q6_family":       { "options": ["기혼/미취학 자녀"], "custom": "" },
--     "q7_concern":      { "priorities": ["[재무] 노후 자금 / 주택 / 부채", "[가족] 자녀 교육·진로"], "custom": "" },
--     "q8_interests":    { "options": ["운동·건강", "재테크·자기계발"] },
--     "q9_lifeStage":    { "options": ["육아·가정 형성기"], "custom": "" },
--     "q10_recentMind":  { "options": ["재무 / 돈", "건강 / 컨디션"], "custom": "최대 1000자 자유입력" }
--   },
--   "consents": {
--     "mydataAuth":   false,   -- ① 마이데이터 (선택)
--     "credit4uAuth": false,   -- ② 크레딧포유(토스) (선택)
--     "privacy":      true     -- ③ 개인정보·AI 활용 (필수)
--   },
--   "submittedAt": "2026-06-15T13:45:00+09:00"
-- }
