CREATE PROCEDURE [dbo].[TEST_P_수수료상세_사원_CJLIFE_기존](
     @마감일자 varchar(8)    = ''
    ,@본부코드 varchar(10)    = ''
    ,@등록자   varchar(15)    = ''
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

    IF OBJECT_ID('tempdb..#임시_계약마스터') IS NOT NULL DROP TABLE #임시_계약마스터;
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
        ,FC초회유지SEQ    INT DEFAULT 0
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
        ,팀장기본지급율     numeric(5,1) default 0
        ,지점장기본지급율   numeric(5,1) default 0
        ,본부장기본지급율   numeric(5,1) default 0
        ,팀장지급율         numeric(5,1) default 0
        ,지점장지급율       numeric(5,1) default 0
        ,본부장지급율       numeric(5,1) default 0
        ,팀장금액           numeric(18,0) default 0
        ,지점장금액         numeric(18,0) default 0
        ,본부장금액         numeric(18,0) default 0
        ,총지급율           numeric(5,1) default 0
        ,SEQNO              numeric(18,0) default 0
        ,분배구분           varchar(10) COLLATE DATABASE_DEFAULT
    )

    IF OBJECT_ID('tempdb..#임시_수수료상세_사원') IS NOT NULL DROP TABLE #임시_수수료상세_사원;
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
        ,등록자         varchar(15) COLLATE DATABASE_DEFAULT
        ,비고           varchar(200) COLLATE DATABASE_DEFAULT
    )

    UPDATE A
       SET A.보험사 = B.CD_CODE
      FROM TEST_수수료계약업로드_수입 A
           INNER JOIN SY_HRCODE B (NOLOCK) ON LTRIM(RTRIM(B.NM_CODE)) = LTRIM(RTRIM(A.보험사)) AND B.CL_CODE = 'IS01' AND B.CD_CODE <> '*'
           INNER JOIN 사원마스터V C (NOLOCK) ON A.등록자 = C.사원코드 AND C.사업단 = @본부코드
     WHERE A.적용월 = LEFT(@마감일자,6)
       AND A.보험사 NOT LIKE 'ISR%'

    UPDATE A
       SET A.보험사 = 'ISR117'
      FROM TEST_수수료계약업로드_수입 A
           INNER JOIN 사원마스터V C (NOLOCK) ON A.등록자 = C.사원코드 AND C.사업단 = @본부코드
     WHERE A.적용월 = LEFT(@마감일자,6)
       AND LTRIM(RTRIM(A.보험사)) = N'현대라이프'

    insert into #임시_사원마스터
           (사원코드,직급코드,직급명,재직구분,본부코드,지사코드,지점코드,센터코드,팀코드,유치사원코드,입사일자)
    select  a.사원코드,a.직책코드,a.직책,a.재직구분명 AS 재직구분
            ,a.사업단 AS 본부코드
            ,ISNULL(a.본부,'') AS 지사코드
            ,ISNULL(a.지점,'') AS 지점코드
            ,ISNULL(a.센터,'') AS 센터코드
            ,ISNULL(a.팀,'')   AS 팀코드
           ,a.유치자코드,a.입사일자
    from    사원마스터v as a (nolock)
    where   a.사업단 = @본부코드

    IF OBJECT_ID('tempdb..#tmp기초계약정보') IS NOT NULL DROP TABLE #tmp기초계약정보;
    select  a.증권번호,a.계약일자
            ,A.보험사 AS 보험사코드
            ,a.수금사원,a.상품종류,a.납입방법,a.상품명,a.보험료,a.환산보험료,a.종납회차,a.계약상태,a.수입수수료
            ,(CASE WHEN LEFT(A.보험사,4) = 'ISR1' THEN N'생보' ELSE N'손보' END) AS 보험사구분
            ,b.본부코드 ,b.지사코드 ,b.지점코드 ,b.센터코드, b.팀코드
    into    #tmp기초계약정보
    from    TEST_수수료계약업로드_수입 as a (nolock)
            INNER JOIN #임시_사원마스터 AS B ON A.수금사원 = B.사원코드
    where   a.적용월 = left(@마감일자,6)

    IF OBJECT_ID('tempdb..#tmp수수료공유') IS NOT NULL DROP TABLE #tmp수수료공유;
    select  계약코드,보험사코드
            ,(case when (보험사코드 = 'ISR104' and len(증권번호) < 13) then right('0000'+증권번호,13) else 증권번호 end) as 증권번호
            ,사원코드,공유구분,공유율,비고
    into    #tmp수수료공유
    from    수수료공유자 (nolock)

    insert into #임시_계약마스터(
                증권번호,계약일자,보험사코드,수금사원코드,상품보종,납입방법,상품명,월초보험료,환산보험료,납입회차,계약상태,수입수수료
                ,보험사구분,본부코드,지사코드,지점코드,센터코드,팀코드,분배구분
    )
    select  a.증권번호,a.계약일자,a.보험사코드
            ,(case when isnull(b.공유율,0) = 0 then a.수금사원 else b.사원코드 end) as 수금사원
            ,a.상품종류,a.납입방법,a.상품명,a.보험료,a.환산보험료,a.종납회차,a.계약상태
            ,(case when isnull(b.공유율,0) = 0 then a.수입수수료 else a.수입수수료 * isnull(b.공유율,0) / 100.0 end) as 수입수수료
            ,a.보험사구분 ,a.본부코드 ,a.지사코드 ,a.지점코드 ,a.센터코드 ,a.팀코드
            ,(case when isnull(b.공유율,0) = 0 then N'일반' else N'분배' end) as 구분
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
            inner join #임시_사원마스터 as b on a.본부코드 = b.본부코드 and a.지사코드 = b.지사코드
                                 and a.지점코드 = b.지점코드 and a.센터코드 = b.센터코드
    where   b.직급명 = N'팀장'
    and     b.재직구분 in(N'재직',N'위촉')

    update  a
    set     지점장코드 = isnull(b.사원코드,'')
    from    #임시_계약마스터 as a
            inner join #임시_사원마스터 as b on a.본부코드 = b.본부코드 and a.지사코드 = b.지사코드 and a.지점코드 = b.지점코드
    where   b.직급명 = N'지점장'
    and     b.재직구분 in(N'재직',N'위촉')

    update  a
    set     본부장코드 = isnull(b.사원코드,'')
    from    #임시_계약마스터 as a
            inner join #임시_사원마스터 as b on a.본부코드 = b.본부코드 and a.지사코드 = b.지사코드
    where   b.직급명 = N'본부장'
    and     b.재직구분 in(N'재직',N'위촉')

    update a set 팀장코드 = '' ,지점장코드 = '' from #임시_계약마스터 as a where a.본부장코드 = a.수금사원코드
    update a set 팀장코드 = '' from #임시_계약마스터 as a where a.지점장코드 = a.수금사원코드

    update  a set 납입회차 = 1 from #임시_계약마스터 as a where 상품보종 in(N'일반',N'자동차')

    -- Step 2. 규정정의
    update  a set FC초회유지SEQ = isnull(dbo.f_지급_규정정의_CJLIFE_메가부산(수금사원코드,보험사코드,보험사구분,계약일자,상품보종,본부코드,@마감일자),0) from #임시_계약마스터 as a
    UPDATE A SET FC총지급회차 = B.총지급회차 FROM #임시_계약마스터 A INNER JOIN 지급_유지규정_사원 B (NOLOCK) ON A.FC초회유지SEQ = B.SEQ WHERE A.FC초회유지SEQ <> 0
    update a set 초회지급율 = isnull(dbo.f_지급_규정정의_회차별_CJLIFE(FC초회유지SEQ,납입회차,@마감일자),0) from #임시_계약마스터 as a
    update a set 초회지급율 = isnull(dbo.f_지급_규정정의_회차별_CJLIFE(FC초회유지SEQ,1,@마감일자),0) from #임시_계약마스터 as a where 수입수수료 < 0 and 납입회차 <= FC총지급회차
    update a set 초회지급율 = isnull(dbo.f_지급_규정정의_회차별_CJLIFE(FC초회유지SEQ,1,@마감일자),0) from #임시_계약마스터 as a where 수입수수료 > 0 and 계약상태 = N'부활' and 납입회차 <= FC총지급회차

    update a set 팀장초회유지SEQ = isnull(dbo.f_지급_규정정의_CJLIFE_메가부산(팀장코드,보험사코드,보험사구분,계약일자,상품보종,본부코드,@마감일자),0) from #임시_계약마스터 as a where isnull(a.팀장코드,'') <> ''
    UPDATE A SET 팀장총지급회차 = B.총지급회차 FROM #임시_계약마스터 A INNER JOIN 지급_유지규정_사원 B (NOLOCK) ON A.팀장초회유지SEQ = B.SEQ WHERE A.팀장초회유지SEQ <> 0
    update a set 팀장기본지급율 = isnull(dbo.f_지급_규정정의_회차별_CJLIFE(팀장초회유지SEQ,납입회차,@마감일자),0) from #임시_계약마스터 as a where isnull(a.팀장코드,'') <> ''
    update a set 팀장기본지급율 = isnull(dbo.f_지급_규정정의_회차별_CJLIFE(팀장초회유지SEQ,1,@마감일자),0) from #임시_계약마스터 as a where isnull(a.팀장코드,'') <> '' and 수입수수료 < 0 and 납입회차 <= 팀장총지급회차
    update a set 팀장기본지급율 = isnull(dbo.f_지급_규정정의_회차별_CJLIFE(팀장초회유지SEQ,1,@마감일자),0) from #임시_계약마스터 as a where isnull(a.팀장코드,'') <> '' and 수입수수료 > 0 and 계약상태 = N'부활' and 납입회차 <= 팀장총지급회차

    update a set 지점장초회유지SEQ = isnull(dbo.f_지급_규정정의_CJLIFE_메가부산(지점장코드,보험사코드,보험사구분,계약일자,상품보종,본부코드,@마감일자),0) from #임시_계약마스터 as a where isnull(a.지점장코드,'') <> ''
    UPDATE A SET 지점장총지급회차 = B.총지급회차 FROM #임시_계약마스터 A INNER JOIN 지급_유지규정_사원 B (NOLOCK) ON A.지점장초회유지SEQ = B.SEQ WHERE A.지점장초회유지SEQ <> 0
    update a set 지점장기본지급율 = isnull(dbo.f_지급_규정정의_회차별_CJLIFE(지점장초회유지SEQ,납입회차,@마감일자),0) from #임시_계약마스터 as a where isnull(a.지점장코드,'') <> ''
    update a set 지점장기본지급율 = isnull(dbo.f_지급_규정정의_회차별_CJLIFE(지점장초회유지SEQ,1,@마감일자),0) from #임시_계약마스터 as a where isnull(a.지점장코드,'') <> '' and 수입수수료 < 0 and 납입회차 <= 지점장총지급회차
    update a set 지점장기본지급율 = isnull(dbo.f_지급_규정정의_회차별_CJLIFE(지점장초회유지SEQ,1,@마감일자),0) from #임시_계약마스터 as a where isnull(a.지점장코드,'') <> '' and 수입수수료 > 0 and 계약상태 = N'부활' and 납입회차 <= 지점장총지급회차

    update a set 본부장초회유지SEQ = isnull(dbo.f_지급_규정정의_CJLIFE_메가부산(본부장코드,보험사코드,보험사구분,계약일자,상품보종,본부코드,@마감일자),0) from #임시_계약마스터 as a where isnull(a.본부장코드,'') <> ''
    UPDATE A SET 본부장총지급회차 = B.총지급회차 FROM #임시_계약마스터 A INNER JOIN 지급_유지규정_사원 B (NOLOCK) ON A.본부장초회유지SEQ = B.SEQ WHERE A.본부장초회유지SEQ <> 0
    update a set 본부장기본지급율 = isnull(dbo.f_지급_규정정의_회차별_CJLIFE(본부장초회유지SEQ,납입회차,@마감일자),0) from #임시_계약마스터 as a where isnull(a.본부장코드,'') <> ''
    update a set 본부장기본지급율 = isnull(dbo.f_지급_규정정의_회차별_CJLIFE(본부장초회유지SEQ,1,@마감일자),0) from #임시_계약마스터 as a where isnull(a.본부장코드,'') <> '' and 수입수수료 < 0 and 납입회차 <= 본부장총지급회차
    update a set 본부장기본지급율 = isnull(dbo.f_지급_규정정의_회차별_CJLIFE(본부장초회유지SEQ,1,@마감일자),0) from #임시_계약마스터 as a where isnull(a.본부장코드,'') <> '' and 수입수수료 > 0 and 계약상태 = N'부활' and 납입회차 <= 본부장총지급회차

    -- OV 지급율
    update a set 팀장지급율 = (case when 팀장기본지급율 <> 0 then 팀장기본지급율 - 초회지급율 else 0 end) from #임시_계약마스터 as a where isnull(팀장코드,'') <> ''
    update a set 지점장지급율 = case when 지점장기본지급율 <> 0 then (case when 팀장기본지급율 <> 0 then 지점장기본지급율 - 팀장기본지급율 else 지점장기본지급율 - 초회지급율 end) else 0 end from #임시_계약마스터 as a where isnull(지점장코드,'') <> ''
    update a set 본부장지급율 = case when (본부장기본지급율 <> 0 and 초회지급율 < 100) then (case when 지점장기본지급율 <> 0 then 본부장기본지급율 - 지점장기본지급율 when 팀장기본지급율 <> 0 then 본부장기본지급율 - 팀장기본지급율 else 본부장기본지급율 - 초회지급율 end) else 0 end from #임시_계약마스터 as a where isnull(본부장코드,'') <> ''

    -- Step 3. 수수료 계산
    update x set x.초회수수료금액 = 수입수수료 * (초회지급율/ 100.0) from #임시_계약마스터 as x where 수입수수료 <> 0 and left(계약일자,6) = left(@마감일자,6)
    update x set x.유지수수료금액 = 수입수수료 * (초회지급율 / 100.0) from #임시_계약마스터 as x where 수입수수료 <> 0 and left(계약일자,6) <> left(@마감일자,6)
    update x set x.팀장금액 = 수입수수료 * (팀장지급율 / 100.0) from #임시_계약마스터 as x where (x.팀장코드 <> '' and x.팀장지급율 <> 0)
    update x set x.지점장금액 = 수입수수료 * (지점장지급율 / 100.0) from #임시_계약마스터 as x where (x.지점장코드 <> '' and x.지점장지급율 <> 0)
    update x set x.본부장금액 = 수입수수료 * (본부장지급율 / 100.0) from #임시_계약마스터 as x where (x.본부장코드 <> '' and x.본부장지급율 <> 0)

    -- Step 4. INSERT
    insert into #임시_수수료상세_사원(업적년월,사원코드,본부코드,지사코드,지점코드,센터코드,팀코드,수수료명,제휴사,증권번호,회차,수수료구분,지급구분,수수료집계구분,상품종류,상품명,납입보험료,환산보험료,지급율,지급액,마감구분,수금사원코드,수수료구분명,계약일자,상품보종,정산월초)
    select LEFT(@마감일자,6),수금사원코드,본부코드,지사코드,지점코드,센터코드,팀코드,N'모집수수료',보험사코드,증권번호,납입회차,N'FC',N'지급',N'수입'+CONVERT(VARCHAR(6),ROW_NUMBER() OVER (PARTITION BY @마감일자 ORDER BY @마감일자)),상품보종,상품명,월초보험료,환산보험료,(case when 상품보종=N'장기' then 초회지급율 when 상품보종=N'일반' then 일반지급율 when 상품보종=N'자동차' then 자동차지급율 else 0 end),초회수수료금액,N'Y',수금사원코드,N'초회지급수수료',계약일자,상품보종,SEQNO from #임시_계약마스터 where 초회수수료금액 <> 0
    union all
    select LEFT(@마감일자,6),수금사원코드,본부코드,지사코드,지점코드,센터코드,팀코드,N'계약관리수수료',보험사코드,증권번호,납입회차,N'FC',N'지급',N'수입'+CONVERT(VARCHAR(6),ROW_NUMBER() OVER (PARTITION BY @마감일자 ORDER BY @마감일자)),상품보종,상품명,월초보험료,환산보험료,(case when 상품보종=N'장기' then 초회지급율 when 상품보종=N'일반' then 일반지급율 when 상품보종=N'자동차' then 자동차지급율 else 0 end),유지수수료금액,N'Y',수금사원코드,N'유지지급수수료',계약일자,상품보종,SEQNO from #임시_계약마스터 where 유지수수료금액 <> 0
    union all
    select LEFT(@마감일자,6),수금사원코드,본부코드,지사코드,지점코드,센터코드,팀코드,N'환수수수료',보험사코드,증권번호,납입회차,N'FC',N'환수',N'수입'+CONVERT(VARCHAR(6),ROW_NUMBER() OVER (PARTITION BY @마감일자 ORDER BY @마감일자)),상품보종,상품명,월초보험료,환산보험료,(case when 상품보종=N'장기' then 초회지급율 when 상품보종=N'일반' then 일반지급율 when 상품보종=N'자동차' then 자동차지급율 else 0 end),환수수수료금액,N'Y',수금사원코드,N'환수수수료',계약일자,상품보종,SEQNO from #임시_계약마스터 where 환수수수료금액 <> 0
    union all
    select LEFT(@마감일자,6),팀장코드,본부코드,지사코드,지점코드,센터코드,팀코드,N'팀장수수료',보험사코드,증권번호,납입회차,N'관리자',N'지급',N'수입'+CONVERT(VARCHAR(6),ROW_NUMBER() OVER (PARTITION BY @마감일자 ORDER BY @마감일자)),상품보종,상품명,월초보험료,환산보험료,팀장기본지급율,팀장금액,N'Y',수금사원코드,N'팀장수수료',계약일자,상품보종,SEQNO from #임시_계약마스터 where 팀장금액 <> 0
    union all
    select LEFT(@마감일자,6),지점장코드,본부코드,지사코드,지점코드,센터코드,팀코드,N'지점장수수료',보험사코드,증권번호,납입회차,N'관리자',N'지급',N'수입'+CONVERT(VARCHAR(6),ROW_NUMBER() OVER (PARTITION BY @마감일자 ORDER BY @마감일자)),상품보종,상품명,월초보험료,환산보험료,지점장기본지급율,지점장금액,N'Y',수금사원코드,N'지점장수수료',계약일자,상품보종,SEQNO from #임시_계약마스터 where 지점장금액 <> 0
    union all
    select LEFT(@마감일자,6),본부장코드,본부코드,지사코드,지점코드,센터코드,팀코드,N'본부장수수료',보험사코드,증권번호,납입회차,N'관리자',N'지급',N'수입'+CONVERT(VARCHAR(6),ROW_NUMBER() OVER (PARTITION BY @마감일자 ORDER BY @마감일자)),상품보종,상품명,월초보험료,환산보험료,본부장기본지급율,본부장금액,N'Y',수금사원코드,N'본부장수수료',계약일자,상품보종,SEQNO from #임시_계약마스터 where 본부장금액 <> 0

    -- Step 5. 결과 반영
    DELETE FROM TEST_수수료상세_사원 WHERE 업적년월 = @업적년월 AND 본부코드 = @본부코드;

    insert into TEST_수수료상세_사원
           (업적년월,사원코드,본부코드,지사코드,지점코드,센터코드,팀코드
           ,수수료명,제휴사,증권번호,회차,수수료구분,지급구분,수수료집계구분,상품명
           ,납입보험료,환산보험료,지급율,지급액,마감구분,수금사원코드,수수료구분명,계약일자,상품종류,정산월초
           ,등록자,시스템일자)
    select  @업적년월,사원코드,@본부코드,지사코드,지점코드,센터코드,팀코드
            ,수수료명,제휴사,증권번호,회차,수수료구분,지급구분,수수료집계구분,상품명
            ,납입보험료,환산보험료,지급율,지급액,마감구분,수금사원코드,수수료구분명,계약일자,상품보종,정산월초
            ,@등록자,GETDATE()
    from    #임시_수수료상세_사원

    insert into TEST_수수료상세_사원
          (업적년월,사원코드,본부코드,지사코드,지점코드,센터코드,팀코드
          ,수수료명,제휴사,증권번호,회차,상품명
          ,수수료구분,지급구분,수수료집계구분,납입보험료,환산보험료,지급율,지급액,기지급일,마감구분,수금사원코드,비고,등록자,시스템일자)
    select  a.업적년월
            ,convert(varchar(15),수금사원)
            ,isnull(본부코드,''),isnull(지사코드,''),isnull(지점코드,''),isnull(센터코드,''),isnull(팀코드,'')
            ,지급_공제항목,isnull(보험사코드,'')
            ,일련번호 AS 증권번호
            ,0 AS 회차,'' AS 상품명
            ,(CASE WHEN 시책여부=N'Y' THEN N'시책' ELSE N'예외처리' END) AS 수수료구분
            ,(CASE WHEN 과표여부=N'Y' THEN N'과표' ELSE N'비과표' END) AS 지급구분
            ,N'지급율' AS 수수료집계구분
            ,0 AS 납입보험료,0 AS 환산보험료,0 AS 지급율
            ,isnull(지급액,0)-isnull(공제액,0),'' AS 기지급일,N'Y' AS 마감구분,'' AS 수금사원코드
            ,(지급_공제항목+N' / '+비고) AS 비고
            ,@등록자,GETDATE()
    from    Pay_수수료_예외처리2V a
    where   a.업적년월 = LEFT(@마감일자,6)
    and     a.본부코드 = @본부코드
    and     a.예외처리구분 = N'지급'
    and     exists (select * from 사원마스터V b where b.사원코드 = a.수금사원 and b.직책코드 <> '05')

    DROP TABLE #임시_사원마스터
    DROP TABLE #임시_계약마스터;
    DROP TABLE #임시_수수료상세_사원;
END

(1 row affected)
