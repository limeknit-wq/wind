-- ============================================================================
-- module-100-fc 결제·포인트 도메인 DDL
-- 대상 DB: beta-mssql-web (mega2014)
-- 적용: SSMS 또는 sqlcmd 로 수동 실행 (ddl-auto: none)
--
-- ※ 운영중 컬럼 추가 시 (이미 FC_결제 존재 시) — 신규 컬럼만 ALTER 로 추가:
--   ALTER TABLE FC_결제 ADD 사용포인트 BIGINT NULL;
--   ALTER TABLE FC_결제 ADD 상품슬러그 NVARCHAR(50) NULL;
--   ALTER TABLE FC_결제 ADD 수량 INT NULL;
--   ALTER TABLE FC_결제 ADD 예약상품데이터 NVARCHAR(MAX) NULL;
--   ALTER TABLE FC_결제 ADD 지역그룹 NVARCHAR(20) NULL;
-- ============================================================================

-- 1) FC_결제 ---------------------------------------------------------------
CREATE TABLE FC_결제 (
    일련번호                BIGINT IDENTITY(1,1) PRIMARY KEY,
    주문번호                NVARCHAR(64)         NOT NULL,           -- toss orderId, 6~64자, UNIQUE
    결제키                  NVARCHAR(200)        NULL,               -- toss paymentKey (prepare 시 NULL)
    사원코드                NVARCHAR(10)         NOT NULL,
    목적                    NVARCHAR(20)         NOT NULL,           -- POINT_CHARGE / DB_PURCHASE / EDU_PURCHASE
    결제방식                NVARCHAR(30)         NULL,               -- CARD/VIRTUAL_ACCOUNT/TRANSFER/EASY_PAY/MOBILE_PHONE/...
    주문명                  NVARCHAR(100)        NOT NULL,
    요청금액                BIGINT               NOT NULL,           -- prepare 시 토스 결제 요청 금액 (변조 방지 비교용)
    사용포인트              BIGINT               NULL,               -- 결제 시 사용한 포인트(prepare 시 예약, confirm 후 실제 차감). PURCHASE 계열에서만 사용
    상품슬러그              NVARCHAR(50)         NULL,               -- DB 스토어 상품 식별자 (charge/megacare/daiku/refund/fingerprint). PURCHASE 계열에서만 사용
    수량                    INT                  NULL,               -- 구매 수량 (DB 건수). PURCHASE 계열에서만 사용
    예약상품데이터          NVARCHAR(MAX)        NULL,               -- DB_PURCHASE 예약된 풀 lead 데이터 JSON (confirm 시 FC_고객 INSERT 에 사용)
    지역그룹                NVARCHAR(20)         NULL,               -- DB_PURCHASE 광역 지역 그룹 (SUDOGWON/CHUNGCHEONG/...). 예약 만료 시 동일 그룹 재예약 등에 사용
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
