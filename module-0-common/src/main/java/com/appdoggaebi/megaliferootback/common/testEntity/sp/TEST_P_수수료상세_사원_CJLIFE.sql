
CREATE procedure [dbo].[TEST_P_수수료상세_사원_CJLIFE](
     @마감일자 varchar(8)    = ''
    ,@본부코드 varchar(10)   = ''
    ,@등록자   varchar(15)   = ''
)
AS
BEGIN
    SET NOCOUNT ON;

    declare
           @현재일자       VARCHAR(8) = ''
          ,@업적년월       VARCHAR(6) = ''
          ,@업적년월말일자 VARCHAR(8) = ''

    set @현재일자 = convert(varchar(8),getdate(),112);
    SET @업적년월     = LEFT(@마감일자,6);
    SET @업적년월말일자 = CONVERT(VARCHAR(8),DATEADD(DD,-1,DATEADD(MM,1,@업적년월+'01')),112);
    SET @마감일자 = @업적년월말일자;

    IF OBJECT_ID('tempdb..#임시_사원마스터') IS NOT NULL DROP TABLE #임시_사원마스터;
    IF OBJECT_ID('tempdb..#임시_계약마스터') IS NOT NULL DROP TABLE #임시_계약마스터;
    IF OBJECT_ID('tempdb..#임시_수수료상세_사원') IS NOT NULL DROP TABLE #임시_수수료상세_사원;
    IF OBJECT_ID('tempdb..#tmp기초계약정보') IS NOT NULL DROP TABLE #tmp기초계약정보;
    IF OBJECT_ID('tempdb..#tmp수수료공유') IS NOT NULL DROP TABLE #tmp수수료공유;
    IF OBJECT_ID('tempdb..#규정캐시') IS NOT NULL DROP TABLE #규정캐시;

    create table #임시_사원마스터(
         사원코드        varchar(10) COLLATE DATABASE_DEFAULT
        ,직급코드        varchar(10) COLLATE DATABASE_DEFAULT
        ,직급명          varchar(20) COLLATE DATABASE_DEFAULT
        ,재직구분        varchar(10) COLLATE DATABASE_DEFAULT
        ,본부코드        varchar(10) COLLATE DATABASE_DEFAULT
        ,지사코드        varchar(10) COLLATE DATABASE_DEFAULT
        ,지점코드        varchar(10) COLLATE DATABASE_DEFAULT
        ,센터코드        varchar(10) COLLATE DATABASE_DEFAULT
        ,팀코드          varchar(10) COLLATE DATABASE_DEFAULT
        ,유치사원코드    varchar(15) COLLATE DATABASE_DEFAULT
        ,입사일자        varchar(10) COLLATE DATABASE_DEFAULT
    )

    create table #임시_계약마스터(
         증권번호        varchar(50) COLLATE DATABASE_DEFAULT
        ,계약일자        varchar(10) COLLATE DATABASE_DEFAULT
        ,보험사코드      varchar(10) COLLATE DATABASE_DEFAULT
        ,모집사원코드    varchar(15) COLLATE DATABASE_DEFAULT
        ,수금사원코드    varchar(15) COLLATE DATABASE_DEFAULT
        ,팀장코드        varchar(15) COLLATE DATABASE_DEFAULT
        ,지점장코드      varchar(15) COLLATE DATABASE_DEFAULT
        ,본부장코드      varchar(15) COLLATE DATABASE_DEFAULT
        ,보험사구분      varchar(10) COLLATE DATABASE_DEFAULT
        ,계약상태        varchar(30) COLLATE DATABASE_DEFAULT
        ,상품구분        varchar(20) COLLATE DATABASE_DEFAULT
        ,상품보종        varchar(20) COLLATE DATABASE_DEFAULT
        ,납입방법        varchar(30) COLLATE DATABASE_DEFAULT
        ,상품명          varchar(200) COLLATE DATABASE_DEFAULT
        ,월초보험료      int default 0
        ,환산보험료      int default 0
        ,납입회차        int default 0
        ,경과회차        int default 0
        ,본부코드        varchar(10) COLLATE DATABASE_DEFAULT
        ,지사코드        varchar(10) COLLATE DATABASE_DEFAULT
        ,지점코드        varchar(10) COLLATE DATABASE_DEFAULT
        ,센터코드        varchar(10) COLLATE DATABASE_DEFAULT
        ,팀코드          varchar(10) COLLATE DATABASE_DEFAULT
        ,최종납입월도    varchar(10) COLLATE DATABASE_DEFAULT
        ,최종납입일자    varchar(10) COLLATE DATABASE_DEFAULT
        ,수입수수료      numeric(18,0) default 0

        ,FC초회유지SEQ   INT DEFAULT 0
        ,FC총지급회차    INT DEFAULT 0
        ,초회지급율      numeric(5,1) default 0
        ,유지지급율      numeric(5,1) default 0
        ,일반지급율      numeric(5,1) default 0
        ,환수율          numeric(5,1) default 0
        ,자동차지급율    numeric(5,1) default 0

        ,초회수수료금액  numeric(18,0) default 0
        ,유지수수료금액  numeric(18,0) default 0
        ,환수수수료금액  numeric(18,0) default 0

        ,팀장초회유지SEQ    INT DEFAULT 0
        ,지점장초회유지SEQ  INT DEFAULT 0
        ,본부장초회유지SEQ  INT DEFAULT 0

        ,팀장총지급회차     INT DEFAULT 0
        ,지점장총지급회차   INT DEFAULT 0
        ,본부장총지급회차   INT DEFAULT 0

        ,팀장기본지급율     decimal(18,10) default 0
        ,지점장기본지급율   decimal(18,10) default 0
        ,본부장기본지급율   decimal(18,10) default 0

        ,팀장지급율         numeric(5,1) default 0
        ,지점장지급율       numeric(5,1) default 0
        ,본부장지급율       numeric(5,1) default 0

        ,팀장금액           numeric(18,0) default 0
        ,지점장금액         numeric(18,0) default 0
        ,본부장금액         numeric(18,0) default 0

        ,총지급율           numeric(5,1) default 0
        ,SEQNO              numeric(18,0) default 0

        ,분배구분           varchar(10) COLLATE DATABASE_DEFAULT

        ,OV산출방식         varchar(10) COLLATE DATABASE_DEFAULT DEFAULT '차감'
        ,정률OV수령자직책   varchar(10) COLLATE DATABASE_DEFAULT
        ,정률OV수령자코드   varchar(15) COLLATE DATABASE_DEFAULT
        ,정률OV비율         decimal(18,10) default 0
        ,정률OV기준         varchar(10) COLLATE DATABASE_DEFAULT
        ,정률규정SEQ         int default 0
        ,정률OV규정타입      varchar(10) COLLATE DATABASE_DEFAULT
    )

    CREATE TABLE #임시_수수료상세_사원(
        업적년월        varchar(10) COLLATE DATABASE_DEFAULT
        ,사원코드       varchar(15) COLLATE DATABASE_DEFAULT
        ,본부코드       varchar(10) COLLATE DATABASE_DEFAULT
        ,지사코드       varchar(10) COLLATE DATABASE_DEFAULT
        ,지점코드       varchar(10) COLLATE DATABASE_DEFAULT
        ,센터코드       varchar(10) COLLATE DATABASE_DEFAULT
        ,팀코드         varchar(10) COLLATE DATABASE_DEFAULT
        ,수수료명       varchar(30) COLLATE DATABASE_DEFAULT
        ,제휴사         varchar(50) COLLATE DATABASE_DEFAULT
        ,증권번호       varchar(50) COLLATE DATABASE_DEFAULT
        ,회차           int
        ,수수료구분     varchar(20) COLLATE DATABASE_DEFAULT
        ,지급구분       varchar(20) COLLATE DATABASE_DEFAULT
        ,수수료집계구분 varchar(10) COLLATE DATABASE_DEFAULT
        ,상품종류       varchar(50) COLLATE DATABASE_DEFAULT
        ,상품명         varchar(200) COLLATE DATABASE_DEFAULT
        ,납입보험료     numeric(18,0)
        ,환산보험료     numeric(18,0)
        ,지급율         numeric(5,2)
        ,지급액         numeric(18,0)
        ,기지급일       varchar(10) COLLATE DATABASE_DEFAULT
        ,마감구분       varchar(20) COLLATE DATABASE_DEFAULT
        ,수금사원코드   varchar(20) COLLATE DATABASE_DEFAULT
        ,수수료구분명   varchar(20) COLLATE DATABASE_DEFAULT
        ,계약일자       varchar(10) COLLATE DATABASE_DEFAULT
        ,상품보종       varchar(20) COLLATE DATABASE_DEFAULT
        ,정산월초       numeric(18,0) default 0
        ,정률규정SEQ    int default 0
        ,등록자         varchar(15) COLLATE DATABASE_DEFAULT
        ,비고           varchar(200) COLLATE DATABASE_DEFAULT
    )

    UPDATE A
       SET A.보험사 = B.CD_CODE
      FROM TEST_수수료계약업로드_수입 A
           INNER JOIN SY_HRCODE B (NOLOCK) ON LTRIM(RTRIM(B.NM_CODE)) = LTRIM(RTRIM(A.보험사))
                                           AND B.CL_CODE = 'IS01'
                                           AND B.CD_CODE <> '*'
           INNER JOIN 사원마스터V C (NOLOCK) ON A.등록자 = C.사원코드
                                            AND C.사업단 = @본부코드
     WHERE A.적용월 = LEFT(@마감일자,6)
       AND A.보험사 NOT LIKE 'ISR%'

    UPDATE A
       SET A.보험사 = 'ISR117'
      FROM TEST_수수료계약업로드_수입 A
           INNER JOIN 사원마스터V C (NOLOCK) ON A.등록자 = C.사원코드 AND C.사업단 = @본부코드
     WHERE A.적용월 = LEFT(@마감일자,6)
       AND LTRIM(RTRIM(A.보험사)) = '현대라이프'


    insert into #임시_사원마스터
           (사원코드,직급코드,직급명,재직구분,본부코드,지사코드,지점코드,센터코드,팀코드,유치사원코드,입사일자)
    select  a.사원코드, a.직책코드, a.직책, a.재직구분명 AS 재직구분
            ,a.사업단 AS 본부코드
            ,ISNULL(a.본부,'') AS 지사코드
            ,ISNULL(a.지점,'') AS 지점코드
            ,ISNULL(a.센터,'') AS 센터코드
            ,ISNULL(a.팀,'')   AS 팀코드
           ,a.유치자코드, a.입사일자
    from    사원마스터v as a (nolock)
    where   a.사업단 = @본부코드

    select  a.증권번호, a.계약일자
            ,A.보험사 AS 보험사코드
            ,a.수금사원, a.상품종류, a.납입방법, a.상품명, a.보험료, a.환산보험료, a.종납회차, a.계약상태, a.수입수수료
            ,(CASE WHEN LEFT(A.보험사,4) = 'ISR1' THEN '생보' ELSE '손보' END) AS 보험사구분
            ,b.본부코드, b.지사코드, b.지점코드, b.센터코드, b.팀코드
    into    #tmp기초계약정보
    from    TEST_수수료계약업로드_수입 as a (nolock)
            INNER JOIN #임시_사원마스터 AS B ON A.수금사원 = B.사원코드
    where   a.적용월 = left(@마감일자,6)

    select  계약코드, 보험사코드
            ,(case when (보험사코드 = 'ISR104' and len(증권번호) < 13)
                   then right('0000'+증권번호,13)
                   else 증권번호 end) as 증권번호
            ,사원코드, 공유구분, 공유율, 비고
    into    #tmp수수료공유
    from    수수료공유자 (nolock)

    insert into #임시_계약마스터(
                증권번호,계약일자,보험사코드,수금사원코드,상품보종,납입방법,상품명,월초보험료,환산보험료,납입회차,계약상태,수입수수료
                ,보험사구분,본부코드,지사코드,지점코드,센터코드,팀코드,분배구분
    )
    select  a.증권번호, a.계약일자, a.보험사코드
            ,(case when isnull(b.공유율,0) = 0 then a.수금사원 else b.사원코드 end) as 수금사원
            ,a.상품종류, a.납입방법, a.상품명, a.보험료, a.환산보험료, a.종납회차, a.계약상태
            ,(case when isnull(b.공유율,0) = 0 then a.수입수수료
                   else a.수입수수료 * isnull(b.공유율,0) / 100.0 end) as 수입수수료
            ,a.보험사구분, a.본부코드, a.지사코드, a.지점코드, a.센터코드, a.팀코드
            ,(case when isnull(b.공유율,0) = 0 then '일반' else '분배' end) as 구분
    from    #tmp기초계약정보 as a
            left outer join #tmp수수료공유 as b on a.증권번호 = b.증권번호

    DROP TABLE #tmp수수료공유;

    update  a
    set     본부코드 = b.본부코드, 지사코드 = b.지사코드, 지점코드 = b.지점코드
           ,센터코드 = b.센터코드, 팀코드   = b.팀코드
    from    #임시_계약마스터 as a
            inner join #임시_사원마스터 as b on a.수금사원코드 = b.사원코드

    update  a
    set     팀장코드 = isnull(b.사원코드,'')
    from    #임시_계약마스터 as a
            inner join #임시_사원마스터 as b
                on a.본부코드 = b.본부코드 and a.지사코드 = b.지사코드
               and a.지점코드 = b.지점코드 and a.센터코드 = b.센터코드
    where   b.직급명 = '팀장'
    and     b.재직구분 in('재직','위촉')

    update  a
    set     지점장코드 = isnull(b.사원코드,'')
    from    #임시_계약마스터 as a
            inner join #임시_사원마스터 as b on a.본부코드 = b.본부코드 and a.지사코드 = b.지사코드 and a.지점코드 = b.지점코드
    where   b.직급명 = '지점장'
    and     b.재직구분 in('재직','위촉')

    update  a
    set     본부장코드 = isnull(b.사원코드,'')
    from    #임시_계약마스터 as a
            inner join #임시_사원마스터 as b on a.본부코드 = b.본부코드 and a.지사코드 = b.지사코드
    where   b.직급명 = '본부장'
    and     b.재직구분 in('재직','위촉')

    update a set 팀장코드 = '', 지점장코드 = '' from #임시_계약마스터 as a where a.본부장코드 = a.수금사원코드
    update a set 팀장코드 = '' from #임시_계약마스터 as a where a.지점장코드 = a.수금사원코드

    update  a
    set     납입회차 = 1
    from    #임시_계약마스터 as a
    where   상품보종 in('일반','자동차')


    -- [주석처리 2026-06-04] 환수 패널티면제 로직 - 이 SP에서 적용하면 안됨
    /*
    UPDATE a
    SET    수입수수료 = CAST(수입수수료 / 1.15 AS INT)
    FROM   #임시_계약마스터 a
    WHERE  a.수입수수료 < 0
      AND  a.계약상태 IN (N'감액', N'실효', N'해약', N'해지')
      AND  EXISTS (
        SELECT 1 FROM TEST_환수패널티_제외 ex
        WHERE ex.사용여부 = 'Y'
          AND (
            (ex.제외구분 = N'지점' AND a.지점코드 = ex.조직코드)
            OR (ex.제외구분 = N'센터' AND a.센터코드 = ex.조직코드)
            OR (ex.제외구분 = N'팀'   AND a.팀코드   = ex.조직코드)
            OR (ex.제외구분 = N'FC'   AND a.수금사원코드 = ex.FC코드)
          )
          AND (ex.시작일 IS NULL OR @마감일자 >= ex.시작일)
          AND (ex.종료일 IS NULL OR @마감일자 <= ex.종료일)
      )
    */



    UPDATE a
    SET    a.OV산출방식       = r.OV산출방식,
           a.정률OV수령자직책 = r.OV수령자직책,
           a.정률OV수령자코드 = r.OV수령자코드,
           a.정률OV비율       = r.OV비율,
           a.정률OV기준       = r.OV기준,
           a.정률규정SEQ      = r.SEQ,
           a.정률OV규정타입   = r.규정타입
    FROM   #임시_계약마스터 a
           INNER JOIN TEST_OV_정률규정 r
             ON  r.사용여부   = 'Y'
             AND r.규정단위   = N'지점'
             AND a.지점코드   = r.지점코드
             AND (r.FC코드     IS NULL OR a.수금사원코드 = r.FC코드)
             AND (r.보험사코드 IS NULL OR a.보험사코드   = r.보험사코드)
             AND (r.보종       IS NULL OR a.상품보종     = r.보종)
             AND a.계약일자  >= r.시작일
             AND a.계약일자  <= r.종료일
             AND (r.적용구분 = N'전체'
                  OR (r.적용구분 = N'초회' AND LEFT(a.계약일자,6) = LEFT(@마감일자,6))
                  OR (r.적용구분 = N'유지' AND LEFT(a.계약일자,6) <> LEFT(@마감일자,6)))
             AND (r.OV비율 = 0 OR r.OV수령자코드 IS NOT NULL)

    UPDATE a
    SET    a.OV산출방식       = r.OV산출방식,
           a.정률OV수령자직책 = r.OV수령자직책,
           a.정률OV수령자코드 = r.OV수령자코드,
           a.정률OV비율       = r.OV비율,
           a.정률OV기준       = r.OV기준,
           a.정률규정SEQ      = r.SEQ,
           a.정률OV규정타입   = r.규정타입
    FROM   #임시_계약마스터 a
           INNER JOIN TEST_OV_정률규정 r
             ON  r.사용여부   = 'Y'
             AND r.규정단위   = N'센터'
             AND a.센터코드   = r.지점코드
             AND (r.FC코드     IS NULL OR a.수금사원코드 = r.FC코드)
             AND (r.보험사코드 IS NULL OR a.보험사코드   = r.보험사코드)
             AND (r.보종       IS NULL OR a.상품보종     = r.보종)
             AND a.계약일자  >= r.시작일
             AND a.계약일자  <= r.종료일
             AND (r.적용구분 = N'전체'
                  OR (r.적용구분 = N'초회' AND LEFT(a.계약일자,6) = LEFT(@마감일자,6))
                  OR (r.적용구분 = N'유지' AND LEFT(a.계약일자,6) <> LEFT(@마감일자,6)))
             AND (r.OV비율 = 0 OR r.OV수령자코드 IS NOT NULL)

    UPDATE a
    SET    a.OV산출방식       = r.OV산출방식,
           a.정률OV수령자직책 = r.OV수령자직책,
           a.정률OV수령자코드 = r.OV수령자코드,
           a.정률OV비율       = r.OV비율,
           a.정률OV기준       = r.OV기준,
           a.정률규정SEQ      = r.SEQ,
           a.정률OV규정타입   = r.규정타입
    FROM   #임시_계약마스터 a
           INNER JOIN TEST_OV_정률규정 r
             ON  r.사용여부   = 'Y'
             AND r.규정단위   = N'팀'
             AND a.팀코드     = r.지점코드
             AND (r.FC코드     IS NULL OR a.수금사원코드 = r.FC코드)
             AND (r.보험사코드 IS NULL OR a.보험사코드   = r.보험사코드)
             AND (r.보종       IS NULL OR a.상품보종     = r.보종)
             AND a.계약일자  >= r.시작일
             AND a.계약일자  <= r.종료일
             AND (r.적용구분 = N'전체'
                  OR (r.적용구분 = N'초회' AND LEFT(a.계약일자,6) = LEFT(@마감일자,6))
                  OR (r.적용구분 = N'유지' AND LEFT(a.계약일자,6) <> LEFT(@마감일자,6)))
             AND (r.OV비율 = 0 OR r.OV수령자코드 IS NOT NULL)

    UPDATE a
    SET    a.OV산출방식       = r.OV산출방식,
           a.정률OV수령자직책 = r.OV수령자직책,
           a.정률OV수령자코드 = r.OV수령자코드,
           a.정률OV비율       = r.OV비율,
           a.정률OV기준       = r.OV기준,
           a.정률규정SEQ      = r.SEQ,
           a.정률OV규정타입   = r.규정타입
    FROM   #임시_계약마스터 a
           INNER JOIN TEST_OV_정률규정 r
             ON  r.사용여부   = 'Y'
             AND r.규정단위   = N'개인'
             AND r.FC코드    IS NOT NULL
             AND a.수금사원코드 = r.FC코드
             AND (r.보험사코드 IS NULL OR a.보험사코드 = r.보험사코드)
             AND (r.보종       IS NULL OR a.상품보종   = r.보종)
             AND a.계약일자  >= r.시작일
             AND a.계약일자  <= r.종료일
             AND (r.적용구분 = N'전체'
                  OR (r.적용구분 = N'초회' AND LEFT(a.계약일자,6) = LEFT(@마감일자,6))
                  OR (r.적용구분 = N'유지' AND LEFT(a.계약일자,6) <> LEFT(@마감일자,6)))
             AND (r.OV비율 = 0 OR r.OV수령자코드 IS NOT NULL)

    -- ★ 증권번호 단위 (최우선 — 특정 증권 오버라이드)
    UPDATE a
    SET    a.OV산출방식       = r.OV산출방식,
           a.정률OV수령자직책 = r.OV수령자직책,
           a.정률OV수령자코드 = r.OV수령자코드,
           a.정률OV비율       = r.OV비율,
           a.정률OV기준       = r.OV기준,
           a.정률규정SEQ      = r.SEQ,
           a.정률OV규정타입   = r.규정타입
    FROM   #임시_계약마스터 a
           INNER JOIN TEST_OV_정률규정 r
             ON  r.사용여부   = 'Y'
             AND r.규정단위   = N'증권번호'
             AND r.증권번호   IS NOT NULL
             AND a.증권번호   = r.증권번호
             AND (r.보험사코드 IS NULL OR a.보험사코드 = r.보험사코드)
             AND a.계약일자  >= r.시작일
             AND a.계약일자  <= r.종료일
             AND (r.적용구분 = N'전체'
                  OR (r.적용구분 = N'초회' AND LEFT(a.계약일자,6) = LEFT(@마감일자,6))
                  OR (r.적용구분 = N'유지' AND LEFT(a.계약일자,6) <> LEFT(@마감일자,6)))
             AND (r.OV비율 = 0 OR r.OV수령자코드 IS NOT NULL)


    -- v3: #임시_계약마스터 인덱스 (UPDATE WHERE 필터 가속)
    CREATE INDEX ix_tmp_팀장코드 ON #임시_계약마스터(팀장코드) WHERE 팀장코드 <> ''
    CREATE INDEX ix_tmp_지점장코드 ON #임시_계약마스터(지점장코드) WHERE 지점장코드 <> ''
    CREATE INDEX ix_tmp_본부장코드 ON #임시_계약마스터(본부장코드) WHERE 본부장코드 <> ''


    -- ======== [성능 최적화 v2 2026-06-05] SEQ+총지급회차+지급율 통합, 1차/2차 폴백 단일화 ========

    SELECT SEQ, 사원코드, ISNULL(보험사코드,'') as 보험사코드, ISNULL(보험사구분,'') as 보험사구분,
           ISNULL(상품보종,'') as 상품보종, ISNULL(시작일자,'') as 시작일자, ISNULL(종료일자,'99991231') as 종료일자,
           ISNULL(총지급회차,0) as 총지급회차, ISNULL(선지급월,0) as 선지급월, ISNULL(지급제한일자,'') as 지급제한일자,
           지급율01,지급율02,지급율03,지급율04,지급율05,지급율06,지급율07,지급율08,지급율09,지급율10,
           지급율11,지급율12,지급율13,지급율14,지급율15,지급율16,지급율17,지급율18,지급율19,지급율20,
           지급율21,지급율22,지급율23,지급율24,지급율25,지급율26,지급율27,지급율28,지급율29,지급율30,
           지급율31,지급율32,지급율33,지급율34,지급율35,지급율36,지급율37,지급율38,지급율39,지급율40,
           지급율41,지급율42,지급율43,지급율44,지급율45,지급율46,지급율47,지급율48,지급율49,지급율50,
           지급율51,지급율52,지급율53,지급율54,지급율55,지급율56,지급율57,지급율58,지급율59,지급율60
    INTO #규정캐시
    FROM 지급_유지규정_사원 (NOLOCK)

    CREATE INDEX ix_규정_사원보험사 ON #규정캐시(사원코드, 보험사코드, 상품보종, 시작일자, 종료일자)
    CREATE INDEX ix_규정_사원구분   ON #규정캐시(사원코드, 보험사구분, 상품보종, 시작일자, 종료일자)
    CREATE INDEX ix_규정_SEQ        ON #규정캐시(SEQ)


    -- ===================== FC =====================
    UPDATE a
    SET FC초회유지SEQ = ISNULL(r.SEQ, 0),
        FC총지급회차  = ISNULL(r.총지급회차, 0),
        초회지급율    = ISNULL(r.지급율, 0)
    FROM #임시_계약마스터 a
    OUTER APPLY (
        SELECT TOP 1
               c.SEQ, c.총지급회차,
               CASE
                   WHEN c.지급제한일자 <> '' AND c.지급제한일자 <= @마감일자 THEN 0
                   WHEN c.선지급월 <> 0 THEN
                       CASE WHEN (CASE WHEN (a.수입수수료 < 0 AND a.납입회차 <= c.총지급회차)
                                        OR (a.수입수수료 > 0 AND a.계약상태 = N'부활' AND a.납입회차 <= c.총지급회차) THEN 1 ELSE a.납입회차 END) = 1
                             AND c.선지급월 > 1 AND c.총지급회차 >= 1
                            THEN c.지급율01 * c.선지급월 ELSE 0 END
                   WHEN c.총지급회차 < (CASE WHEN (a.수입수수료 < 0 AND a.납입회차 <= c.총지급회차)
                                             OR (a.수입수수료 > 0 AND a.계약상태 = N'부활' AND a.납입회차 <= c.총지급회차) THEN 1 ELSE a.납입회차 END) THEN 0
                   WHEN (a.수입수수료 < 0 AND a.납입회차 <= c.총지급회차)
                     OR (a.수입수수료 > 0 AND a.계약상태 = N'부활' AND a.납입회차 <= c.총지급회차)
                   THEN c.지급율01
                   WHEN a.납입회차 > 60 THEN ISNULL(c.지급율60,0)
                   WHEN a.납입회차 = 1 THEN ISNULL(c.지급율01,0)  WHEN a.납입회차 = 2 THEN ISNULL(c.지급율02,0)
                   WHEN a.납입회차 = 3 THEN ISNULL(c.지급율03,0)  WHEN a.납입회차 = 4 THEN ISNULL(c.지급율04,0)
                   WHEN a.납입회차 = 5 THEN ISNULL(c.지급율05,0)  WHEN a.납입회차 = 6 THEN ISNULL(c.지급율06,0)
                   WHEN a.납입회차 = 7 THEN ISNULL(c.지급율07,0)  WHEN a.납입회차 = 8 THEN ISNULL(c.지급율08,0)
                   WHEN a.납입회차 = 9 THEN ISNULL(c.지급율09,0)  WHEN a.납입회차 = 10 THEN ISNULL(c.지급율10,0)
                   WHEN a.납입회차 = 11 THEN ISNULL(c.지급율11,0) WHEN a.납입회차 = 12 THEN ISNULL(c.지급율12,0)
                   WHEN a.납입회차 = 13 THEN ISNULL(c.지급율13,0) WHEN a.납입회차 = 14 THEN ISNULL(c.지급율14,0)
                   WHEN a.납입회차 = 15 THEN ISNULL(c.지급율15,0) WHEN a.납입회차 = 16 THEN ISNULL(c.지급율16,0)
                   WHEN a.납입회차 = 17 THEN ISNULL(c.지급율17,0) WHEN a.납입회차 = 18 THEN ISNULL(c.지급율18,0)
                   WHEN a.납입회차 = 19 THEN ISNULL(c.지급율19,0) WHEN a.납입회차 = 20 THEN ISNULL(c.지급율20,0)
                   WHEN a.납입회차 = 21 THEN ISNULL(c.지급율21,0) WHEN a.납입회차 = 22 THEN ISNULL(c.지급율22,0)
                   WHEN a.납입회차 = 23 THEN ISNULL(c.지급율23,0) WHEN a.납입회차 = 24 THEN ISNULL(c.지급율24,0)
                   WHEN a.납입회차 = 25 THEN ISNULL(c.지급율25,0) WHEN a.납입회차 = 26 THEN ISNULL(c.지급율26,0)
                   WHEN a.납입회차 = 27 THEN ISNULL(c.지급율27,0) WHEN a.납입회차 = 28 THEN ISNULL(c.지급율28,0)
                   WHEN a.납입회차 = 29 THEN ISNULL(c.지급율29,0) WHEN a.납입회차 = 30 THEN ISNULL(c.지급율30,0)
                   WHEN a.납입회차 = 31 THEN ISNULL(c.지급율31,0) WHEN a.납입회차 = 32 THEN ISNULL(c.지급율32,0)
                   WHEN a.납입회차 = 33 THEN ISNULL(c.지급율33,0) WHEN a.납입회차 = 34 THEN ISNULL(c.지급율34,0)
                   WHEN a.납입회차 = 35 THEN ISNULL(c.지급율35,0) WHEN a.납입회차 = 36 THEN ISNULL(c.지급율36,0)
                   WHEN a.납입회차 = 37 THEN ISNULL(c.지급율37,0) WHEN a.납입회차 = 38 THEN ISNULL(c.지급율38,0)
                   WHEN a.납입회차 = 39 THEN ISNULL(c.지급율39,0) WHEN a.납입회차 = 40 THEN ISNULL(c.지급율40,0)
                   WHEN a.납입회차 = 41 THEN ISNULL(c.지급율41,0) WHEN a.납입회차 = 42 THEN ISNULL(c.지급율42,0)
                   WHEN a.납입회차 = 43 THEN ISNULL(c.지급율43,0) WHEN a.납입회차 = 44 THEN ISNULL(c.지급율44,0)
                   WHEN a.납입회차 = 45 THEN ISNULL(c.지급율45,0) WHEN a.납입회차 = 46 THEN ISNULL(c.지급율46,0)
                   WHEN a.납입회차 = 47 THEN ISNULL(c.지급율47,0) WHEN a.납입회차 = 48 THEN ISNULL(c.지급율48,0)
                   WHEN a.납입회차 = 49 THEN ISNULL(c.지급율49,0) WHEN a.납입회차 = 50 THEN ISNULL(c.지급율50,0)
                   WHEN a.납입회차 = 51 THEN ISNULL(c.지급율51,0) WHEN a.납입회차 = 52 THEN ISNULL(c.지급율52,0)
                   WHEN a.납입회차 = 53 THEN ISNULL(c.지급율53,0) WHEN a.납입회차 = 54 THEN ISNULL(c.지급율54,0)
                   WHEN a.납입회차 = 55 THEN ISNULL(c.지급율55,0) WHEN a.납입회차 = 56 THEN ISNULL(c.지급율56,0)
                   WHEN a.납입회차 = 57 THEN ISNULL(c.지급율57,0) WHEN a.납입회차 = 58 THEN ISNULL(c.지급율58,0)
                   WHEN a.납입회차 = 59 THEN ISNULL(c.지급율59,0) WHEN a.납입회차 = 60 THEN ISNULL(c.지급율60,0)
                   ELSE 0
               END AS 지급율
        FROM #규정캐시 c
        WHERE c.사원코드 = a.수금사원코드
          AND c.상품보종 = CASE WHEN a.상품보종 IN (N'일반', N'자동차') THEN a.상품보종 ELSE N'장기' END
          AND a.계약일자 >= c.시작일자 AND a.계약일자 <= c.종료일자
          AND (
                (c.보험사코드 = a.보험사코드 AND c.보험사코드 <> '')
             OR (c.보험사코드 = ''            AND c.보험사구분 = a.보험사구분)
              )
        ORDER BY
            CASE WHEN c.보험사코드 = a.보험사코드 AND c.보험사코드 <> '' THEN 0 ELSE 1 END,
            c.SEQ DESC
    ) r


    -- ===================== 팀장 =====================
    UPDATE a
    SET 팀장초회유지SEQ = ISNULL(r.SEQ, 0),
        팀장총지급회차  = ISNULL(r.총지급회차, 0),
        팀장기본지급율  = ISNULL(r.지급율, 0)
    FROM #임시_계약마스터 a
    OUTER APPLY (
        SELECT TOP 1
               c.SEQ, c.총지급회차,
               CASE
                   WHEN c.지급제한일자 <> '' AND c.지급제한일자 <= @마감일자 THEN 0
                   WHEN c.선지급월 <> 0 THEN
                       CASE WHEN (CASE WHEN (a.수입수수료 < 0 AND a.납입회차 <= c.총지급회차)
                                        OR (a.수입수수료 > 0 AND a.계약상태 = N'부활' AND a.납입회차 <= c.총지급회차) THEN 1 ELSE a.납입회차 END) = 1
                             AND c.선지급월 > 1 AND c.총지급회차 >= 1
                            THEN c.지급율01 * c.선지급월 ELSE 0 END
                   WHEN c.총지급회차 < (CASE WHEN (a.수입수수료 < 0 AND a.납입회차 <= c.총지급회차)
                                             OR (a.수입수수료 > 0 AND a.계약상태 = N'부활' AND a.납입회차 <= c.총지급회차) THEN 1 ELSE a.납입회차 END) THEN 0
                   WHEN (a.수입수수료 < 0 AND a.납입회차 <= c.총지급회차)
                     OR (a.수입수수료 > 0 AND a.계약상태 = N'부활' AND a.납입회차 <= c.총지급회차)
                   THEN c.지급율01
                   WHEN a.납입회차 > 60 THEN ISNULL(c.지급율60,0)
                   WHEN a.납입회차 = 1 THEN ISNULL(c.지급율01,0)  WHEN a.납입회차 = 2 THEN ISNULL(c.지급율02,0)
                   WHEN a.납입회차 = 3 THEN ISNULL(c.지급율03,0)  WHEN a.납입회차 = 4 THEN ISNULL(c.지급율04,0)
                   WHEN a.납입회차 = 5 THEN ISNULL(c.지급율05,0)  WHEN a.납입회차 = 6 THEN ISNULL(c.지급율06,0)
                   WHEN a.납입회차 = 7 THEN ISNULL(c.지급율07,0)  WHEN a.납입회차 = 8 THEN ISNULL(c.지급율08,0)
                   WHEN a.납입회차 = 9 THEN ISNULL(c.지급율09,0)  WHEN a.납입회차 = 10 THEN ISNULL(c.지급율10,0)
                   WHEN a.납입회차 = 11 THEN ISNULL(c.지급율11,0) WHEN a.납입회차 = 12 THEN ISNULL(c.지급율12,0)
                   WHEN a.납입회차 = 13 THEN ISNULL(c.지급율13,0) WHEN a.납입회차 = 14 THEN ISNULL(c.지급율14,0)
                   WHEN a.납입회차 = 15 THEN ISNULL(c.지급율15,0) WHEN a.납입회차 = 16 THEN ISNULL(c.지급율16,0)
                   WHEN a.납입회차 = 17 THEN ISNULL(c.지급율17,0) WHEN a.납입회차 = 18 THEN ISNULL(c.지급율18,0)
                   WHEN a.납입회차 = 19 THEN ISNULL(c.지급율19,0) WHEN a.납입회차 = 20 THEN ISNULL(c.지급율20,0)
                   WHEN a.납입회차 = 21 THEN ISNULL(c.지급율21,0) WHEN a.납입회차 = 22 THEN ISNULL(c.지급율22,0)
                   WHEN a.납입회차 = 23 THEN ISNULL(c.지급율23,0) WHEN a.납입회차 = 24 THEN ISNULL(c.지급율24,0)
                   WHEN a.납입회차 = 25 THEN ISNULL(c.지급율25,0) WHEN a.납입회차 = 26 THEN ISNULL(c.지급율26,0)
                   WHEN a.납입회차 = 27 THEN ISNULL(c.지급율27,0) WHEN a.납입회차 = 28 THEN ISNULL(c.지급율28,0)
                   WHEN a.납입회차 = 29 THEN ISNULL(c.지급율29,0) WHEN a.납입회차 = 30 THEN ISNULL(c.지급율30,0)
                   WHEN a.납입회차 = 31 THEN ISNULL(c.지급율31,0) WHEN a.납입회차 = 32 THEN ISNULL(c.지급율32,0)
                   WHEN a.납입회차 = 33 THEN ISNULL(c.지급율33,0) WHEN a.납입회차 = 34 THEN ISNULL(c.지급율34,0)
                   WHEN a.납입회차 = 35 THEN ISNULL(c.지급율35,0) WHEN a.납입회차 = 36 THEN ISNULL(c.지급율36,0)
                   WHEN a.납입회차 = 37 THEN ISNULL(c.지급율37,0) WHEN a.납입회차 = 38 THEN ISNULL(c.지급율38,0)
                   WHEN a.납입회차 = 39 THEN ISNULL(c.지급율39,0) WHEN a.납입회차 = 40 THEN ISNULL(c.지급율40,0)
                   WHEN a.납입회차 = 41 THEN ISNULL(c.지급율41,0) WHEN a.납입회차 = 42 THEN ISNULL(c.지급율42,0)
                   WHEN a.납입회차 = 43 THEN ISNULL(c.지급율43,0) WHEN a.납입회차 = 44 THEN ISNULL(c.지급율44,0)
                   WHEN a.납입회차 = 45 THEN ISNULL(c.지급율45,0) WHEN a.납입회차 = 46 THEN ISNULL(c.지급율46,0)
                   WHEN a.납입회차 = 47 THEN ISNULL(c.지급율47,0) WHEN a.납입회차 = 48 THEN ISNULL(c.지급율48,0)
                   WHEN a.납입회차 = 49 THEN ISNULL(c.지급율49,0) WHEN a.납입회차 = 50 THEN ISNULL(c.지급율50,0)
                   WHEN a.납입회차 = 51 THEN ISNULL(c.지급율51,0) WHEN a.납입회차 = 52 THEN ISNULL(c.지급율52,0)
                   WHEN a.납입회차 = 53 THEN ISNULL(c.지급율53,0) WHEN a.납입회차 = 54 THEN ISNULL(c.지급율54,0)
                   WHEN a.납입회차 = 55 THEN ISNULL(c.지급율55,0) WHEN a.납입회차 = 56 THEN ISNULL(c.지급율56,0)
                   WHEN a.납입회차 = 57 THEN ISNULL(c.지급율57,0) WHEN a.납입회차 = 58 THEN ISNULL(c.지급율58,0)
                   WHEN a.납입회차 = 59 THEN ISNULL(c.지급율59,0) WHEN a.납입회차 = 60 THEN ISNULL(c.지급율60,0)
                   ELSE 0
               END AS 지급율
        FROM #규정캐시 c
        WHERE c.사원코드 = a.팀장코드
          AND c.상품보종 = CASE WHEN a.상품보종 IN (N'일반', N'자동차') THEN a.상품보종 ELSE N'장기' END
          AND a.계약일자 >= c.시작일자 AND a.계약일자 <= c.종료일자
          AND (
                (c.보험사코드 = a.보험사코드 AND c.보험사코드 <> '')
             OR (c.보험사코드 = ''            AND c.보험사구분 = a.보험사구분)
              )
        ORDER BY
            CASE WHEN c.보험사코드 = a.보험사코드 AND c.보험사코드 <> '' THEN 0 ELSE 1 END,
            c.SEQ DESC
    ) r
    WHERE a.팀장코드 IS NOT NULL AND a.팀장코드 <> ''


    -- ===================== 지점장 =====================
    UPDATE a
    SET 지점장초회유지SEQ = ISNULL(r.SEQ, 0),
        지점장총지급회차  = ISNULL(r.총지급회차, 0),
        지점장기본지급율  = ISNULL(r.지급율, 0)
    FROM #임시_계약마스터 a
    OUTER APPLY (
        SELECT TOP 1
               c.SEQ, c.총지급회차,
               CASE
                   WHEN c.지급제한일자 <> '' AND c.지급제한일자 <= @마감일자 THEN 0
                   WHEN c.선지급월 <> 0 THEN
                       CASE WHEN (CASE WHEN (a.수입수수료 < 0 AND a.납입회차 <= c.총지급회차)
                                        OR (a.수입수수료 > 0 AND a.계약상태 = N'부활' AND a.납입회차 <= c.총지급회차) THEN 1 ELSE a.납입회차 END) = 1
                             AND c.선지급월 > 1 AND c.총지급회차 >= 1
                            THEN c.지급율01 * c.선지급월 ELSE 0 END
                   WHEN c.총지급회차 < (CASE WHEN (a.수입수수료 < 0 AND a.납입회차 <= c.총지급회차)
                                             OR (a.수입수수료 > 0 AND a.계약상태 = N'부활' AND a.납입회차 <= c.총지급회차) THEN 1 ELSE a.납입회차 END) THEN 0
                   WHEN (a.수입수수료 < 0 AND a.납입회차 <= c.총지급회차)
                     OR (a.수입수수료 > 0 AND a.계약상태 = N'부활' AND a.납입회차 <= c.총지급회차)
                   THEN c.지급율01
                   WHEN a.납입회차 > 60 THEN ISNULL(c.지급율60,0)
                   WHEN a.납입회차 = 1 THEN ISNULL(c.지급율01,0)  WHEN a.납입회차 = 2 THEN ISNULL(c.지급율02,0)
                   WHEN a.납입회차 = 3 THEN ISNULL(c.지급율03,0)  WHEN a.납입회차 = 4 THEN ISNULL(c.지급율04,0)
                   WHEN a.납입회차 = 5 THEN ISNULL(c.지급율05,0)  WHEN a.납입회차 = 6 THEN ISNULL(c.지급율06,0)
                   WHEN a.납입회차 = 7 THEN ISNULL(c.지급율07,0)  WHEN a.납입회차 = 8 THEN ISNULL(c.지급율08,0)
                   WHEN a.납입회차 = 9 THEN ISNULL(c.지급율09,0)  WHEN a.납입회차 = 10 THEN ISNULL(c.지급율10,0)
                   WHEN a.납입회차 = 11 THEN ISNULL(c.지급율11,0) WHEN a.납입회차 = 12 THEN ISNULL(c.지급율12,0)
                   WHEN a.납입회차 = 13 THEN ISNULL(c.지급율13,0) WHEN a.납입회차 = 14 THEN ISNULL(c.지급율14,0)
                   WHEN a.납입회차 = 15 THEN ISNULL(c.지급율15,0) WHEN a.납입회차 = 16 THEN ISNULL(c.지급율16,0)
                   WHEN a.납입회차 = 17 THEN ISNULL(c.지급율17,0) WHEN a.납입회차 = 18 THEN ISNULL(c.지급율18,0)
                   WHEN a.납입회차 = 19 THEN ISNULL(c.지급율19,0) WHEN a.납입회차 = 20 THEN ISNULL(c.지급율20,0)
                   WHEN a.납입회차 = 21 THEN ISNULL(c.지급율21,0) WHEN a.납입회차 = 22 THEN ISNULL(c.지급율22,0)
                   WHEN a.납입회차 = 23 THEN ISNULL(c.지급율23,0) WHEN a.납입회차 = 24 THEN ISNULL(c.지급율24,0)
                   WHEN a.납입회차 = 25 THEN ISNULL(c.지급율25,0) WHEN a.납입회차 = 26 THEN ISNULL(c.지급율26,0)
                   WHEN a.납입회차 = 27 THEN ISNULL(c.지급율27,0) WHEN a.납입회차 = 28 THEN ISNULL(c.지급율28,0)
                   WHEN a.납입회차 = 29 THEN ISNULL(c.지급율29,0) WHEN a.납입회차 = 30 THEN ISNULL(c.지급율30,0)
                   WHEN a.납입회차 = 31 THEN ISNULL(c.지급율31,0) WHEN a.납입회차 = 32 THEN ISNULL(c.지급율32,0)
                   WHEN a.납입회차 = 33 THEN ISNULL(c.지급율33,0) WHEN a.납입회차 = 34 THEN ISNULL(c.지급율34,0)
                   WHEN a.납입회차 = 35 THEN ISNULL(c.지급율35,0) WHEN a.납입회차 = 36 THEN ISNULL(c.지급율36,0)
                   WHEN a.납입회차 = 37 THEN ISNULL(c.지급율37,0) WHEN a.납입회차 = 38 THEN ISNULL(c.지급율38,0)
                   WHEN a.납입회차 = 39 THEN ISNULL(c.지급율39,0) WHEN a.납입회차 = 40 THEN ISNULL(c.지급율40,0)
                   WHEN a.납입회차 = 41 THEN ISNULL(c.지급율41,0) WHEN a.납입회차 = 42 THEN ISNULL(c.지급율42,0)
                   WHEN a.납입회차 = 43 THEN ISNULL(c.지급율43,0) WHEN a.납입회차 = 44 THEN ISNULL(c.지급율44,0)
                   WHEN a.납입회차 = 45 THEN ISNULL(c.지급율45,0) WHEN a.납입회차 = 46 THEN ISNULL(c.지급율46,0)
                   WHEN a.납입회차 = 47 THEN ISNULL(c.지급율47,0) WHEN a.납입회차 = 48 THEN ISNULL(c.지급율48,0)
                   WHEN a.납입회차 = 49 THEN ISNULL(c.지급율49,0) WHEN a.납입회차 = 50 THEN ISNULL(c.지급율50,0)
                   WHEN a.납입회차 = 51 THEN ISNULL(c.지급율51,0) WHEN a.납입회차 = 52 THEN ISNULL(c.지급율52,0)
                   WHEN a.납입회차 = 53 THEN ISNULL(c.지급율53,0) WHEN a.납입회차 = 54 THEN ISNULL(c.지급율54,0)
                   WHEN a.납입회차 = 55 THEN ISNULL(c.지급율55,0) WHEN a.납입회차 = 56 THEN ISNULL(c.지급율56,0)
                   WHEN a.납입회차 = 57 THEN ISNULL(c.지급율57,0) WHEN a.납입회차 = 58 THEN ISNULL(c.지급율58,0)
                   WHEN a.납입회차 = 59 THEN ISNULL(c.지급율59,0) WHEN a.납입회차 = 60 THEN ISNULL(c.지급율60,0)
                   ELSE 0
               END AS 지급율
        FROM #규정캐시 c
        WHERE c.사원코드 = a.지점장코드
          AND c.상품보종 = CASE WHEN a.상품보종 IN (N'일반', N'자동차') THEN a.상품보종 ELSE N'장기' END
          AND a.계약일자 >= c.시작일자 AND a.계약일자 <= c.종료일자
          AND (
                (c.보험사코드 = a.보험사코드 AND c.보험사코드 <> '')
             OR (c.보험사코드 = ''            AND c.보험사구분 = a.보험사구분)
              )
        ORDER BY
            CASE WHEN c.보험사코드 = a.보험사코드 AND c.보험사코드 <> '' THEN 0 ELSE 1 END,
            c.SEQ DESC
    ) r
    WHERE a.지점장코드 IS NOT NULL AND a.지점장코드 <> ''


    -- ===================== 본부장 =====================
    UPDATE a
    SET 본부장초회유지SEQ = ISNULL(r.SEQ, 0),
        본부장총지급회차  = ISNULL(r.총지급회차, 0),
        본부장기본지급율  = ISNULL(r.지급율, 0)
    FROM #임시_계약마스터 a
    OUTER APPLY (
        SELECT TOP 1
               c.SEQ, c.총지급회차,
               CASE
                   WHEN c.지급제한일자 <> '' AND c.지급제한일자 <= @마감일자 THEN 0
                   WHEN c.선지급월 <> 0 THEN
                       CASE WHEN (CASE WHEN (a.수입수수료 < 0 AND a.납입회차 <= c.총지급회차)
                                        OR (a.수입수수료 > 0 AND a.계약상태 = N'부활' AND a.납입회차 <= c.총지급회차) THEN 1 ELSE a.납입회차 END) = 1
                             AND c.선지급월 > 1 AND c.총지급회차 >= 1
                            THEN c.지급율01 * c.선지급월 ELSE 0 END
                   WHEN c.총지급회차 < (CASE WHEN (a.수입수수료 < 0 AND a.납입회차 <= c.총지급회차)
                                             OR (a.수입수수료 > 0 AND a.계약상태 = N'부활' AND a.납입회차 <= c.총지급회차) THEN 1 ELSE a.납입회차 END) THEN 0
                   WHEN (a.수입수수료 < 0 AND a.납입회차 <= c.총지급회차)
                     OR (a.수입수수료 > 0 AND a.계약상태 = N'부활' AND a.납입회차 <= c.총지급회차)
                   THEN c.지급율01
                   WHEN a.납입회차 > 60 THEN ISNULL(c.지급율60,0)
                   WHEN a.납입회차 = 1 THEN ISNULL(c.지급율01,0)  WHEN a.납입회차 = 2 THEN ISNULL(c.지급율02,0)
                   WHEN a.납입회차 = 3 THEN ISNULL(c.지급율03,0)  WHEN a.납입회차 = 4 THEN ISNULL(c.지급율04,0)
                   WHEN a.납입회차 = 5 THEN ISNULL(c.지급율05,0)  WHEN a.납입회차 = 6 THEN ISNULL(c.지급율06,0)
                   WHEN a.납입회차 = 7 THEN ISNULL(c.지급율07,0)  WHEN a.납입회차 = 8 THEN ISNULL(c.지급율08,0)
                   WHEN a.납입회차 = 9 THEN ISNULL(c.지급율09,0)  WHEN a.납입회차 = 10 THEN ISNULL(c.지급율10,0)
                   WHEN a.납입회차 = 11 THEN ISNULL(c.지급율11,0) WHEN a.납입회차 = 12 THEN ISNULL(c.지급율12,0)
                   WHEN a.납입회차 = 13 THEN ISNULL(c.지급율13,0) WHEN a.납입회차 = 14 THEN ISNULL(c.지급율14,0)
                   WHEN a.납입회차 = 15 THEN ISNULL(c.지급율15,0) WHEN a.납입회차 = 16 THEN ISNULL(c.지급율16,0)
                   WHEN a.납입회차 = 17 THEN ISNULL(c.지급율17,0) WHEN a.납입회차 = 18 THEN ISNULL(c.지급율18,0)
                   WHEN a.납입회차 = 19 THEN ISNULL(c.지급율19,0) WHEN a.납입회차 = 20 THEN ISNULL(c.지급율20,0)
                   WHEN a.납입회차 = 21 THEN ISNULL(c.지급율21,0) WHEN a.납입회차 = 22 THEN ISNULL(c.지급율22,0)
                   WHEN a.납입회차 = 23 THEN ISNULL(c.지급율23,0) WHEN a.납입회차 = 24 THEN ISNULL(c.지급율24,0)
                   WHEN a.납입회차 = 25 THEN ISNULL(c.지급율25,0) WHEN a.납입회차 = 26 THEN ISNULL(c.지급율26,0)
                   WHEN a.납입회차 = 27 THEN ISNULL(c.지급율27,0) WHEN a.납입회차 = 28 THEN ISNULL(c.지급율28,0)
                   WHEN a.납입회차 = 29 THEN ISNULL(c.지급율29,0) WHEN a.납입회차 = 30 THEN ISNULL(c.지급율30,0)
                   WHEN a.납입회차 = 31 THEN ISNULL(c.지급율31,0) WHEN a.납입회차 = 32 THEN ISNULL(c.지급율32,0)
                   WHEN a.납입회차 = 33 THEN ISNULL(c.지급율33,0) WHEN a.납입회차 = 34 THEN ISNULL(c.지급율34,0)
                   WHEN a.납입회차 = 35 THEN ISNULL(c.지급율35,0) WHEN a.납입회차 = 36 THEN ISNULL(c.지급율36,0)
                   WHEN a.납입회차 = 37 THEN ISNULL(c.지급율37,0) WHEN a.납입회차 = 38 THEN ISNULL(c.지급율38,0)
                   WHEN a.납입회차 = 39 THEN ISNULL(c.지급율39,0) WHEN a.납입회차 = 40 THEN ISNULL(c.지급율40,0)
                   WHEN a.납입회차 = 41 THEN ISNULL(c.지급율41,0) WHEN a.납입회차 = 42 THEN ISNULL(c.지급율42,0)
                   WHEN a.납입회차 = 43 THEN ISNULL(c.지급율43,0) WHEN a.납입회차 = 44 THEN ISNULL(c.지급율44,0)
                   WHEN a.납입회차 = 45 THEN ISNULL(c.지급율45,0) WHEN a.납입회차 = 46 THEN ISNULL(c.지급율46,0)
                   WHEN a.납입회차 = 47 THEN ISNULL(c.지급율47,0) WHEN a.납입회차 = 48 THEN ISNULL(c.지급율48,0)
                   WHEN a.납입회차 = 49 THEN ISNULL(c.지급율49,0) WHEN a.납입회차 = 50 THEN ISNULL(c.지급율50,0)
                   WHEN a.납입회차 = 51 THEN ISNULL(c.지급율51,0) WHEN a.납입회차 = 52 THEN ISNULL(c.지급율52,0)
                   WHEN a.납입회차 = 53 THEN ISNULL(c.지급율53,0) WHEN a.납입회차 = 54 THEN ISNULL(c.지급율54,0)
                   WHEN a.납입회차 = 55 THEN ISNULL(c.지급율55,0) WHEN a.납입회차 = 56 THEN ISNULL(c.지급율56,0)
                   WHEN a.납입회차 = 57 THEN ISNULL(c.지급율57,0) WHEN a.납입회차 = 58 THEN ISNULL(c.지급율58,0)
                   WHEN a.납입회차 = 59 THEN ISNULL(c.지급율59,0) WHEN a.납입회차 = 60 THEN ISNULL(c.지급율60,0)
                   ELSE 0
               END AS 지급율
        FROM #규정캐시 c
        WHERE c.사원코드 = a.본부장코드
          AND c.상품보종 = CASE WHEN a.상품보종 IN (N'일반', N'자동차') THEN a.상품보종 ELSE N'장기' END
          AND a.계약일자 >= c.시작일자 AND a.계약일자 <= c.종료일자
          AND (
                (c.보험사코드 = a.보험사코드 AND c.보험사코드 <> '')
             OR (c.보험사코드 = ''            AND c.보험사구분 = a.보험사구분)
              )
        ORDER BY
            CASE WHEN c.보험사코드 = a.보험사코드 AND c.보험사코드 <> '' THEN 0 ELSE 1 END,
            c.SEQ DESC
    ) r
    WHERE a.본부장코드 IS NOT NULL AND a.본부장코드 <> ''


    DROP TABLE #규정캐시
    -- ======== [성능 최적화 v2 2026-06-05] END ========


    -- v3: OV차감 3개 UPDATE -> 1개 통합
    UPDATE a
    SET 팀장지급율 = CASE WHEN a.팀장코드 IS NOT NULL AND a.팀장코드 <> '' AND 팀장기본지급율 <> 0
                         THEN 팀장기본지급율 - 초회지급율 ELSE 0 END,
        지점장지급율 = CASE WHEN a.지점장코드 IS NOT NULL AND a.지점장코드 <> '' AND 지점장기본지급율 <> 0
                          THEN CASE WHEN 팀장기본지급율 <> 0 THEN 지점장기본지급율 - 팀장기본지급율
                                    ELSE 지점장기본지급율 - 초회지급율 END
                          ELSE 0 END,
        본부장지급율 = CASE WHEN a.본부장코드 IS NOT NULL AND a.본부장코드 <> '' AND 본부장기본지급율 <> 0 AND 초회지급율 < 100
                          THEN CASE WHEN 지점장기본지급율 <> 0 THEN 본부장기본지급율 - 지점장기본지급율
                                    WHEN 팀장기본지급율 <> 0   THEN 본부장기본지급율 - 팀장기본지급율
                                    ELSE 본부장기본지급율 - 초회지급율 END
                          ELSE 0 END
    FROM #임시_계약마스터 a



    -- v3: 금액계산 5개 UPDATE -> 1개 통합
    UPDATE x
    SET x.초회수수료금액 = CASE WHEN LEFT(계약일자,6) = LEFT(@마감일자,6) THEN 수입수수료 * (초회지급율 / 100.0) ELSE 0 END,
        x.유지수수료금액 = CASE WHEN LEFT(계약일자,6) <> LEFT(@마감일자,6) THEN 수입수수료 * (초회지급율 / 100.0) ELSE 0 END,
        x.팀장금액 = CASE WHEN x.팀장코드 <> '' AND x.팀장지급율 <> 0 THEN 수입수수료 * (팀장지급율 / 100.0) ELSE 0 END,
        x.지점장금액 = CASE WHEN x.지점장코드 <> '' AND x.지점장지급율 <> 0 THEN 수입수수료 * (지점장지급율 / 100.0) ELSE 0 END,
        x.본부장금액 = CASE WHEN x.본부장코드 <> '' AND x.본부장지급율 <> 0 THEN 수입수수료 * (본부장지급율 / 100.0) ELSE 0 END
    FROM #임시_계약마스터 AS x
    WHERE 수입수수료 <> 0



    -- ★★★ 정률OV 처리내역 로깅 (정률 덮어쓰기 전, 차감OV 원본값 보존) ★★★
    -- DELETE FROM TEST_수수료_정률OV_처리내역 WHERE 업적년월 = @업적년월;  -- 누적 보존

    INSERT INTO TEST_수수료_정률OV_처리내역 (
        업적년월, 증권번호, 보험사코드, 수금사원코드, 계약일자, 상품보종, 납입회차,
        수입수수료, 환산보험료, 초회지급율, FC지급액,
        차감_팀장코드, 차감_팀장지급율, 차감_팀장금액,
        차감_지점장코드, 차감_지점장지급율, 차감_지점장금액,
        차감_본부장코드, 차감_본부장지급율, 차감_본부장금액,
        정률_OV산출방식, 정률_수령자직책, 정률_수령자코드, 정률_OV비율, 정률_OV기준,
        정률_OV금액, 정률규정SEQ
    )
    SELECT
        @업적년월, 증권번호, 보험사코드, 수금사원코드, 계약일자, 상품보종, 납입회차,
        수입수수료, 환산보험료, 초회지급율,
        ISNULL(초회수수료금액,0) + ISNULL(유지수수료금액,0) AS FC지급액,
        ISNULL(팀장코드,''), 팀장지급율, 팀장금액,
        ISNULL(지점장코드,''), 지점장지급율, 지점장금액,
        ISNULL(본부장코드,''), 본부장지급율, 본부장금액,
        OV산출방식, 정률OV수령자직책, ISNULL(정률OV수령자코드,''), 정률OV비율, 정률OV기준,
        -- 정률OV 금액 미리 계산
        CASE ISNULL(정률OV수령자직책, N'팀장')
            WHEN N'팀장' THEN
                CASE 정률OV기준
                    WHEN N'FC지급액'  THEN CAST((ISNULL(초회수수료금액,0) + ISNULL(유지수수료금액,0)) * 정률OV비율 / 100.0 AS INT)
                    WHEN N'환산보험료' THEN CAST(환산보험료 * 정률OV비율 / 100.0 AS INT)
                    WHEN N'수입금액'  THEN CAST(수입수수료 * 정률OV비율 / 100.0 AS INT)
                    WHEN N'수입차감'  THEN FLOOR(수입수수료 * 정률OV비율 / 100.0) - (ISNULL(초회수수료금액,0) + ISNULL(유지수수료금액,0))
                    ELSE 0
                END
            WHEN N'지점장' THEN
                CASE 정률OV기준
                    WHEN N'FC지급액'  THEN CAST((ISNULL(초회수수료금액,0) + ISNULL(유지수수료금액,0)) * 정률OV비율 / 100.0 AS INT)
                    WHEN N'환산보험료' THEN CAST(환산보험료 * 정률OV비율 / 100.0 AS INT)
                    WHEN N'수입금액'  THEN CAST(수입수수료 * 정률OV비율 / 100.0 AS INT)
                    WHEN N'수입차감'  THEN FLOOR(수입수수료 * 정률OV비율 / 100.0) - (ISNULL(초회수수료금액,0) + ISNULL(유지수수료금액,0))
                    ELSE 0
                END
            WHEN N'본부장' THEN
                CASE 정률OV기준
                    WHEN N'FC지급액'  THEN CAST((ISNULL(초회수수료금액,0) + ISNULL(유지수수료금액,0)) * 정률OV비율 / 100.0 AS INT)
                    WHEN N'환산보험료' THEN CAST(환산보험료 * 정률OV비율 / 100.0 AS INT)
                    WHEN N'수입금액'  THEN CAST(수입수수료 * 정률OV비율 / 100.0 AS INT)
                    WHEN N'수입차감'  THEN FLOOR(수입수수료 * 정률OV비율 / 100.0) - (ISNULL(초회수수료금액,0) + ISNULL(유지수수료금액,0))
                    ELSE 0
                END
            ELSE 0
        END AS 정률_OV금액,
        정률규정SEQ
    FROM #임시_계약마스터
    WHERE OV산출방식 = N'정률'
    AND   초회지급율 <> 0
    -- ★★★ 정률OV 처리내역 로깅 끝 ★★★



    -- ★ 해촉자 정률OV: 규정타입='해촉'인 FC의 차감OV를 정률OV수령자에게 redirect ★
    UPDATE a
    SET    팀장코드 = ISNULL(정률OV수령자코드, ''),
           팀장금액 = ISNULL(팀장금액,0) + ISNULL(지점장금액,0) + ISNULL(본부장금액,0),
           팀장기본지급율 = CASE WHEN ISNULL(지점장기본지급율,0) <> 0 THEN 지점장기본지급율
                                 WHEN ISNULL(팀장기본지급율,0) <> 0 THEN 팀장기본지급율
                                 ELSE 본부장기본지급율 END,
           지점장코드 = '', 지점장금액 = 0, 지점장기본지급율 = 0,
           본부장코드 = '', 본부장금액 = 0, 본부장기본지급율 = 0
    FROM   #임시_계약마스터 a
    WHERE  OV산출방식 = N'정률'
    AND    정률OV규정타입 = N'해촉'

    -- 정률OV 리셋 (해촉자 제외)
    UPDATE a
    SET    팀장코드 = '', 팀장금액 = 0, 팀장기본지급율 = 0,
           지점장코드 = '', 지점장금액 = 0, 지점장기본지급율 = 0,
           본부장코드 = '', 본부장금액 = 0, 본부장기본지급율 = 0
    FROM   #임시_계약마스터 a
    WHERE  OV산출방식 = N'정률'
    AND    ISNULL(정률OV규정타입, '') <> N'해촉'

    UPDATE a
    SET    팀장코드 = ISNULL(정률OV수령자코드, ''),
           팀장기본지급율 = 정률OV비율,
           팀장금액 = CASE 정률OV기준
             WHEN N'FC지급액'   THEN CAST((ISNULL(초회수수료금액,0) + ISNULL(유지수수료금액,0)) * 정률OV비율 / 100.0 AS INT)
             WHEN N'환산보험료'  THEN CAST(환산보험료 * 정률OV비율 / 100.0 AS INT)
             WHEN N'수입금액'   THEN CAST(수입수수료 * 정률OV비율 / 100.0 AS INT)
             WHEN N'수입차감'   THEN CASE WHEN 초회지급율 = 0 THEN 0 ELSE FLOOR(수입수수료 * 정률OV비율 / 100.0) - (ISNULL(초회수수료금액,0) + ISNULL(유지수수료금액,0)) END
             ELSE 0
           END
    FROM   #임시_계약마스터 a
    WHERE  OV산출방식 = N'정률'
    AND    초회지급율 <> 0
    AND    ISNULL(정률OV수령자직책, N'팀장') = N'팀장'

    UPDATE a
    SET    지점장코드 = ISNULL(정률OV수령자코드, ''),
           지점장기본지급율 = 정률OV비율,
           지점장금액 = CASE 정률OV기준
             WHEN N'FC지급액'   THEN CAST((ISNULL(초회수수료금액,0) + ISNULL(유지수수료금액,0)) * 정률OV비율 / 100.0 AS INT)
             WHEN N'환산보험료'  THEN CAST(환산보험료 * 정률OV비율 / 100.0 AS INT)
             WHEN N'수입금액'   THEN CAST(수입수수료 * 정률OV비율 / 100.0 AS INT)
             WHEN N'수입차감'   THEN CASE WHEN 초회지급율 = 0 THEN 0 ELSE FLOOR(수입수수료 * 정률OV비율 / 100.0) - (ISNULL(초회수수료금액,0) + ISNULL(유지수수료금액,0)) END
             ELSE 0
           END
    FROM   #임시_계약마스터 a
    WHERE  OV산출방식 = N'정률'
    AND    초회지급율 <> 0
    AND    정률OV수령자직책 = N'지점장'

    UPDATE a
    SET    본부장코드 = ISNULL(정률OV수령자코드, ''),
           본부장기본지급율 = 정률OV비율,
           본부장금액 = CASE 정률OV기준
             WHEN N'FC지급액'   THEN CAST((ISNULL(초회수수료금액,0) + ISNULL(유지수수료금액,0)) * 정률OV비율 / 100.0 AS INT)
             WHEN N'환산보험료'  THEN CAST(환산보험료 * 정률OV비율 / 100.0 AS INT)
             WHEN N'수입금액'   THEN CAST(수입수수료 * 정률OV비율 / 100.0 AS INT)
             WHEN N'수입차감'   THEN CASE WHEN 초회지급율 = 0 THEN 0 ELSE FLOOR(수입수수료 * 정률OV비율 / 100.0) - (ISNULL(초회수수료금액,0) + ISNULL(유지수수료금액,0)) END
             ELSE 0
           END
    FROM   #임시_계약마스터 a
    WHERE  OV산출방식 = N'정률'
    AND    초회지급율 <> 0
    AND    정률OV수령자직책 = N'본부장'



   insert into #임시_수수료상세_사원(
        업적년월,사원코드,본부코드,지사코드,지점코드,센터코드,팀코드,수수료명,제휴사,증권번호,회차,수수료구분,지급구분,수수료집계구분
        ,상품종류,상품명,납입보험료,환산보험료,지급율,지급액,마감구분,수금사원코드,수수료구분명,계약일자,상품보종,정산월초,정률규정SEQ
    )
    select  LEFT(@마감일자,6) AS 업적년월
            ,수금사원코드,본부코드,지사코드,지점코드,센터코드,팀코드
            ,'모집수수료' as 수수료명
            ,보험사코드,증권번호,납입회차
            ,'FC' as 수수료구분
            ,'지급' as 지급구분
            ,'수입'+CONVERT(VARCHAR(6),ROW_NUMBER() OVER (PARTITION BY @마감일자 ORDER BY @마감일자)) as 수수료집계구분
            ,상품보종,상품명,월초보험료,환산보험료
            ,(case when 상품보종 = '장기' then 초회지급율
                   when 상품보종 = '일반' then 일반지급율
                   when 상품보종 = '자동차' then 자동차지급율
                   else 0
              end)
            ,초회수수료금액
            ,'Y' as 마감구분,수금사원코드,'초회지급수수료' as 수수료구분명,계약일자,상품보종,SEQNO,정률규정SEQ
    from    #임시_계약마스터
    where   초회수수료금액 <> 0
    union all
    select  LEFT(@마감일자,6) AS 업적년월
            ,수금사원코드,본부코드,지사코드,지점코드,센터코드,팀코드
            ,'계약관리수수료' as 수수료명
            ,보험사코드,증권번호,납입회차,'FC' as 수수료구분,'지급' as 지급구분
            ,'수입'+CONVERT(VARCHAR(6),ROW_NUMBER() OVER (PARTITION BY @마감일자 ORDER BY @마감일자)) as 수수료집계구분
            ,상품보종,상품명,월초보험료,환산보험료
            ,(case when 상품보종 = '장기' then 초회지급율
                   when 상품보종 = '일반' then 일반지급율
                   when 상품보종 = '자동차' then 자동차지급율
                   else 0
              end)
            ,유지수수료금액,'Y' as 마감구분,수금사원코드,'유지지급수수료' as 수수료구분명,계약일자,상품보종,SEQNO,정률규정SEQ
    from    #임시_계약마스터
    where   유지수수료금액 <> 0
    union all
    select  LEFT(@마감일자,6) AS 업적년월
            ,수금사원코드,본부코드,지사코드,지점코드,센터코드,팀코드
            ,'환수수수료' as 수수료명,보험사코드,증권번호,납입회차
            ,'FC' as 수수료구분,'환수' as 지급구분
            ,'수입'+CONVERT(VARCHAR(6),ROW_NUMBER() OVER (PARTITION BY @마감일자 ORDER BY @마감일자)) as 수수료집계구분
            ,상품보종,상품명,월초보험료,환산보험료
            ,(case when 상품보종 = '장기' then 초회지급율
                   when 상품보종 = '일반' then 일반지급율
                   when 상품보종 = '자동차' then 자동차지급율
                   else 0
              end)
            ,환수수수료금액,'Y' as 마감구분,수금사원코드,'환수수수료' as 수수료구분명,계약일자,상품보종,SEQNO,정률규정SEQ
    from    #임시_계약마스터
    where   환수수수료금액 <> 0
    union all
    select  LEFT(@마감일자,6) AS 업적년월
            ,팀장코드,본부코드,지사코드,지점코드,센터코드,팀코드
            ,'팀장수수료' as 수수료명,보험사코드,증권번호,납입회차
            ,'관리자' as 수수료구분,'지급' as 지급구분
            ,'수입'+CONVERT(VARCHAR(6),ROW_NUMBER() OVER (PARTITION BY @마감일자 ORDER BY @마감일자)) as 수수료집계구분
            ,상품보종,상품명,월초보험료,환산보험료
            ,팀장기본지급율
            ,팀장금액
            ,'Y' as 마감구분,수금사원코드,'팀장수수료' as 수수료구분명,계약일자,상품보종,SEQNO,정률규정SEQ
    from    #임시_계약마스터
    where   팀장금액 <> 0
    union all
    select  LEFT(@마감일자,6) AS 업적년월
            ,지점장코드,본부코드,지사코드,지점코드,센터코드,팀코드
            ,'지점장수수료' as 수수료명,보험사코드,증권번호,납입회차,'관리자' as 수수료구분,'지급' as 지급구분
            ,'수입'+CONVERT(VARCHAR(6),ROW_NUMBER() OVER (PARTITION BY @마감일자 ORDER BY @마감일자)) as 수수료집계구분
            ,상품보종,상품명,월초보험료,환산보험료,지점장기본지급율,지점장금액,'Y' as 마감구분,수금사원코드,'지점장수수료' as 수수료구분명,계약일자,상품보종,SEQNO,정률규정SEQ
    from    #임시_계약마스터
    where   지점장금액 <> 0
    union all
    select  LEFT(@마감일자,6) AS 업적년월
            ,본부장코드,본부코드,지사코드,지점코드,센터코드,팀코드
            ,'본부장수수료' as 수수료명,보험사코드,증권번호,납입회차,'관리자' as 수수료구분,'지급' as 지급구분
            ,'수입'+CONVERT(VARCHAR(6),ROW_NUMBER() OVER (PARTITION BY @마감일자 ORDER BY @마감일자)) as 수수료집계구분
            ,상품보종,상품명,월초보험료,환산보험료,본부장기본지급율,본부장금액,'Y' as 마감구분,수금사원코드,'본부장수수료' as 수수료구분명,계약일자,상품보종,SEQNO,정률규정SEQ
    from    #임시_계약마스터
    where   본부장금액 <> 0



    DELETE FROM TEST_수수료상세_사원 WHERE 업적년월 = @업적년월 AND 본부코드 = @본부코드;

    insert into TEST_수수료상세_사원
           (업적년월,사원코드,본부코드,지사코드,지점코드,센터코드,팀코드
           ,수수료명,제휴사,증권번호,회차,수수료구분,지급구분,수수료집계구분,상품명
           ,납입보험료,환산보험료,지급율,지급액,마감구분,수금사원코드,수수료구분명,계약일자,상품종류,정산월초
           ,정률규정SEQ,등록자,시스템일자)
    select  @업적년월
            ,사원코드
            ,@본부코드
            ,지사코드,지점코드,센터코드,팀코드
            ,수수료명,제휴사,증권번호,회차,수수료구분,지급구분,수수료집계구분,상품명
            ,납입보험료,환산보험료,지급율,지급액,마감구분,수금사원코드,수수료구분명,계약일자,상품보종,정산월초
            ,ISNULL(정률규정SEQ,0),@등록자,GETDATE()
    from    #임시_수수료상세_사원


    insert into TEST_수수료상세_사원
          (업적년월, 사원코드, 본부코드, 지사코드, 지점코드, 센터코드, 팀코드
          ,수수료명, 제휴사, 증권번호, 회차, 상품명
          ,수수료구분, 지급구분, 수수료집계구분, 납입보험료, 환산보험료, 지급율, 지급액
          ,기지급일, 마감구분, 수금사원코드, 비고, 등록자, 시스템일자)
    select  a.업적년월
            ,convert(varchar(15),수금사원)
            ,isnull(본부코드,''), isnull(지사코드,''), isnull(지점코드,''), isnull(센터코드,''), isnull(팀코드,'')
            ,지급_공제항목
            ,isnull(보험사코드,'')
            ,일련번호 AS 증권번호
            ,0 AS 회차, '' AS 상품명
            ,(CASE WHEN 시책여부 = 'Y' THEN '시책' ELSE '예외처리' END) AS 수수료구분
            ,(CASE WHEN 과표여부 = 'Y' THEN '과표' ELSE '비과표'   END) AS 지급구분
            ,'지급율' AS 수수료집계구분
            ,0 AS 납입보험료, 0 AS 환산보험료, 0 AS 지급율
            ,isnull(지급액,0)-isnull(공제액,0)
            ,'' AS 기지급일, 'Y' AS 마감구분, '' AS 수금사원코드
            ,(지급_공제항목+' / '+비고) AS 비고
            ,@등록자
            ,GETDATE()
    from    Pay_수수료_예외처리2V a
    where   a.업적년월 = LEFT(@마감일자,6)
    and     a.본부코드 = @본부코드
    and     a.예외처리구분 = '지급'
    and     exists (select * from 사원마스터V b where b.사원코드 = a.수금사원 and b.직책코드 <> '05')

    DROP TABLE #임시_사원마스터
    DROP TABLE #임시_계약마스터;
    DROP TABLE #임시_수수료상세_사원;

END
