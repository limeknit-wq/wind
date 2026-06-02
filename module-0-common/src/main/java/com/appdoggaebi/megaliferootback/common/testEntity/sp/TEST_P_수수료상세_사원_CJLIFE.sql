-- =============================================
-- Author: 김종진
-- Create date: 2016.09.01
-- Description: 메가-CJLIFE 사원별 수수료집계
--
-- [비즈니스 개요]
-- 보험대리점(메가라이프) 사업단별 월 수수료를 계산하는 프로시저.
-- 보험사로부터 수신한 수입수수료(TEST_수수료계약업로드_수입)를 기반으로
-- FC(설계사) 본인 수수료 + 관리자(팀장/지점장/본부장) 오버라이드 수수료를 산출한다.
--
-- [전체 흐름]
-- Step 0:  파라미터 정리 + 임시테이블 3개 생성
-- Step 0.5: 보험사명→코드 매핑 (원천 데이터 정규화)
-- Step 1:  기초데이터 로드 (사원, 계약, 쉐어링, 관리자 배정)
-- Step 1.4: [신규] 환수 패널티(115%) 면제 처리 (업로드 데이터의 1.15를 제거)
-- Step 1.5: [신규] 정률 OV 대상 판정 (TEST_OV_정률규정 CASE-based 매칭)
-- Step 2:  규정정의 (FC/팀장/지점장/본부장별 지급율 결정)
-- Step 3:  수수료 금액 계산 (수입수수료 × 지급율)
-- Step 3.5: [신규] 정률 OV 금액 계산 (차감 방식 대신 정률 비율 적용)
-- Step 4:  결과를 #임시_수수료상세_사원에 정리 (초회/유지/환수/관리자별 행 분리)
-- Step 5:  최종 테이블(TEST_수수료상세_사원)에 INSERT + 예외처리 반영
--
-- [핵심 개념]
-- • 초회수수료: 계약일자가 당월(마감월도)인 계약 → 신규 계약에 대한 수수료
-- • 유지수수료: 계약일자가 당월이 아닌 계약 → 기존 계약의 납입 유지에 대한 수수료
-- • 환수수수료: 수입수수료가 음수(< 0) → 계약 해지/실효 시 이미 지급한 수수료를 회수
-- • 오버라이드(OV): 관리자가 소속 FC의 계약에서 차등 지급율 차이만큼 받는 수수료
--   예: FC 지급율 85%, 팀장 지급율 90% → 팀장 OV = 90% - 85% = 5%
-- • 정률 OV: [신규] 차감 방식 대신, 규정 테이블에 정해진 고정 비율로 계산하는 방식
--
-- exec TEST_P_수수료상세_사원_CJLIFE '20161031', '0000010', '130001'
-- =============================================
ALTER procedure [dbo].[TEST_P_수수료상세_사원_CJLIFE](
     @마감일자 varchar(8)    = ''    -- 마감년월 (YYYYMMDD 형식이지만 실제로는 YYYYMM 6자리만 의미 있음)
    ,@본부코드 varchar(10)   = ''    -- 사업단 코드 (예: '0000010' = 메가부산). 이 사업단 소속 사원만 처리
    ,@등록자   varchar(15)   = ''    -- SP 실행자 사원코드 (결과 테이블의 등록자 필드에 기록용)
)
AS
BEGIN
    SET NOCOUNT ON;

    -- ─── Step 0. 변수 초기화 ───
    declare
           @현재일자       VARCHAR(8) = ''
          ,@업적년월       VARCHAR(6) = ''
          ,@업적년월말일자 VARCHAR(8) = ''

    set @현재일자 = convert(varchar(8),getdate(),112);
    SET @업적년월     = LEFT(@마감일자,6);
    SET @업적년월말일자 = CONVERT(VARCHAR(8),DATEADD(DD,-1,DATEADD(MM,1,@업적년월+'01')),112);
    SET @마감일자 = @업적년월말일자;

    -- ═══════════════════════════════════════════════════════════════
    -- ─── Step 0. 임시테이블 3개 생성 ───
    -- ═══════════════════════════════════════════════════════════════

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

        -- ─── FC 본인 규정 관련 ───
        ,FC초회유지SEQ   INT DEFAULT 0
        ,FC총지급회차    INT DEFAULT 0
        ,초회지급율      numeric(5,1) default 0
        ,유지지급율      numeric(5,1) default 0
        ,일반지급율      numeric(5,1) default 0
        ,환수율          numeric(5,1) default 0
        ,자동차지급율    numeric(5,1) default 0

        -- ─── FC 본인 금액 ───
        ,초회수수료금액  numeric(18,0) default 0
        ,유지수수료금액  numeric(18,0) default 0
        ,환수수수료금액  numeric(18,0) default 0

        -- ─── 관리자 규정 SEQ ───
        ,팀장초회유지SEQ    INT DEFAULT 0
        ,지점장초회유지SEQ  INT DEFAULT 0
        ,본부장초회유지SEQ  INT DEFAULT 0

        -- ─── 관리자 총지급회차 ───
        ,팀장총지급회차     INT DEFAULT 0
        ,지점장총지급회차   INT DEFAULT 0
        ,본부장총지급회차   INT DEFAULT 0

        -- ─── 관리자 기본지급율 ───
        ,팀장기본지급율     numeric(5,1) default 0
        ,지점장기본지급율   numeric(5,1) default 0
        ,본부장기본지급율   numeric(5,1) default 0

        -- ─── 관리자 차감 후 OV 지급율 ───
        ,팀장지급율         numeric(5,1) default 0
        ,지점장지급율       numeric(5,1) default 0
        ,본부장지급율       numeric(5,1) default 0

        -- ─── 관리자 금액 ───
        ,팀장금액           numeric(18,0) default 0
        ,지점장금액         numeric(18,0) default 0
        ,본부장금액         numeric(18,0) default 0

        ,총지급율           numeric(5,1) default 0
        ,SEQNO              numeric(18,0) default 0

        ,분배구분           varchar(10) COLLATE DATABASE_DEFAULT

        -- ★ 정률 OV 관련 컬럼 5개
        ,OV산출방식         varchar(10) COLLATE DATABASE_DEFAULT DEFAULT '차감'
        ,정률OV수령자직책   varchar(10) COLLATE DATABASE_DEFAULT
        ,정률OV수령자코드   varchar(15) COLLATE DATABASE_DEFAULT
        ,정률OV비율         numeric(5,2) default 0
        ,정률OV기준         varchar(10) COLLATE DATABASE_DEFAULT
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
        ,등록자         varchar(15) COLLATE DATABASE_DEFAULT
        ,비고           varchar(200) COLLATE DATABASE_DEFAULT
    )

    -- ═══════════════════════════════════════════════════════════════
    -- ─── Step 0.5. 보험사명 → 보험사코드 매핑 ───
    -- ═══════════════════════════════════════════════════════════════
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

    -- ═══════════════════════════════════════════════════════════════
    -- ─── Step 1. 기초데이터 로드 ───
    -- ═══════════════════════════════════════════════════════════════

    -- ⓐ 사원정보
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

    -- ⓑ 계약정보: 당월 수입수수료 + 사원 조직정보
    select  a.증권번호, a.계약일자
            ,A.보험사 AS 보험사코드
            ,a.수금사원, a.상품종류, a.납입방법, a.상품명, a.보험료, a.환산보험료, a.종납회차, a.계약상태, a.수입수수료
            ,(CASE WHEN LEFT(A.보험사,4) = 'ISR1' THEN '생보' ELSE '손보' END) AS 보험사구분
            ,b.본부코드, b.지사코드, b.지점코드, b.센터코드, b.팀코드
    into    #tmp기초계약정보
    from    TEST_수수료계약업로드_수입 as a (nolock)
            INNER JOIN #임시_사원마스터 AS B ON A.수금사원 = B.사원코드
    where   a.적용월 = left(@마감일자,6)

    -- ⓒ 쉐어링
    select  계약코드, 보험사코드
            ,(case when (보험사코드 = 'ISR104' and len(증권번호) < 13)
                   then right('0000'+증권번호,13)
                   else 증권번호 end) as 증권번호
            ,사원코드, 공유구분, 공유율, 비고
    into    #tmp수수료공유
    from    수수료공유자 (nolock)

    -- ⓓ 기초계약정보 + 쉐어링 → #임시_계약마스터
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

    -- ⓔ 조직코드 재배정 (쉐어링으로 수금사원 변경 시)
    update  a
    set     본부코드 = b.본부코드, 지사코드 = b.지사코드, 지점코드 = b.지점코드
           ,센터코드 = b.센터코드, 팀코드   = b.팀코드
    from    #임시_계약마스터 as a
            inner join #임시_사원마스터 as b on a.수금사원코드 = b.사원코드

    -- ⓕ 관리자 배정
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

    -- ⓖ 자기 자신이 관리자인 경우 하위 OV 제거
    update a set 팀장코드 = '', 지점장코드 = '' from #임시_계약마스터 as a where a.본부장코드 = a.수금사원코드
    update a set 팀장코드 = '' from #임시_계약마스터 as a where a.지점장코드 = a.수금사원코드

    -- ⓗ 일반/자동차 계약은 무조건 1회차
    update  a
    set     납입회차 = 1
    from    #임시_계약마스터 as a
    where   상품보종 in('일반','자동차')


    -- ═══════════════════════════════════════════════════════════════
    -- ★ Step 1.4. 환수 패널티(115%) 면제 처리
    --   업로드 데이터에는 이미 1.15가 곱해져 있음.
    --   TEST_환수패널티_제외 테이블에 등록된 지점/센터/팀/FC는 면제 대상이므로
    --   1.15로 나누어 패널티를 제거한다.
    -- ═══════════════════════════════════════════════════════════════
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


    -- ═══════════════════════════════════════════════════════════════
    -- ★ Step 1.5. 정률 / 사업단귀속 OV 대상 판정
    --   넓은 단위 → 좁은 단위 순서로 UPDATE (뒤 단계가 앞 단계를 덮어씀)
    --   ① 지점 → ② 센터 → ③ 팀 → ④ FC전용
    --   매칭 안 된 계약은 DEFAULT '차감' 그대로 유지 → Step 2~3 차감 로직 작동
    -- ═══════════════════════════════════════════════════════════════

    -- ① 지점 단위 (가장 넓음 → 먼저)  : 메가테크 / 메가서부
    UPDATE a
    SET    a.OV산출방식       = r.OV산출방식,
           a.정률OV수령자직책 = r.OV수령자직책,
           a.정률OV수령자코드 = r.OV수령자코드,
           a.정률OV비율       = r.OV비율,
           a.정률OV기준       = r.OV기준
    FROM   #임시_계약마스터 a
           INNER JOIN TEST_OV_정률규정 r
             ON  r.사용여부   = 'Y'
             AND r.조직구분   = N'지점'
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

    -- ② 센터 단위 (지점을 덮어씀)
    UPDATE a
    SET    a.OV산출방식       = r.OV산출방식,
           a.정률OV수령자직책 = r.OV수령자직책,
           a.정률OV수령자코드 = r.OV수령자코드,
           a.정률OV비율       = r.OV비율,
           a.정률OV기준       = r.OV기준
    FROM   #임시_계약마스터 a
           INNER JOIN TEST_OV_정률규정 r
             ON  r.사용여부   = 'Y'
             AND r.조직구분   = N'센터'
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

    -- ③ 팀 단위 (센터를 덮어씀)
    UPDATE a
    SET    a.OV산출방식       = r.OV산출방식,
           a.정률OV수령자직책 = r.OV수령자직책,
           a.정률OV수령자코드 = r.OV수령자코드,
           a.정률OV비율       = r.OV비율,
           a.정률OV기준       = r.OV기준
    FROM   #임시_계약마스터 a
           INNER JOIN TEST_OV_정률규정 r
             ON  r.사용여부   = 'Y'
             AND r.조직구분   = N'팀'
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

    -- ④ FC 전용 (조직 무관, 최종 덮어씀)  : 고춘국 / 신현숙1 / 이정아 / 임은옥 / 조재경
    --    조직구분 NULL + FC코드 지정 → 그 사원의 계약이면 조직과 상관없이 덮어씀
    UPDATE a
    SET    a.OV산출방식       = r.OV산출방식,
           a.정률OV수령자직책 = r.OV수령자직책,
           a.정률OV수령자코드 = r.OV수령자코드,
           a.정률OV비율       = r.OV비율,
           a.정률OV기준       = r.OV기준
    FROM   #임시_계약마스터 a
           INNER JOIN TEST_OV_정률규정 r
             ON  r.사용여부   = 'Y'
             AND r.조직구분  IS NULL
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


    -- ═══════════════════════════════════════════════════════════════
    -- ─── Step 2. 규정정의 (지급율 결정) ───
    -- ═══════════════════════════════════════════════════════════════

    -- ─── 1. FC 본인 ───
    update  a
    set     FC초회유지SEQ = isnull(dbo.f_지급_규정정의_CJLIFE_메가부산(수금사원코드,보험사코드,보험사구분,계약일자,상품보종,본부코드,@마감일자),0)
    from    #임시_계약마스터 as a

    UPDATE  A
    SET     FC총지급회차 = B.총지급회차
    FROM    #임시_계약마스터 A
            INNER JOIN 지급_유지규정_사원 B (NOLOCK) ON A.FC초회유지SEQ = B.SEQ
    WHERE   A.FC초회유지SEQ <> 0

    update  a
    set     초회지급율 = isnull(dbo.f_지급_규정정의_회차별_CJLIFE(FC초회유지SEQ,납입회차,@마감일자),0)
    from    #임시_계약마스터 as a

    -- 환수: 1회차 지급율
    update  a
    set     초회지급율 = isnull(dbo.f_지급_규정정의_회차별_CJLIFE(FC초회유지SEQ,1,@마감일자),0)
    from    #임시_계약마스터 as a
    where   수입수수료 < 0
      and   납입회차 <= FC총지급회차

    -- 부활: 1회차 지급율
    update  a
    set     초회지급율 = isnull(dbo.f_지급_규정정의_회차별_CJLIFE(FC초회유지SEQ,1,@마감일자),0)
    from    #임시_계약마스터 as a
    where   수입수수료 > 0
      and   계약상태 = '부활'
      and   납입회차 <= FC총지급회차

    -- ─── 2. 팀장 ───
    update  a
    set     팀장초회유지SEQ = isnull(dbo.f_지급_규정정의_CJLIFE_메가부산(팀장코드,보험사코드,보험사구분,계약일자,상품보종,본부코드,@마감일자),0)
    from    #임시_계약마스터 as a
    where   isnull(a.팀장코드,'') <> ''

    UPDATE  A
    SET     팀장총지급회차 = B.총지급회차
    FROM    #임시_계약마스터 A
            INNER JOIN 지급_유지규정_사원 B (NOLOCK) ON A.팀장초회유지SEQ = B.SEQ
    WHERE   A.팀장초회유지SEQ <> 0

    update  a
    set     팀장기본지급율 = isnull(dbo.f_지급_규정정의_회차별_CJLIFE(팀장초회유지SEQ,납입회차,@마감일자),0)
    from    #임시_계약마스터 as a
    where   isnull(a.팀장코드,'') <> ''

    update  a
    set     팀장기본지급율 = isnull(dbo.f_지급_규정정의_회차별_CJLIFE(팀장초회유지SEQ,1,@마감일자),0)
    from    #임시_계약마스터 as a
    where   isnull(a.팀장코드,'') <> ''
    and     수입수수료 < 0
    and     납입회차 <= 팀장총지급회차

    update  a
    set     팀장기본지급율 = isnull(dbo.f_지급_규정정의_회차별_CJLIFE(팀장초회유지SEQ,1,@마감일자),0)
    from    #임시_계약마스터 as a
    where   isnull(a.팀장코드,'') <> ''
    and     수입수수료 > 0
    and     계약상태 = '부활'
    and     납입회차 <= 팀장총지급회차

    -- ─── 3. 지점장 ───
    update  a
    set     지점장초회유지SEQ = isnull(dbo.f_지급_규정정의_CJLIFE_메가부산(지점장코드,보험사코드,보험사구분,계약일자,상품보종,본부코드,@마감일자),0)
    from    #임시_계약마스터 as a
    where   isnull(a.지점장코드,'') <> ''

    UPDATE  A
    SET     지점장총지급회차 = B.총지급회차
    FROM    #임시_계약마스터 A
            INNER JOIN 지급_유지규정_사원 B (NOLOCK) ON A.지점장초회유지SEQ = B.SEQ
    WHERE   A.지점장초회유지SEQ <> 0

    update  a
    set     지점장기본지급율 = isnull(dbo.f_지급_규정정의_회차별_CJLIFE(지점장초회유지SEQ,납입회차,@마감일자),0)
    from    #임시_계약마스터 as a
    where   isnull(a.지점장코드,'') <> ''

    update  a
    set     지점장기본지급율 = isnull(dbo.f_지급_규정정의_회차별_CJLIFE(지점장초회유지SEQ,1,@마감일자),0)
    from    #임시_계약마스터 as a
    where   isnull(a.지점장코드,'') <> ''
    and     수입수수료 < 0
    and     납입회차 <= 지점장총지급회차

    update  a
    set     지점장기본지급율 = isnull(dbo.f_지급_규정정의_회차별_CJLIFE(지점장초회유지SEQ,1,@마감일자),0)
    from    #임시_계약마스터 as a
    where   isnull(a.지점장코드,'') <> ''
    and     수입수수료 > 0
    and     계약상태 = '부활'
    and     납입회차 <= 지점장총지급회차

    -- ─── 4. 본부장 ───
    update  a
    set     본부장초회유지SEQ = isnull(dbo.f_지급_규정정의_CJLIFE_메가부산(본부장코드,보험사코드,보험사구분,계약일자,상품보종,본부코드,@마감일자),0)
    from    #임시_계약마스터 as a
    where   isnull(a.본부장코드,'') <> ''

    UPDATE  A
    SET     본부장총지급회차 = B.총지급회차
    FROM    #임시_계약마스터 A
            INNER JOIN 지급_유지규정_사원 B (NOLOCK) ON A.본부장초회유지SEQ = B.SEQ
    WHERE   A.본부장초회유지SEQ <> 0

    update  a
    set     본부장기본지급율 = isnull(dbo.f_지급_규정정의_회차별_CJLIFE(본부장초회유지SEQ,납입회차,@마감일자),0)
    from    #임시_계약마스터 as a
    where   isnull(a.본부장코드,'') <> ''

    update  a
    set     본부장기본지급율 = isnull(dbo.f_지급_규정정의_회차별_CJLIFE(본부장초회유지SEQ,1,@마감일자),0)
    from    #임시_계약마스터 as a
    where   isnull(a.본부장코드,'') <> ''
    and     수입수수료 < 0
    and     납입회차 <= 본부장총지급회차

    update  a
    set     본부장기본지급율 = isnull(dbo.f_지급_규정정의_회차별_CJLIFE(본부장초회유지SEQ,1,@마감일자),0)
    from    #임시_계약마스터 as a
    where   isnull(a.본부장코드,'') <> ''
    and     수입수수료 > 0
    and     계약상태 = '부활'
    and     납입회차 <= 본부장총지급회차

    -- ─── 5. 차감 방식 OV 지급율 계산 ───
    update  a
    set     팀장지급율 = (case when 팀장기본지급율 <> 0 then 팀장기본지급율 - 초회지급율 else 0 end)
    from    #임시_계약마스터 as a
    where   isnull(팀장코드,'') <> ''

    update  a
    set     지점장지급율 = case when 지점장기본지급율 <> 0
                               then (case when 팀장기본지급율 <> 0
                                          then 지점장기본지급율 - 팀장기본지급율
                                          else 지점장기본지급율 - 초회지급율
                                     end)
                               else 0
                          end
    from    #임시_계약마스터 as a
    where   isnull(지점장코드,'') <> ''

    update  a
    set     본부장지급율 = case when (본부장기본지급율 <> 0 and 초회지급율 < 100)
                               then (case when 지점장기본지급율 <> 0 then 본부장기본지급율 - 지점장기본지급율
                                          when 팀장기본지급율 <> 0   then 본부장기본지급율 - 팀장기본지급율
                                          else 본부장기본지급율 - 초회지급율
                                     end)
                               else 0
                          end
    from    #임시_계약마스터 as a
    where   isnull(본부장코드,'') <> ''


    -- ═══════════════════════════════════════════════════════════════
    -- ─── Step 3. 수수료 금액 계산 ───
    -- ═══════════════════════════════════════════════════════════════

    -- FC 초회
    update  x
    set     x.초회수수료금액 = 수입수수료 * (초회지급율 / 100.0)
    from    #임시_계약마스터 as x
    where   수입수수료 <> 0
    and     left(계약일자,6) = left(@마감일자,6)

    -- FC 유지
    update  x
    set     x.유지수수료금액 = 수입수수료 * (초회지급율 / 100.0)
    from    #임시_계약마스터 as x
    where   수입수수료 <> 0
    and     left(계약일자,6) <> left(@마감일자,6)

    -- 차감 방식 관리자 OV 금액
    update  x
    set     x.팀장금액 = 수입수수료 * (팀장지급율 / 100.0)
    from    #임시_계약마스터 as x
    where   (x.팀장코드 <> '' and x.팀장지급율 <> 0)

    update  x
    set     x.지점장금액 = 수입수수료 * (지점장지급율 / 100.0)
    from    #임시_계약마스터 as x
    where   (x.지점장코드 <> '' and x.지점장지급율 <> 0)

    update  x
    set     x.본부장금액 = 수입수수료 * (본부장지급율 / 100.0)
    from    #임시_계약마스터 as x
    where   (x.본부장코드 <> '' and x.본부장지급율 <> 0)


    -- ═══════════════════════════════════════════════════════════════
    -- ★ Step 3.5. 정률 OV 금액 계산
    -- ═══════════════════════════════════════════════════════════════
    -- [비즈니스] OV산출방식='정률'인 계약만 처리. '사업단귀속'은 Step 2~3 차감 로직으로.
    -- 정률OV수령자직책에 따라 팀장/지점장/본부장 슬롯에 배정.
    -- 해당 슬롯 외의 관리자 OV는 0으로 초기화.
    --
    -- OV기준별 계산식:
    --   'FC지급액'  : (초회수수료금액 + 유지수수료금액) × OV비율%
    --   '환산보험료' : 환산보험료 × OV비율%
    --   '수입금액'  : 수입수수료 × OV비율%
    --   '수입차감'  : FLOOR(수입수수료 × OV비율%) - (초회수수료금액 + 유지수수료금액)
    --   '보정FC'   : FC지급액 보정계수 적용 후 OV비율%

    -- 먼저 정률 대상의 관리자 OV를 전부 초기화
    UPDATE a
    SET    팀장코드 = '', 팀장금액 = 0, 팀장기본지급율 = 0,
           지점장코드 = '', 지점장금액 = 0, 지점장기본지급율 = 0,
           본부장코드 = '', 본부장금액 = 0, 본부장기본지급율 = 0
    FROM   #임시_계약마스터 a
    WHERE  OV산출방식 = N'정률'

    -- OV 금액 계산 (공통 CASE 식)
    -- 정률OV수령자직책에 따라 해당 슬롯에 배정
    -- 팀장 슬롯
    UPDATE a
    SET    팀장코드 = ISNULL(정률OV수령자코드, ''),
           팀장기본지급율 = 정률OV비율,
           팀장금액 = CASE 정률OV기준
             WHEN N'FC지급액'   THEN CAST((ISNULL(초회수수료금액,0) + ISNULL(유지수수료금액,0)) * 정률OV비율 / 100.0 AS INT)
             WHEN N'환산보험료'  THEN CAST(환산보험료 * 정률OV비율 / 100.0 AS INT)
             WHEN N'수입금액'   THEN CAST(수입수수료 * 정률OV비율 / 100.0 AS INT)
             WHEN N'수입차감'   THEN FLOOR(수입수수료 * 정률OV비율 / 100.0) - (ISNULL(초회수수료금액,0) + ISNULL(유지수수료금액,0))
             ELSE 0
           END
    FROM   #임시_계약마스터 a
    WHERE  OV산출방식 = N'정률'
    AND    ISNULL(정률OV수령자직책, N'팀장') = N'팀장'

    -- 지점장 슬롯
    UPDATE a
    SET    지점장코드 = ISNULL(정률OV수령자코드, ''),
           지점장기본지급율 = 정률OV비율,
           지점장금액 = CASE 정률OV기준
             WHEN N'FC지급액'   THEN CAST((ISNULL(초회수수료금액,0) + ISNULL(유지수수료금액,0)) * 정률OV비율 / 100.0 AS INT)
             WHEN N'환산보험료'  THEN CAST(환산보험료 * 정률OV비율 / 100.0 AS INT)
             WHEN N'수입금액'   THEN CAST(수입수수료 * 정률OV비율 / 100.0 AS INT)
             WHEN N'수입차감'   THEN FLOOR(수입수수료 * 정률OV비율 / 100.0) - (ISNULL(초회수수료금액,0) + ISNULL(유지수수료금액,0))
             ELSE 0
           END
    FROM   #임시_계약마스터 a
    WHERE  OV산출방식 = N'정률'
    AND    정률OV수령자직책 = N'지점장'

    -- 본부장 슬롯
    UPDATE a
    SET    본부장코드 = ISNULL(정률OV수령자코드, ''),
           본부장기본지급율 = 정률OV비율,
           본부장금액 = CASE 정률OV기준
             WHEN N'FC지급액'   THEN CAST((ISNULL(초회수수료금액,0) + ISNULL(유지수수료금액,0)) * 정률OV비율 / 100.0 AS INT)
             WHEN N'환산보험료'  THEN CAST(환산보험료 * 정률OV비율 / 100.0 AS INT)
             WHEN N'수입금액'   THEN CAST(수입수수료 * 정률OV비율 / 100.0 AS INT)
             WHEN N'수입차감'   THEN FLOOR(수입수수료 * 정률OV비율 / 100.0) - (ISNULL(초회수수료금액,0) + ISNULL(유지수수료금액,0))
             ELSE 0
           END
    FROM   #임시_계약마스터 a
    WHERE  OV산출방식 = N'정률'
    AND    정률OV수령자직책 = N'본부장'


    -- ═══════════════════════════════════════════════════════════════
    -- ─── Step 4. 계약별 결과를 #임시_수수료상세_사원에 INSERT ───
    -- ═══════════════════════════════════════════════════════════════

   insert into #임시_수수료상세_사원(
        업적년월,사원코드,본부코드,지사코드,지점코드,센터코드,팀코드,수수료명,제휴사,증권번호,회차,수수료구분,지급구분,수수료집계구분
        ,상품종류,상품명,납입보험료,환산보험료,지급율,지급액,마감구분,수금사원코드,수수료구분명,계약일자,상품보종,정산월초
    )
    -- (1) FC 초회수수료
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
            ,'Y' as 마감구분,수금사원코드,'초회지급수수료' as 수수료구분명,계약일자,상품보종,SEQNO
    from    #임시_계약마스터
    where   초회수수료금액 <> 0
    union all
    -- (2) FC 유지수수료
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
            ,유지수수료금액,'Y' as 마감구분,수금사원코드,'유지지급수수료' as 수수료구분명,계약일자,상품보종,SEQNO
    from    #임시_계약마스터
    where   유지수수료금액 <> 0
    union all
    -- (3) FC 환수수수료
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
            ,환수수수료금액,'Y' as 마감구분,수금사원코드,'환수수수료' as 수수료구분명,계약일자,상품보종,SEQNO
    from    #임시_계약마스터
    where   환수수수료금액 <> 0
    union all
    -- (4) 팀장 OV (정률 OV 포함 — 팀장코드/팀장금액에 결과가 들어있음)
    select  LEFT(@마감일자,6) AS 업적년월
            ,팀장코드,본부코드,지사코드,지점코드,센터코드,팀코드
            ,'팀장수수료' as 수수료명,보험사코드,증권번호,납입회차
            ,'관리자' as 수수료구분,'지급' as 지급구분
            ,'수입'+CONVERT(VARCHAR(6),ROW_NUMBER() OVER (PARTITION BY @마감일자 ORDER BY @마감일자)) as 수수료집계구분
            ,상품보종,상품명,월초보험료,환산보험료
            ,팀장기본지급율
            ,팀장금액
            ,'Y' as 마감구분,수금사원코드,'팀장수수료' as 수수료구분명,계약일자,상품보종,SEQNO
    from    #임시_계약마스터
    where   팀장금액 <> 0
    union all
    -- (5) 지점장 OV (정률 OV에서는 0으로 초기화되어 해당 없음)
    select  LEFT(@마감일자,6) AS 업적년월
            ,지점장코드,본부코드,지사코드,지점코드,센터코드,팀코드
            ,'지점장수수료' as 수수료명,보험사코드,증권번호,납입회차,'관리자' as 수수료구분,'지급' as 지급구분
            ,'수입'+CONVERT(VARCHAR(6),ROW_NUMBER() OVER (PARTITION BY @마감일자 ORDER BY @마감일자)) as 수수료집계구분
            ,상품보종,상품명,월초보험료,환산보험료,지점장기본지급율,지점장금액,'Y' as 마감구분,수금사원코드,'지점장수수료' as 수수료구분명,계약일자,상품보종,SEQNO
    from    #임시_계약마스터
    where   지점장금액 <> 0
    union all
    -- (6) 본부장 OV (정률 OV에서는 0으로 초기화되어 해당 없음)
    select  LEFT(@마감일자,6) AS 업적년월
            ,본부장코드,본부코드,지사코드,지점코드,센터코드,팀코드
            ,'본부장수수료' as 수수료명,보험사코드,증권번호,납입회차,'관리자' as 수수료구분,'지급' as 지급구분
            ,'수입'+CONVERT(VARCHAR(6),ROW_NUMBER() OVER (PARTITION BY @마감일자 ORDER BY @마감일자)) as 수수료집계구분
            ,상품보종,상품명,월초보험료,환산보험료,본부장기본지급율,본부장금액,'Y' as 마감구분,수금사원코드,'본부장수수료' as 수수료구분명,계약일자,상품보종,SEQNO
    from    #임시_계약마스터
    where   본부장금액 <> 0


    -- ═══════════════════════════════════════════════════════════════
    -- ─── Step 5. 결과 반영 (실테이블 INSERT) ───
    -- ═══════════════════════════════════════════════════════════════

    DELETE FROM TEST_수수료상세_사원 WHERE 업적년월 = @업적년월 AND 본부코드 = @본부코드;

    insert into TEST_수수료상세_사원
           (업적년월,사원코드,본부코드,지사코드,지점코드,센터코드,팀코드
           ,수수료명,제휴사,증권번호,회차,수수료구분,지급구분,수수료집계구분,상품명
           ,납입보험료,환산보험료,지급율,지급액,마감구분,수금사원코드,수수료구분명,계약일자,상품종류,정산월초
           ,등록자,시스템일자)
    select  @업적년월
            ,사원코드
            ,@본부코드
            ,지사코드,지점코드,센터코드,팀코드
            ,수수료명,제휴사,증권번호,회차,수수료구분,지급구분,수수료집계구분,상품명
            ,납입보험료,환산보험료,지급율,지급액,마감구분,수금사원코드,수수료구분명,계약일자,상품보종,정산월초
            ,@등록자,GETDATE()
    from    #임시_수수료상세_사원


    -- ═══════════════════════════════════════════════════════════════
    -- ─── Step 5-2. 예외처리 반영 ───
    -- ═══════════════════════════════════════════════════════════════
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

    -- ─── 정리 ───
    DROP TABLE #임시_사원마스터
    DROP TABLE #임시_계약마스터;
    DROP TABLE #임시_수수료상세_사원;

END
