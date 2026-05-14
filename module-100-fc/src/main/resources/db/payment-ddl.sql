-- ============================================================================
-- module-100-fc 결제·포인트 도메인 DDL
-- 대상 DB: beta-mssql-rds-public (mega2014)
-- 적용: SSMS 또는 sqlcmd 로 수동 실행 (ddl-auto: none)
-- ============================================================================

-- 1) FC_결제 ---------------------------------------------------------------
CREATE TABLE FC_결제 (
    일련번호                BIGINT IDENTITY(1,1) PRIMARY KEY,
    주문번호                NVARCHAR(64)         NOT NULL,           -- toss orderId, 6~64자, UNIQUE
    결제키                  NVARCHAR(200)        NULL,               -- toss paymentKey (prepare 시 NULL)
    사원코드                NVARCHAR(10)         NOT NULL,
    목적                    NVARCHAR(20)         NOT NULL,           -- POINT_CHARGE / PURCHASE
    결제방식                NVARCHAR(30)         NULL,               -- CARD/VIRTUAL_ACCOUNT/TRANSFER/EASY_PAY/MOBILE_PHONE/...
    주문명                  NVARCHAR(100)        NOT NULL,
    요청금액                BIGINT               NOT NULL,           -- prepare 시 사용자 요청 금액 (변조 방지 비교용)
    승인금액                BIGINT               NULL,               -- confirm 응답 totalAmount
    잔액                    BIGINT               NULL,               -- confirm 응답 balanceAmount (취소 가능 잔액)
    상태                    NVARCHAR(30)         NOT NULL,           -- READY/IN_PROGRESS/WAITING_FOR_DEPOSIT/DONE/CANCELED/PARTIAL_CANCELED/FAILED/EXPIRED
    시크릿                  NVARCHAR(50)         NULL,               -- 웹훅 검증용 Payment.secret
    가상계좌_은행코드       NVARCHAR(10)         NULL,
    가상계좌_계좌번호       NVARCHAR(30)         NULL,
    가상계좌_입금자명       NVARCHAR(100)        NULL,
    가상계좌_입금기한       DATETIME2            NULL,
    실패코드                NVARCHAR(50)         NULL,
    실패메시지              NVARCHAR(500)        NULL,
    요청일시                DATETIME2            NOT NULL DEFAULT SYSDATETIME(),
    승인일시                DATETIME2            NULL,
    응답원본                NVARCHAR(MAX)        NULL,               -- 토스 confirm 전체 응답 JSON (감사용)
    등록일시                DATETIME2            NOT NULL DEFAULT SYSDATETIME(),
    수정일시                DATETIME2            NOT NULL DEFAULT SYSDATETIME(),
    CONSTRAINT UQ_FC_결제_주문번호 UNIQUE (주문번호)
);
CREATE INDEX idx_FC_결제_사원_등록일시 ON FC_결제 (사원코드, 등록일시 DESC);
CREATE INDEX idx_FC_결제_상태        ON FC_결제 (상태);
CREATE UNIQUE INDEX uq_FC_결제_결제키 ON FC_결제 (결제키) WHERE 결제키 IS NOT NULL;

-- 2) FC_포인트_잔액 --------------------------------------------------------
CREATE TABLE FC_포인트_잔액 (
    사원코드                NVARCHAR(10)         NOT NULL PRIMARY KEY,
    잔액                    BIGINT               NOT NULL DEFAULT 0,
    수정일시                DATETIME2            NOT NULL DEFAULT SYSDATETIME()
);

-- 3) FC_포인트_원장 --------------------------------------------------------
CREATE TABLE FC_포인트_원장 (
    일련번호                BIGINT IDENTITY(1,1) PRIMARY KEY,
    사원코드                NVARCHAR(10)         NOT NULL,
    구분                    NVARCHAR(20)         NOT NULL,           -- CHARGE/USE/REFUND/EXPIRE/ADJUST
    금액                    BIGINT               NOT NULL,           -- 양수: 증가, 음수: 감소
    잔액후                  BIGINT               NOT NULL,           -- 거래 직후 잔액 (감사용)
    결제일련번호            BIGINT               NULL,               -- FC_결제 FK (CHARGE/REFUND시)
    메모                    NVARCHAR(200)        NULL,
    등록일시                DATETIME2            NOT NULL DEFAULT SYSDATETIME()
);
CREATE INDEX idx_FC_포인트_원장_사원_등록일시 ON FC_포인트_원장 (사원코드, 등록일시 DESC);
CREATE INDEX idx_FC_포인트_원장_결제           ON FC_포인트_원장 (결제일련번호);

-- 4) FC_웹훅_수신이력 (멱등 처리용) ----------------------------------------
-- 토스 웹훅 transmission-id 헤더 기준 중복 수신 차단
CREATE TABLE FC_웹훅_수신이력 (
    일련번호                BIGINT IDENTITY(1,1) PRIMARY KEY,
    전송ID                  NVARCHAR(100)        NOT NULL,           -- tosspayments-webhook-transmission-id
    이벤트타입              NVARCHAR(50)         NULL,               -- PAYMENT_STATUS_CHANGED / DEPOSIT_CALLBACK 등
    주문번호                NVARCHAR(64)         NULL,
    바디                    NVARCHAR(MAX)        NULL,               -- 원본 JSON (감사용)
    처리결과                NVARCHAR(20)         NOT NULL,           -- OK / DUPLICATE / INVALID_SECRET / ERROR
    등록일시                DATETIME2            NOT NULL DEFAULT SYSDATETIME(),
    CONSTRAINT UQ_FC_웹훅_전송ID UNIQUE (전송ID)
);
