-- FC_일정 — FC(설계사) 본인 일정. 캘린더 + 고객 미팅 연결.
-- 격리 키: FC사원코드 = JWT noEmp. 다른 FC 데이터 접근 시 404 은닉.
-- 정책: 단일 날짜만 (멀티데이 X), 반복 X, 알림 X, 종일 시 시간 NULL.

CREATE TABLE FC_일정 (
    일련번호       BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    FC사원코드     NVARCHAR(10)   NOT NULL,
    제목           NVARCHAR(200)  NOT NULL,
    일정유형       NVARCHAR(20)   NOT NULL,
        -- '개인 일정' | '고객 미팅' | '교육' | '내부 일정'
    고객일련번호   BIGINT         NULL,
        -- '고객 미팅'일 때만 채움 (cross-module, FK 제약 없음)
    일정날짜       DATE           NOT NULL,
    시작시간       TIME(0)        NULL,
        -- 종일이면 NULL
    종료시간       TIME(0)        NULL,
    종일여부       NCHAR(1)       NOT NULL DEFAULT 'F',
        -- 'T'/'F'. 'T'면 시작·종료 NULL
    메모           NVARCHAR(MAX)  NULL,
    등록일시       DATETIME2      NOT NULL DEFAULT SYSDATETIME(),
    수정일시       DATETIME2      NOT NULL DEFAULT SYSDATETIME(),
    삭제여부       NCHAR(1)       NOT NULL DEFAULT 'F'
);

-- 캘린더 범위 조회: FC + 날짜 범위 + 삭제 안 된 것
CREATE INDEX idx_FC일정_사원_날짜 ON FC_일정 (FC사원코드, 일정날짜, 삭제여부);

-- 고객 상세에서 "이 고객의 일정" 조회용 (filtered index)
CREATE INDEX idx_FC일정_고객 ON FC_일정 (고객일련번호) WHERE 고객일련번호 IS NOT NULL;
