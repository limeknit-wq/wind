-- FC 보험사 번호 관리 — 청구·팩스 전송용 보험사별 팩스/담당자 번호 보관
-- 격리키: 담당자코드 = JWT noEmp. 본인 데이터만 CRUD.
-- 팩스/담당자 전화번호는 숫자만 저장(서버에서 normalize), 표시 시 frontend formatPhoneNumber 적용.

CREATE TABLE FC_보험사번호 (
    일련번호       BIGINT IDENTITY(1,1) PRIMARY KEY,
    담당자코드     NVARCHAR(10)  NOT NULL,
    보험사         NVARCHAR(100) NOT NULL,
    팩스번호       NVARCHAR(20)  NOT NULL,
    담당자번호     NVARCHAR(20)  NULL,
    비고           NVARCHAR(MAX) NULL,
    등록일시       DATETIME2     NOT NULL DEFAULT SYSDATETIME(),
    수정일시       DATETIME2     NOT NULL DEFAULT SYSDATETIME(),
    삭제여부       NCHAR(1)      NOT NULL DEFAULT 'F'
);

CREATE INDEX idx_FC_보험사번호_담당자_등록일시
    ON FC_보험사번호 (담당자코드, 등록일시 DESC)
    WHERE 삭제여부 = 'F';

CREATE INDEX idx_FC_보험사번호_담당자_보험사
    ON FC_보험사번호 (담당자코드, 보험사)
    WHERE 삭제여부 = 'F';
