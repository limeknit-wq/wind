-- FC 팩스 발신번호 — 본인 팝빌 등록 발신번호 풀
-- 격리키: 담당자코드 = JWT noEmp. 본인 등록 번호만 본인 드롭다운에 노출.
-- 발신번호는 팝빌 포털에서 본인 인증 후 등록 → 우리 백엔드가 checkSenderNumber() 로 등록 여부 검증 → DB INSERT
-- 별칭(alias)은 사용자 식별용 메모 ("내 휴대폰" / "사무실 팩스" 등).
-- UNIQUE(담당자코드, 발신번호) — 같은 담당자가 같은 번호 중복 등록 방지

CREATE TABLE FC_팩스_발신번호 (
    일련번호       BIGINT IDENTITY(1,1) PRIMARY KEY,
    담당자코드     NVARCHAR(10)  NOT NULL,
    발신번호       NVARCHAR(20)  NOT NULL,
    별칭           NVARCHAR(50)  NULL,
    등록일시       DATETIME2     NOT NULL DEFAULT SYSDATETIME(),
    삭제여부       NCHAR(1)      NOT NULL DEFAULT 'F'
);

CREATE UNIQUE INDEX uk_FC_팩스_발신번호_담당자_번호
    ON FC_팩스_발신번호 (담당자코드, 발신번호)
    WHERE 삭제여부 = 'F';

CREATE INDEX idx_FC_팩스_발신번호_담당자_등록일시
    ON FC_팩스_발신번호 (담당자코드, 등록일시 DESC)
    WHERE 삭제여부 = 'F';
