

-- 신전산 MegaNet 반영 완료
 
/********************************************************************************************
                             수입지급대차(표준)

1.화면 : 수수료>지급수수료>수입지급대차(표준)[Pay/PayBalanceBnsF_STD.xfdl]

2.참고사항
     2-1. 조직만 보여줌.
	 2-2. 메가라이프(000000010): 본부장/지점장의 지급율 규정으로 수입지급대차 조회

3.생성일자 : 2021.08.10 손혜진
-- 공통조회 : EXEC P_수입지급대차_MCB_조회_보험사별 '202106', '0000000010' ,'0000001595','','','','','','M430354'
-- P_수입지급대차_MCB_조회_보험사별 N'202311',N'0000000010',N'0000001606',N'',N'',N'',N'',N'',N'admin'

********************************************************************************************/
 
CREATE PROCEDURE [dbo].[P_수입지급대차_MCB_조회_보험사별]
	@마감년월    VARCHAR(8)  = '',  -- 마감년월
	@본부코드    VARCHAR(20) = '',
	@지사코드    VARCHAR(20) = '',
	@지점코드    VARCHAR(20) = '',
	@센터코드    VARCHAR(20) = '',
	@팀코드      VARCHAR(20) = '',
	@보험사구분  VARCHAR(20) = '', -- 전체(공백),생보,손보
	@보험사코드  VARCHAR(20) = '',  
	@로그인사원	 VARCHAR(20) = '' 
AS
BEGIN  
SET NOCOUNT ON;   

--if @로그인사원 = 'admin' set @로그인사원 = 'M430354'
if @로그인사원 = 'admin' set @로그인사원 = 'M430789'

DECLARE @마감일자    VARCHAR(8) = '',
        @당월시작일  VARCHAR(8) = '',
		@현재일자    VARCHAR(8) = '',
   @CHK_InsureGbn varchar(20) = '',
   @RuleName01  varchar(20) = '',
   @RuleName02  varchar(20) = '',
   @RuleName03  varchar(20) = '',
   @RuleName04  varchar(20) = '',

   @InsureName  varchar(250) = '',
   @InsureCode  varchar(10) = '',
   @InsureGbn  varchar(20) = '',
   @Col01      varchar(250) = '',
   @Col02      varchar(250) = '',
   @Col03      varchar(250) = '',
   @Col04      varchar(250) = '',
   @Col11      varchar(250) = '',
   @Col12      varchar(250) = '',
   @Col13      varchar(250) = '',
   @Col14      varchar(250) = '',
   @Col21      varchar(250) = '',
   @Col22      varchar(250) = '',
   @Col23      varchar(250) = '',
   @Col24      varchar(250) = '',

   @생보집계_칼럼01 varchar(2500) = '',  --생보 집계용
   @생보집계_칼럼02 varchar(2500) = '',   
   @손보집계_칼럼01 varchar(2500) = '',  --손보 집계용
   @손보집계_칼럼02 varchar(2500) = '',   

   @StrSQL_10000 varchar(2500) = '',
   @StrSQL_90000 varchar(2500) = '',

   @StrSQL_80001 varchar(2500) = '',
   @StrSQL_80002 varchar(2500) = '',
   @StrSQL_80003 varchar(2500) = '',
   @StrSQL_80004 varchar(2500) = '',
   @StrSQL_80005 varchar(2500) = '',
   @StrSQL_80006 varchar(2500) = '',

   /* 생보 보험사코드 변수 선언 부분 */
   @StrSQL_00001 varchar(2500) = '',--sum 칼럼용 : sum(case when 제휴사 = '00001' then 1 else 0 end) 한화생명_건수
   @StrSQL_00002 varchar(2500) = '',
   @StrSQL_00003 varchar(2500) = '',
   @StrSQL_00004 varchar(2500) = '',
   @StrSQL_00005 varchar(2500) = '',
   @StrSQL_00006 varchar(2500) = '',
   @StrSQL_00007 varchar(2500) = '',
   @StrSQL_00008 varchar(2500) = '',
   @StrSQL_00009 varchar(2500) = '',
   @StrSQL_00010 varchar(2500) = '',
   @StrSQL_00011 varchar(2500) = '',
   @StrSQL_00012 varchar(2500) = '',
   @StrSQL_00013 varchar(2500) = '',
   @StrSQL_00014 varchar(2500) = '',
   @StrSQL_00015 varchar(2500) = '',
   @StrSQL_00016 varchar(2500) = '',
   @StrSQL_00017 varchar(2500) = '',
   @StrSQL_00018 varchar(2500) = '',
   @StrSQL_00019 varchar(2500) = '',
   @StrSQL_00020 varchar(2500) = '',
   @StrSQL_00021 varchar(2500) = '',
   @StrSQL_00022 varchar(2500) = '',
   @StrSQL_00023 varchar(2500) = '',
   @StrSQL_00024 varchar(2500) = '',
   @StrSQL_00025 varchar(2500) = '',
   @StrSQL_ISR126 varchar(2500) = '',	-- 20240112 하나생명 추가
   
   /* 손보 보험사코드 변수 선언 부분 */
   @StrSQL_00031 varchar(2500) = '',
   @StrSQL_00032 varchar(2500) = '',
   @StrSQL_00033 varchar(2500) = '',
   @StrSQL_00034 varchar(2500) = '',
   @StrSQL_00035 varchar(2500) = '',
   @StrSQL_00036 varchar(2500) = '',
   @StrSQL_00037 varchar(2500) = '',
   @StrSQL_00038 varchar(2500) = '',
   @StrSQL_00039 varchar(2500) = '',
   @StrSQL_00040 varchar(2500) = '',
   @StrSQL_00041 varchar(2500) = '',
   @StrSQL_00042 varchar(2500) = '',
   @StrSQL_00043 varchar(2500) = '',
   @StrSQL_00045 varchar(2500) = '',
   @StrSQL_ISR211 varchar(2500) = '', -- 하나손보
         
   /* 생보 보험사코드 변수 선언 부분 */
   @SumSQL_00001 varchar(2500) = '',  -- sum 칼럼용 : sum(한화생명_건수)
   @SumSQL_00002 varchar(2500) = '',
   @SumSQL_00003 varchar(2500) = '',
   @SumSQL_00004 varchar(2500) = '',
   @SumSQL_00005 varchar(2500) = '',
   @SumSQL_00006 varchar(2500) = '',
   @SumSQL_00007 varchar(2500) = '',
   @SumSQL_00008 varchar(2500) = '',
   @SumSQL_00009 varchar(2500) = '',
   @SumSQL_00010 varchar(2500) = '',
   @SumSQL_00011 varchar(2500) = '',
   @SumSQL_00012 varchar(2500) = '',
   @SumSQL_00013 varchar(2500) = '',
   @SumSQL_00014 varchar(2500) = '',
   @SumSQL_00015 varchar(2500) = '',
   @SumSQL_00016 varchar(2500) = '',
   @SumSQL_00017 varchar(2500) = '',
   @SumSQL_00018 varchar(2500) = '',
   @SumSQL_00019 varchar(2500) = '',
   @SumSQL_00020 varchar(2500) = '',
   @SumSQL_00021 varchar(2500) = '',
   @SumSQL_00022 varchar(2500) = '',
   @SumSQL_00023 varchar(2500) = '',
   @SumSQL_00024 varchar(2500) = '',
   @SumSQL_00025 varchar(2500) = '',
   @SumSQL_ISR126 varchar(2500) = '',	-- 20240112 하나생명 추가

   /* 손보 보험사코드 변수 선언 부분 */
   @SumSQL_00031 varchar(2500) = '',
   @SumSQL_00032 varchar(2500) = '',
   @SumSQL_00033 varchar(2500) = '',
   @SumSQL_00034 varchar(2500) = '',
   @SumSQL_00035 varchar(2500) = '',
   @SumSQL_00036 varchar(2500) = '',
   @SumSQL_00037 varchar(2500) = '',
   @SumSQL_00038 varchar(2500) = '',
   @SumSQL_00039 varchar(2500) = '',
   @SumSQL_00040 varchar(2500) = '',
   @SumSQL_00041 varchar(2500) = '',
   @SumSQL_00042 varchar(2500) = '',
   @SumSQL_00043 varchar(2500) = '',
   @SumSQL_00045 varchar(2500) = '',
   @SumSQL_ISR211 varchar(2500) = '' -- 하나손보
   ,@집계월	  varchar(6) = '' -- 증권번호별집계시 집계한 일자 조직 기준임..
		;
 
  --입력받은 일자의 말일자 설정
  SELECT @마감일자 = CONVERT(VARCHAR(8),DATEADD(DAY,-1,DATEADD(MM,1, LEFT(@마감년월,6)+'01')),112);
  SELECT @집계월 = CONVERT(VARCHAR(6),DATEADD(MM,1, LEFT(@마감년월,6)+'01'),112);

  --현재일자
  SELECT @현재일자 = CONVERT(VARCHAR(8),GETDATE(),112);

  IF (@보험사구분 IN ('전체','00000','undefinded')) SET @보험사구분 = '';
  IF (@보험사코드 IN ('전체','00000','undefinded')) SET @보험사코드 = '';
    
  IF (ISNULL(@본부코드,'00000') IN ('00000','0000000000','undefinded'))   SET @본부코드 = '';
  IF (ISNULL(@지사코드,'00000') IN ('00000','0000000000','undefinded'))   SET @지사코드 = '';
  IF (ISNULL(@지점코드,'00000') IN ('00000','0000000000','undefinded'))   SET @지점코드 = '';
  IF (ISNULL(@센터코드,'00000') IN ('00000','0000000000','undefinded'))   SET @센터코드 = '';  
  IF (ISNULL(@팀코드,'00000')   IN ('00000','0000000000','undefinded'))   SET @팀코드   = '';  
  
  -- 보험사구분 : 전체(공백) 이면 보험사코드 = '' 처리
  IF (@보험사구분 IN ('전체','00000','undefinded')) SET @보험사코드 = '';
  
  --생보전체(ISR100), 손보전체(ISR200): 보험사코드 = ''
  IF @보험사코드 IN ('ISR100','ISR200') SET @보험사코드 = '';

/********************************************************************
                      임시테이블 생성 (시작)
*********************************************************************/
 CREATE TABLE #최종결과(
   자신       INT NULL,
   코드       VARCHAR(20) NOT NULL,  
   상위       INT DEFAULT 0,
   명칭       VARCHAR(50) NULL,
   사원코드   VARCHAR(15) DEFAULT '', 
 			 
   본부코드   VARCHAR(20) DEFAULT '',
   본부명	  VARCHAR(50) DEFAULT '',
   지사코드   VARCHAR(20) DEFAULT '',
   지사명	  VARCHAR(50) DEFAULT '',
   지점코드   VARCHAR(20) DEFAULT '',
   지점명	  VARCHAR(50) DEFAULT '',
   센터코드	  VARCHAR(20) DEFAULT '',
   센터명	  VARCHAR(50) DEFAULT '',
   팀코드	  VARCHAR(20) DEFAULT '',
   팀명	      VARCHAR(50) DEFAULT ''  
 )

 -- drop table #임시자료
 CREATE TABLE #임시자료(
    본부코드         VARCHAR(20) DEFAULT '',
    지사코드         VARCHAR(20) DEFAULT '',
    지점코드         VARCHAR(20) DEFAULT '', 
	센터코드	     VARCHAR(20) DEFAULT '', 
    팀코드           VARCHAR(20) DEFAULT '',  
    사원코드         VARCHAR(10) DEFAULT '', 
	
	본부명           VARCHAR(50) DEFAULT '',
    지사명           VARCHAR(50) DEFAULT '',
    지점명           VARCHAR(50) DEFAULT '',
	센터명           VARCHAR(50) DEFAULT '',
    팀명             VARCHAR(50) DEFAULT '',
	보험사코드       VARCHAR(10) null, 

	사원명           VARCHAR(50) DEFAULT '',  
	직책             VARCHAR(50) DEFAULT '',  
    재직구분         VARCHAR(50) DEFAULT '',  
    
	생보수입수수료   NUMERIC(18,0) DEFAULT 0,
	손보수입수수료   NUMERIC(18,0) DEFAULT 0,
	전체수입수수료   NUMERIC(18,0) DEFAULT 0,

    수입예외_임차     NUMERIC(18,0) DEFAULT 0,
	수입예외_시책     NUMERIC(18,0) DEFAULT 0,
	수입예외_기타     NUMERIC(18,0) DEFAULT 0,
	수입예외_계       NUMERIC(18,0) DEFAULT 0, 

	전체지급수수료    NUMERIC(18,0) DEFAULT 0,
	지급예외_계       NUMERIC(18,0) DEFAULT 0
 )
  
 CREATE TABLE #트리 (
     자신              INT DEFAULT 0,
--	레벨               INT DEFAULT 0,
    코드               VARCHAR(20) not null,
    명칭               VARCHAR(50) null,
    상위               INT DEFAULT 0,
    본부코드           VARCHAR(20) DEFAULT '',
    지사코드           VARCHAR(20) DEFAULT '',
    지점코드           VARCHAR(20) DEFAULT '',  
    센터코드	       VARCHAR(20) DEFAULT '',
	팀코드             VARCHAR(20) DEFAULT '',  
    사원코드           VARCHAR(10) DEFAULT '',  
				       
	본부명             VARCHAR(50) DEFAULT '',
    지사명             VARCHAR(50) DEFAULT '',
    지점명             VARCHAR(50) DEFAULT '',
    센터명             VARCHAR(50) DEFAULT '',
	팀명               VARCHAR(50) DEFAULT '',
	보험사코드         VARCHAR(10) null, 
	
	사원명             VARCHAR(50) DEFAULT '',  
	직책               VARCHAR(50) DEFAULT '',  
    재직구분           VARCHAR(50) DEFAULT '', 
    
    생보수입수수료     NUMERIC(18,0) DEFAULT 0,
	손보수입수수료     NUMERIC(18,0) DEFAULT 0,
	전체수입수수료     NUMERIC(18,0) DEFAULT 0,

    수입예외_임차     NUMERIC(18,0) DEFAULT 0,
	수입예외_시책     NUMERIC(18,0) DEFAULT 0,
	수입예외_기타     NUMERIC(18,0) DEFAULT 0,
	수입예외_계       NUMERIC(18,0) DEFAULT 0, 
	전체지급수수료    NUMERIC(18,0) DEFAULT 0,
	지급예외_계       NUMERIC(18,0) DEFAULT 0,	

	수입계            NUMERIC(18,0) DEFAULT 0,
	지급계            NUMERIC(18,0) DEFAULT 0,
	대차금액          NUMERIC(18,0) DEFAULT 0  -- (전체수입수수료 + 수입예외_계) - (전체지급수수료 + 지급예외_계)
 ) 

-- drop table #보험사_임시
create table #보험사_임시(
  보험사코드 varchar(10),
  보험사명   varchar(50),
  보험사구분 varchar(50),
  칼럼01     varchar(200),
  칼럼02     varchar(200),  
  칼럼11     varchar(200),
  칼럼12     varchar(200), 
  칼럼21     varchar(200),
  칼럼22     varchar(200),
  정렬순서   INT DEFAULT 0
 )
/********************************************************************
                      임시테이블 생성 (끝)
*********************************************************************/


     create table #본부 (본부코드 varchar(20) null )
     create table #지사 (지사코드 varchar(20) null )
     create table #지점 (지점코드 varchar(20) null )
	 create table #센터 (센터코드 varchar(20) null )
     create table #팀   (팀코드   varchar(20) null )
     
     create table #매칭 (
       idx   int identity(2,1),
	   레벨  varchar(1) null, 
       코드  varchar(20) null )
     
	 /*
     insert #본부 (본부코드)	select distinct '1'+본부코드 from 조직마스터 (nolock) where isnull(본부코드,'') <> ''
     insert #지사 (지사코드)	select distinct '2'+지사코드 from 조직마스터 (nolock) where isnull(지사코드,'') <> ''
     insert #지점 (지점코드)	select distinct '3'+지점코드 from 조직마스터 (nolock) where isnull(지점코드,'') <> ''
     insert #팀 (팀코드)		select distinct '4'+팀코드   from 조직마스터 (nolock) where isnull(팀코드,'') <> ''
     */

     insert #본부 (본부코드)	select distinct '1'+점포코드 from 점포마스터 (nolock) where 점포레벨 = 1 AND isnull(점포코드,'') <> ''
     insert #지사 (지사코드)	select distinct '2'+점포코드 from 점포마스터 (nolock) where 점포레벨 = 2 AND isnull(점포코드,'') <> ''
     insert #지점 (지점코드)	select distinct '3'+점포코드 from 점포마스터 (nolock) where 점포레벨 = 4 AND isnull(점포코드,'') <> ''
	 insert #센터 (센터코드)    select distinct '4'+점포코드 from 점포마스터 (nolock) where 점포레벨 = 5 AND isnull(점포코드,'') <> ''
     insert #팀 (팀코드)		select distinct '5'+점포코드 from 점포마스터 (nolock) where 점포레벨 = 6 AND isnull(점포코드,'') <> ''

     insert #매칭 (레벨,코드)
     select '1',* from #본부
     union all
     select '2',* from #지사
     union all
     select '3',* from #지점
     union all
     select '4',* from #센터
     union all
     select '5',* from #팀
     
	 /*
	 --과거 Mega 사용로직
     select a.본부코드, (select idx from #매칭 b where '1'+a.본부코드 = b.코드) 본부idx, (select 본부명 from 본부 b (nolock) where a.본부코드 = b.본부코드) 본부명,
            a.지사코드, (select idx from #매칭 b where '2'+a.지사코드 = b.코드) 지사idx, (select 지사명 from 지사 b (nolock) where a.지사코드 = b.지사코드) 지사명,
            a.지점코드, (select idx from #매칭 b where '3'+a.지점코드 = b.코드) 지점idx, (select 지점명 from 지점 b (nolock) where a.지점코드 = b.지점코드) 지점명,
            a.팀코드,   (select idx from #매칭 b where '4'+a.팀코드 = b.코드)  팀idx,    (select 팀명   from 팀 b   (nolock) where a.팀코드 = b.팀코드) 팀명
       INTO #조직
       from 조직마스터 a (nolock)
      where CONVERT(varchar(8),getdate(),112) between a.시작일자 and a.종료일자
     */
	 ----------------------------------------------------------------------------------------------------------//시작
	 --1.저장
     select a.사업단 AS 본부코드
	       ,(select idx from #매칭 b where '1'+a.점포코드 = b.코드 AND b.레벨 = '1') AS 본부idx
		   ,(select 점포명 from 점포마스터 b (nolock) where a.점포코드 = b.점포코드) AS 본부명

           ,a.본부 AS 지사코드
		   ,(select idx from #매칭 b where '2'+a.점포코드 = b.코드 AND b.레벨 = '2') AS 지사idx
		   ,(select 점포명 from 점포마스터 b (nolock) where a.점포코드 = b.점포코드) AS 지사명

           ,a.지점 AS 지점코드
		   ,(select idx from #매칭 b where '3'+a.점포코드 = b.코드 AND b.레벨 = '3') AS 지점idx
		   ,(select 점포명 from 점포마스터 b (nolock) where a.점포코드 = b.점포코드) AS 지점명

           ,a.센터 AS 센터코드
		   ,(select idx from #매칭 b where '4'+a.점포코드 = b.코드 AND b.레벨 = '4') AS 센터idx
		   ,(select 점포명 from 점포마스터 b (nolock) where a.점포코드 = b.점포코드) AS 센터명	

           ,a.팀 AS 팀코드
		   ,(select idx from #매칭 b where '5'+a.점포코드 = b.코드 AND b.레벨 = '5') AS 팀idx
		   ,(select 점포명 from 점포마스터 b (nolock) where a.점포코드 = b.점포코드) AS 팀명
       INTO #조직
       FROM 점포변경이력_시점별V A (NOLOCK)
      WHERE LEFT(@현재일자,6) BETWEEN LEFT(A.시작년월,6) AND LEFT(A.종료년월,6)
	 ----------------------------------------------------------------------------------------------------------//끝

     --조직도 저장
     -- insert #트리 (자신, 코드, 상위, 명칭, 본부코드, 본부명, 지사코드, 지사명, 지점코드, 지점명, 팀코드, 팀명)
     SELECT DISTINCT 1 AS 자신, '1'+본부코드 AS 코드, 0 AS 상위, 본부명 AS 명칭, 
	        본부코드 AS 본부코드, 본부명 AS 본부명, 
	        SPACE(20) AS 지사코드, SPACE(100) AS 지사명, 
			SPACE(20) AS 지점코드, SPACE(100) AS 지점명, 
			SPACE(20) AS 센터코드, SPACE(100) AS 센터명, 
			SPACE(20) AS 팀코드,   SPACE(100) AS 팀명
	   INTO #조직도
       FROM #조직
      WHERE ISNULL(본부코드,'') <> ''  
      UNION ALL 
     SELECT DISTINCT 2 AS 자신, '2'+지사코드, 1 AS 상위, 지사명 AS 명칭, 
	        본부코드, 본부명, 
			지사코드, 지사명, 
			'' AS 지점코드, '' AS 지점명,
			'' AS 센터코드, '' AS 센터명,
			'' AS 팀코드,   '' AS 팀명
       FROM #조직    
      WHERE ISNULL(지사코드,'') <> ''  
     UNION ALL 
     SELECT DISTINCT 3 AS 자신, '3'+지점코드, 2 AS 상위, 지점명 AS 명칭, 
	        본부코드, 본부명, 
			지사코드, 지사명, 
			지점코드, 지점명, 
			'' AS 센터코드, '' AS 센터명,
			'' AS 팀코드,   '' AS 팀명
       FROM #조직    
      WHERE ISNULL(지점코드,'') <> ''  
     UNION ALL 
     SELECT DISTINCT 4 AS 자신, '4'+지점코드, 3 AS 상위, 지점명 AS 명칭, 
	        본부코드, 본부명, 
			지사코드, 지사명, 
			지점코드, 지점명, 
			센터코드, 센터명, 
			'' AS 팀코드, '' AS 팀명
       FROM #조직    
      WHERE ISNULL(센터코드,'') <> '' 

     UNION ALL 
     SELECT DISTINCT 5 AS 자신, '5'+팀코드, 4 AS 상위, 팀명 AS 명칭, 
	        본부코드, 본부명,
			지사코드, 지사명, 
			지점코드, 지점명, 
			센터코드, 센터명, 
			팀코드,   팀명
       FROM #조직  
      WHERE ISNULL(팀코드,'') <> '' 
  
     --declare @MaxIdx int
     --select @MaxIdx = MAX(자신)+1 from #트리
      
     --조회대상 조직이 아닌 조직 삭제
     IF @본부코드 NOT IN ('00000','0000000000','') DELETE FROM #조직도 WHERE 본부코드 <> @본부코드;
     IF @지사코드 NOT IN ('00000','0000000000','') DELETE FROM #조직도 WHERE 지사코드 NOT IN ('', @지사코드);
     IF @지점코드 NOT IN ('00000','0000000000','') DELETE FROM #조직도 WHERE 지점코드 NOT IN ('', @지점코드);
	 IF @센터코드 NOT IN ('00000','0000000000','') DELETE FROM #조직도 WHERE 센터코드 NOT IN ('', @센터코드);
     IF @팀코드   NOT IN ('00000','0000000000','') DELETE FROM #조직도 WHERE 팀코드   NOT IN ('', @팀코드);
     
     /*
     --전체합계 자료 저장
     insert into #트리(자신,코드,명칭,상위,본부코드,지사코드,지점코드,팀코드,사원코드)
     select 1,'0','전체합계',0,'0','','','',' '
     */
	
/**************************************************************************************************************
                                 0.기본조회. (시작)
***************************************************************************************************************/ 
  --1.수입수수료 자료 저장
  --사원마스터V를 기준으로 조회하는 이유 : 화면에서는 조직도가 현재기준 조직도이므로 과거시점 조직(Pay_증권번호별수수료 테이블에서 조직코드)을 참조하면... 조직변경시 조회 할 수 없음.
  ---------------------------------------------------------------------------------------------------//시작
	select  CD_CODE as 보험사코드
			,NM_CODE as 보험사명
			,case when STR_RELATION2 = 'L' then '생보'
				  when STR_RELATION2 = 'N' then '손보'
				  else STR_RELATION2
			 end as 보험사구분
	into	#보험사코드
	from	SY_HRCODE b (nolock)
	where 	CL_CODE = 'is01'
	and		CD_CODE not in ('*','ISR000','ISR100','ISR200')
	and		STR_RELATION2 in ('L','N')
  
   SELECT	  A.수금사원 as 수령사원코드
			, A.보험사 as 제휴사, A.증권번호
			, c.채널 as 본부코드, c.본부 as 지사코드, c.지사 as 지점코드, c.지점 as 센터코드, c.팀 as 팀코드
			, isnull((select 점포명 from 점포마스터 (nolock) where 점포코드 = c.채널),'') AS 본부명 
			, isnull((select 점포명 from 점포마스터 (nolock) where 점포코드 = c.본부),'') AS 지사명 
			, isnull((select 점포명 from 점포마스터 (nolock) where 점포코드 = c.지사),'') AS 지점명 
			, isnull((select 점포명 from 점포마스터 (nolock) where 점포코드 = c.지점),'') AS 센터명
			, isnull((select 점포명 from 점포마스터 (nolock) where 점포코드 = c.팀),'')   AS 팀명
			, ISNULL(b.보험사구분,'') AS 제휴사구분
			, ISNULL(A.수입수수료,0) AS 수입수수료
			, CONVERT(NUMERIC(18,0),0) AS 수입수수료_지급율적용
			
			-- 지급율
			, case when a.상품종류 in('일반','자동차') then 1 else ISNULL(종납회차,0) end	AS 납입회차 -- 일반 / 자동차 계약은 무조건 1회차로 정의 : 성호섭이사 협의사항
			, CONVERT(INT,0)			AS 총지급회차
			, ISNULL(A.계약상태,'')			AS 상태
			, isnull(dbo.f_지급_규정정의_CJLIFE_메가부산(@로그인사원,A.보험사,b.보험사구분,A.계약일자,A.상품종류,c.채널,LEFT(@마감년월,6)),0) AS 지급율SEQ
			, CONVERT(FLOAT,0)			AS 지급율
    INTO	#지급율적용기초자료
    FROM	수수료계약업로드_수입 A (NOLOCK)
	inner join
			#보험사코드 b
	on		a.보험사 = b.보험사코드
	and		b.보험사구분 like @보험사구분+'%'
	inner join
			사원점포변경이력 c (nolock)
	on		a.수금사원 = c.사원코드
	and		@집계월 between 시작년월 and 종료년월
	WHERE A.적용월 = LEFT(@마감년월,6)
	and (CASE WHEN @보험사코드 = '' THEN '1' ELSE A.보험사     END)
	=	(CASE WHEN @보험사코드 = '' THEN '1' ELSE @보험사코드  END)
	
	AND (CASE WHEN @본부코드 = '' THEN '1' ELSE c.채널 END)
	  = (CASE WHEN @본부코드 = '' THEN '1' ELSE @본부코드  END)
	AND (CASE WHEN @지사코드 = '' THEN '1' ELSE c.본부 END)
	  = (CASE WHEN @지사코드 = '' THEN '1' ELSE @지사코드  END)     
	AND (CASE WHEN @지점코드 = '' THEN '1' ELSE c.지사 END)
	  = (CASE WHEN @지점코드 = '' THEN '1' ELSE @지점코드  END)
	AND (CASE WHEN @센터코드 = '' THEN '1' ELSE c.지점 END)
	  = (CASE WHEN @센터코드 = '' THEN '1' ELSE @센터코드  END)
	AND (CASE WHEN @팀코드 = ''   THEN '1' ELSE c.팀 END)
	  = (CASE WHEN @팀코드 = ''   THEN '1' ELSE @팀코드  END)

	-- 수정이 필요한 건들은 수입 건별 자료에 올리지않고 빼서 유지업로드에 올림.
	-- 사업단장코드 없이 사업단장 수수료에 입력함 해당 자료는 수입자료로 봐도 됨
	-- 성호섭이사 협의 사항
	insert into #지급율적용기초자료
	SELECT	  A.수금사원코드 as 수령사원코드
			, A.보험사코드 as 제휴사, A.증권번호
			, c.채널 as 본부코드, c.본부 as 지사코드, c.지사 as 지점코드, c.지점 as 센터코드, c.팀 as 팀코드
			, isnull((select 점포명 from 점포마스터 (nolock) where 점포코드 = c.채널),'') AS 본부명 
			, isnull((select 점포명 from 점포마스터 (nolock) where 점포코드 = c.본부),'') AS 지사명 
			, isnull((select 점포명 from 점포마스터 (nolock) where 점포코드 = c.지사),'') AS 지점명 
			, isnull((select 점포명 from 점포마스터 (nolock) where 점포코드 = c.지점),'') AS 센터명
			, isnull((select 점포명 from 점포마스터 (nolock) where 점포코드 = c.팀),'')   AS 팀명
			, ISNULL(b.보험사구분,'') AS 제휴사구분
			, ISNULL(A.사업단장수수료,0) AS 수입수수료
			, CONVERT(NUMERIC(18,0),0) AS 수입수수료_지급율적용
			
			-- 지급율
			, case when a.상품종류 in('일반','자동차') then 1 else ISNULL(지급회차,0) end	AS 납입회차 -- 일반 / 자동차 계약은 무조건 1회차로 정의 : 성호섭이사 협의사항
			, CONVERT(INT,0)			AS 총지급회차
			, ''			AS 상태
			, 0 AS 지급율SEQ
			, 100			AS 지급율
    FROM	수수료기유지지급액업로드 A (NOLOCK)
	inner join
			#보험사코드 b
	on		a.보험사코드 = b.보험사코드
	and		b.보험사구분 like @보험사구분+'%'
	inner join
			사원점포변경이력 c (nolock)
	on		a.수금사원코드 = c.사원코드
	and		@집계월 between 시작년월 and 종료년월
	WHERE A.마감월 = LEFT(@마감년월,6)
	and		isnull(a.사업단장코드,'') = ''
	and		isnull(a.사업단장수수료,0) <> 0
	and (CASE WHEN @보험사코드 = '' THEN '1' ELSE A.보험사코드     END)
	=	(CASE WHEN @보험사코드 = '' THEN '1' ELSE @보험사코드  END)
	AND (CASE WHEN @본부코드 = '' THEN '1' ELSE c.채널 END)
	  = (CASE WHEN @본부코드 = '' THEN '1' ELSE @본부코드  END)
	AND (CASE WHEN @지사코드 = '' THEN '1' ELSE c.본부 END)
	  = (CASE WHEN @지사코드 = '' THEN '1' ELSE @지사코드  END)     
	AND (CASE WHEN @지점코드 = '' THEN '1' ELSE c.지사 END)
	  = (CASE WHEN @지점코드 = '' THEN '1' ELSE @지점코드  END)
	AND (CASE WHEN @센터코드 = '' THEN '1' ELSE c.지점 END)
	  = (CASE WHEN @센터코드 = '' THEN '1' ELSE @센터코드  END)
	AND (CASE WHEN @팀코드 = ''   THEN '1' ELSE c.팀 END)
	  = (CASE WHEN @팀코드 = ''   THEN '1' ELSE @팀코드  END)


    --1-2.규정에 맞는 지급율 설정
	UPDATE	A
	SET		총지급회차 = B.총지급회차	        
	FROM	#지급율적용기초자료 A
	        INNER JOIN 지급_유지규정_사원 B (NOLOCK) ON A.지급율SEQ = B.SEQ
    WHERE   A.지급율SEQ <> 0

	--1-3. 본인계약 지급율
	--60회차 이상일 경우 : 60회차 지급율 적용
	update	a 
	set		지급율 = isnull(dbo.f_지급_규정정의_회차별_CJLIFE(지급율SEQ,납입회차,LEFT(@마감년월,6)),0)
	from	#지급율적용기초자료 as a
	WHERE   A.지급율SEQ <> 0

	--1-4.[FC] 환수일때 : 1회차 지급율로 환수
	--60회차 이상일 경우 : 60회차 지급율 적용
	update	a 
	set		지급율 = isnull(dbo.f_지급_규정정의_회차별_CJLIFE(지급율SEQ,1,LEFT(@마감년월,6)),0)
	from	#지급율적용기초자료 as a
	where	수입수수료 < 0
	and		납입회차 <= 총지급회차  -- 총지급회차 이내 회차에서 환수시 1회차 지급율로 환수 (※2017.12.26 로직 추가)
	and		A.지급율SEQ <> 0

	--1-5.[FC] 부활일때 : 1회차 지급율로 지급 (※2017.09.25 로직 추가)
	--60회차 이상일 경우 : 60회차 지급율 적용
	update	a 
	set		지급율 = isnull(dbo.f_지급_규정정의_회차별_CJLIFE(지급율SEQ,1,LEFT(@마감년월,6)),0)
	from	#지급율적용기초자료 as a
	where	수입수수료 > 0
	and		상태 = '부활'	
	and		납입회차 <= 총지급회차  -- 총지급회차 이내 회차에서 환수시 1회차 지급율로 환수 (※2017.12.26 로직 추가)
	and		A.지급율SEQ <> 0

	
	IF(@마감년월 >= '202107')
	BEGIN
		UPDATE	A
		SET		수입수수료_지급율적용 = ROUND(수입수수료 * (지급율/ 100.0),0,-1) 
		FROM	#지급율적용기초자료 A
		WHERE		A.지급율 <> 0
	END
	ELSE
	BEGIN
		UPDATE	A
		SET		수입수수료_지급율적용 = 수입수수료 * 지급율/ 100.0
		FROM	#지급율적용기초자료 A
		WHERE		A.지급율 <> 0
	END
 
  INSERT INTO #임시자료
         (사원코드, 본부코드, 지사코드, 지점코드, 센터코드, 팀코드, 본부명, 지사명, 지점명, 센터명, 팀명, 보험사코드, 
          생보수입수수료, 손보수입수수료, 전체수입수수료)
  SELECT A.수령사원코드, 
         A.본부코드, A.지사코드, A.지점코드, A.센터코드,  A.팀코드, 
		 ISNULL(MAX(A.본부명),''), ISNULL(MAX(A.지사명),''), ISNULL(MAX(A.지점명),''), ISNULL(MAX(A.센터명),''), ISNULL(MAX(A.팀명),''),
		 A.제휴사,

         SUM(CASE WHEN A.제휴사구분 = '생보' THEN 수입수수료_지급율적용 ELSE 0 END) AS 생보수입수수료,
  	     SUM(CASE WHEN A.제휴사구분 = '손보' THEN 수입수수료_지급율적용 ELSE 0 END) AS 손보수입수수료,
  	     SUM(수입수수료_지급율적용) AS 전체수입수수료

    FROM #지급율적용기초자료 A

	 --AND ISNULL(A.수령사원코드,'') LIKE @사원코드+'%'
   GROUP BY A.수령사원코드, A.본부코드, A.지사코드, A.지점코드, A.센터코드, A.팀코드, A.제휴사
  ---------------------------------------------------------------------------------------------------//끝

  --2.예외처리 저장
  --사원마스터V를 기준으로 조회하는 이유 : 화면에서는 조직도가 현재기준 조직도이므로 과거시점 조직(Pay_증권번호별수수료 테이블에서 조직코드)을 참조하면... 조직변경시 조회 할 수 없음.
  --Pay_수수료_예외처리2V : 사원마스터V 의 조직(현재조직) 참조
  ---------------------------------------------------------------------------------------------------//시작     
  --1.(예외처리리구분 = '수입')만 예외처리 자료 임시저장
  SELECT *, 
	     (SELECT TOP 1 LTRIM(RTRIM(STR_RELATION4))
	        FROM SY_HRCODE (NOLOCK)
	       WHERE CL_CODE = 'IS320'  --예외처리구분('00020')
		     AND CD_CODE <> '*'
	         AND LTRIM(RTRIM(NM_CODE)) = LTRIM(RTRIM(A.지급_공제항목))
	  	     AND LTRIM(RTRIM(STR_RELATION3)) = (CASE WHEN A.과표여부 = 'Y' THEN '과표' ELSE '비과표' END)) AS 구분
    INTO #임시_예외처리
    FROM Pay_수수료_예외처리2V AS A
   WHERE A.업적년월 = LEFT(@마감년월,6)
	 AND (CASE WHEN @본부코드 = '' THEN '1' ELSE A.본부코드 END)
	   = (CASE WHEN @본부코드 = '' THEN '1' ELSE @본부코드  END)
	 AND (CASE WHEN @지사코드 = '' THEN '1' ELSE A.지사코드 END)
	   = (CASE WHEN @지사코드 = '' THEN '1' ELSE @지사코드  END)     
	 AND (CASE WHEN @지점코드 = '' THEN '1' ELSE A.지점코드 END)
	   = (CASE WHEN @지점코드 = '' THEN '1' ELSE @지점코드  END)

	 AND (CASE WHEN @센터코드 = '' THEN '1' ELSE A.센터코드 END)
	   = (CASE WHEN @센터코드 = '' THEN '1' ELSE @센터코드  END)
	 AND (CASE WHEN @팀코드 = ''   THEN '1' ELSE A.팀코드 END)
	   = (CASE WHEN @팀코드 = ''   THEN '1' ELSE @팀코드  END)

	 AND A.지급_공제항목 IN ('수수료-지급','수수료-환수','수수료-임차환수','수수료-임차지급')
     AND (CASE WHEN @보험사구분 = '' THEN '1' ELSE A.보험사구분 END)
       = (CASE WHEN @보험사구분 = '' THEN '1' ELSE @보험사구분  END)
     AND (CASE WHEN @보험사코드 = '' THEN '1' ELSE A.보험사코드 END)
       = (CASE WHEN @보험사코드 = '' THEN '1' ELSE @보험사코드  END)
	        
	 
  --2.(예외처리리구분 = '수입') : 시책 -> 수입예외_시책, 임차 -> 수입예외_임차, 기타 -> 수입예외_기타
  --  (예외처리리구분 = '지급') : 지급예외처리 계 : 지급_공제항목 (수수료-지급,수수료-환수,수수료-임차환수) 해당 항목만 반영함.
  INSERT INTO #임시자료
         (사원코드, 본부코드, 지사코드, 지점코드, 센터코드, 팀코드, 본부명, 지사명, 지점명, 센터명, 팀명, 보험사코드, 
          수입예외_임차, 수입예외_기타, 수입예외_계, 지급예외_계)
  SELECT 수금사원, 
         본부코드, 지사코드, 지점코드, 센터코드, 팀코드,
		 ISNULL(MAX(본부명),''), ISNULL(MAX(지사명),''), ISNULL(MAX(지점명),''), ISNULL(MAX(센터명),''), ISNULL(MAX(팀명),''),
         보험사코드,

		 SUM(CASE WHEN 예외처리구분 = '수입' AND 지급_공제항목 IN ('수수료-임차환수','수수료-임차지급')  THEN ISNULL(지급액,0) - ISNULL(공제액,0) ELSE 0 END) AS 수입예외_임차,
         SUM(CASE WHEN 예외처리구분 = '수입' AND 지급_공제항목 IN ('수수료-지급','수수료-환수')          THEN ISNULL(지급액,0) - ISNULL(공제액,0) ELSE 0 END) AS 수입예외_기타,
		 SUM(CASE WHEN 예외처리구분 = '수입'                                                             THEN ISNULL(지급액,0) - ISNULL(공제액,0) ELSE 0 END) AS 수입예외_계,
		 SUM(CASE WHEN 예외처리구분 = '지급' AND 지급_공제항목 IN ('수수료-지급','수수료-환수','수수료-임차환수','수수료-임차지급')  THEN ISNULL(지급액,0) - ISNULL(공제액,0) ELSE 0 END) AS 지급예외_계
    FROM #임시_예외처리
   GROUP BY 수금사원, 본부코드, 지사코드, 지점코드, 센터코드, 팀코드, 보험사코드

  DROP TABLE #임시_예외처리;
  ---------------------------------------------------------------------------------------------------//끝
  
  --3.지급수수료(지급/예외처리) 저장
  --사원마스터V를 기준으로 조회하는 이유 : 화면에서는 조직도가 현재기준 조직도이므로 과거시점 조직(Pay_증권번호별수수료 테이블에서 조직코드)을 참조하면... 조직변경시 조회 할 수 없음.
  ---------------------------------------------------------------------------------------------------//시작       
  INSERT INTO #임시자료(사원코드, 본부코드, 지사코드, 지점코드, 센터코드, 팀코드, 본부명, 지사명, 지점명, 센터명, 팀명, 보험사코드, 전체지급수수료)
  SELECT A.사원코드, 
         A.본부코드, A.지사코드, A.지점코드, A.센터코드, A.팀코드, 
		 ISNULL(MAX(본부명),''), ISNULL(MAX(지사명),''), ISNULL(MAX(지점명),''), ISNULL(MAX(센터명),''), ISNULL(MAX(팀명),''),
		 A.제휴사,
         SUM(CASE WHEN A.수수료구분 NOT IN ('시책','예외처리') THEN ISNULL(A.지급액,0) ELSE 0 END) AS 전체지급수수료
    FROM 수수료상세_사원V A (NOLOCK)
   WHERE A.업적년월 = LEFT(@마감년월,6)
     AND (CASE WHEN @보험사구분 = '' THEN '1' ELSE A.보험사구분 END)
       = (CASE WHEN @보험사구분 = '' THEN '1' ELSE @보험사구분  END)
     AND (CASE WHEN @보험사코드 = '' THEN '1' ELSE A.제휴사     END)
       = (CASE WHEN @보험사코드 = '' THEN '1' ELSE @보험사코드  END)
	 AND (CASE WHEN @본부코드 = '' THEN '1' ELSE A.본부코드 END)
	   = (CASE WHEN @본부코드 = '' THEN '1' ELSE @본부코드  END)
	 AND (CASE WHEN @지사코드 = '' THEN '1' ELSE A.지사코드 END)
	   = (CASE WHEN @지사코드 = '' THEN '1' ELSE @지사코드  END)     
	 AND (CASE WHEN @지점코드 = '' THEN '1' ELSE A.지점코드 END)
	   = (CASE WHEN @지점코드 = '' THEN '1' ELSE @지점코드  END)

	 AND (CASE WHEN @센터코드 = '' THEN '1' ELSE A.센터코드 END)
	   = (CASE WHEN @센터코드 = '' THEN '1' ELSE @센터코드  END)

	 AND (CASE WHEN @팀코드 = ''   THEN '1' ELSE A.팀코드 END)
	   = (CASE WHEN @팀코드 = ''   THEN '1' ELSE @팀코드  END)

	 AND A.수수료구분 NOT IN ('시책','예외처리')
   GROUP BY A.사원코드, A.본부코드, A.지사코드, A.지점코드, A.센터코드, A.팀코드, A.제휴사
  ---------------------------------------------------------------------------------------------------//끝
    
  --4.사원마스터v 조직으로 update
  UPDATE A
     SET 
	     사원명 = B.사원명,
	     직책   = B.직책,           --B.직책명,
		 재직구분 = B.재직구분명    --b.재직구분
		 --본부코드 = b.본부코드,
		 --본부명   = b.본부명,
		 --지사코드 = b.지사코드,
		 --지사명   = b.지사명,
		 --지점코드 = b.지점코드,
		 --지점명   = b.지점명,
		 --팀코드   = b.팀코드,
		 --팀명     = b.팀명
	FROM #임시자료 A 
	     INNER JOIN 사원마스터V B (NOLOCK) ON A.사원코드 = B.사원코드 
   WHERE ISNULL(A.사원코드,'') <> ''

    
  --5.사원자료 저장(상위 = 5 : 팀코드)
  INSERT INTO #트리
        (자신, 코드, 상위, 명칭, 본부코드, 지사코드, 지점코드, 센터코드, 팀코드, 
		 본부명, 지사명, 지점명, 센터명, 팀명, 보험사코드, 사원코드, 사원명, 직책, 재직구분,
		 생보수입수수료, 손보수입수수료, 전체수입수수료,
		 수입예외_임차, 수입예외_시책, 수입예외_기타, 수입예외_계, 수입계,
         전체지급수수료, 지급예외_계, 지급계, 대차금액) 
  SELECT 99       AS 자신,   --고정
         (CASE WHEN 사원코드='' THEN 본부코드 ELSE 사원코드 END) AS 코드, 
		 5        AS 상위,   --고정 
		 (CASE WHEN 사원코드='' THEN  MAX(본부명) ELSE MAX(사원명) END) AS 명칭, 
         본부코드,    지사코드,    지점코드,    센터코드, 팀코드, 
		 MAX(본부명), MAX(지사명), MAX(지점명), MAX(센터명), MAX(팀명), 
		 보험사코드,
		 (CASE WHEN 사원코드='' THEN 본부코드 ELSE 사원코드 END) AS 사원코드, 
		 (CASE WHEN 사원코드='' THEN  MAX(본부명) ELSE MAX(사원명) END) AS 사원명, MAX(직책), MAX(재직구분),
	     SUM(생보수입수수료), SUM(손보수입수수료), SUM(전체수입수수료),
		 SUM(수입예외_임차),  SUM(수입예외_시책),  SUM(수입예외_기타), SUM(수입예외_계),
		 SUM(전체수입수수료 + 수입예외_계) AS 수입계,
         SUM(전체지급수수료), SUM(지급예외_계), 
		 SUM(전체지급수수료 + 지급예외_계) AS 지급계,
		 SUM(전체수입수수료 + 수입예외_계 - 전체지급수수료 - 지급예외_계) AS 대차금액 -- 20171020 공식수정
   FROM #임시자료
  GROUP BY 사원코드, 본부코드, 지사코드, 지점코드, 센터코드, 팀코드, 보험사코드
  
  DROP TABLE #임시자료;
/**************************************************************************************************************
                                 0.기본조회. (끝)
***************************************************************************************************************/ 
  
/***********************************************************************************************
               1.선택한 보험사구분(생보,손보)에 따른 원수사별 수수료 합계 계산 (시작)
*************************************************************************************************/
-- 공통으로 사용하는 이름 설정 (※명치 변경하지 말것.. -> 화면 그리드에서 바인딩되어 있으므로... 되도록이면 수정하지 말것)
select @RuleName01 = '_수입계';
select @RuleName02 = '_지급계';

--0.생보/손보사 조회
insert #보험사_임시(보험사코드, 보험사명, 보험사구분, 칼럼01, 칼럼02, 칼럼11, 칼럼12, 칼럼21, 칼럼22, 정렬순서)
select CD_CODE AS 보험사코드 
       ,LTRIM(RTRIM(NM_CODE)) AS 보험사명
       ,(CASE WHEN LEFT(CD_CODE,4) = 'ISR1' THEN '생보' ELSE '손보' END) AS 보험사구분
--     '---------1---------2---------3---------4---------5---------6---------7---------8---------9---------10 
       ,'sum(case when CD_CODE = '''+CD_CODE+''' then 수입계  else 0 end) ' + LTRIM(RTRIM(NM_CODE)) + @RuleName01   --칼럼01
       ,'sum(case when CD_CODE = '''+CD_CODE+''' then 지급계  else 0 end) ' + LTRIM(RTRIM(NM_CODE)) + @RuleName02   --칼럼02
	   
       ,LTRIM(RTRIM(NM_CODE))+@RuleName01   --칼럼11
       ,LTRIM(RTRIM(NM_CODE))+@RuleName02   --칼럼12

       ,'sum('+LTRIM(RTRIM(NM_CODE))+@RuleName01+')'  --칼럼11
       ,'sum('+LTRIM(RTRIM(NM_CODE))+@RuleName02+')'  --칼럼12
	   ,NO_SORT AS 정렬순서
  FROM SY_HRCODE (NOLOCK) 
 WHERE YN_USE = 'T' AND CL_CODE = 'IS01' AND CD_CODE <> '*'
 ORDER BY NO_SORT  --※순번 중요함(순번 틀어지면... 보험사명칭에 금액 상이하게 매칭됨)

--1.생보 선택시 -> 손보 삭제, 손보 선택시 -> 생보삭제
if @보험사구분 NOT IN ('전체','') begin
    delete from #보험사_임시 where 보험사구분 <> @보험사구분

	if @보험사코드 NOT IN ('전체','') begin
	    delete from #보험사_임시 where 보험사코드 <> @보험사코드
	end
end

--CD_CODE -> 보험사코드 로 명칭 변경
UPDATE A
  SET A.칼럼01 = REPLACE(칼럼01,'CD_CODE','보험사코드')
     ,A.칼럼02 = REPLACE(칼럼02,'CD_CODE','보험사코드')
  FROM #보험사_임시 A
/***********************************************************************************************
               1.선택한 보험사구분(생보,손보)에 따른 원수사별 수수료 합계 계산 (시작)
*************************************************************************************************/

/***********************************************************************************************
                          2.자료 집계 (시작)
*************************************************************************************************/
   -- 변수 Clear
   select @StrSQL_00001 = ''
   select @StrSQL_00002 = ''
   select @StrSQL_00003 = ''
   select @StrSQL_00004 = ''
   select @StrSQL_00005 = ''
   select @StrSQL_00006 = ''
   select @StrSQL_00007 = ''
   select @StrSQL_00008 = ''
   select @StrSQL_00009 = ''
   select @StrSQL_00010 = ''
   select @StrSQL_00011 = ''
   select @StrSQL_00012 = ''
   select @StrSQL_00013 = ''
   select @StrSQL_00014 = ''

   select @생보집계_칼럼01 = '0'
   select @생보집계_칼럼02 = '0'
   select @손보집계_칼럼01 = '0'
   select @손보집계_칼럼02 = '0'   

   /***********************************************************************************************
                       2-1.원수사별 자료 집계 (시작)
   *************************************************************************************************/
     select @StrSQL_10000 = ' insert #최종결과 '
     select @StrSQL_10000 = @StrSQL_10000 +' select 자신, 코드, 상위, MAX(명칭) AS 명칭, 사원코드, 본부코드, MAX(본부명) AS 본부명, 지사코드, MAX(지사명) AS 지사명,   '
	 select @StrSQL_10000 = @StrSQL_10000 +'        지점코드, MAX(지점명) AS 지점명, 센터코드, MAX(센터명) AS 센터명, 팀코드, MAX(팀명) AS 팀명   '
     -----------------------------------------------------------// Fetch START

   
    declare insure_cursor CURSOR FOR
	select	보험사코드
			, REPLACE(보험사명, '(구)', '구_') AS 보험사명
			, 보험사구분
			, REPLACE(칼럼01, '(구)', '구_') AS 칼럼01
			, REPLACE(칼럼02, '(구)', '구_') AS 칼럼02
			, REPLACE(칼럼11, '(구)', '구_') AS 칼럼11
			, REPLACE(칼럼12, '(구)', '구_') AS 칼럼12
			, REPLACE(칼럼21, '(구)', '구_') AS 칼럼21
			, REPLACE(칼럼22, '(구)', '구_') AS 칼럼22
	from	#보험사_임시
	order by 정렬순서   --※순번 중요함(순번 틀어지면... 보험사명칭에 금액 상이하게 매칭됨)
     
     OPEN insure_cursor
     FETCH NEXT FROM insure_cursor INTO @InsureCode, @InsureName, @InsureGbn, @Col01, @Col02, @Col11, @Col12, @Col21, @Col22
     
     WHILE @@FETCH_STATUS = 0
     BEGIN

	     --원수사별 집계 칼럼
		 --※순번 중요함(순번 틀어지면... 보험사명칭에 금액 상이하게 매칭됨)
		 ----------------------------------------------------------------------------//시작
		 --1.생보 시작
		 if @InsureCode = 'ISR101'  begin  --00007	교보생명
		    select @StrSQL_00001= ', '+@Col01+ ', '+@Col02			
			select @SumSQL_00001 = ', '+@Col21+ ', '+@Col22
         end
		 if @InsureCode = 'ISR103'  begin  --00004	동양생명
		    select @StrSQL_00002 = ', '+@Col01+ ', '+@Col02			
			select @SumSQL_00002 = ', '+@Col21+ ', '+@Col22
         end
		 if @InsureCode = 'ISR114'  begin  --00013	라이나생명
		    select @StrSQL_00003 = ', '+@Col01+ ', '+@Col02
			select @SumSQL_00003 = ', '+@Col21+ ', '+@Col22
         end
		 if @InsureCode = 'ISR112'  begin  --00009	메트라이프
		    select @StrSQL_00004 = ', '+@Col01+ ', '+@Col02			
			select @SumSQL_00004 = ', '+@Col21+ ', '+@Col22
         end
	     if @InsureCode = 'ISR106'  begin  --00002	미래에셋생명
		    select @StrSQL_00005 = ', '+@Col01+ ', '+@Col02			
			select @SumSQL_00005 = ', '+@Col21+ ', '+@Col22
         end
		 if @InsureCode = 'ISR108'  begin  --00006	삼성생명
		    select @StrSQL_00006 = ', '+@Col01+ ', '+@Col02			
			select @SumSQL_00006 = ', '+@Col21+ ', '+@Col22
         end
	     if @InsureCode = 'ISR111'  begin  --00005	신한생명
		    select @StrSQL_00007 = ', '+@Col01+ ', '+@Col02			
			select @SumSQL_00007 = ', '+@Col21+ ', '+@Col22
         end
		 if @InsureCode = 'ISR118'  begin  --00032	ING생명
		    select @StrSQL_00008 = ', '+@Col01+ ', '+@Col02
			select @SumSQL_00008 = ', '+@Col21+ ', '+@Col22
         end
		 if @InsureCode = 'ISR120'  begin  --00036	처브라이프생명(구.에이스생명)
		    select @StrSQL_00009 = ', '+@Col01+ ', '+@Col02
			select @SumSQL_00009 = ', '+@Col21+ ', '+@Col22
         end
		 if @InsureCode = 'ISR124'  begin  --00041 카디프생명
		    select @StrSQL_00010 = ', '+@Col01+ ', '+@Col02
			select @SumSQL_00010 = ', '+@Col21+ ', '+@Col22
         end
		 if @InsureCode = 'ISR121'  begin  --00035	푸르덴셜생명
		    select @StrSQL_00011 = ', '+@Col01+ ', '+@Col02
			select @SumSQL_00011 = ', '+@Col21+ ', '+@Col22
         end

		 if @InsureCode = 'ISR117'  begin  --00016	현대라이프
		    select @StrSQL_00013 = ', '+@Col01+ ', '+@Col02
			select @SumSQL_00013 = ', '+@Col21+ ', '+@Col22
         end

	     if @InsureCode = 'ISR107'  begin  --00001	한화생명
		    select @StrSQL_00012 = ', '+@Col01+ ', '+@Col02  --sum 칼럼용 : sum(case when 제휴사 = 'ISR107' then 수입계 else 0 end) 한화생명_수입계			
			select @SumSQL_00012 = ', '+@Col21+ ', '+@Col22  --sum 칼럼용 : sum(한화생명_수입계)
         end

		 if @InsureCode = 'ISR125'  begin  --00034	휴먼라이프
		    select @StrSQL_00014 = ', '+@Col01+ ', '+@Col02
			select @SumSQL_00014 = ', '+@Col21+ ', '+@Col22
         end
		 if @InsureCode = 'ISR104'  begin  --00012	흥국생명
		    select @StrSQL_00015 = ', '+@Col01+ ', '+@Col02
			select @SumSQL_00015 = ', '+@Col21+ ', '+@Col22
         end
	     if @InsureCode = 'ISR110'  begin  --00014	ABL생명
		    select @StrSQL_00016 = ', '+@Col01+ ', '+@Col02
			select @SumSQL_00016 = ', '+@Col21+ ', '+@Col22
         end
		 if @InsureCode = 'ISR109'  begin  --00010	AIA생명
		    select @StrSQL_00017 = ', '+@Col01+ ', '+@Col02			
			select @SumSQL_00017 = ', '+@Col21+ ', '+@Col22
         end
	     if @InsureCode = 'ISR102'  begin  --00003	DB생명
		    select @StrSQL_00018 = ', '+@Col01+ ', '+@Col02
		    select @SumSQL_00018 = ', '+@Col21+ ', '+@Col22
         end

		 if @InsureCode = 'ISR113'  begin  --00027	DGB생명
		    select @StrSQL_00019 = ', '+@Col01+ ', '+@Col02
			select @SumSQL_00019 = ', '+@Col21+ ', '+@Col22
         end
		 if @InsureCode = 'ISR119'  begin  --00031	KB생명
		    select @StrSQL_00020 = ', '+@Col01+ ', '+@Col02
			select @SumSQL_00020 = ', '+@Col21+ ', '+@Col22
         end
		 if @InsureCode = 'ISR122'  begin  --00030	IBK연금
		    select @StrSQL_00021 = ', '+@Col01+ ', '+@Col02			
			select @SumSQL_00021 = ', '+@Col21+ ', '+@Col22
         end		 
	     if @InsureCode = 'ISR105'  begin  --00008	KDB생명
		    select @StrSQL_00022 = ', '+@Col01+ ', '+@Col02			
			select @SumSQL_00022 = ', '+@Col21+ ', '+@Col22
         end
		 if @InsureCode = 'ISR116'  begin  --00015	NH생명
		    select @StrSQL_00023 = ', '+@Col01+ ', '+@Col02
			select @SumSQL_00023 = ', '+@Col21+ ', '+@Col22
         end
	     if @InsureCode = 'ISR115'  begin  --00011	PCA생명
		    select @StrSQL_00024 = ', '+@Col01+ ', '+@Col02
			select @SumSQL_00024 = ', '+@Col21+ ', '+@Col22
         end
		 /*
		 if @InsureCode = '00028'  begin  --00028	제일생명
		    select @StrSQL_00025 = ', '+@Col01+ ', '+@Col02			
			select @SumSQL_00025 = ', '+@Col21+ ', '+@Col22
         end
		 */
		 if @InsureCode = 'ISR126'  begin  --00028	제일생명
		    select @StrSQL_ISR126 = ', '+@Col01+ ', '+@Col02			
			select @SumSQL_ISR126 = ', '+@Col21+ ', '+@Col22
         end

	 
		 --2.손보 시작
		 if @InsureCode = 'ISR212'  begin  --00033	농협손보
		    select @StrSQL_00031 = ', '+@Col01+ ', '+@Col02
			select @SumSQL_00031 = ', '+@Col21+ ', '+@Col22
         end
		 if @InsureCode = 'ISR209'  begin  --00025	롯데손보
		    select @StrSQL_00032 = ', '+@Col01+ ', '+@Col02
			select @SumSQL_00032 = ', '+@Col21+ ', '+@Col22
         end
		 if @InsureCode = 'ISR205'  begin  --00017	메리츠화재
		    select @StrSQL_00033 = ', '+@Col01+ ', '+@Col02
			select @SumSQL_00033 = ', '+@Col21+ ', '+@Col22
         end
		 if @InsureCode = 'ISR210'  begin  --00021	삼성화재
		    select @StrSQL_00034 = ', '+@Col01+ ', '+@Col02
			select @SumSQL_00034 = ', '+@Col21+ ', '+@Col22
         end
		 if @InsureCode = 'ISR213'  begin  --00040 처브손보(구.에이스손보)
		    select @StrSQL_00035 = ', '+@Col01+ ', '+@Col02
			select @SumSQL_00035 = ', '+@Col21+ ', '+@Col22
         end

		 if @InsureCode = 'ISR211'  begin  -- 하나손보
		    select @StrSQL_ISR211 = ', '+@Col01+ ', '+@Col02
			select @SumSQL_ISR211 = ', '+@Col21+ ', '+@Col22
         end

		 if @InsureCode = 'ISR206'  begin  --00020	한화손보
		    select @StrSQL_00036 = ', '+@Col01+ ', '+@Col02
			select @SumSQL_00036 = ', '+@Col21+ ', '+@Col22
         end
		 if @InsureCode = 'ISR207'  begin  --00018	현대해상
		    select @StrSQL_00037 = ', '+@Col01+ ', '+@Col02
			select @SumSQL_00037 = ', '+@Col21+ ', '+@Col22
         end
		 if @InsureCode = 'ISR208'  begin  --00023	흥국화재
		    select @StrSQL_00038 = ', '+@Col01+ ', '+@Col02
			select @SumSQL_00038 = ', '+@Col21+ ', '+@Col22
         end
		 if @InsureCode = 'ISR204'  begin  --00026	AIG손보
		    select @StrSQL_00039 = ', '+@Col01+ ', '+@Col02
			select @SumSQL_00039 = ', '+@Col21+ ', '+@Col22
         end
		 if @InsureCode = 'ISR202'  begin  --00022	DB손보
		    select @StrSQL_00040 = ', '+@Col01+ ', '+@Col02
			select @SumSQL_00040 = ', '+@Col21+ ', '+@Col22
         end
		 if @InsureCode = 'ISR201'  begin  --00019	KB손보
		    select @StrSQL_00041 = ', '+@Col01+ ', '+@Col02
			select @SumSQL_00041 = ', '+@Col21+ ', '+@Col22
         end
		 if @InsureCode = 'ISR203'  begin  --00024	MG손보
		    select @StrSQL_00042 = ', '+@Col01+ ', '+@Col02
			select @SumSQL_00042 = ', '+@Col21+ ', '+@Col22
         end

		 /*
		 if @InsureCode = '00029'  begin  --00029	그린화재
		    select @StrSQL_00043 = ', '+@Col01+ ', '+@Col02
			select @SumSQL_00043 = ', '+@Col21+ ', '+@Col22
         end
		 */		  
		 ----------------------------------------------------------------------------//끝

		 --생보/손보 실적 집계용
		 --------------------------------------------------------------------//시작
		 if @InsureGbn = '생보' begin
		     select @생보집계_칼럼01 = @생보집계_칼럼01 + '+ isnull('+@Col11 +',0)'			 
		     select @생보집계_칼럼02 = @생보집계_칼럼02 + '+ isnull('+@Col12 +',0)'			 
		 end
		 else if @InsureGbn = '손보' begin
		     select @손보집계_칼럼01 = @손보집계_칼럼01 + '+ isnull('+@Col11 +',0)'			 
		     select @손보집계_칼럼02 = @손보집계_칼럼02 + '+ isnull('+@Col12 +',0)'
		 end
		 --------------------------------------------------------------------//끝

		 /*************************************************************************
		            해당 로직은 아래에서 구현함.(시작)
         --사용하지 않음.
		 *************************************************************************/
		 /*
		 --제일 처음 한번만 생손보실적 합계 칼럼 생성
		 if @CHK_InsureGbn = '' begin
		     -- #최종결과 테이블
		     select @StrSQL_80001 =  ' alter table #최종결과 ADD '+ '생손보실적'+@RuleName01 +' numeric(18,0) default 0'
		     select @StrSQL_80002 =  ' alter table #최종결과 ADD '+ '생손보실적'+@RuleName02 +' numeric(18,0) default 0'
		     
		     exec(@StrSQL_80001 + @StrSQL_80002)

			 select @CHK_InsureGbn = '1'
		 end

		 --보험사구분 (생보,손보)
		 if @CHK_InsureGbn <> @InsureGbn begin
		     -- #최종결과 테이블 생보/손보 집계칼럼 추가 (예. 칼럼명 : 생보_건수, 생보_보험료,..  손보_건수, 손보_보험료,..)
		     select @StrSQL_80001 =  ' alter table #최종결과 ADD '+ @InsureGbn+@RuleName01 +' numeric(18,0) default 0'
		     select @StrSQL_80002 =  ' alter table #최종결과 ADD '+ @InsureGbn+@RuleName02 +' numeric(18,0) default 0'
		     
			  exec(@StrSQL_80001 + @StrSQL_80002)

		     select @CHK_InsureGbn = @InsureGbn
		 end
		 */
		 /*************************************************************************
		            해당 로직은 아래에서 구현함.(끝)
		 *************************************************************************/

		 --결과 테이블(#최종결과 ) 칼럼 추가용
		 -------------------------------------------------------------------------------------//START
		 -- #최종결과 칼럼 추가
		 select @StrSQL_80001 =  ' alter table #최종결과 ADD '+ @Col11 +' numeric(18,0) default 0 '
		 select @StrSQL_80002 =  ' alter table #최종결과 ADD '+ @Col12 +' numeric(18,0) default 0 '

		-- print(@StrSQL_80001 + @StrSQL_80002)
		 exec(@StrSQL_80001 + @StrSQL_80002)
		 -------------------------------------------------------------------------------------//END



         FETCH NEXT FROM insure_cursor INTO @InsureCode, @InsureName, @InsureGbn, @Col01, @Col02,@Col11, @Col12, @Col21, @Col22
     END
     
     CLOSE insure_cursor
     DEALLOCATE insure_cursor
     -----------------------------------------------------------// Fetch END
	 


	 select @StrSQL_90000 =               + '  FROM #트리        '
	 select @StrSQL_90000 = @StrSQL_90000 + ' GROUP BY 자신, 코드, 상위, 사원코드, 본부코드, 지사코드, 지점코드, 센터코드, 팀코드  '


	 exec( @StrSQL_10000+

	       @StrSQL_00001+@StrSQL_00002+@StrSQL_00003+@StrSQL_00004+@StrSQL_00005+@StrSQL_00006+@StrSQL_00007+@StrSQL_00008+@StrSQL_00009+@StrSQL_00010+
		   @StrSQL_00011+@StrSQL_00013+@StrSQL_00012+@StrSQL_00014+@StrSQL_00015+@StrSQL_00016+@StrSQL_00017+@StrSQL_00018+@StrSQL_00019+@StrSQL_00020+
		   @StrSQL_00021+@StrSQL_00022+@StrSQL_00023+@StrSQL_00024+@StrSQL_00025+@StrSQL_ISR126+

		   @StrSQL_00031+@StrSQL_00032+@StrSQL_00033+@StrSQL_00034+@StrSQL_00035+@StrSQL_ISR211+@StrSQL_00036+@StrSQL_00037+@StrSQL_00038+@StrSQL_00039+@StrSQL_00040+
		   @StrSQL_00041+@StrSQL_00042+@StrSQL_00043+

	       @StrSQL_90000);

	
		        
   CREATE NONCLUSTERED INDEX IX_AA ON  #최종결과 (사원코드 ASC);
   /***********************************************************************************************
                       2-1.원수사별 자료 집계 (끝)
   *************************************************************************************************/
/***********************************************************************************************
                          2.자료 집계 (끝)
*************************************************************************************************/

/**************************************************************************************************************
                                 3.조직 합계 구하기. (시작)
 **************************************************************************************************************/

   /***********************************************************************************************
                       3-0.회사전체 자료 집계 (시작)
   *************************************************************************************************/
     select @StrSQL_10000 = ' insert #최종결과 '
     select @StrSQL_10000 = @StrSQL_10000 +' select 0 AS 자신, ''0'' AS 코드, 0 AS 상위, ''전체합계'' AS 명칭, '''' AS 사원코드, '
	 select @StrSQL_10000 = @StrSQL_10000 +'        '''' AS 본부코드, ''전체합계'' AS 본부명, '''' AS 지사코드, '''' AS 지사명, '''' AS 지점코드, '''' AS 지점명, '''' AS 센터코드, '''' AS 센터명, '''' AS 팀코드, '''' AS 팀명 '

	 select @StrSQL_90000 =                 '  FROM #최종결과  '
	 select @StrSQL_90000 = @StrSQL_90000 + ' WHERE ISNULL(사원코드,'''') <> '''' '		 
	 	 
	 EXEC( @StrSQL_10000+

	       @SumSQL_00001+@SumSQL_00002+@SumSQL_00003+@SumSQL_00004+@SumSQL_00005+@SumSQL_00006+@SumSQL_00007+@SumSQL_00008+@SumSQL_00009+@SumSQL_00010+
		   @SumSQL_00011+@SumSQL_00013+@SumSQL_00012+@SumSQL_00014+@SumSQL_00015+@SumSQL_00016+@SumSQL_00017+@SumSQL_00018+@SumSQL_00019+@SumSQL_00020+
		   @SumSQL_00021+@SumSQL_00022+@SumSQL_00023+@SumSQL_00024+@SumSQL_00025+@SumSQL_ISR126+

		   @SumSQL_00031+@SumSQL_00032+@SumSQL_00033+@SumSQL_00034+@SumSQL_00035+@SumSQL_00036+@SumSQL_ISR211+@SumSQL_00037+@SumSQL_00038+@SumSQL_00039+@SumSQL_00040+
		   @SumSQL_00041+@SumSQL_00042+@SumSQL_00043+

	       @StrSQL_90000);
   /***********************************************************************************************
                       3-0.회사전체 자료 집계 (끝)
   *************************************************************************************************/
   
   /***********************************************************************************************
                       3-1.본부별 자료 집계 (시작)
   *************************************************************************************************/
     select @StrSQL_10000 = ' insert #최종결과 '
     select @StrSQL_10000 = @StrSQL_10000 +' select 1 AS 자신, ''1''+본부코드 AS 코드, 0 AS 상위, MAX(본부명) AS 명칭, '''' AS 사원코드, '
	 select @StrSQL_10000 = @StrSQL_10000 +'        본부코드, MAX(본부명) AS 본부명, '''' AS 지사코드, '''' AS 지사명, '''' AS 지점코드, '''' AS 지점명, '''' AS 센터코드, '''' AS 센터명, '''' AS 팀코드, '''' AS 팀명 '

	 select @StrSQL_90000 =                 '  FROM #최종결과  '
	 select @StrSQL_90000 = @StrSQL_90000 + ' WHERE ISNULL(사원코드,'''') <> '''' '
	 select @StrSQL_90000 = @StrSQL_90000 + '   AND ISNULL(본부코드,'''') <> '''' '	 
	 select @StrSQL_90000 = @StrSQL_90000 + ' GROUP BY 본부코드 '
	 	 
	 EXEC( @StrSQL_10000+

	       @SumSQL_00001+@SumSQL_00002+@SumSQL_00003+@SumSQL_00004+@SumSQL_00005+@SumSQL_00006+@SumSQL_00007+@SumSQL_00008+@SumSQL_00009+@SumSQL_00010+
		   @SumSQL_00011+@SumSQL_00013+@SumSQL_00012+@SumSQL_00014+@SumSQL_00015+@SumSQL_00016+@SumSQL_00017+@SumSQL_00018+@SumSQL_00019+@SumSQL_00020+
		   @SumSQL_00021+@SumSQL_00022+@SumSQL_00023+@SumSQL_00024+@SumSQL_00025+@SumSQL_ISR126+

		   @SumSQL_00031+@SumSQL_00032+@SumSQL_00033+@SumSQL_00034+@SumSQL_00035+@SumSQL_00036+@SumSQL_ISR211+@SumSQL_00037+@SumSQL_00038+@SumSQL_00039+@SumSQL_00040+
		   @SumSQL_00041+@SumSQL_00042+@SumSQL_00043+

	       @StrSQL_90000);
   /***********************************************************************************************
                       3-1.본부별 자료 집계 (끝)
   *************************************************************************************************/

   /***********************************************************************************************
                       3-2.지사별 자료 집계 (시작)
   *************************************************************************************************/
     select @StrSQL_10000 = ' insert #최종결과 '
     select @StrSQL_10000 = @StrSQL_10000 +' select 2 AS 자신, ''2''+지사코드 AS 코드, 1 AS 상위, MAX(지사명) AS 명칭, '''' AS 사원코드, '
	 select @StrSQL_10000 = @StrSQL_10000 +'        본부코드, MAX(본부명) AS 본부명, 지사코드, MAX(지사명) AS 지사명, '''' AS 지점코드, '''' AS 지점명, '''' AS 센터코드, '''' AS 센터명, '''' AS 팀코드, '''' AS 팀명 '

	 select @StrSQL_90000 =                 '  FROM #최종결과  '
	 select @StrSQL_90000 = @StrSQL_90000 + ' WHERE ISNULL(사원코드,'''') <> '''' '
	 select @StrSQL_90000 = @StrSQL_90000 + '   AND ISNULL(본부코드,'''') <> '''' '
	 select @StrSQL_90000 = @StrSQL_90000 + '   AND ISNULL(지사코드,'''') <> '''' '	 
	 select @StrSQL_90000 = @StrSQL_90000 + ' GROUP BY 본부코드, 지사코드 '
	 	 
	 EXEC( @StrSQL_10000+

	       @SumSQL_00001+@SumSQL_00002+@SumSQL_00003+@SumSQL_00004+@SumSQL_00005+@SumSQL_00006+@SumSQL_00007+@SumSQL_00008+@SumSQL_00009+@SumSQL_00010+
		   @SumSQL_00011+@SumSQL_00013+@SumSQL_00012+@SumSQL_00014+@SumSQL_00015+@SumSQL_00016+@SumSQL_00017+@SumSQL_00018+@SumSQL_00019+@SumSQL_00020+
		   @SumSQL_00021+@SumSQL_00022+@SumSQL_00023+@SumSQL_00024+@SumSQL_00025+@SumSQL_ISR126+

		   @SumSQL_00031+@SumSQL_00032+@SumSQL_00033+@SumSQL_00034+@SumSQL_00035+@SumSQL_00036+@SumSQL_ISR211+@SumSQL_00037+@SumSQL_00038+@SumSQL_00039+@SumSQL_00040+
		   @SumSQL_00041+@SumSQL_00042+@SumSQL_00043+

	       @StrSQL_90000);
   /***********************************************************************************************
                       3-2.지사별 자료 집계 (끝)
   *************************************************************************************************/

   /***********************************************************************************************
                       3-3.지점별 자료 집계 (시작)
   *************************************************************************************************/
     select @StrSQL_10000 = ' insert #최종결과 '
     select @StrSQL_10000 = @StrSQL_10000 +' select 3 AS 자신, ''3''+지점코드 AS 코드, 2 AS 상위, MAX(지점명) AS 명칭, '''' AS 사원코드, '
	 select @StrSQL_10000 = @StrSQL_10000 +'        본부코드, MAX(본부명) AS 본부명, 지사코드, MAX(지사명) AS 지사명, 지점코드, MAX(지점명) AS 지점명, '''' AS 센터코드, '''' AS 센터명, '''' AS 팀코드, '''' AS 팀명 '

	 select @StrSQL_90000 =                 '  FROM #최종결과  '
	 select @StrSQL_90000 = @StrSQL_90000 + ' WHERE ISNULL(사원코드,'''') <> '''' '
	 select @StrSQL_90000 = @StrSQL_90000 + '   AND ISNULL(본부코드,'''') <> '''' '
	 select @StrSQL_90000 = @StrSQL_90000 + '   AND ISNULL(지사코드,'''') <> '''' '
	 select @StrSQL_90000 = @StrSQL_90000 + '   AND ISNULL(지점코드,'''') <> '''' '	 
	 select @StrSQL_90000 = @StrSQL_90000 + ' GROUP BY 본부코드, 지사코드, 지점코드 '
	 	 
	 EXEC( @StrSQL_10000+

	       @SumSQL_00001+@SumSQL_00002+@SumSQL_00003+@SumSQL_00004+@SumSQL_00005+@SumSQL_00006+@SumSQL_00007+@SumSQL_00008+@SumSQL_00009+@SumSQL_00010+
		   @SumSQL_00011+@SumSQL_00013+@SumSQL_00012+@SumSQL_00014+@SumSQL_00015+@SumSQL_00016+@SumSQL_00017+@SumSQL_00018+@SumSQL_00019+@SumSQL_00020+
		   @SumSQL_00021+@SumSQL_00022+@SumSQL_00023+@SumSQL_00024+@SumSQL_00025+@SumSQL_ISR126+

		   @SumSQL_00031+@SumSQL_00032+@SumSQL_00033+@SumSQL_00034+@SumSQL_00035+@SumSQL_00036+@SumSQL_ISR211+@SumSQL_00037+@SumSQL_00038+@SumSQL_00039+@SumSQL_00040+
		   @SumSQL_00041+@SumSQL_00042+@SumSQL_00043+

	       @StrSQL_90000);
   /***********************************************************************************************
                       3-3.지점별 자료 집계 (끝)
   *************************************************************************************************/


   /***********************************************************************************************
                       3-4.센터별 자료 집계 (시작)
   *************************************************************************************************/
     select @StrSQL_10000 = ' insert #최종결과 '
     select @StrSQL_10000 = @StrSQL_10000 +' select 4 AS 자신, ''4''+지점코드 AS 코드, 3 AS 상위, MAX(지점명) AS 명칭, '''' AS 사원코드, '
	 select @StrSQL_10000 = @StrSQL_10000 +'        본부코드, MAX(본부명) AS 본부명, 지사코드, MAX(지사명) AS 지사명, 지점코드, MAX(지점명) AS 지점명, 센터코드, MAX(센터명) AS 센터명, '''' AS 팀코드, '''' AS 팀명 '

	 select @StrSQL_90000 =                 '  FROM #최종결과  '
	 select @StrSQL_90000 = @StrSQL_90000 + ' WHERE ISNULL(사원코드,'''') <> '''' '
	 select @StrSQL_90000 = @StrSQL_90000 + '   AND ISNULL(본부코드,'''') <> '''' '
	 select @StrSQL_90000 = @StrSQL_90000 + '   AND ISNULL(지사코드,'''') <> '''' '
	 select @StrSQL_90000 = @StrSQL_90000 + '   AND ISNULL(지점코드,'''') <> '''' '	 
	 select @StrSQL_90000 = @StrSQL_90000 + '   AND ISNULL(센터코드,'''') <> '''' '	 
	 select @StrSQL_90000 = @StrSQL_90000 + ' GROUP BY 본부코드, 지사코드, 지점코드, 센터코드 '
	 	 
	 EXEC( @StrSQL_10000+

	       @SumSQL_00001+@SumSQL_00002+@SumSQL_00003+@SumSQL_00004+@SumSQL_00005+@SumSQL_00006+@SumSQL_00007+@SumSQL_00008+@SumSQL_00009+@SumSQL_00010+
		   @SumSQL_00011+@SumSQL_00013+@SumSQL_00012+@SumSQL_00014+@SumSQL_00015+@SumSQL_00016+@SumSQL_00017+@SumSQL_00018+@SumSQL_00019+@SumSQL_00020+
		   @SumSQL_00021+@SumSQL_00022+@SumSQL_00023+@SumSQL_00024+@SumSQL_00025+@SumSQL_ISR126+

		   @SumSQL_00031+@SumSQL_00032+@SumSQL_00033+@SumSQL_00034+@SumSQL_00035+@SumSQL_00036+@SumSQL_ISR211+@SumSQL_00037+@SumSQL_00038+@SumSQL_00039+@SumSQL_00040+
		   @SumSQL_00041+@SumSQL_00042+@SumSQL_00043+

	       @StrSQL_90000);
   /***********************************************************************************************
                       3-4.센터별 자료 집계 (끝)
   *************************************************************************************************/

   /***********************************************************************************************
                       3-5.팀별 자료 집계 (시작)
   *************************************************************************************************/
     select @StrSQL_10000 = ' insert #최종결과 '
     select @StrSQL_10000 = @StrSQL_10000 +' select 5 AS 자신, ''5''+팀코드 AS 코드, 4 AS 상위, MAX(팀명) AS 명칭, '''' AS 사원코드, '
	 select @StrSQL_10000 = @StrSQL_10000 +'        본부코드, MAX(본부명) AS 본부명, 지사코드, MAX(지사명) AS 지사명, 지점코드, MAX(지점명) AS 지점명, 센터코드, MAX(센터명) AS 센터명, 팀코드, MAX(팀명) AS 팀명 '

	 select @StrSQL_90000 =                 '  FROM #최종결과  '
	 select @StrSQL_90000 = @StrSQL_90000 + ' WHERE ISNULL(사원코드,'''') <> '''' '
	 select @StrSQL_90000 = @StrSQL_90000 + '   AND ISNULL(본부코드,'''') <> '''' '
	 select @StrSQL_90000 = @StrSQL_90000 + '   AND ISNULL(지사코드,'''') <> '''' '
	 select @StrSQL_90000 = @StrSQL_90000 + '   AND ISNULL(지점코드,'''') <> '''' '
	 select @StrSQL_90000 = @StrSQL_90000 + '   AND ISNULL(센터코드,'''') <> '''' '	
	 select @StrSQL_90000 = @StrSQL_90000 + '   AND ISNULL(팀코드,'''')   <> '''' '
	 select @StrSQL_90000 = @StrSQL_90000 + ' GROUP BY 본부코드, 지사코드, 지점코드, 센터코드, 팀코드 '
	 	 
	 EXEC( @StrSQL_10000+

	       @SumSQL_00001+@SumSQL_00002+@SumSQL_00003+@SumSQL_00004+@SumSQL_00005+@SumSQL_00006+@SumSQL_00007+@SumSQL_00008+@SumSQL_00009+@SumSQL_00010+
		   @SumSQL_00011+@SumSQL_00013+@SumSQL_00012+@SumSQL_00014+@SumSQL_00015+@SumSQL_00016+@SumSQL_00017+@SumSQL_00018+@SumSQL_00019+@SumSQL_00020+
		   @SumSQL_00021+@SumSQL_00022+@SumSQL_00023+@SumSQL_00024+@SumSQL_00025+@SumSQL_ISR126+

		   @SumSQL_00031+@SumSQL_00032+@SumSQL_00033+@SumSQL_00034+@SumSQL_00035+@SumSQL_00036+@SumSQL_ISR211+@SumSQL_00037+@SumSQL_00038+@SumSQL_00039+@SumSQL_00040+
		   @SumSQL_00041+@SumSQL_00042+@SumSQL_00043+

	       @StrSQL_90000);
   /***********************************************************************************************
                       3-5.팀별 자료 집계 (끝)
   *************************************************************************************************/
 	

   /***********************************************************************************************
                       3-5.생보/손보 집계 자료 (시작)
   *************************************************************************************************/
   -- update 동적쿼리 작업시 사용됨.. (gbn_update 해당 칼럼을 사용하지 않으면... 아래 동적쿼리문에서... 콤마(,) 처리가 문제됨으로 해당 칼럼 임의 추가함.
   ALTER TABLE #최종결과 ADD gbn_update VARCHAR(1) NULL;

   --제일 처음 한번만 생손보실적 합계 칼럼 생성	  
   -- #최종결과 테이블 생보/손보 집계칼럼 추가 (예. 칼럼명 : 생보_건수, 생보_보험료,..  손보_건수, 손보_보험료,..)
   select @StrSQL_80001 =  ' alter table #최종결과 ADD '+ '생보'+@RuleName01 +' numeric(18,0) default 0'
   select @StrSQL_80002 =  ' alter table #최종결과 ADD '+ '생보'+@RuleName02 +' numeric(18,0) default 0'
   select @StrSQL_80003 =  ' alter table #최종결과 ADD '+ '손보'+@RuleName01 +' numeric(18,0) default 0'
   select @StrSQL_80004 =  ' alter table #최종결과 ADD '+ '손보'+@RuleName02 +' numeric(18,0) default 0'
   select @StrSQL_80005 =  ' alter table #최종결과 ADD '+ '생손보실적'+@RuleName01 +' numeric(18,0) default 0'
   select @StrSQL_80006 =  ' alter table #최종결과 ADD '+ '생손보실적'+@RuleName02 +' numeric(18,0) default 0'
   
  EXEC(@StrSQL_80001 + @StrSQL_80002 + @StrSQL_80003 + @StrSQL_80004 + @StrSQL_80005 + @StrSQL_80006);
  
   --변수 Clear
   select @StrSQL_00001 = ''
   select @StrSQL_00002 = ''
   select @StrSQL_00003 = ''
   select @StrSQL_00004 = ''
   select @StrSQL_00005 = ''
   select @StrSQL_00006 = ''
   select @StrSQL_00007 = ''
   select @StrSQL_00008 = ''
   select @StrSQL_00009 = ''
   select @StrSQL_00010 = ''
   select @StrSQL_00011 = ''
   select @StrSQL_00012 = ''

   -- update 동적쿼리 작업시 사용됨.. (gbn_update 해당 칼럼을 사용하지 않으면... 아래 동적쿼리문에서... 콤마(,) 처리가 문제됨.
   select @StrSQL_10000 = ' update #최종결과 set gbn_update = ''Y'' '  
   --생보 실적 합
   select @StrSQL_00001 = ', '+'생보'+@RuleName01+' = '+@생보집계_칼럼01
   select @StrSQL_00002 = ', '+'생보'+@RuleName02+' = '+@생보집계_칼럼02
   --손보 실적 합
   select @StrSQL_00005 = ', '+'손보'+@RuleName01+' = '+@손보집계_칼럼01
   select @StrSQL_00006 = ', '+'손보'+@RuleName02+' = '+@손보집계_칼럼02
   --생손보 전체실적 합
   select @StrSQL_00009 = ', '+'생손보실적'+@RuleName01+' = '+@생보집계_칼럼01+'+'+@손보집계_칼럼01
   select @StrSQL_00010 = ', '+'생손보실적'+@RuleName02+' = '+@생보집계_칼럼02+'+'+@손보집계_칼럼02      

   EXEC (@StrSQL_10000+
        @StrSQL_00001+@StrSQL_00002+   --생보 합
		@StrSQL_00005+@StrSQL_00006+   --손보 합
		@StrSQL_00009+@StrSQL_00010    --생+손보 합
        );
   /***********************************************************************************************
                       3-5.생보/손보 집계 자료 (끝)
   *************************************************************************************************/

  /**************************************************************************************************************
                                   9.결과 조회 (시작)
   **************************************************************************************************************/ 
   --1.결과값이 없는 조직도 저장
   INSERT #최종결과 (자신, 코드, 상위, 명칭, 본부코드, 본부명, 지사코드, 지사명, 지점코드, 지점명, 센터코드, 센터명, 팀코드, 팀명)
   SELECT A.자신, A.코드, A.상위, A.명칭, A.본부코드, A.본부명, A.지사코드, A.지사명, A.지점코드, A.지점명, A.센터코드, A.센터명, A.팀코드, A.팀명
     FROM #조직도 A
	 WHERE NOT EXISTS(SELECT * 
	                    FROM #최종결과 
					   WHERE 본부코드 = A.본부코드 AND 지사코드 = A.지사코드 
					     AND 지점코드 = A.지점코드 AND 센터코드 = A.센터코드 
						 AND 팀코드 = A.팀코드)
	 	 

   --2.결과조회(자신 = 99 : FC 자료, 나머지는 조직 정보)
   SELECT A.*, 
          (CASE WHEN ISNULL(A.사원코드,'') = ''  THEN SUBSTRING(A.코드,1,1) 
		      
		        ELSE 자신
                   -- CASE WHEN (A.본부코드 <> '' AND A.지사코드 =  '' AND A.지점코드 =  '' AND A.팀코드 =  '')  THEN 1 
                   --      WHEN (A.본부코드 <> '' AND A.지사코드 <> '' AND A.지점코드 =  '' AND A.팀코드 =  '')  THEN 2
                   --      WHEN (A.본부코드 <> '' AND A.지사코드 <> '' AND A.지점코드 <> '' AND A.팀코드 =  '')  THEN 3
                   --      WHEN (A.본부코드 <> '' AND A.지사코드 <> '' AND A.지점코드 <> '' AND A.팀코드 <> '')  THEN 4
                    --END
                END) AS 레벨,
         (CASE WHEN ISNULL(B.사원명,'') = '' THEN A.본부명 ELSE B.사원명 END) AS 사원명,
	     (CASE WHEN (ISNULL(B.사원명,'') = '' AND 자신 = 99) THEN '사원미매칭' ELSE B.직책 END) AS 직책,
		 B.재직구분
         ,B.고유번호
     FROM #최종결과 A
	      LEFT OUTER JOIN 사원마스터V B (NOLOCK) ON A.사원코드 = B.사원코드 
--	WHERE A.자신 <> 99  --(자신 = 99 : FC 자료, 나머지는 조직 정보)	
    ORDER BY A.본부코드,A.지사코드,A.지점코드,A.센터코드,A.팀코드,A.자신

  /**************************************************************************************************************
                                   9.결과 조회 (끝)
   **************************************************************************************************************/ 

   DROP TABLE #조직;
  DROP TABLE #조직도;
  DROP TABLE #본부;
  DROP TABLE #지사;
  DROP TABLE #지점;
  DROP TABLE #센터;
  DROP TABLE #팀;
END

