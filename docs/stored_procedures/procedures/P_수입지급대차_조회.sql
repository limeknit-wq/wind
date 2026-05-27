
-- 신전산 MegaNet 반영 완료
 
/********************************************************************************************
                             수입지급대차(표준)

1.화면 : 수수료>지급수수료>수입지급대차(표준)[Pay/PayBalanceBnsF_STD.xfdl]

2.참고사항
     2-1. 조직만 보여줌.
     2-2. 리스트에서 보험사코드+증권번호+사원코드 선택시 상세내역 조회  --사용하지 않음.

3.생성일자 : 201710.19 백성흠
-- 2021.04.29 메가리치 테이블 분리
-- 공통조회 : EXEC P_수입지급대차_조회 '201911', 'M', '0000000007' ,'','','','','',''
			  EXEC P_수입지급대차_조회 '201912', 'M', '0000000007' ,'', '', '', '', '',''
-- 상세조회 : EXEC P_수입지급대차_조회 '20170831', 'D', '0000016' ,'' ,'' ,'' ,'M820295' ,'' ,''  --사용하지 않음.
********************************************************************************************/
 
CREATE PROCEDURE [dbo].[P_수입지급대차_조회]
	@마감년월    VARCHAR(8)  = '',  -- 마감년월
	@조회구분    VARCHAR(1)  = 'M', -- M : 기본조회, D : 상세조회
	@본부코드    VARCHAR(20) = '',
	@지사코드    VARCHAR(20) = '',
	@지점코드    VARCHAR(20) = '',
	@센터코드    VARCHAR(20) = '',
	@팀코드      VARCHAR(20) = '',
	@사원코드    VARCHAR(20) = '', 
	@보험사구분  VARCHAR(20) = '', -- 전체(공백),생보,손보
	@보험사코드  VARCHAR(20) = ''  -- 보험사코드	
AS
BEGIN  
SET NOCOUNT ON;   

DECLARE @마감일자     VARCHAR(8) = ''        
        ,@당월시작일  VARCHAR(8) = ''
		,@현재일자    VARCHAR(8) = ''
 
  --입력받은 일자의 말일자 설정
  SELECT @마감일자 = CONVERT(VARCHAR(8),DATEADD(DAY,-1,DATEADD(MM,1, LEFT(@마감년월,6)+'01')),112);

  --현재일자
  SELECT @현재일자 = CONVERT(VARCHAR(8),GETDATE(),112);

  IF (@보험사구분 IN ('전체','00000','undefinded')) SET @보험사구분 = '';
  IF (@보험사코드 IN ('전체','00000','undefinded')) SET @보험사코드 = '';
    
  IF (ISNULL(@본부코드,'00000') IN ('00000','0000000000','undefinded'))   SET @본부코드 = '';
  IF (ISNULL(@지사코드,'00000') IN ('00000','0000000000','undefinded'))   SET @지사코드 = '';
  IF (ISNULL(@지점코드,'00000') IN ('00000','0000000000','undefinded'))   SET @지점코드 = '';
  IF (ISNULL(@센터코드,'00000') IN ('00000','0000000000','undefinded'))   SET @센터코드 = '';
  IF (ISNULL(@팀코드,'00000')   IN ('00000','0000000000','undefinded'))   SET @팀코드   = '';


  IF @사원코드 = 'undefinded'  SET @사원코드 = '';
  
  -- 보험사구분 : 전체(공백) 이면 보험사코드 = '' 처리
  IF (@보험사구분 IN ('전체','00000','undefinded')) SET @보험사코드 = '';
  
  --생보전체(ISR100), 손보전체(ISR200): 보험사코드 = ''
  IF @보험사코드 IN ('ISR100','ISR200') SET @보험사코드 = '';

 -- 임시테이블 생성 (시작) --------------------------------------
 -- drop table #임시자료
 CREATE TABLE #임시자료(
    본부코드         VARCHAR(20) DEFAULT '',
    지사코드         VARCHAR(20) DEFAULT '',
    지점코드         VARCHAR(20) DEFAULT '',  
    센터코드         VARCHAR(20) DEFAULT '',  
	팀코드           VARCHAR(20) DEFAULT '',  
    사원코드         VARCHAR(10) null, 
	
	본부명           VARCHAR(50) DEFAULT '',
    지사명           VARCHAR(50) DEFAULT '',
    지점명           VARCHAR(50) DEFAULT '',
	센터명           VARCHAR(50) DEFAULT '',
    팀명             VARCHAR(50) DEFAULT '',
	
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

 -- drop table #트리
 CREATE TABLE #트리 (
     자신              INT DEFAULT 0,
--	레벨               INT DEFAULT 0,
    코드               VARCHAR(20) not null,
    명칭               VARCHAR(50) null,
    상위               INT DEFAULT 0,
    본부코드           VARCHAR(20) DEFAULT '',
    지사코드           VARCHAR(20) DEFAULT '',
    지점코드           VARCHAR(20) DEFAULT '',  
    센터코드           VARCHAR(20) DEFAULT '',
	팀코드             VARCHAR(20) DEFAULT '',  
    사원코드           VARCHAR(10) null,  
				       
	본부명             VARCHAR(50) DEFAULT '',
    지사명             VARCHAR(50) DEFAULT '',
    지점명             VARCHAR(50) DEFAULT '',
	센터명             VARCHAR(50) DEFAULT '',
    팀명               VARCHAR(50) DEFAULT '',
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
	대차금액          NUMERIC(18,0) DEFAULT 0  -- (전체수입수수료 + 수입예외_계) - (전체지급수수료 + 지급예외_계)
 ) 

 -- drop table #임시자료_상세
 CREATE TABLE #임시자료_상세(
    사원코드          VARCHAR(10) null,  
	보험사코드        VARCHAR(20) null,
	증권번호          VARCHAR(50) DEFAULT '', 
	납입회차          INT DEFAULT 0,
    본부코드          VARCHAR(20) DEFAULT '',
    지사코드          VARCHAR(20) DEFAULT '',
    지점코드          VARCHAR(20) DEFAULT '',
    센터코드          VARCHAR(20) DEFAULT '',
	팀코드            VARCHAR(20) DEFAULT '',
	본부명            VARCHAR(50) DEFAULT '',
    지사명            VARCHAR(50) DEFAULT '',
    지점명            VARCHAR(50) DEFAULT '',
    센터명            VARCHAR(50) DEFAULT '',
	팀명              VARCHAR(50) DEFAULT '',	
	사원명            VARCHAR(50) DEFAULT '',
	보험사명          VARCHAR(50) DEFAULT '', 
	보험사구분        VARCHAR(50) DEFAULT '', 
	계약일자          VARCHAR(10) DEFAULT '',  
	계약자명          VARCHAR(50) DEFAULT '', 
	상품명            VARCHAR(200) DEFAULT '',
	수수료구분명      VARCHAR(50) DEFAULT '',  
    필터구분          VARCHAR(50) DEFAULT '',   --수입/수입예외/지급/지급예외
	정렬              INT DEFAULT 0,            --수입(1)/수입예외(2)/지급(3)/지급예외(4)
	납입보험료        NUMERIC(18,0) DEFAULT 0,
	환산보험료        NUMERIC(18,0) DEFAULT 0,
	수입수수료        NUMERIC(18,0) DEFAULT 0,
	수입예외_계       NUMERIC(18,0) DEFAULT 0, 
	지급수수료        NUMERIC(18,0) DEFAULT 0,
	지급예외_계       NUMERIC(18,0) DEFAULT 0
 )
-- 임시테이블 생성 (끝) --------------------------------------


/**************************************************************************************************************
                                 0. 조직생성 (시작)
 **************************************************************************************************************/ 
IF @조회구분 = 'M'  --M : 기본조회
BEGIN
     create table #본부 (본부코드 varchar(20) null )
     create table #지사 (지사코드 varchar(20) null )
     create table #지점 (지점코드 varchar(20) null )
	 create table #센터 (센터코드 varchar(20) null )
     create table #팀   (팀코드   varchar(20) null )
     
     create table #매칭 (
       idx   int identity(2,1),
	   레벨  varchar(1) null, 
       코드  varchar(20) null )
     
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
     select a.본부코드, (select idx from #매칭 b where '1'+a.본부코드 = b.코드) AS 본부idx, (select 점포명 from 점포마스터 b (nolock) where a.본부코드 = b.점포코드) AS 본부명,
            a.지사코드, (select idx from #매칭 b where '2'+a.지사코드 = b.코드) AS 지사idx, (select 점포명 from 점포마스터 b (nolock) where a.지사코드 = b.점포코드) AS 지사명,
            a.지점코드, (select idx from #매칭 b where '3'+a.지점코드 = b.코드) AS 지점idx, (select 점포명 from 점포마스터 b (nolock) where a.지점코드 = b.점포코드) AS 지점명,
            a.팀코드,   (select idx from #매칭 b where '4'+a.팀코드 = b.코드)   AS 팀idx,   (select 점포명 from 점포마스터 b (nolock) where a.팀코드   = b.점포코드) AS 팀명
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
	        ISNULL(본부코드,'') AS 본부코드, ISNULL(본부명,'') AS 본부명, 
	        SPACE(20) AS 지사코드, SPACE(100) AS 지사명, 
			SPACE(20) AS 지점코드, SPACE(100) AS 지점명, 
			SPACE(20) AS 센터코드, SPACE(100) AS 센터명, 
			SPACE(20) AS 팀코드, SPACE(100) AS 팀명
	   INTO #조직도
       FROM #조직
      WHERE ISNULL(본부코드,'') <> ''  
      UNION ALL 
     SELECT DISTINCT 2 AS 자신, '2'+지사코드, 1 AS 상위, 지사명 AS 명칭, 
	        본부코드, 본부명, 지사코드, 지사명, '' AS 지점코드, '' AS 지점명, '' AS 센터코드,'' AS 센터명, '' AS 팀코드,'' AS 팀명
       FROM #조직    
      WHERE ISNULL(지사코드,'') <> ''  
     UNION ALL 
     SELECT DISTINCT 3 AS 자신, '3'+지점코드, 2 AS 상위, 지점명 AS 명칭, 
	        본부코드, 본부명, 지사코드, 지사명, 지점코드, 지점명, '' AS 센터코드, '' AS 센터명, '' AS 팀코드,'' AS 팀명
       FROM #조직    
      WHERE ISNULL(지점코드,'') <> '' 
     UNION ALL 
     SELECT DISTINCT 4 AS 자신, '4'+지점코드, 3 AS 상위, 지점명 AS 명칭, 
	        본부코드, 본부명, 지사코드, 지사명, 지점코드, 지점명, 센터코드, 센터명, '' AS 팀코드, '' AS 팀명
       FROM #조직    
      WHERE ISNULL(센터코드,'') <> '' 	   
     UNION ALL 
     SELECT DISTINCT 5 AS 자신, '5'+팀코드, 4 AS 상위, 팀명 AS 명칭, 
	       본부코드, 본부명, 지사코드, 지사명, 지점코드, 지점명, 센터코드, 센터명, 팀코드, 팀명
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
END
/**************************************************************************************************************
                                 0. 조직생성 (끝)
 **************************************************************************************************************/ 


  /**************************************************************************************************************
                                   사원별 상세조회. (시작)
  --@조회구분    VARCHAR(1)  = 'M', -- M : 기본조회, D : 상세조회
   **************************************************************************************************************/
  IF @조회구분 = 'D'
  BEGIN
       --1.수입수수료 자료 저장
       --사원마스터V를 기준으로 조회하는 이유 : 화면에서는 조직도가 현재기준 조직도이므로 과거시점 조직(Pay_증권번호별수수료 테이블에서 조직코드)을 참조하면... 조직변경시 조회 할 수 없음.
       ---------------------------------------------------------------------------------------------------//시작
       INSERT INTO #임시자료_상세
	          (사원코드, 보험사코드, 보험사명, 보험사구분, 증권번호, 계약일자, 계약자명, 상품명, 납입회차, 납입보험료, 환산보험료,
	           본부코드, 지사코드, 지점코드, 센터코드, 팀코드, 본부명, 지사명, 지점명, 센터명, 팀명, 
               수입수수료, 필터구분, 정렬)
       SELECT A.사원코드, A.제휴사, A.제휴사명, A.제휴사구분, A.증권번호, A.계약일자, A.계약자명, A.상품명, A.납입회차, A.보험료, A.환산보험료, 
              A.본부코드, A.지사코드, A.지점코드, A.센터코드, A.팀코드, 
			  A.본부명, A.지사명, A.지점명, A.센터명, A.팀명,
              --(A.초회수수료+A.유지수수료+A.OA수수료) AS 수입수수료, 
			  (A.초회수수료+A.유지수수료) AS 수입수수료, 
			  '수입' AS 필터구분,
			  1 AS 정렬   --수입(1)/수입예외(2)/지급(3)/지급예외(4)
         FROM Pay_증권번호별수수료V A (NOLOCK)  
        WHERE A.업적년월 = LEFT(@마감년월,6)
          AND A.구분 = '정상'
		  AND (CASE WHEN @보험사구분 = '' THEN '1' ELSE A.제휴사구분 END)
		    = (CASE WHEN @보험사구분 = '' THEN '1' ELSE @보험사구분  END)
		  AND (CASE WHEN @보험사코드 = '' THEN '1' ELSE A.제휴사     END)
		    = (CASE WHEN @보험사코드 = '' THEN '1' ELSE @보험사코드  END)
        
		  AND ISNULL(A.수령사원코드,'') = @사원코드
       ---------------------------------------------------------------------------------------------------//끝
	   
       --2.예외처리 저장
       --사원마스터V를 기준으로 조회하는 이유 : 화면에서는 조직도가 현재기준 조직도이므로 과거시점 조직(Pay_증권번호별수수료 테이블에서 조직코드)을 참조하면... 조직변경시 조회 할 수 없음.
       --Pay_수수료_예외처리2V : 사원마스터V 의 조직(현재조직) 참조
       ---------------------------------------------------------------------------------------------------//시작     
       --1.(예외처리리구분 = '수입')만 예외처리 자료 임시저장
       INSERT INTO #임시자료_상세
	          (사원코드, 보험사코드, 보험사명, 보험사구분,
	           본부코드, 지사코드, 지점코드, 센터코드, 팀코드, 본부명, 지사명, 지점명, 센터명, 팀명, 
               수수료구분명, 수입예외_계, 필터구분, 정렬)
       SELECT A.수금사원, A.보험사코드, A.보험사명, 
	          (CASE WHEN LEFT(A.보험사코드,4) = 'ISR1' THEN '생보' ELSE '손보' END) AS 보험사구분, --B.보험사구분, 
	          A.본부코드, A.지사코드, A.지점코드, A.센터코드, A.팀코드, 
			  ISNULL(A.본부명,''), ISNULL(A.지사명,''), ISNULL(A.지점명,''), ISNULL(A.센터명,''), ISNULL(A.팀명,''),
	          A.지급_공제항목,
			  ISNULL(A.지급액,0) - ISNULL(A.공제액,0) AS 수입예외_계,
			  (CASE WHEN A.예외처리구분 = '수입' THEN '수입예외' ELSE '지급예외' END)  AS 필터구분,
			  2 AS 정렬   --수입(1)/수입예외(2)/지급(3)/지급예외(4)
         FROM Pay_수수료_예외처리2V AS A (NOLOCK)
		      --LEFT OUTER JOIN SY_HRCODE AS B (NOLOCK) ON A.보험사코드 = B.CD_CODE AND CL_CODE = 'IS01' AND CD_CODE <> '*'
        WHERE A.업적년월 = LEFT(@마감년월,6)
          AND ISNULL(A.수금사원,'') = @사원코드
		  AND A.지급_공제항목 IN ('수수료-지급','수수료-환수','수수료-임차환수','수수료-임차지급')
          --AND A.예외처리구분 = '수입' 
          AND ISNULL(A.보험사코드,'') <> ''
       ---------------------------------------------------------------------------------------------------//끝

       --3.지급수수료(지급/예외처리) 저장
       --사원마스터V를 기준으로 조회하는 이유 : 화면에서는 조직도가 현재기준 조직도이므로 과거시점 조직(Pay_증권번호별수수료 테이블에서 조직코드)을 참조하면... 조직변경시 조회 할 수 없음.       
       ---------------------------------------------------------------------------------------------------//시작            
		if @본부코드 ='0000000003'
		begin
			INSERT INTO #임시자료_상세
				  (사원코드, 보험사코드, 보험사명, 보험사구분, 증권번호, 계약일자, 계약자명, 상품명, 납입회차, 납입보험료, 환산보험료,
				   본부코드, 지사코드, 지점코드, 센터코드, 팀코드, 본부명, 지사명, 지점명, 센터명, 팀명, 
				   수수료구분명, 지급수수료, 지급예외_계, 필터구분, 정렬)
		   SELECT A.사원코드, A.제휴사, A.제휴사명, A.보험사구분, A.증권번호, A.계약일자, A.계약자, A.상품명, A.회차, A.납입보험료, A.환산보험료, 
				  A.본부코드, A.지사코드, A.지점코드, A.센터코드, A.팀코드, 
				  A.본부명, A.지사명, A.지점명, A.센터명, A.팀명,
				  ISNULL(A.수수료구분명,'') AS 수수료구분명, 
				  (CASE WHEN A.수수료구분 NOT IN ('시책','예외처리') THEN ISNULL(A.지급액,0) ELSE 0 END) AS 지급수수료,
				  (CASE WHEN A.수수료구분     IN ('시책','예외처리') THEN ISNULL(A.지급액,0) ELSE 0 END) AS 지급예외_계,
				  (CASE WHEN A.수수료구분 NOT IN ('시책','예외처리') THEN '지급' ELSE '지급예외' END)    AS 필터구분,
				  (CASE WHEN A.수수료구분 NOT IN ('시책','예외처리') THEN 3 ELSE 4 END)                  AS 정렬   --수입(1)/수입예외(2)/지급(3)/지급예외(4)
			 FROM 수수료상세_사원_메가리치V A (NOLOCK)
			WHERE A.업적년월 = LEFT(@마감년월,6)
			  AND (CASE WHEN @보험사구분 = '' THEN '1' ELSE A.보험사구분 END)
				= (CASE WHEN @보험사구분 = '' THEN '1' ELSE @보험사구분  END)
			  AND (CASE WHEN @보험사코드 = '' THEN '1' ELSE A.제휴사     END)
				= (CASE WHEN @보험사코드 = '' THEN '1' ELSE @보험사코드  END)

			  AND ISNULL(A.사원코드,'') = @사원코드
		end
		else
		begin
		   INSERT INTO #임시자료_상세
				  (사원코드, 보험사코드, 보험사명, 보험사구분, 증권번호, 계약일자, 계약자명, 상품명, 납입회차, 납입보험료, 환산보험료,
				   본부코드, 지사코드, 지점코드, 센터코드, 팀코드, 본부명, 지사명, 지점명, 센터명, 팀명, 
				   수수료구분명, 지급수수료, 지급예외_계, 필터구분, 정렬)
		   SELECT A.사원코드, A.제휴사, A.제휴사명, A.보험사구분, A.증권번호, A.계약일자, A.계약자, A.상품명, A.회차, A.납입보험료, A.환산보험료, 
				  A.본부코드, A.지사코드, A.지점코드, A.센터코드, A.팀코드, 
				  A.본부명, A.지사명, A.지점명, A.센터명, A.팀명,
				  ISNULL(A.수수료구분명,'') AS 수수료구분명, 
				  (CASE WHEN A.수수료구분 NOT IN ('시책','예외처리') THEN ISNULL(A.지급액,0) ELSE 0 END) AS 지급수수료,
				  (CASE WHEN A.수수료구분     IN ('시책','예외처리') THEN ISNULL(A.지급액,0) ELSE 0 END) AS 지급예외_계,
				  (CASE WHEN A.수수료구분 NOT IN ('시책','예외처리') THEN '지급' ELSE '지급예외' END)    AS 필터구분,
				  (CASE WHEN A.수수료구분 NOT IN ('시책','예외처리') THEN 3 ELSE 4 END)                  AS 정렬   --수입(1)/수입예외(2)/지급(3)/지급예외(4)
			 FROM 수수료상세_사원V A (NOLOCK)
			WHERE A.업적년월 = LEFT(@마감년월,6)
			  AND (CASE WHEN @보험사구분 = '' THEN '1' ELSE A.보험사구분 END)
				= (CASE WHEN @보험사구분 = '' THEN '1' ELSE @보험사구분  END)
			  AND (CASE WHEN @보험사코드 = '' THEN '1' ELSE A.제휴사     END)
				= (CASE WHEN @보험사코드 = '' THEN '1' ELSE @보험사코드  END)

			  AND ISNULL(A.사원코드,'') = @사원코드
		  end

	   
       ---------------------------------------------------------------------------------------------------//끝
	   
       -- 결과조회 
	   -- 정렬 : 수입(1)/수입예외(2)/지급(3)/지급예외(4)
       SELECT 사원코드, 보험사코드, 보험사명, 보험사구분, 증권번호, 계약일자, 계약자명, 상품명, 납입회차, 납입보험료, 환산보험료,
	          본부코드, 지사코드, 지점코드, 센터코드, 팀코드, 본부명, 지사명, 지점명, 센터명, 팀명, 
              수입수수료, 수입예외_계, 지급수수료, 지급예외_계, 수수료구분명, 필터구분
         FROM #임시자료_상세
        ORDER BY 정렬,보험사구분,보험사코드,납입회차
       RETURN;
  END
  /**************************************************************************************************************
                                   사원별 상세조회. (끝)
   **************************************************************************************************************/


  /**************************************************************************************************************
                                   기본조회. (시작)
   **************************************************************************************************************/ 
  --1.수입수수료 자료 저장
  --사원마스터V를 기준으로 조회하는 이유 : 화면에서는 조직도가 현재기준 조직도이므로 과거시점 조직(Pay_증권번호별수수료 테이블에서 조직코드)을 참조하면... 조직변경시 조회 할 수 없음.
  ---------------------------------------------------------------------------------------------------//시작
  --1-1.임시저장
  SELECT A.수령사원코드, A.제휴사, A.증권번호,
         A.본부코드, A.지사코드, A.지점코드, A.센터코드, A.팀코드, 
		 ISNULL(MAX(A.본부명),'') AS 본부명, 
		 ISNULL(MAX(A.지사명),'') AS 지사명, 
		 ISNULL(MAX(A.지점명),'') AS 지점명, 
		 ISNULL(MAX(A.센터명),'') AS 센터명,
		 ISNULL(MAX(A.팀명),'')   AS 팀명,
         SUM(CASE WHEN A.제휴사구분 = '생보' THEN ISNULL(A.초회수수료,0)+ISNULL(A.유지수수료,0)+ISNULL(A.OA수수료,0)+ISNULL(A.기타수수료,0) ELSE 0 END) AS 생보수입수수료,
  	     SUM(CASE WHEN A.제휴사구분 = '손보' THEN ISNULL(A.초회수수료,0)+ISNULL(A.유지수수료,0)+ISNULL(A.OA수수료,0)+ISNULL(A.기타수수료,0) ELSE 0 END) AS 손보수입수수료,
  	     SUM(ISNULL(A.초회수수료,0)+ISNULL(A.유지수수료,0)+ISNULL(A.OA수수료,0)+ISNULL(A.기타수수료,0)) AS 전체수입수수료
		 --SUM(CASE WHEN A.제휴사구분 = '생보' THEN ISNULL(A.초회수수료,0)+ISNULL(A.유지수수료,0) ELSE 0 END) AS 생보수입수수료,
  	     --SUM(CASE WHEN A.제휴사구분 = '손보' THEN ISNULL(A.초회수수료,0)+ISNULL(A.유지수수료,0) ELSE 0 END) AS 손보수입수수료,
  	     --SUM(ISNULL(A.초회수수료,0)+ISNULL(A.유지수수료,0)) AS 전체수입수수료
    INTO #임시자료_증권번호
    FROM Pay_증권번호별수수료V A (NOLOCK)
   WHERE A.업적년월 = LEFT(@마감년월,6)
     AND A.구분 = '정상'	   
	 AND (CASE WHEN @보험사구분 = '' THEN '1' ELSE A.제휴사구분 END)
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
	   	   	 
	 --AND ISNULL(A.수령사원코드,'') LIKE @사원코드+'%'
   GROUP BY A.수령사원코드, A.제휴사, A.증권번호, A.본부코드, A.지사코드, A.지점코드, A.센터코드, A.팀코드

  --1-2.공유건 반영
  --------------------------------------------------------------------------------------//시작
  --1.공유자료 임시저장
  SELECT B.사원코드 AS 공유사원코드, B.공유율
         ,A.수령사원코드, A.제휴사, A.증권번호
		 ,ISNULL(C.사업단,'')    AS 본부코드
		 ,ISNULL(C.본부,'')      AS 지사코드
		 ,ISNULL(C.지점,'')      AS 지점코드
		 ,ISNULL(C.센터,'')      AS 센터코드
		 ,ISNULL(C.팀,'')        AS 팀코드
		 ,ISNULL(C.사업단명,'')  AS 본부명
		 ,ISNULL(C.본부명,'')    AS 지사명
		 ,ISNULL(C.지점명,'')    AS 지점명
		 ,ISNULL(C.센터명,'')    AS 센터명
		 ,ISNULL(C.팀명,'')      AS 팀명
		 ,A.생보수입수수료, A.손보수입수수료, A.전체수입수수료
    INTO #공유자료
    FROM #임시자료_증권번호 A
	     INNER JOIN 수수료공유자 B (NOLOCK) ON A.증권번호 = B.증권번호 AND A.제휴사 = B.보험사코드 --AND A.수령사원코드 = B.사원코드
		 INNER JOIN 사원마스터V  C (NOLOCK) ON B.사원코드 = C.사원코드 
   WHERE A.전체수입수수료 <> 0
     AND ISNULL(C.사업단,'') LIKE @본부코드+'%'
	 AND ISNULL(C.본부,'')   LIKE @지사코드+'%'
	 AND ISNULL(C.지점,'')   LIKE @지점코드+'%'
	 AND ISNULL(C.센터,'')   LIKE @센터코드+'%'
	 AND ISNULL(C.팀,'')     LIKE @팀코드+'%'
  
  --2.공유자료 삭제
  DELETE A
    FROM #임시자료_증권번호 A
	     INNER JOIN #공유자료 B ON A.증권번호 = B.증권번호 AND A.제휴사 = B.제휴사

  --3.공유자료 저장	   
  INSERT #임시자료_증권번호(수령사원코드, 제휴사, 증권번호, 본부코드, 지사코드, 지점코드, 센터코드, 팀코드,
		                    본부명, 지사명, 지점명, 센터명, 팀명, 생보수입수수료, 손보수입수수료, 전체수입수수료)
  SELECT 공유사원코드 AS 수령사원코드, 제휴사, 증권번호, 
         본부코드, 지사코드, 지점코드, 센터코드, 팀코드, 본부명, 지사명, 지점명, 센터명, 팀명, 
         (생보수입수수료 * (공유율/100.0)) AS 생보수입수수료,
		 (손보수입수수료 * (공유율/100.0)) AS 손보수입수수료,
		 (전체수입수수료 * (공유율/100.0)) AS 전체수입수수료
    FROM #공유자료
   WHERE 공유율 <> 0

  DROP TABLE #공유자료;
  --------------------------------------------------------------------------------------//끝

  --1-3.조직 검색조건으로 쉐어건 미반영건 추가
  --------------------------------------------------------------------------------------//시작
  --1.검색 조직에 해당하는 쉐어자료 임시저장
  SELECT A.보험사코드, A.증권번호, A.사원코드, A.공유율
        ,B.사업단              AS 본부코드
		,ISNULL(B.본부,'')     AS 지사코드
		,ISNULL(B.지점,'')     AS 지점코드
		,ISNULL(B.센터,'')     AS 센터코드
		,ISNULL(B.팀,'')       AS 팀코드
		,ISNULL(B.사업단명,'') AS 본부명
		,ISNULL(B.본부명,'')   AS 지사명
		,ISNULL(B.지점명,'')   AS 지점명
		,ISNULL(B.센터명,'')   AS 센터명
		,ISNULL(B.팀명,'')     AS 팀명
	INTO #추가자료
	FROM 수수료공유자 A (NOLOCK)
		 INNER JOIN 사원마스터V B (NOLOCK) ON A.사원코드 = B.사원코드
		 LEFT OUTER JOIN #임시자료_증권번호 C ON A.증권번호 = C.증권번호 AND A.보험사코드 = C.제휴사
   WHERE ISNULL(B.사업단,'') LIKE @본부코드+'%'
	 AND ISNULL(B.본부,'')   LIKE @지사코드+'%'
	 AND ISNULL(B.지점,'')   LIKE @지점코드+'%'
	 AND ISNULL(B.센터,'')   LIKE @센터코드+'%'
	 AND ISNULL(B.팀,'')     LIKE @팀코드+'%'
	 AND C.증권번호 IS NULL     --기존자료건은 제외

	--2.추가자료 저장
   INSERT #임시자료_증권번호
         (수령사원코드, 제휴사, 증권번호, 본부코드, 지사코드, 지점코드, 센터코드, 팀코드, 본부명, 지사명, 지점명, 센터명, 팀명, 생보수입수수료, 손보수입수수료, 전체수입수수료)
    SELECT B.사원코드, B.보험사코드, B.증권번호,
           B.본부코드, B.지사코드, B.지점코드, B.센터코드, B.팀코드, 
		   ISNULL(MAX(B.본부명),'') AS 본부명, 
		   ISNULL(MAX(B.지사명),'') AS 지사명, 
		   ISNULL(MAX(B.지점명),'') AS 지점명, 
		   ISNULL(MAX(B.센터명),'') AS 센터명,
		   ISNULL(MAX(B.팀명),'')   AS 팀명,
           
		   SUM(CASE WHEN A.제휴사구분 = '생보' THEN ISNULL(A.초회수수료,0)+ISNULL(A.유지수수료,0)+ISNULL(A.OA수수료,0)+ISNULL(A.기타수수료,0) ELSE 0 END)* (B.공유율/100.0) AS 생보수입수수료,
  	       SUM(CASE WHEN A.제휴사구분 = '손보' THEN ISNULL(A.초회수수료,0)+ISNULL(A.유지수수료,0)+ISNULL(A.OA수수료,0)+ISNULL(A.기타수수료,0) ELSE 0 END)* (B.공유율/100.0) AS 손보수입수수료,
  	       SUM(ISNULL(A.초회수수료,0)+ISNULL(A.유지수수료,0)+ISNULL(A.OA수수료,0)+ISNULL(A.기타수수료,0))* (B.공유율/100.0) AS 전체수입수수료		 
      FROM #추가자료 B
	       INNER JOIN Pay_증권번호별수수료V A (NOLOCK) ON A.제휴사 = B.보험사코드 AND A.증권번호 = B.증권번호
     WHERE A.업적년월 = LEFT(@마감년월,6)
           AND A.구분 = '정상'
           AND ISNULL(A.제휴사구분,'') LIKE @보험사구분+'%'
           AND ISNULL(A.제휴사,'')     LIKE @보험사코드+'%'
           AND ISNULL(A.본부코드,'')   LIKE @본부코드+'%'	       
     GROUP BY B.사원코드, B.보험사코드, B.증권번호, B.본부코드, B.지사코드, B.지점코드, B.센터코드, B.팀코드, B.공유율

  DROP TABLE #추가자료;
  --------------------------------------------------------------------------------------//끝

  --1-4.결과저장
  INSERT INTO #임시자료
         (사원코드, 본부코드, 지사코드, 지점코드, 센터코드, 팀코드, 본부명, 지사명, 지점명, 센터명, 팀명, 생보수입수수료, 손보수입수수료, 전체수입수수료)
  SELECT A.수령사원코드, 
         A.본부코드, A.지사코드, A.지점코드, A.센터코드, A.팀코드, 
		 MAX(A.본부명), MAX(A.지사명), MAX(A.지점명), MAX(A.센터명), MAX(A.팀명),
		 SUM(생보수입수수료) AS 생보수입수수료,
  	     SUM(손보수입수수료) AS 손보수입수수료,
  	     SUM(전체수입수수료) AS 전체수입수수료
    FROM #임시자료_증권번호 A
   GROUP BY A.수령사원코드, A.본부코드, A.지사코드, A.지점코드, A.센터코드, A.팀코드

  DROP TABLE #임시자료_증권번호;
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

	 AND (CASE WHEN @팀코드   = '' THEN '1' ELSE A.팀코드 END)
	   = (CASE WHEN @팀코드   = '' THEN '1' ELSE @팀코드  END)

	 AND A.지급_공제항목 IN ('수수료-지급','수수료-환수','수수료-임차환수','수수료-임차지급')
     --AND ISNULL(A.수금사원,'') LIKE @사원코드+'%'
	 --AND A.예외처리구분 = '수입' 
	 --AND ISNULL(A.보험사코드,'') <> ''


  --2.(예외처리리구분 = '수입') : 시책 -> 수입예외_시책, 임차 -> 수입예외_임차, 기타 -> 수입예외_기타
  --  (예외처리리구분 = '지급') : 지급예외처리 계 : 지급_공제항목 (수수료-지급,수수료-환수,수수료-임차환수) 해당 항목만 반영함.
  INSERT INTO #임시자료
         (사원코드, 본부코드, 지사코드, 지점코드, 센터코드, 팀코드, 본부명, 지사명, 지점명, 센터명, 팀명, 수입예외_임차, 수입예외_기타, 수입예외_계, 지급예외_계)
  SELECT 수금사원, 
         본부코드, 지사코드, 지점코드, 센터코드, 팀코드,		 
		 ISNULL(MAX(본부명),''), ISNULL(MAX(지사명),''), ISNULL(MAX(지점명),''), ISNULL(MAX(센터명),''), ISNULL(MAX(팀명),''),

		 SUM(CASE WHEN 예외처리구분 = '수입' AND 지급_공제항목 IN ('수수료-임차환수','수수료-임차지급')  THEN ISNULL(지급액,0) - ISNULL(공제액,0) ELSE 0 END) AS 수입예외_임차,
         SUM(CASE WHEN 예외처리구분 = '수입' AND 지급_공제항목 IN ('수수료-지급','수수료-환수')          THEN ISNULL(지급액,0) - ISNULL(공제액,0) ELSE 0 END) AS 수입예외_기타,
		 SUM(CASE WHEN 예외처리구분 = '수입'                                                             THEN ISNULL(지급액,0) - ISNULL(공제액,0) ELSE 0 END) AS 수입예외_계,
		 SUM(CASE WHEN 예외처리구분 = '지급' AND 지급_공제항목 IN ('수수료-지급','수수료-환수','수수료-임차환수','수수료-임차지급')  THEN ISNULL(지급액,0) - ISNULL(공제액,0) ELSE 0 END) AS 지급예외_계
    FROM #임시_예외처리
   GROUP BY 수금사원, 본부코드, 지사코드, 지점코드, 센터코드, 팀코드

  DROP TABLE #임시_예외처리;
  ---------------------------------------------------------------------------------------------------//끝
  
  --3.지급수수료(지급/예외처리) 저장
  --사원마스터V를 기준으로 조회하는 이유 : 화면에서는 조직도가 현재기준 조직도이므로 과거시점 조직(Pay_증권번호별수수료 테이블에서 조직코드)을 참조하면... 조직변경시 조회 할 수 없음.
  ---------------------------------------------------------------------------------------------------//시작       
	if @본부코드 ='0000000003'
	begin
		INSERT INTO #임시자료(사원코드, 본부코드, 지사코드, 지점코드, 센터코드, 팀코드, 본부명, 지사명, 지점명, 센터명, 팀명, 전체지급수수료)
		SELECT A.사원코드, 
				 A.본부코드, A.지사코드, A.지점코드, A.센터코드, A.팀코드, 
				 ISNULL(MAX(A.본부명),''), ISNULL(MAX(A.지사명),''), ISNULL(MAX(A.지점명),''), ISNULL(MAX(A.센터명),''), ISNULL(MAX(A.팀명),''),
				 SUM(CASE WHEN A.수수료구분 NOT IN ('시책','예외처리') THEN ISNULL(A.지급액,0) ELSE 0 END) AS 전체지급수수료
			FROM 수수료상세_사원_메가리치V A (NOLOCK)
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

			 AND (CASE WHEN @팀코드   = '' THEN '1' ELSE A.팀코드 END)
			   = (CASE WHEN @팀코드   = '' THEN '1' ELSE @팀코드  END)

			 --AND ISNULL(A.사원코드,'')   LIKE @사원코드+'%'
			 AND A.수수료구분 NOT IN ('시책','예외처리')
		 GROUP BY A.사원코드, A.본부코드, A.지사코드, A.지점코드, A.센터코드, A.팀코드
	end
	else
	begin
	  INSERT INTO #임시자료(사원코드, 본부코드, 지사코드, 지점코드, 센터코드, 팀코드, 본부명, 지사명, 지점명, 센터명, 팀명, 전체지급수수료)
	  SELECT A.사원코드, 
			 A.본부코드, A.지사코드, A.지점코드, A.센터코드, A.팀코드, 
			 ISNULL(MAX(A.본부명),''), ISNULL(MAX(A.지사명),''), ISNULL(MAX(A.지점명),''), ISNULL(MAX(A.센터명),''), ISNULL(MAX(A.팀명),''),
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

		 AND (CASE WHEN @팀코드   = '' THEN '1' ELSE A.팀코드 END)
		   = (CASE WHEN @팀코드   = '' THEN '1' ELSE @팀코드  END)

		 --AND ISNULL(A.사원코드,'')   LIKE @사원코드+'%'
		 AND A.수수료구분 NOT IN ('시책','예외처리')
	   GROUP BY A.사원코드, A.본부코드, A.지사코드, A.지점코드, A.센터코드, A.팀코드
	end
  ---------------------------------------------------------------------------------------------------//끝


  
  
  --4.사원마스터v 조직으로 update
  UPDATE A
     SET 
	     사원명 = B.사원명,
	     직책   = B.직책,           --B.직책명,
		 재직구분 = B.재직구분명    --B.재직구분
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
  INSERT INTO #트리(자신, 코드, 상위, 명칭, 
                    본부코드, 지사코드, 지점코드, 센터코드, 팀코드, 본부명, 지사명, 지점명, 센터명, 팀명, 사원코드, 사원명, 직책, 재직구분,
					생보수입수수료, 손보수입수수료, 전체수입수수료,
					수입예외_임차, 수입예외_시책, 수입예외_기타, 수입예외_계,
                    전체지급수수료, 지급예외_계, 대차금액) 
  SELECT 99       AS 자신, 
         (CASE WHEN 사원코드='' THEN 본부코드 ELSE 사원코드 END) AS 코드, 
		 5        AS 상위, 
		 (CASE WHEN 사원코드='' THEN  MAX(본부명) ELSE MAX(사원명) END) AS 명칭, 
         본부코드,    지사코드,    지점코드,    센터코드,     팀코드, 
		 MAX(본부명), MAX(지사명), MAX(지점명), MAX(센터명), MAX(팀명), 
		 (CASE WHEN 사원코드='' THEN 본부코드 ELSE 사원코드 END) AS 사원코드, 
		 (CASE WHEN 사원코드='' THEN  MAX(본부명) ELSE MAX(사원명) END) AS 사원명, 		  
		 (CASE WHEN 사원코드='' THEN '사원미매칭' ELSE MAX(직책) END) AS 직책,
		 MAX(재직구분),
	     SUM(생보수입수수료), SUM(손보수입수수료), SUM(전체수입수수료),
		 SUM(수입예외_임차),  SUM(수입예외_시책),  SUM(수입예외_기타), SUM(수입예외_계),
         SUM(전체지급수수료), SUM(지급예외_계), 
		 SUM(전체수입수수료 + 수입예외_계 - 전체지급수수료 - 지급예외_계) AS 대차금액 -- 20171020 공식수정
   FROM #임시자료
  GROUP BY 사원코드, 본부코드, 지사코드, 지점코드, 센터코드, 팀코드
  
  /**************************************************************************************************************
                                   조직 합계 구하기. (시작)
   **************************************************************************************************************/
   --4-0. 회사전체 합계금액 저장
   INSERT INTO #트리(자신, 코드, 상위, 명칭, 본부코드, 본부명, 지사코드, 지사명, 지점코드, 지점명, 센터코드, 센터명, 팀코드, 팀명,
                     생보수입수수료, 손보수입수수료, 전체수입수수료,
					 수입예외_임차, 수입예외_시책, 수입예외_기타, 수입예외_계,
                     전체지급수수료, 지급예외_계, 대차금액) 
   SELECT 0 AS 자신, '0' AS 코드, 0 AS 상위, '전체합계' AS 명칭, 
          '' AS 본부코드, '전체합계' AS 본부명, 
		  '' AS 지사코드, '' AS 지사명, 
		  '' AS 지점코드, '' AS 지점명, 
		  '' AS 센터코드, '' AS 센터명, 
		  '' AS 팀코드,   '' AS 팀명,
          SUM(생보수입수수료), SUM(손보수입수수료), SUM(전체수입수수료),
		  SUM(수입예외_임차),  SUM(수입예외_시책),  SUM(수입예외_기타), SUM(수입예외_계),
		  SUM(전체지급수수료), SUM(지급예외_계),    SUM(대차금액)
     FROM #트리 
    WHERE ISNULL(사원코드,'') <> ''

   --4-1. 본부 합계금액 저장
   INSERT INTO #트리(자신, 코드, 상위, 명칭, 본부코드, 본부명, 지사코드, 지사명, 지점코드, 지점명, 센터코드, 센터명, 팀코드, 팀명,
                     생보수입수수료, 손보수입수수료, 전체수입수수료,
					 수입예외_임차, 수입예외_시책, 수입예외_기타, 수입예외_계,
                     전체지급수수료, 지급예외_계, 대차금액) 
   SELECT 1 AS 자신, '1'+본부코드 AS 코드, 0 AS 상위, MAX(본부명) AS 명칭, 
          본부코드, MAX(본부명) AS 본부명, 
		  '' AS 지사코드, '' AS 지사명, 
		  '' AS 지점코드, '' AS 지점명, 
		  '' AS 센터코드, '' AS 센터명, 
		  '' AS 팀코드,   '' AS 팀명,
          SUM(생보수입수수료), SUM(손보수입수수료), SUM(전체수입수수료),
		  SUM(수입예외_임차),  SUM(수입예외_시책),  SUM(수입예외_기타), SUM(수입예외_계),
		  SUM(전체지급수수료), SUM(지급예외_계),    SUM(대차금액)
     FROM #트리 
    WHERE ISNULL(사원코드,'') <> ''
	  AND ISNULL(본부코드,'') <> ''
   GROUP BY 본부코드 

   --4-2. 지사 합계금액 저장
   INSERT INTO #트리(자신, 코드, 상위, 명칭, 본부코드, 본부명, 지사코드, 지사명, 지점코드, 지점명, 센터코드, 센터명, 팀코드, 팀명,
                     생보수입수수료, 손보수입수수료, 전체수입수수료,
					 수입예외_임차, 수입예외_시책, 수입예외_기타, 수입예외_계,
                     전체지급수수료, 지급예외_계, 대차금액) 
   SELECT 2 AS 자신, '2'+지사코드 AS 코드, 1 AS 상위, MAX(지사명) AS 명칭, 
          본부코드, MAX(본부명) AS 본부명, 
		  지사코드, MAX(지사명) AS 지사명, 
		  '' AS 지점코드, '' AS 지점명, 
		  '' AS 센터코드, '' AS 센터명, 
		  '' AS 팀코드,   '' AS 팀명,
          SUM(생보수입수수료), SUM(손보수입수수료), SUM(전체수입수수료),
		  SUM(수입예외_임차),  SUM(수입예외_시책),  SUM(수입예외_기타), SUM(수입예외_계),
		  SUM(전체지급수수료), SUM(지급예외_계),    SUM(대차금액)
     FROM #트리 
    WHERE ISNULL(사원코드,'') <> ''
	  AND ISNULL(본부코드,'') <> ''
	  AND ISNULL(지사코드,'') <> ''
   GROUP BY 본부코드, 지사코드 

   --4-3. 지점 합계금액 저장
   INSERT INTO #트리(자신, 코드, 상위, 명칭, 본부코드, 본부명, 지사코드, 지사명, 지점코드, 지점명, 센터코드, 센터명, 팀코드, 팀명,
                     생보수입수수료, 손보수입수수료, 전체수입수수료,
					 수입예외_임차, 수입예외_시책, 수입예외_기타, 수입예외_계,
                     전체지급수수료, 지급예외_계, 대차금액) 
   SELECT 3 AS 자신, '3'+지점코드 AS 코드, 2 AS 상위, MAX(지점명) AS 명칭, 
          본부코드, MAX(본부명) AS 본부명, 
		  지사코드, MAX(지사명) AS 지사명, 
		  지점코드, MAX(지점명) AS 지점명, 
		  '' AS 센터코드, '' AS 센터명, 
		  '' AS 팀코드,   '' AS 팀명,
          SUM(생보수입수수료), SUM(손보수입수수료), SUM(전체수입수수료),
		  SUM(수입예외_임차),  SUM(수입예외_시책),  SUM(수입예외_기타), SUM(수입예외_계),
		  SUM(전체지급수수료), SUM(지급예외_계),    SUM(대차금액)
     FROM #트리 
    WHERE ISNULL(사원코드,'') <> ''
	  AND ISNULL(본부코드,'') <> ''
	  AND ISNULL(지사코드,'') <> ''
	  AND ISNULL(지점코드,'') <> ''
   GROUP BY 본부코드, 지사코드, 지점코드 

   --4-4. 센터 합계금액 저장
   INSERT INTO #트리(자신, 코드, 상위, 명칭, 본부코드, 본부명, 지사코드, 지사명, 지점코드, 지점명, 센터코드, 센터명, 팀코드, 팀명,
                     생보수입수수료, 손보수입수수료, 전체수입수수료,
					 수입예외_임차, 수입예외_시책, 수입예외_기타, 수입예외_계,
                     전체지급수수료, 지급예외_계, 대차금액) 
   SELECT 4 AS 자신, '4'+센터코드 AS 코드, 3 AS 상위, MAX(센터명) AS 명칭, 
          본부코드, MAX(본부명) AS 본부명, 
		  지사코드, MAX(지사명) AS 지사명, 
		  지점코드, MAX(지점명) AS 지점명, 
		  센터코드, MAX(센터명) AS 센터명,
		  '' AS 팀코드, '' AS 팀명,
          SUM(생보수입수수료), SUM(손보수입수수료), SUM(전체수입수수료),
		  SUM(수입예외_임차),  SUM(수입예외_시책),  SUM(수입예외_기타), SUM(수입예외_계),
		  SUM(전체지급수수료), SUM(지급예외_계),    SUM(대차금액)
     FROM #트리 
    WHERE ISNULL(사원코드,'') <> ''
	  AND ISNULL(본부코드,'') <> ''
	  AND ISNULL(지사코드,'') <> ''
	  AND ISNULL(지점코드,'') <> ''
	  AND ISNULL(센터코드,'') <> ''
   GROUP BY 본부코드, 지사코드, 지점코드, 센터코드 

   --4-4. 팀 합계금액 저장
   INSERT INTO #트리(자신, 코드, 상위, 명칭, 본부코드, 본부명, 지사코드, 지사명, 지점코드, 지점명, 센터코드, 센터명, 팀코드, 팀명,
                     생보수입수수료, 손보수입수수료, 전체수입수수료,
					 수입예외_임차, 수입예외_시책, 수입예외_기타, 수입예외_계,
                     전체지급수수료, 지급예외_계, 대차금액) 
   SELECT 5 AS 자신, '5'+팀코드 AS 코드, 4 AS 상위, MAX(팀명) AS 명칭, 
          본부코드, MAX(본부명) AS 본부명, 
		  지사코드, MAX(지사명) AS 지사명, 
		  지점코드, MAX(지점명) AS 지점명, 
		  센터코드, MAX(센터명) AS 센터명,
		  팀코드,   MAX(팀명)   AS 팀명,
          SUM(생보수입수수료), SUM(손보수입수수료), SUM(전체수입수수료),
		  SUM(수입예외_임차),  SUM(수입예외_시책),  SUM(수입예외_기타), SUM(수입예외_계),
		  SUM(전체지급수수료), SUM(지급예외_계),    SUM(대차금액)
     FROM #트리 
    WHERE ISNULL(사원코드,'') <> ''
	  AND ISNULL(본부코드,'') <> ''
	  AND ISNULL(지사코드,'') <> ''
	  AND ISNULL(지점코드,'') <> ''
	  AND ISNULL(센터코드,'') <> ''
	  AND ISNULL(팀코드,'') <> ''
   GROUP BY 본부코드, 지사코드, 지점코드, 센터코드, 팀코드 
  /**************************************************************************************************************
                                   조직 합계 구하기. (끝)
   **************************************************************************************************************/
   	
   --1.결과값이 없는 조직도 저장
   INSERT #트리 (자신, 코드, 상위, 명칭, 본부코드, 본부명, 지사코드, 지사명, 지점코드, 지점명, 센터코드, 센터명, 팀코드, 팀명)
   SELECT A.자신, A.코드, A.상위, A.명칭, A.본부코드, A.본부명, A.지사코드, A.지사명, A.지점코드, A.지점명, A.센터코드, A.센터명, A.팀코드, A.팀명
     FROM #조직도 A
	 WHERE NOT EXISTS(SELECT * 
	                    FROM #트리 
					   WHERE 본부코드 = A.본부코드 AND 지사코드 = A.지사코드 
					     AND 지점코드 = A.지점코드 AND 센터코드 = A.센터코드 
						 AND 팀코드 = A.팀코드)

   --2.결과조회(자신 = 99 : FC 자료, 나머지는 조직 정보)
   SELECT *, 
          (CASE WHEN ISNULL(사원코드,'') = ''  THEN SUBSTRING(코드,1,1) 
		      
		        ELSE 자신
                   -- CASE WHEN (본부코드 <> '' AND 지사코드 =  '' AND 지점코드 =  '' AND 팀코드 =  '')  THEN 1 
                   --      WHEN (본부코드 <> '' AND 지사코드 <> '' AND 지점코드 =  '' AND 팀코드 =  '')  THEN 2
                   --      WHEN (본부코드 <> '' AND 지사코드 <> '' AND 지점코드 <> '' AND 팀코드 =  '')  THEN 3
                   --      WHEN (본부코드 <> '' AND 지사코드 <> '' AND 지점코드 <> '' AND 팀코드 <> '')  THEN 4
                    --END
                END) AS 레벨
        ,(select 고유번호 from 사원마스터 (nolock) where 사원코드 = #트리.사원코드) as 고유번호
     FROM #트리
--	WHERE 자신 <> 99  --(자신 = 99 : FC 자료, 나머지는 조직 정보)	
    ORDER BY 본부코드,지사코드,지점코드,센터코드,팀코드,자신,상위


  DROP TABLE #조직;
  DROP TABLE #조직도;
  DROP TABLE #본부;
  DROP TABLE #지사;
  DROP TABLE #지점;
  DROP TABLE #센터;
  DROP TABLE #팀;
  /**************************************************************************************************************
                                   기본조회. (끝)
   **************************************************************************************************************/ 
END
