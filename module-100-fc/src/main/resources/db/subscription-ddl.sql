-- FC 구독 — 유료 플랜(Basic/Premium) 구독 상태 보관
-- 격리키: 담당자코드 = JWT noEmp. 본인 구독만 조회.
-- "Basic 이상" 활성 구독이 있어야 설계요청/보험청구/실적리포트 사용 가능.
-- 활성 판정: 상태='활성' AND 만료일시 >= now. 만료일시는 결제주기에 따라 +1개월/+1년.
-- 결제 성공(FcPaymentService.confirm, purpose=SUBSCRIPTION) 시 활성화. 결제주문번호로 결제건 연결.

CREATE TABLE FC_구독 (
    일련번호       BIGINT IDENTITY(1,1) PRIMARY KEY,
    담당자코드     NVARCHAR(10)  NOT NULL,
    플랜           NVARCHAR(20)  NOT NULL,   -- 'Basic' | 'Premium'
    결제주기       NVARCHAR(10)  NOT NULL,   -- '월결제' | '연결제'
    상태           NVARCHAR(10)  NOT NULL DEFAULT '활성',  -- '활성' | '만료' | '취소'
    시작일시       DATETIME2     NOT NULL DEFAULT SYSDATETIME(),
    만료일시       DATETIME2     NOT NULL,
    결제주문번호   NVARCHAR(64)  NULL,
    등록일시       DATETIME2     NOT NULL DEFAULT SYSDATETIME(),
    수정일시       DATETIME2     NOT NULL DEFAULT SYSDATETIME()
);

-- 활성 구독 조회 최적화 (담당자 + 상태 + 만료일시)
CREATE INDEX idx_FC_구독_담당자_상태_만료
    ON FC_구독 (담당자코드, 상태, 만료일시 DESC);
