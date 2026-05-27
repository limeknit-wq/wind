



-- MIP = 월납P  ,  3월납P/3 , 6,  연납P/12, 일시납P * commission Rate
-- MC = 성적
-- 비월납, 일시납 => 보험료를 넣어준다.


/*********************************************************************
-- Author:      Y.H.Y
-- Create date: 2019-04-18
-- Description: 월별영업실적 조회

-- 수정자 : 백성흠
   참고사항 : 조회년월 : ~ 2019.05 월 까지 : 계약마스터 기반
                         2019.06월 ~  부터 : 신계약마스터 기반 (접수/정산)

-- exec P_SalesRecord_월별영업실적_조회 '0000000001','201905','A','',''
**********************************************************************/
CREATE PROCEDURE [dbo].[P_SalesRecord_월별영업실적_조회]
@점포코드		AS VARCHAR(10)
,@조회년월		AS VARCHAR(6)
,@마감기준		AS VARCHAR(1)
,@사원코드		AS VARCHAR(10)=''
,@사원명		AS VARCHAR(40)=''

AS
BEGIN
 SET NOCOUNT ON;

 DECLARE @접수구분 VARCHAR(10) = ''

 SET @점포코드 = ISNULL(@점포코드,'');
	
 IF @사원코드 IS NULL SET @사원코드 = '';
 IF @사원명 IS NULL   SET @사원명 = '';

 IF (@마감기준 = 'S')  -- 정산마감
 BEGIN
	 IF EXISTS(SELECT 1 FROM 신계약마스터 (NOLOCK) WHERE LEFT(계약일자,6) = @조회년월 AND 접수상태 = '정산')
	     SET @접수구분 = '정산'
	 ELSE 
	     SET @접수구분 = '접수'
  END
  ELSE 
      SET @접수구분 = '접수' 

-- 임시테이블
-------------------------------------------//시작		 
-- 집계대상자만 가지고 작업
create table #tmp_업적현황_마스터( 
사원코드        varchar(10) not null,
사원명          varchar(50) null,
직상점포코드    varchar(10) null,
재적대상여부    varchar(1) null,
가동재적여부    varchar(1) null,
업적대상여부    varchar(1) null
)

CREATE TABLE #TMP_신계약( 
사원코드        VARCHAR(10) NULL,
보험사코드      VARCHAR(10) NULL,
보종코드        VARCHAR(10) NULL,
생손보구분      VARCHAR(1) NULL,
납입방법        VARCHAR(20) NULL,
건수            FLOAT DEFAULT 0,
납입보험료      NUMERIC(18,0) DEFAULT 0,
MIP             NUMERIC(18,0) DEFAULT 0,
MC              NUMERIC(18,0) DEFAULT 0
)
-------------------------------------------//끝


   --1. 집계대상자만 가지고 작업
   INSERT INTO #TMP_업적현황_마스터(사원코드, 사원명, 직상점포코드,재적대상여부, 가동재적여부, 업적대상여부) 
   SELECT 사원코드, 사원명, 직상점포코드, 재적대상여부, 가동재적여부, 업적대상여부 
     FROM dbo.F_재적기준(@점포코드,@조회년월) A
    WHERE (CASE WHEN @사원코드 = '' THEN '1' ELSE A.사원코드 END)
        = (CASE WHEN @사원코드 = '' THEN '1' ELSE @사원코드  END)

   /************************************************************************************
           2.신계약 건수, MIP, MC 집계 (최초 모집 시점 계약상태로 집계) - 시작
   ************************************************************************************/
   IF @조회년월 <= '201905'
   BEGIN
        INSERT #TMP_신계약(사원코드,보험사코드,보종코드,생손보구분,납입방법,건수,납입보험료,MIP,MC)
		SELECT	SH.사원코드
			   ,SH.보험사코드
			   ,G.보종코드
			   ,(CASE WHEN LEFT(SH.보험사코드, 4) = 'ISR1' THEN 'L' ELSE 'N' END) AS 생손보구분
			   ,G.납입주기 AS 납입방법
			   ,SUM(1 * (SH.공유율 / 100.0)) AS 건수
			   ,ISNULL(SUM(ROUND((H.납입보험료) * (SH.공유율 / 100), 0)), 0) AS 납입보험료
			   ,ISNULL(SUM((
			   			ROUND((CASE	G.납입주기	WHEN '월납' THEN H.납입보험료
			   									WHEN '2월납'	THEN FLOOR(H.납입보험료 / 2)
			   									WHEN '3월납'	THEN FLOOR(H.납입보험료 / 3)
			   									WHEN '4월납'	THEN FLOOR(H.납입보험료 / 4)
			   									WHEN '6월납'	THEN FLOOR(H.납입보험료 / 6)
			   									WHEN '8월납'	THEN FLOOR(H.납입보험료 / 8)
			   									WHEN '36회납'	THEN FLOOR(H.납입보험료 / 36)
			   									WHEN '연납'		THEN FLOOR(H.납입보험료 / 12)
			   									WHEN '년납'		THEN FLOOR(H.납입보험료 / 12)
			   									WHEN '일시납'	THEN FLOOR(H.납입보험료 / 100)
			   									ELSE 0 END) * (SH.공유율 / 100), 0)
			   			)), 0) AS MIP
			   ,ISNULL(SUM((ROUND((H.MC_1차년도 * (SH.공유율 / 100)), 0))), 0) AS MC
		  FROM 계약마스터 AS G
			   INNER JOIN 수수료공유자 AS SH (NOLOCK) ON G.증권번호 = SH.증권번호 AND G.보험사코드 = SH.보험사코드
			   INNER JOIN 계약상태이력 AS H  (NOLOCK) ON G.증권번호 = H.증권번호 AND G.보험사코드 = H.보험사코드
					                                 AND H.일련번호 = (SELECT MIN(H2.일련번호)
					                                 			         FROM 계약상태이력 AS H2 (NOLOCK)
					                                 			        WHERE H2.보험사코드 = H.보험사코드
					                                 			          AND H2.증권번호 = H.증권번호
					                                 			          AND H2.계약상태 = 'C01'
					                                 		              AND H2.계약상세상태 = '001'   -- 신계약 시점 자료기준
																		  AND H2.회차 = 1
					                                 		            )
              INNER JOIN #tmp_업적현황_마스터 AS hu ON SH.사원코드 = hu.사원코드
		WHERE G.계약일자 LIKE @조회년월+'%'
		  AND G.계약상태 NOT IN ('C02', 'C04')  --청약철회(C02),반송(C04) 제외
		  AND ISNULL(G.계약이관구분, '') <> '01' -- 타사 이관은 집계하지 않음
		GROUP BY SH.사원코드, SH.보험사코드, G.보종코드, G.납입주기
   END
   ELSE
   BEGIN
        INSERT #TMP_신계약(사원코드,보험사코드,보종코드,생손보구분,납입방법,건수,납입보험료,MIP,MC)
		SELECT	SH.사원코드
			   ,SH.보험사코드
			   ,A.보종코드
			   ,(CASE WHEN LEFT(SH.보험사코드, 4) = 'ISR1' THEN 'L' ELSE 'N' END) AS 생손보구분
			   ,A.납입방법
			   ,SUM(1 * (SH.공유율 / 100.0)) AS 건수
			   ,ISNULL(SUM(ROUND((A.원보험료) * (SH.공유율 / 100), 0)), 0) AS 납입보험료
			   ,ISNULL(SUM((
			   			ROUND((CASE	A.납입방법	WHEN '월납'     THEN A.원보험료
			   									WHEN '2월납'	THEN FLOOR(A.원보험료 / 2)
			   									WHEN '3월납'	THEN FLOOR(A.원보험료 / 3)
			   									WHEN '4월납'	THEN FLOOR(A.원보험료 / 4)
			   									WHEN '6월납'	THEN FLOOR(A.원보험료 / 6)
			   									WHEN '8월납'	THEN FLOOR(A.원보험료 / 8)
			   									WHEN '36회납'	THEN FLOOR(A.원보험료 / 36)
			   									WHEN '연납'		THEN FLOOR(A.원보험료 / 12)
			   									WHEN '년납'		THEN FLOOR(A.원보험료 / 12)
			   									WHEN '일시납'	THEN FLOOR(A.원보험료 / 100)
			   									ELSE 0 END) * (SH.공유율 / 100), 0)
			   			)), 0) AS MIP
			   ,ISNULL(SUM((ROUND((A.MC_1차년도 * (SH.공유율 / 100)), 0))), 0) AS MC
		  FROM 신계약마스터  A
		       INNER JOIN 수수료공유자 AS SH (NOLOCK) ON A.증권번호 = SH.증권번호 AND A.보험사코드 = SH.보험사코드
			   INNER JOIN #tmp_업적현황_마스터 AS hu  ON SH.사원코드 = hu.사원코드
		 WHERE A.계약일자 LIKE @조회년월+'%'
		   AND A.접수상태 = @접수구분
		 GROUP BY SH.사원코드, SH.보험사코드, A.보종코드, A.납입방법			
   END

   --결과저장		
   SELECT	 ORG.본부
			,MAX(ORG.본부명) AS 본부명
			,ORG.지점
			,MAX(ORG.지점명) AS 지점명
			,ORG.팀
			,MAX(ORG.팀명)   AS 팀명
			,A.사원코드
			,MAX(HU.사원명)  AS 사원명
			,ORG.순서3
			,99 AS 순서4
			--METLIFE,	보험사코드(ISR112) : METLIFE
			,SUM(CASE WHEN A.보험사코드 = 'ISR112'																			THEN A.건수			ELSE 0 END) AS met_건수		
			,SUM(CASE WHEN A.보험사코드 = 'ISR112'																			THEN A.MC			ELSE 0 END) AS met_MC
			,SUM(CASE WHEN A.보험사코드 = 'ISR112' AND A.납입방법 = '월납'													THEN A.MIP			ELSE 0 END) AS met_MIP
			,SUM(CASE WHEN A.보험사코드 = 'ISR112' AND A.납입방법 NOT IN ('월납','일시납')									THEN A.납입보험료	ELSE 0 END) AS met_비월납
			,SUM(CASE WHEN A.보험사코드 = 'ISR112' AND A.납입방법 = '일시납'												THEN A.납입보험료	ELSE 0 END) AS met_일시납

			--타생보, STR_RELATION2(L:생보, N:손보)
			,SUM(CASE WHEN A.보험사코드 <> 'ISR112' AND A.보험사코드 LIKE 'ISR1%'											THEN A.건수			ELSE 0 END) AS 타생보_건수
			,SUM(CASE WHEN A.보험사코드 <> 'ISR112' AND A.보험사코드 LIKE 'ISR1%'											THEN A.MC			ELSE 0 END) AS 타생보_MC
			,SUM(CASE WHEN A.보험사코드 <> 'ISR112' AND A.보험사코드 LIKE 'ISR1%' AND A.납입방법 = '월납'					THEN A.MIP			ELSE 0 END) AS 타생보_MIP
			,SUM(CASE WHEN A.보험사코드 <> 'ISR112' AND A.보험사코드 LIKE 'ISR1%' AND A.납입방법 NOT IN ('월납','일시납')	THEN A.납입보험료	ELSE 0 END) AS 타생보_비월납
			,SUM(CASE WHEN A.보험사코드 <> 'ISR112' AND A.보험사코드 LIKE 'ISR1%' AND A.납입방법 = '일시납'					THEN A.납입보험료	ELSE 0 END) AS 타생보_일시납
	  
			--생보 합계, STR_RELATION2(L:생보, N:손보)
			,SUM(CASE WHEN A.보험사코드 LIKE 'ISR1%'																		THEN A.건수			ELSE 0 END) AS 생보_건수 
			,SUM(CASE WHEN A.보험사코드 LIKE 'ISR1%'																		THEN A.MC			ELSE 0 END) AS 생보_MC 
			,SUM(CASE WHEN A.보험사코드 LIKE 'ISR1%' AND A.납입방법 = '월납'												THEN A.MIP			ELSE 0 END) AS 생보_MIP 
			,SUM(CASE WHEN A.보험사코드 LIKE 'ISR1%' AND A.납입방법 NOT IN ('월납','일시납')								THEN A.납입보험료	ELSE 0 END) AS 생보_비월납
			,SUM(CASE WHEN A.보험사코드 LIKE 'ISR1%' AND A.납입방법 = '일시납'												THEN A.납입보험료	ELSE 0 END) AS 생보_일시납 
	  
			--손보 합계, STR_RELATION2(L:생보, N:손보) : 장기+일반 포함
			,SUM(CASE WHEN A.보험사코드 LIKE 'ISR2%' AND 보종코드 NOT IN ('자차')											THEN A.건수			ELSE 0 END) AS 손보_건수 
			,SUM(CASE WHEN A.보험사코드 LIKE 'ISR2%' AND A.납입방법 = '월납' AND 보종코드 NOT IN ('자차')					THEN A.MIP			ELSE 0 END) AS 손보_MIP
			,SUM(CASE WHEN A.보험사코드 LIKE 'ISR2%' AND A.납입방법 NOT IN ('월납','일시납') AND 보종코드 NOT IN ('자차')	THEN A.납입보험료	ELSE 0 END) AS 손보_비월납
			,SUM(CASE WHEN A.보험사코드 LIKE 'ISR2%' AND A.납입방법 = '일시납' AND 보종코드 NOT IN ('자차')					THEN A.납입보험료	ELSE 0 END) AS 손보_일시납

			-- 자동차 합계 보종 : 자차
			,SUM(CASE WHEN A.보험사코드 LIKE 'ISR2%' AND A.보종코드 IN ('자차')												THEN A.건수			ELSE 0 END) AS 자동차_건수  
			,SUM(CASE WHEN A.보험사코드 LIKE 'ISR2%' AND A.보종코드 IN ('자차')												THEN A.납입보험료	ELSE 0 END) AS 자동차_보험료
     INTO   #tmp_결과_전체
     FROM	#TMP_신계약 AS A
			INNER JOIN #tmp_업적현황_마스터 AS hu ON A.사원코드 = hu.사원코드 
			INNER JOIN F_ORG_TopDown(@점포코드) AS ORG ON hu.직상점포코드 = ORG.점포코드
     GROUP BY ORG.본부, ORG.지점, ORG.팀, A.사원코드, ORG.순서3
	 --ORDER BY ORG.순서3
			 

   -- 0. 회사전체값 계산
   select ' 전체 ' AS 본부명, '' AS 지점명, '' AS 팀명, '' AS 사원명, '' AS 사원코드, '' AS 점포코드, CONVERT(NUMERIC(18, 0), 0) AS 순서3
          ,0 AS 순서4

		  --METLIFE
		  , SUM(met_건수)   AS met_건수
		  , SUM(met_MC)     AS met_MC
		  , SUM(met_MIP)    AS met_MIP
		  , SUM(met_비월납) AS met_비월납
		  , SUM(met_일시납) AS met_일시납
		  
		  --타생보
		  , SUM(타생보_건수)   AS 타생보_건수
		  , SUM(타생보_MC)     AS 타생보_MC
		  , SUM(타생보_MIP)    AS 타생보_MIP
		  , SUM(타생보_비월납) AS 타생보_비월납
		  , SUM(타생보_일시납) AS 타생보_일시납
	  	  
		  --생보 합계
		  , SUM(생보_건수)   AS 생보_건수
		  , SUM(생보_MC)     AS 생보_MC
		  , SUM(생보_MIP)    AS 생보_MIP
		  , SUM(생보_비월납) AS 생보_비월납
		  , SUM(생보_일시납) AS 생보_일시납
	  	  
		  --손보 합계
		  , SUM(손보_건수)   AS 손보_건수 
		  , SUM(손보_MIP)	 AS 손보_MIP
		  , SUM(손보_비월납) AS 손보_비월납
		  , SUM(손보_일시납) AS 손보_일시납
		  
          -- 자동차 합계
		  , SUM(자동차_건수)   AS 자동차_건수
	      , SUM(자동차_보험료) AS 자동차_보험료
    into #회사	
    from #tmp_결과_전체
			
   -- 1. 본부
   select 본부명, '' AS 지점명, '' AS 팀명, '' AS 사원명, '' AS 사원코드, 본부 AS 점포코드, CONVERT(NUMERIC(18, 0), 0) AS 순서3
		  ,1 AS 순서4

		  --METLIFE
		  , SUM(met_건수)   AS met_건수
		  , SUM(met_MC)     AS met_MC
		  , SUM(met_MIP)    AS met_MIP
		  , SUM(met_비월납) AS met_비월납
		  , SUM(met_일시납) AS met_일시납
		  
          --타생보
          , SUM(타생보_건수)   AS 타생보_건수
          , SUM(타생보_MC)     AS 타생보_MC
          , SUM(타생보_MIP)    AS 타생보_MIP
          , SUM(타생보_비월납) AS 타생보_비월납
          , SUM(타생보_일시납) AS 타생보_일시납
	  
          --생보 합계
          , SUM(생보_건수)   AS 생보_건수
          , SUM(생보_MC)     AS 생보_MC
          , SUM(생보_MIP)    AS 생보_MIP
          , SUM(생보_비월납) AS 생보_비월납
          , SUM(생보_일시납) AS 생보_일시납
          
          --손보 합계
          , SUM(손보_건수)   AS 손보_건수 
          , SUM(손보_MIP)	 AS 손보_MIP
          , SUM(손보_비월납) AS 손보_비월납
          , SUM(손보_일시납) AS 손보_일시납
          
          -- 자동차 합계
          , SUM(자동차_건수)   AS 자동차_건수
          , SUM(자동차_보험료) AS 자동차_보험료
	 into #본부	
	 from #tmp_결과_전체
	 group by 본부, 본부명
			  
   --0.순서 UPDATE
   UPDATE A
      SET 순서3 = B.순서3
     FROM #본부 AS A
          INNER JOIN 점포마스터 AS B (NOLOCK) ON A.점포코드 = B.점포코드

   --2. 지점
   select 본부명, 지점명, '' AS 팀명, '' AS 사원명, '' AS 사원코드, 지점 AS 점포코드, CONVERT(NUMERIC(18, 0), 0) AS 순서3
          ,2 AS 순서4

          --METLIFE
          , SUM(met_건수)   AS met_건수
          , SUM(met_MC)     AS met_MC
          , SUM(met_MIP)    AS met_MIP
          , SUM(met_비월납) AS met_비월납
          , SUM(met_일시납) AS met_일시납
          
          --타생보
          , SUM(타생보_건수)   AS 타생보_건수
          , SUM(타생보_MC)     AS 타생보_MC
          , SUM(타생보_MIP)    AS 타생보_MIP
          , SUM(타생보_비월납) AS 타생보_비월납
          , SUM(타생보_일시납) AS 타생보_일시납
          
          --생보 합계
          , SUM(생보_건수)   AS 생보_건수
          , SUM(생보_MC)     AS 생보_MC
          , SUM(생보_MIP)    AS 생보_MIP
          , SUM(생보_비월납) AS 생보_비월납
          , SUM(생보_일시납) AS 생보_일시납
          
          --손보 합계
          , SUM(손보_건수)   AS 손보_건수 
          , SUM(손보_MIP)	 AS 손보_MIP
          , SUM(손보_비월납) AS 손보_비월납
          , SUM(손보_일시납) AS 손보_일시납
          
          -- 자동차 합계
          , SUM(자동차_건수)   AS 자동차_건수
          , SUM(자동차_보험료) AS 자동차_보험료
	 into #지점	
	 from #tmp_결과_전체 
	 where 지점 <> ''
	 group by  본부명,지점명, 지점 
			 
   --  순서 UPDATE
   UPDATE A
      SET 순서3 = B.순서3
     FROM #지점 AS A
          INNER JOIN 점포마스터 AS B (NOLOCK) ON A.점포코드 = B.점포코드

   --3. 팀
   select 본부명, 지점명, 팀명, '' AS 사원명, '' AS 사원코드, 팀 AS 점포코드, CONVERT(NUMERIC(18, 0), 0) AS 순서3
		  ,3 AS 순서4

          --METLIFE
          , SUM(met_건수)   AS met_건수
          , SUM(met_MC)     AS met_MC
          , SUM(met_MIP)    AS met_MIP
          , SUM(met_비월납) AS met_비월납
          , SUM(met_일시납) AS met_일시납
          
          --타생보
          , SUM(타생보_건수)   AS 타생보_건수
          , SUM(타생보_MC)     AS 타생보_MC
          , SUM(타생보_MIP)    AS 타생보_MIP
          , SUM(타생보_비월납) AS 타생보_비월납
          , SUM(타생보_일시납) AS 타생보_일시납
          
          --생보 합계
          , SUM(생보_건수)   AS 생보_건수
          , SUM(생보_MC)     AS 생보_MC
          , SUM(생보_MIP)    AS 생보_MIP
          , SUM(생보_비월납) AS 생보_비월납
          , SUM(생보_일시납) AS 생보_일시납
          
          --손보 합계
          , SUM(손보_건수)   AS 손보_건수 
          , SUM(손보_MIP)	 AS 손보_MIP
          , SUM(손보_비월납) AS 손보_비월납
          , SUM(손보_일시납) AS 손보_일시납
          
          -- 자동차 합계
          , SUM(자동차_건수)   AS 자동차_건수
          , SUM(자동차_보험료) AS 자동차_보험료
     into #팀	
     from #tmp_결과_전체 
     where 팀 <> ''
     group by  본부명,지점명, 팀명, 팀
			  
   -- 팀 순서 UPDATE
   UPDATE A
      SET 순서3 = B.순서3
     FROM #팀 AS A
          INNER JOIN 점포마스터 AS B (NOLOCK) ON A.점포코드 = B.점포코드

   -- 4. FP
   select 본부명, 지점명, 팀명, 사원명, 사원코드, 팀 AS 점포코드, CONVERT(NUMERIC(18, 0), 0) AS 순서3
		  ,4 AS 순서4

          --METLIFE
          , SUM(met_건수)   AS met_건수
          , SUM(met_MC)     AS met_MC
          , SUM(met_MIP)    AS met_MIP
          , SUM(met_비월납) AS met_비월납
          , SUM(met_일시납) AS met_일시납
          
          --타생보
          , SUM(타생보_건수)   AS 타생보_건수
          , SUM(타생보_MC)     AS 타생보_MC
          , SUM(타생보_MIP)    AS 타생보_MIP
          , SUM(타생보_비월납) AS 타생보_비월납
          , SUM(타생보_일시납) AS 타생보_일시납
          
          --생보 합계
          , SUM(생보_건수)   AS 생보_건수
          , SUM(생보_MC)     AS 생보_MC
          , SUM(생보_MIP)    AS 생보_MIP
          , SUM(생보_비월납) AS 생보_비월납
          , SUM(생보_일시납) AS 생보_일시납
          
          --손보 합계
          , SUM(손보_건수)   AS 손보_건수 
          , SUM(손보_MIP)	 AS 손보_MIP
          , SUM(손보_비월납) AS 손보_비월납
          , SUM(손보_일시납) AS 손보_일시납
          
           -- 자동차 합계
          , SUM(자동차_건수)   AS 자동차_건수
          , SUM(자동차_보험료) AS 자동차_보험료
      into #FP	
      from #tmp_결과_전체 
      where 팀 <> ''
      group by  본부명,지점명, 팀명, 팀, 사원명, 사원코드 
			  
     -- FP 순서 UPDATE
     UPDATE	A
        SET	순서3 = B.순서3
       FROM	#FP AS A
             INNER JOIN 점포마스터 AS B (NOLOCK) ON A.점포코드 = B.점포코드


   --최종 결과
   SELECT *,'1' AS sup_본부, '1' AS sup_지점, '1' AS sup_팀
     FROM (
			SELECT	*
			FROM	#본부
			UNION ALL
			SELECT	*
			FROM	#지점
			UNION ALL
			SELECT	*
			FROM	#팀
			UNION ALL
			SELECT	*
			FROM	#FP
			UNION ALL
			SELECT	*	
			FROM	#회사  
			) AS AA
     ORDER BY 순서3, 순서4	--순서4 로 조회기준(본부별,지점별,Mento별,Fp별) 처리	
	
    --월별영업실적 조회 ------------------------------//끝
END


