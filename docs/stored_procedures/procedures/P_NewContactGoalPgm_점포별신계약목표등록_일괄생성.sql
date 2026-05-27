-- =============================================
-- Author:		S.H.J
-- Create date: 2016.10.21
-- Description:	점포별신계약목표등록
-- 변경일   :   2011.11.22 
-- 변경자   :   조상인
-- 변경이력	:	직전3개월 실적의 평균으로 계산 

-- EXEC P_NewContactGoalPgm_점포별신계약목표등록_일괄생성 '0000000011','201605' 
-- =============================================
CREATE PROCEDURE [dbo].[P_NewContactGoalPgm_점포별신계약목표등록_일괄생성]
@점포코드		AS NVARCHAR(10)
,@업적년월		AS	NVARCHAR(6)		--업적년월

AS
BEGIN

	SET NOCOUNT ON;

	
/* 직전 3개월을 만들기 위한 함수 셋팅   */
DECLARE @DT_FROM AS NVARCHAR(6)  --시작일 추가 조상인 2011.11.22 
DECLARE @DT_TO AS NVARCHAR(6)    --마지막일 추가 조상인 2011.11.22 

SET @DT_FROM = SUBSTRING(REPLACE(CONVERT (NCHAR(10),dateadd(Month,-3,@업적년월+'01'),126),'-',''),1,6);
SET @DT_TO = SUBSTRING(REPLACE(CONVERT (NCHAR(10),dateadd(Month,-1,@업적년월+'01'),126),'-',''),1,6);

	SELECT	(CASE WHEN A.점포레벨 = 5 THEN CONVERT(VARCHAR(MAX),(ROW_NUMBER() OVER(PARTITION BY A.점포레벨 ORDER BY A.순서3))) ELSE '' END) AS [NO]
	,		@업적년월										AS 업적년월
	,		(CASE WHEN A.점포레벨 = '0' THEN '0000000001' 
			ELSE CASE WHEN A.점포레벨 = '2' THEN A.CD_REGION 
			ELSE CASE WHEN A.점포레벨 = '4' THEN A.CD_DIVISION
			ELSE CASE WHEN A.점포레벨 = '5' THEN A.CD_BRANCH END END END END)	AS 점포코드

	,		(CASE WHEN A.점포레벨 < '5' THEN '' ELSE A.NM_BRANCH END)	AS 점포명

	,		A.CD_REGION															AS 본부										 
	,		A.NM_REGION   														AS 본부명

	,		A.CD_DIVISION														AS 지사
	,		A.NM_DIVISION														AS 지사명

	,		A.CD_BRANCH															AS 지점
	,		A.NM_BRANCH															AS 지점명

	,		A.순서3
	,		A.점포레벨

	,		ISNULL(B.ISR101_MONTHP, 0)											AS 교보생명
	,		ISNULL(B.ISR102_MONTHP, 0)											AS 동부생명
	,		ISNULL(B.ISR103_MONTHP, 0)											AS 동양생명
	,		ISNULL(B.ISR104_MONTHP, 0)											AS 흥국생명
	,		ISNULL(B.ISR105_MONTHP, 0)											AS KDB생명
	,		ISNULL(B.ISR106_MONTHP, 0)											AS 미래에셋
	,		ISNULL(B.ISR107_MONTHP, 0)											AS 한화생명
	,		ISNULL(B.ISR108_MONTHP, 0)											AS 삼성생명
	,		ISNULL(B.ISR109_MONTHP, 0)											AS AIA생명
	,		ISNULL(B.ISR110_MONTHP, 0)											AS 알리안츠생명
	,		ISNULL(B.ISR111_MONTHP, 0)											AS 신한생명
	,		ISNULL(B.ISR112_MONTHP, 0)											AS 메트라이프생명
	,		ISNULL(B.ISR113_MONTHP, 0)											AS DGB생명
	,		ISNULL(B.ISR114_MONTHP, 0)											AS 라이나생명
	,		ISNULL(B.ISR115_MONTHP, 0)											AS PCA생명
	,		ISNULL(B.ISR116_MONTHP, 0)											AS 농협생명
	,		ISNULL(B.ISR117_MONTHP, 0)											AS 현대라이프
	,		ISNULL(B.ISR118_MONTHP, 0)											AS ING생명
	,		ISNULL(B.ISR119_MONTHP, 0)											AS KB생명
														
	,		ISNULL(B.ISR201_MONTHP, 0)											AS KB손보
	,		ISNULL(B.ISR202_MONTHP, 0)											AS 동부화재
	,		ISNULL(B.ISR203_MONTHP, 0)											AS MG손보
	,		ISNULL(B.ISR204_MONTHP, 0)											AS AIG손보
	,		ISNULL(B.ISR205_MONTHP, 0)											AS 메리츠화재
	,		ISNULL(B.ISR206_MONTHP, 0)											AS 한화손보
	,		ISNULL(B.ISR207_MONTHP, 0)											AS 현대해상
	,		ISNULL(B.ISR208_MONTHP, 0)											AS 흥국화재
	,		ISNULL(B.ISR209_MONTHP, 0)											AS 롯데손보
	,		ISNULL(B.ISR210_MONTHP, 0)											AS 삼성화재
	,		ISNULL(B.ISR211_MONTHP, 0)											AS 농협손보

	FROM	(
			SELECT	점포코드
			,		(CASE WHEN 점포코드 = '0000000001' THEN '0000000001' ELSE ISNULL(본부, '') END) AS CD_REGION
			,		(CASE WHEN 점포코드 = '0000000001' THEN '회사전체' ELSE ISNULL(본부명, '') END)	AS NM_REGION
			,		ISNULL(지사, '')	AS CD_DIVISION
			,		ISNULL(지사명, '')	AS NM_DIVISION
			,		ISNULL(지점, '')	AS CD_BRANCH
			,		ISNULL(지점명, '')	AS NM_BRANCH
	 		,		점포레벨
			,		(CASE WHEN 점포코드 = '0000000001' THEN 0 ELSE 순서3 END)	AS 순서3

			FROM	점포마스터V			
					--OG_DEPT A
					--LEFT OUTER JOIN OG_DEPT B		ON	A.CD_DIVISION = B.CD_DEPT		--관리지사
					--LEFT OUTER JOIN OG_DEPT C		ON	B.CD_DIVISION = C.CD_DEPT		--지역본부
			WHERE	본부		<> '0000000010' --      (A.CD_DEPT = 'A000001' OR LEFT(A.CD_DEPT, 3) <> 'A00')
			AND		점포레벨	<>	'6'
			AND		실적포함여부 = 'T'
			AND		사용여부 = 'T'
			)	A

		
			LEFT OUTER JOIN	(
							SELECT	A.CD_BRANCH		-- 지점
							,		ISNULL(SUM(A.ISR101_MONTHP),0)	AS ISR101_MONTHP
							,		ISNULL(SUM(A.ISR102_MONTHP),0)	AS ISR102_MONTHP
							,		ISNULL(SUM(A.ISR103_MONTHP),0)	AS ISR103_MONTHP
							,		ISNULL(SUM(A.ISR104_MONTHP),0)	AS ISR104_MONTHP
							,		ISNULL(SUM(A.ISR105_MONTHP),0)	AS ISR105_MONTHP
							,		ISNULL(SUM(A.ISR106_MONTHP),0)	AS ISR106_MONTHP
							,		ISNULL(SUM(A.ISR107_MONTHP),0)	AS ISR107_MONTHP
							,		ISNULL(SUM(A.ISR108_MONTHP),0)	AS ISR108_MONTHP
							,		ISNULL(SUM(A.ISR109_MONTHP),0)	AS ISR109_MONTHP
							,		ISNULL(SUM(A.ISR110_MONTHP),0)	AS ISR110_MONTHP
							,		ISNULL(SUM(A.ISR111_MONTHP),0)	AS ISR111_MONTHP
							,		ISNULL(SUM(A.ISR112_MONTHP),0)	AS ISR112_MONTHP
							,		ISNULL(SUM(A.ISR113_MONTHP),0)	AS ISR113_MONTHP
							,		ISNULL(SUM(A.ISR114_MONTHP),0)	AS ISR114_MONTHP
							,		ISNULL(SUM(A.ISR115_MONTHP),0)	AS ISR115_MONTHP
							,		ISNULL(SUM(A.ISR116_MONTHP),0)	AS ISR116_MONTHP
							,		ISNULL(SUM(A.ISR117_MONTHP),0)	AS ISR117_MONTHP
							,		ISNULL(SUM(A.ISR118_MONTHP),0)	AS ISR118_MONTHP
							,		ISNULL(SUM(A.ISR119_MONTHP),0)	AS ISR119_MONTHP
							
							,		ISNULL(SUM(A.ISR201_MONTHP),0)	AS ISR201_MONTHP
							,		ISNULL(SUM(A.ISR202_MONTHP),0)	AS ISR202_MONTHP
							,		ISNULL(SUM(A.ISR203_MONTHP),0)	AS ISR203_MONTHP
							,		ISNULL(SUM(A.ISR204_MONTHP),0)	AS ISR204_MONTHP
							,		ISNULL(SUM(A.ISR205_MONTHP),0)	AS ISR205_MONTHP
							,		ISNULL(SUM(A.ISR206_MONTHP),0)	AS ISR206_MONTHP
							,		ISNULL(SUM(A.ISR207_MONTHP),0)	AS ISR207_MONTHP
							,		ISNULL(SUM(A.ISR208_MONTHP),0)	AS ISR208_MONTHP
							,		ISNULL(SUM(A.ISR209_MONTHP),0)	AS ISR209_MONTHP
							,		ISNULL(SUM(A.ISR210_MONTHP),0)	AS ISR210_MONTHP
							,		ISNULL(SUM(A.ISR211_MONTHP),0)	AS ISR211_MONTHP
							FROM	(
									SELECT	B.지점 			CD_BRANCH		-- 지점
									,		CASE WHEN A.보험사코드 = 'ISR101' THEN 
													  ISNULL(SUM(A.월납P),0) /
													 (SELECT CASE WHEN SUM(D.CNT) =0 THEN 1 ELSE  iSNULL(SUM(D.CNT),1) END AS CNT
													  FROM (
														   SELECT CASE WHEN  ISNULL(C.[MONTH],0) = 0 THEN 0 ELSE 1 END AS CNT
															 FROM ( 
																	SELECT B.CONTACTDT,B.ISRCORPCD,SUM(B.MONTHP) AS [MONTH] FROM (
																		 SELECT A.CONTACTDT,A.ISRCORPCD,A.MONTHP
																		  FROM (
																				SELECT SUBSTRING(A.계약일자,1,6) AS CONTACTDT, A.보험사코드 AS ISRCORPCD,
																					   CASE WHEN A.보험사코드 = 'ISR101'  THEN SUM(A.월납P) 					        
																						ELSE 0 END		AS MONTHP 
																				 FROM	계약_장기신계약업로드 A WITH(NOLOCK)  
																				WHERE A.계약일자 BETWEEN @DT_FROM AND  @DT_TO   
																				  AND A.보험사코드 ='ISR101'
																				  AND A.접수상태 = '접수'
																				GROUP BY	  A.보험사코드,A.계약일자
																			   ) A GROUP BY A.CONTACTDT,A.ISRCORPCD,A.MONTHP
																	) B GROUP BY B.CONTACTDT,B.ISRCORPCD 
															 ) C
														) D) 
											ELSE 0 END		AS ISR101_MONTHP
									,		CASE WHEN A.보험사코드 = 'ISR102' THEN 
													  ISNULL(SUM(A.월납P),0) /
													 (SELECT CASE WHEN SUM(D.CNT) =0 THEN 1 ELSE  iSNULL(SUM(D.CNT),1) END AS CNT
													  FROM (
														   SELECT CASE WHEN  ISNULL(C.[MONTH],0) = 0 THEN 0 ELSE 1 END AS CNT
															 FROM ( 
																	SELECT B.CONTACTDT,B.ISRCORPCD,SUM(B.MONTHP) AS [MONTH] FROM (
																		 SELECT A.CONTACTDT,A.ISRCORPCD,A.MONTHP
																		  FROM (
																				SELECT SUBSTRING(A.계약일자,1,6) AS CONTACTDT, A.보험사코드 AS ISRCORPCD,
																					   CASE WHEN A.보험사코드 = 'ISR102'  THEN SUM(A.월납P) 					        
																						ELSE 0 END		AS MONTHP 
																				 FROM	계약_장기신계약업로드 A WITH(NOLOCK) 
																				WHERE A.계약일자 BETWEEN @DT_FROM AND  @DT_TO   
																				  AND A.보험사코드 ='ISR102'
																				  AND A.접수상태 = '접수'
																				GROUP BY	  A.보험사코드,A.계약일자
																			   ) A GROUP BY A.CONTACTDT,A.ISRCORPCD,A.MONTHP
																	) B GROUP BY B.CONTACTDT,B.ISRCORPCD 
															 ) C
														) D) 
											ELSE 0 END		AS ISR102_MONTHP
									,		CASE WHEN A.보험사코드 = 'ISR103' THEN 
													  ISNULL(SUM(A.월납P),0) /
													  (SELECT CASE WHEN SUM(D.CNT) =0 THEN 1 ELSE iSNULL(SUM(D.CNT),1) END AS CNT
														 FROM (
														   SELECT CASE WHEN  ISNULL(C.[MONTH],0) = 0 THEN 0 ELSE 1 END AS CNT
															 FROM ( 
																	SELECT B.CONTACTDT,B.ISRCORPCD,SUM(B.MONTHP) AS [MONTH] FROM (
																		 SELECT A.CONTACTDT,A.ISRCORPCD,A.MONTHP
																		  FROM (
																				SELECT SUBSTRING(A.계약일자,1,6) AS CONTACTDT, A.보험사코드 AS ISRCORPCD,
																					   CASE WHEN A.보험사코드 = 'ISR103'  THEN SUM(A.월납P) 					        
																						ELSE 0 END		AS MONTHP 
																				 FROM	계약_장기신계약업로드 A WITH(NOLOCK) 
																				WHERE A.계약일자 BETWEEN @DT_FROM AND  @DT_TO   
																				  AND A.보험사코드 ='ISR103'
																				  AND A.접수상태 = '접수'
																				GROUP BY	  A.보험사코드,A.계약일자
																			   ) A GROUP BY A.CONTACTDT,A.ISRCORPCD,A.MONTHP
																	) B GROUP BY B.CONTACTDT,B.ISRCORPCD 
															 ) C
														) D) 
											ELSE 0 END		AS ISR103_MONTHP
									,		CASE WHEN A.보험사코드 = 'ISR104' THEN 
													  ISNULL(SUM(A.월납P),0) /
													  (SELECT CASE WHEN SUM(D.CNT) =0 THEN 1 ELSE  iSNULL(SUM(D.CNT),1) END AS CNT
														 FROM (
														   SELECT CASE WHEN  ISNULL(C.[MONTH],0) = 0 THEN 0 ELSE 1 END AS CNT
															 FROM ( 
																	SELECT B.CONTACTDT,B.ISRCORPCD,SUM(B.MONTHP) AS [MONTH] FROM (
																		 SELECT A.CONTACTDT,A.ISRCORPCD,A.MONTHP
																		  FROM (
																				SELECT SUBSTRING(A.계약일자,1,6) AS CONTACTDT, A.보험사코드 AS ISRCORPCD,
																					   CASE WHEN A.보험사코드 = 'ISR104'  THEN SUM(A.월납P) 					        
																						ELSE 0 END		AS MONTHP 
																				 FROM	계약_장기신계약업로드 A WITH(NOLOCK) 
																				WHERE A.계약일자 BETWEEN @DT_FROM AND  @DT_TO   
																				  AND A.보험사코드 ='ISR104'
																				  AND A.접수상태 = '접수'
																				GROUP BY	  A.보험사코드,A.계약일자
																			   ) A GROUP BY A.CONTACTDT,A.ISRCORPCD,A.MONTHP
																	) B GROUP BY B.CONTACTDT,B.ISRCORPCD 
															 ) C
														) D)   
											ELSE 0 END		AS ISR104_MONTHP
									,		CASE WHEN A.보험사코드 = 'ISR105' THEN 
													  ISNULL(SUM(A.월납P),0) /
													  (SELECT CASE WHEN SUM(D.CNT) =0 THEN 1 ELSE  iSNULL(SUM(D.CNT),1) END AS CNT
														 FROM (
														   SELECT CASE WHEN  ISNULL(C.[MONTH],0) = 0 THEN 0 ELSE 1 END AS CNT
															 FROM ( 
																	SELECT B.CONTACTDT,B.ISRCORPCD,SUM(B.MONTHP) AS [MONTH] FROM (
																		 SELECT A.CONTACTDT,A.ISRCORPCD,A.MONTHP
																		  FROM (
																				SELECT SUBSTRING(A.계약일자,1,6) AS CONTACTDT, A.보험사코드 AS ISRCORPCD,
																					   CASE WHEN A.보험사코드 = 'ISR105'  THEN SUM(A.월납P) 					        
																						ELSE 0 END		AS MONTHP 
																				 FROM	계약_장기신계약업로드 A WITH(NOLOCK) 
																				WHERE A.계약일자 BETWEEN @DT_FROM AND  @DT_TO   
																				  AND A.보험사코드 ='ISR105'
																				  AND A.접수상태 = '접수'
																				GROUP BY	  A.보험사코드,A.계약일자
																			   ) A GROUP BY A.CONTACTDT,A.ISRCORPCD,A.MONTHP
																	) B GROUP BY B.CONTACTDT,B.ISRCORPCD 
															 ) C
														) D)   
											ELSE 0 END		AS ISR105_MONTHP
									,		CASE WHEN A.보험사코드 = 'ISR106' THEN 
													  ISNULL(SUM(A.월납P),0) /
													  (SELECT CASE WHEN SUM(D.CNT) =0 THEN 1 ELSE  iSNULL(SUM(D.CNT),1) END AS CNT
														 FROM (
														   SELECT CASE WHEN  ISNULL(C.[MONTH],0) = 0 THEN 0 ELSE 1 END AS CNT
															 FROM ( 
																	SELECT B.CONTACTDT,B.ISRCORPCD,SUM(B.MONTHP) AS [MONTH] FROM (
																		 SELECT A.CONTACTDT,A.ISRCORPCD,A.MONTHP
																		  FROM (
																				SELECT SUBSTRING(A.계약일자,1,6) AS CONTACTDT, A.보험사코드 AS ISRCORPCD,
																					   CASE WHEN A.보험사코드 = 'ISR106'  THEN SUM(A.월납P) 					        
																						ELSE 0 END		AS MONTHP 
																				 FROM	계약_장기신계약업로드 A WITH(NOLOCK) 
																				WHERE A.계약일자 BETWEEN @DT_FROM AND  @DT_TO   
																				  AND A.보험사코드 ='ISR106'
																				  AND A.접수상태 = '접수'
																				GROUP BY	  A.보험사코드,A.계약일자
																			   ) A GROUP BY A.CONTACTDT,A.ISRCORPCD,A.MONTHP
																	) B GROUP BY B.CONTACTDT,B.ISRCORPCD 
															 ) C
														) D)    
											ELSE 0 END		AS ISR106_MONTHP
									,		CASE WHEN A.보험사코드 = 'ISR107' THEN 
													  ISNULL(SUM(A.월납P),0) /
													  (SELECT CASE WHEN SUM(D.CNT) =0 THEN 1 ELSE  iSNULL(SUM(D.CNT),1) END AS CNT
														 FROM (
														   SELECT CASE WHEN  ISNULL(C.[MONTH],0) = 0 THEN 0 ELSE 1 END AS CNT
															 FROM ( 
																	SELECT B.CONTACTDT,B.ISRCORPCD,SUM(B.MONTHP) AS [MONTH] FROM (
																		 SELECT A.CONTACTDT,A.ISRCORPCD,A.MONTHP
																		  FROM (
																				SELECT SUBSTRING(A.계약일자,1,6) AS CONTACTDT, A.보험사코드 AS ISRCORPCD,
																					   CASE WHEN A.보험사코드 = 'ISR107'  THEN SUM(A.월납P) 					        
																						ELSE 0 END		AS MONTHP 
																				 FROM	계약_장기신계약업로드 A WITH(NOLOCK) 
																				WHERE A.계약일자 BETWEEN @DT_FROM AND  @DT_TO   
																				  AND A.보험사코드 ='ISR107'
																				  AND A.접수상태 = '접수'
																				GROUP BY	  A.보험사코드,A.계약일자
																			   ) A GROUP BY A.CONTACTDT,A.ISRCORPCD,A.MONTHP
																	) B GROUP BY B.CONTACTDT,B.ISRCORPCD 
															 ) C
														) D)   
											ELSE 0 END		AS ISR107_MONTHP
									,		CASE WHEN A.보험사코드 = 'ISR108' THEN 
													  ISNULL(SUM(A.월납P),0) /
													  (SELECT CASE WHEN SUM(D.CNT) =0 THEN 1 ELSE  iSNULL(SUM(D.CNT),1) END AS CNT
														 FROM (
														   SELECT CASE WHEN  ISNULL(C.[MONTH],0) = 0 THEN 0 ELSE 1 END AS CNT
															 FROM ( 
																	SELECT B.CONTACTDT,B.ISRCORPCD,SUM(B.MONTHP) AS [MONTH] FROM (
																		 SELECT A.CONTACTDT,A.ISRCORPCD,A.MONTHP
																		  FROM (
																				SELECT SUBSTRING(A.계약일자,1,6) AS CONTACTDT, A.보험사코드 AS ISRCORPCD,
																					   CASE WHEN A.보험사코드 = 'ISR108'  THEN SUM(A.월납P) 					        
																						ELSE 0 END		AS MONTHP 
																				 FROM	계약_장기신계약업로드 A WITH(NOLOCK) 
																				WHERE A.계약일자 BETWEEN @DT_FROM AND  @DT_TO   
																				  AND A.보험사코드 ='ISR108'
																				  AND A.접수상태 = '접수'
																				GROUP BY	  A.보험사코드,A.계약일자
																			   ) A GROUP BY A.CONTACTDT,A.ISRCORPCD,A.MONTHP
																	) B GROUP BY B.CONTACTDT,B.ISRCORPCD 
															 ) C
														) D)
											ELSE 0 END		AS ISR108_MONTHP
									,		CASE WHEN A.보험사코드 = 'ISR109' THEN 
													  ISNULL(SUM(A.월납P),0) /
													  (SELECT CASE WHEN SUM(D.CNT) =0 THEN 1 ELSE iSNULL(SUM(D.CNT),1) END AS CNT
														 FROM (
														   SELECT CASE WHEN  ISNULL(C.[MONTH],0) = 0 THEN 0 ELSE 1 END AS CNT
															 FROM ( 
																	SELECT B.CONTACTDT,B.ISRCORPCD,SUM(B.MONTHP) AS [MONTH] FROM (
																		 SELECT A.CONTACTDT,A.ISRCORPCD,A.MONTHP
																		  FROM (
																				SELECT SUBSTRING(A.계약일자,1,6) AS CONTACTDT, A.보험사코드 AS ISRCORPCD,
																					   CASE WHEN A.보험사코드 = 'ISR109'  THEN SUM(A.월납P) 					        
																						ELSE 0 END		AS MONTHP 
																				 FROM	계약_장기신계약업로드 A WITH(NOLOCK) 
																				WHERE A.계약일자 BETWEEN @DT_FROM AND  @DT_TO   
																				  AND A.보험사코드 ='ISR109'
																				  AND A.접수상태 = '접수'
																				GROUP BY	  A.보험사코드,A.계약일자
																			   ) A GROUP BY A.CONTACTDT,A.ISRCORPCD,A.MONTHP
																	) B GROUP BY B.CONTACTDT,B.ISRCORPCD 
															 ) C
														) D)
											ELSE 0 END		AS ISR109_MONTHP
									,		CASE WHEN A.보험사코드 = 'ISR110' THEN 
													  ISNULL(SUM(A.월납P),0) /
													  (SELECT CASE WHEN SUM(D.CNT) =0 THEN 1 ELSE  iSNULL(SUM(D.CNT),1) END AS CNT
														 FROM (
														   SELECT CASE WHEN  ISNULL(C.[MONTH],0) = 0 THEN 0 ELSE 1 END AS CNT
															 FROM ( 
																	SELECT B.CONTACTDT,B.ISRCORPCD,SUM(B.MONTHP) AS [MONTH] FROM (
																		 SELECT A.CONTACTDT,A.ISRCORPCD,A.MONTHP
																		  FROM (
																				SELECT SUBSTRING(A.계약일자,1,6) AS CONTACTDT, A.보험사코드 AS ISRCORPCD,
																					   CASE WHEN A.보험사코드 = 'ISR110'  THEN SUM(A.월납P) 					        
																						ELSE 0 END		AS MONTHP 
																				 FROM	계약_장기신계약업로드 A WITH(NOLOCK) 
																				WHERE A.계약일자 BETWEEN @DT_FROM AND  @DT_TO   
																				  AND A.보험사코드 ='ISR110'
																				  AND A.접수상태 = '접수'
																				GROUP BY	  A.보험사코드,A.계약일자
																			   ) A GROUP BY A.CONTACTDT,A.ISRCORPCD,A.MONTHP
																	) B GROUP BY B.CONTACTDT,B.ISRCORPCD 
															 ) C
														) D)  
											ELSE 0 END		AS ISR110_MONTHP
									,		CASE WHEN A.보험사코드 = 'ISR111' THEN
													  ISNULL(SUM(A.월납P),0) /
													  (SELECT CASE WHEN SUM(D.CNT) =0 THEN 1 ELSE  iSNULL(SUM(D.CNT),1) END AS CNT
														 FROM (
														   SELECT CASE WHEN  ISNULL(C.[MONTH],0) = 0 THEN 0 ELSE 1 END AS CNT
															 FROM ( 
																	SELECT B.CONTACTDT,B.ISRCORPCD,SUM(B.MONTHP) AS [MONTH] FROM (
																		 SELECT A.CONTACTDT,A.ISRCORPCD,A.MONTHP
																		  FROM (
																				SELECT SUBSTRING(A.계약일자,1,6) AS CONTACTDT, A.보험사코드 AS ISRCORPCD,
																					   CASE WHEN A.보험사코드 = 'ISR111'  THEN SUM(A.월납P) 					        
																						ELSE 0 END		AS MONTHP 
																				 FROM	계약_장기신계약업로드 A WITH(NOLOCK) 
																				WHERE A.계약일자 BETWEEN @DT_FROM AND  @DT_TO   
																				  AND A.보험사코드 ='ISR111'
																				  AND A.접수상태 = '접수'
																				GROUP BY	  A.보험사코드,A.계약일자
																			   ) A GROUP BY A.CONTACTDT,A.ISRCORPCD,A.MONTHP
																	) B GROUP BY B.CONTACTDT,B.ISRCORPCD 
															 ) C
														) D)  
											ELSE 0 END		AS ISR111_MONTHP
									,		CASE WHEN A.보험사코드 = 'ISR112' THEN 
													  ISNULL(SUM(A.월납P),0) /
													  (SELECT CASE WHEN SUM(D.CNT) =0 THEN 1 ELSE  iSNULL(SUM(D.CNT),1) END AS CNT
														 FROM (
														   SELECT CASE WHEN  ISNULL(C.[MONTH],0) = 0 THEN 0 ELSE 1 END AS CNT
															 FROM ( 
																	SELECT B.CONTACTDT,B.ISRCORPCD,SUM(B.MONTHP) AS [MONTH] FROM (
																		 SELECT A.CONTACTDT,A.ISRCORPCD,A.MONTHP
																		  FROM (
																				SELECT SUBSTRING(A.계약일자,1,6) AS CONTACTDT, A.보험사코드 AS ISRCORPCD,
																					   CASE WHEN A.보험사코드 = 'ISR112'  THEN SUM(A.월납P) 					        
																						ELSE 0 END		AS MONTHP 
																				 FROM	계약_장기신계약업로드 A WITH(NOLOCK) 
																				WHERE A.계약일자 BETWEEN @DT_FROM AND  @DT_TO   
																				  AND A.보험사코드 ='ISR112'
																				  AND A.접수상태 = '접수'
																				GROUP BY	  A.보험사코드,A.계약일자
																			   ) A GROUP BY A.CONTACTDT,A.ISRCORPCD,A.MONTHP
																	) B GROUP BY B.CONTACTDT,B.ISRCORPCD 
															 ) C
														) D)    
											ELSE 0 END		AS ISR112_MONTHP
									,		CASE WHEN A.보험사코드 = 'ISR113' THEN 
													  ISNULL(SUM(A.월납P),0) /
  													  (SELECT CASE WHEN SUM(D.CNT) = 0 THEN 1 ELSE  iSNULL(SUM(D.CNT),1) END AS CNT
														 FROM (
														   SELECT CASE WHEN  ISNULL(C.[MONTH],0) = 0 THEN 0 ELSE 1 END AS CNT
															 FROM ( 
																	SELECT B.CONTACTDT,B.ISRCORPCD,SUM(B.MONTHP) AS [MONTH] FROM (
																		 SELECT A.CONTACTDT,A.ISRCORPCD,A.MONTHP
																		  FROM (
																				SELECT SUBSTRING(A.계약일자,1,6) AS CONTACTDT, A.보험사코드 AS ISRCORPCD,
																					   CASE WHEN A.보험사코드 = 'ISR113'  THEN SUM(A.월납P) 					        
																						ELSE 0 END		AS MONTHP 
																				 FROM	계약_장기신계약업로드 A WITH(NOLOCK) 
																				WHERE A.계약일자 BETWEEN @DT_FROM AND  @DT_TO   
																				  AND A.보험사코드 ='ISR113'
																				  AND A.접수상태 = '접수'
																				GROUP BY	  A.보험사코드,A.계약일자
																			   ) A GROUP BY A.CONTACTDT,A.ISRCORPCD,A.MONTHP
																	) B GROUP BY B.CONTACTDT,B.ISRCORPCD 
															 ) C
														) D)
											ELSE 0 END		AS ISR113_MONTHP
									,		CASE WHEN A.보험사코드 = 'ISR114' THEN 
													  ISNULL(SUM(A.월납P),0) /
	  												  (SELECT CASE WHEN SUM(D.CNT) = 0 THEN 1 ELSE  iSNULL(SUM(D.CNT),1) END AS CNT
														 FROM (
														   SELECT CASE WHEN  ISNULL(C.[MONTH],0) = 0 THEN 0 ELSE 1 END AS CNT
															 FROM ( 
																	SELECT B.CONTACTDT,B.ISRCORPCD,SUM(B.MONTHP) AS [MONTH] FROM (
																		 SELECT A.CONTACTDT,A.ISRCORPCD,A.MONTHP
																		  FROM (
																				SELECT SUBSTRING(A.계약일자,1,6) AS CONTACTDT, A.보험사코드 AS ISRCORPCD,
																					   CASE WHEN A.보험사코드 = 'ISR114'  THEN SUM(A.월납P) 					        
																						ELSE 0 END		AS MONTHP 
																				 FROM	계약_장기신계약업로드 A WITH(NOLOCK) 
																				WHERE A.계약일자 BETWEEN @DT_FROM AND  @DT_TO   
																				  AND A.보험사코드 ='ISR114'
																				  AND A.접수상태 = '접수'
																				GROUP BY	  A.보험사코드,A.계약일자
																			   ) A GROUP BY A.CONTACTDT,A.ISRCORPCD,A.MONTHP
																	) B GROUP BY B.CONTACTDT,B.ISRCORPCD 
															 ) C
														) D)						
											ELSE 0 END		AS ISR114_MONTHP
									,		CASE WHEN A.보험사코드 = 'ISR115' THEN 
													  ISNULL(SUM(A.월납P),0) /
	  												  (SELECT CASE WHEN SUM(D.CNT) = 0 THEN 1 ELSE  iSNULL(SUM(D.CNT),1) END AS CNT
														 FROM (
														   SELECT CASE WHEN  ISNULL(C.[MONTH],0) = 0 THEN 0 ELSE 1 END AS CNT
															 FROM ( 
																	SELECT B.CONTACTDT,B.ISRCORPCD,SUM(B.MONTHP) AS [MONTH] FROM (
																		 SELECT A.CONTACTDT,A.ISRCORPCD,A.MONTHP
																		  FROM (
																				SELECT SUBSTRING(A.계약일자,1,6) AS CONTACTDT, A.보험사코드 AS ISRCORPCD,
																					   CASE WHEN A.보험사코드 = 'ISR115'  THEN SUM(A.월납P) 					        
																						ELSE 0 END		AS MONTHP 
																				 FROM	계약_장기신계약업로드 A WITH(NOLOCK) 
																				WHERE A.계약일자 BETWEEN @DT_FROM AND  @DT_TO   
																				  AND A.보험사코드 ='ISR115'
																				  AND A.접수상태 = '접수'
																				GROUP BY	  A.보험사코드,A.계약일자
																			   ) A GROUP BY A.CONTACTDT,A.ISRCORPCD,A.MONTHP
																	) B GROUP BY B.CONTACTDT,B.ISRCORPCD 
															 ) C
														) D)						
											ELSE 0 END		AS ISR115_MONTHP
									,		CASE WHEN A.보험사코드 = 'ISR116' THEN 
													  ISNULL(SUM(A.월납P),0) /
	  												  (SELECT CASE WHEN SUM(D.CNT) = 0 THEN 1 ELSE  iSNULL(SUM(D.CNT),1) END AS CNT
														 FROM (
														   SELECT CASE WHEN  ISNULL(C.[MONTH],0) = 0 THEN 0 ELSE 1 END AS CNT
															 FROM ( 
																	SELECT B.CONTACTDT,B.ISRCORPCD,SUM(B.MONTHP) AS [MONTH] FROM (
																		 SELECT A.CONTACTDT,A.ISRCORPCD,A.MONTHP
																		  FROM (
																				SELECT SUBSTRING(A.계약일자,1,6) AS CONTACTDT, A.보험사코드 AS ISRCORPCD,
																					   CASE WHEN A.보험사코드 = 'ISR116'  THEN SUM(A.월납P) 					        
																						ELSE 0 END		AS MONTHP 
																				 FROM	계약_장기신계약업로드 A WITH(NOLOCK) 
																				WHERE A.계약일자 BETWEEN @DT_FROM AND  @DT_TO   
																				  AND A.보험사코드 ='ISR116'
																				  AND A.접수상태 = '접수'
																				GROUP BY	  A.보험사코드,A.계약일자
																			   ) A GROUP BY A.CONTACTDT,A.ISRCORPCD,A.MONTHP
																	) B GROUP BY B.CONTACTDT,B.ISRCORPCD 
															 ) C
														) D)						
											ELSE 0 END		AS ISR116_MONTHP
									,		CASE WHEN A.보험사코드 = 'ISR117' THEN 
													  ISNULL(SUM(A.월납P),0) /
	  												  (SELECT CASE WHEN SUM(D.CNT) = 0 THEN 1 ELSE  iSNULL(SUM(D.CNT),1) END AS CNT
														 FROM (
														   SELECT CASE WHEN  ISNULL(C.[MONTH],0) = 0 THEN 0 ELSE 1 END AS CNT
															 FROM ( 
																	SELECT B.CONTACTDT,B.ISRCORPCD,SUM(B.MONTHP) AS [MONTH] FROM (
																		 SELECT A.CONTACTDT,A.ISRCORPCD,A.MONTHP
																		  FROM (
																				SELECT SUBSTRING(A.계약일자,1,6) AS CONTACTDT, A.보험사코드 AS ISRCORPCD,
																					   CASE WHEN A.보험사코드 = 'ISR117'  THEN SUM(A.월납P) 					        
																						ELSE 0 END		AS MONTHP 
																				 FROM	계약_장기신계약업로드 A WITH(NOLOCK) 
																				WHERE A.계약일자 BETWEEN @DT_FROM AND  @DT_TO   
																				  AND A.보험사코드 ='ISR117'
																				  AND A.접수상태 = '접수'
																				GROUP BY	  A.보험사코드,A.계약일자
																			   ) A GROUP BY A.CONTACTDT,A.ISRCORPCD,A.MONTHP
																	) B GROUP BY B.CONTACTDT,B.ISRCORPCD 
															 ) C
														) D)						
											ELSE 0 END		AS ISR117_MONTHP
									,		CASE WHEN A.보험사코드 = 'ISR118' THEN 
													  ISNULL(SUM(A.월납P),0) /
	  												  (SELECT CASE WHEN SUM(D.CNT) = 0 THEN 1 ELSE  iSNULL(SUM(D.CNT),1) END AS CNT
														 FROM (
														   SELECT CASE WHEN  ISNULL(C.[MONTH],0) = 0 THEN 0 ELSE 1 END AS CNT
															 FROM ( 
																	SELECT B.CONTACTDT,B.ISRCORPCD,SUM(B.MONTHP) AS [MONTH] FROM (
																		 SELECT A.CONTACTDT,A.ISRCORPCD,A.MONTHP
																		  FROM (
																				SELECT SUBSTRING(A.계약일자,1,6) AS CONTACTDT, A.보험사코드 AS ISRCORPCD,
																					   CASE WHEN A.보험사코드 = 'ISR118'  THEN SUM(A.월납P) 					        
																						ELSE 0 END		AS MONTHP 
																				 FROM	계약_장기신계약업로드 A WITH(NOLOCK) 
																				WHERE A.계약일자 BETWEEN @DT_FROM AND  @DT_TO   
																				  AND A.보험사코드 ='ISR118'
																				  AND A.접수상태 = '접수'
																				GROUP BY	  A.보험사코드,A.계약일자
																			   ) A GROUP BY A.CONTACTDT,A.ISRCORPCD,A.MONTHP
																	) B GROUP BY B.CONTACTDT,B.ISRCORPCD 
															 ) C
														) D)						
											ELSE 0 END		AS ISR118_MONTHP
									,		CASE WHEN A.보험사코드 = 'ISR119' THEN 
													  ISNULL(SUM(A.월납P),0) /
	  												  (SELECT CASE WHEN SUM(D.CNT) = 0 THEN 1 ELSE  iSNULL(SUM(D.CNT),1) END AS CNT
														 FROM (
														   SELECT CASE WHEN  ISNULL(C.[MONTH],0) = 0 THEN 0 ELSE 1 END AS CNT
															 FROM ( 
																	SELECT B.CONTACTDT,B.ISRCORPCD,SUM(B.MONTHP) AS [MONTH] FROM (
																		 SELECT A.CONTACTDT,A.ISRCORPCD,A.MONTHP
																		  FROM (
																				SELECT SUBSTRING(A.계약일자,1,6) AS CONTACTDT, A.보험사코드 AS ISRCORPCD,
																					   CASE WHEN A.보험사코드 = 'ISR119'  THEN SUM(A.월납P) 					        
																						ELSE 0 END		AS MONTHP 
																				 FROM	계약_장기신계약업로드 A WITH(NOLOCK) 
																				WHERE A.계약일자 BETWEEN @DT_FROM AND  @DT_TO   
																				  AND A.보험사코드 ='ISR119'
																				  AND A.접수상태 = '접수'
																				GROUP BY	  A.보험사코드,A.계약일자
																			   ) A GROUP BY A.CONTACTDT,A.ISRCORPCD,A.MONTHP
																	) B GROUP BY B.CONTACTDT,B.ISRCORPCD 
															 ) C
														) D)						
											ELSE 0 END		AS ISR119_MONTHP

									--손보
									,		CASE WHEN A.보험사코드 = 'ISR201' THEN
													  ISNULL(SUM(A.월납P),0) /
													  (SELECT CASE WHEN SUM(D.CNT) = 0 THEN 1 ELSE  iSNULL(SUM(D.CNT),1) END AS CNT
														 FROM (
														   SELECT CASE WHEN  ISNULL(C.[MONTH],0) = 0 THEN 0 ELSE 1 END AS CNT
															 FROM ( 
																	SELECT B.CONTACTDT,B.ISRCORPCD,SUM(B.MONTHP) AS [MONTH] FROM (
																		 SELECT A.CONTACTDT,A.ISRCORPCD,A.MONTHP
																		  FROM (
																				SELECT SUBSTRING(A.계약일자,1,6) AS CONTACTDT, A.보험사코드 AS ISRCORPCD,
																					   CASE WHEN A.보험사코드 = 'ISR201'  THEN SUM(A.월납P) 					        
																						ELSE 0 END		AS MONTHP 
																				 FROM	계약_장기신계약업로드 A WITH(NOLOCK) 
																				WHERE A.계약일자 BETWEEN @DT_FROM AND  @DT_TO   
																				  AND A.보험사코드 ='ISR201'
																				  AND A.접수상태 = '접수'
																				GROUP BY	  A.보험사코드,A.계약일자
																			   ) A GROUP BY A.CONTACTDT,A.ISRCORPCD,A.MONTHP
																	) B GROUP BY B.CONTACTDT,B.ISRCORPCD 
															 ) C
														) D)	  
											ELSE 0 END		AS ISR201_MONTHP
									,		CASE WHEN A.보험사코드 = 'ISR202' THEN 
													  ISNULL(SUM(A.월납P),0) /
													  (SELECT CASE WHEN SUM(D.CNT) = 0 THEN 1 ELSE  iSNULL(SUM(D.CNT),1) END AS CNT
														 FROM (
														   SELECT CASE WHEN  ISNULL(C.[MONTH],0) = 0 THEN 0 ELSE 1 END AS CNT
															 FROM ( 
																	SELECT B.CONTACTDT,B.ISRCORPCD,SUM(B.MONTHP) AS [MONTH] FROM (
																		 SELECT A.CONTACTDT,A.ISRCORPCD,A.MONTHP
																		  FROM (
																				SELECT SUBSTRING(A.계약일자,1,6) AS CONTACTDT, A.보험사코드 AS ISRCORPCD,
																					   CASE WHEN A.보험사코드 = 'ISR202'  THEN SUM(A.월납P) 					        
																						ELSE 0 END		AS MONTHP 
																				 FROM	계약_장기신계약업로드 A WITH(NOLOCK) 
																				WHERE A.계약일자 BETWEEN @DT_FROM AND  @DT_TO   
																				  AND A.보험사코드 ='ISR202'
																				  AND A.접수상태 = '접수'
																				GROUP BY	  A.보험사코드,A.계약일자
																			   ) A GROUP BY A.CONTACTDT,A.ISRCORPCD,A.MONTHP
																	) B GROUP BY B.CONTACTDT,B.ISRCORPCD 
															 ) C
														) D)  
											ELSE 0 END		AS ISR202_MONTHP
									,		CASE WHEN A.보험사코드 = 'ISR203' THEN 
													  ISNULL(SUM(A.월납P),0) /
													  (SELECT CASE WHEN SUM(D.CNT) = 0 THEN 1 ELSE  iSNULL(SUM(D.CNT),1) END AS CNT
														 FROM (
														   SELECT CASE WHEN  ISNULL(C.[MONTH],0) = 0 THEN 0 ELSE 1 END AS CNT
															 FROM ( 
																	SELECT B.CONTACTDT,B.ISRCORPCD,SUM(B.MONTHP) AS [MONTH] FROM (
																		 SELECT A.CONTACTDT,A.ISRCORPCD,A.MONTHP
																		  FROM (
																				SELECT SUBSTRING(A.계약일자,1,6) AS CONTACTDT, A.보험사코드 AS ISRCORPCD,
																					   CASE WHEN A.보험사코드 = 'ISR203'  THEN SUM(A.월납P) 					        
																						ELSE 0 END		AS MONTHP 
																				 FROM	계약_장기신계약업로드 A WITH(NOLOCK) 
																				WHERE A.계약일자 BETWEEN @DT_FROM AND  @DT_TO   
																				  AND A.보험사코드 ='ISR203'
																				  AND A.접수상태 = '접수'
																				GROUP BY	  A.보험사코드,A.계약일자
																			   ) A GROUP BY A.CONTACTDT,A.ISRCORPCD,A.MONTHP
																	) B GROUP BY B.CONTACTDT,B.ISRCORPCD 
															 ) C
														) D)   
											ELSE 0 END		AS ISR203_MONTHP
									,		CASE WHEN A.보험사코드 = 'ISR204' THEN
													  ISNULL(SUM(A.월납P),0) /
													  (SELECT CASE WHEN SUM(D.CNT) = 0 THEN 1 ELSE  iSNULL(SUM(D.CNT),1) END AS CNT
														 FROM (
														   SELECT CASE WHEN  ISNULL(C.[MONTH],0) = 0 THEN 0 ELSE 1 END AS CNT
															 FROM ( 
																	SELECT B.CONTACTDT,B.ISRCORPCD,SUM(B.MONTHP) AS [MONTH] FROM (
																		 SELECT A.CONTACTDT,A.ISRCORPCD,A.MONTHP
																		  FROM (
																				SELECT SUBSTRING(A.계약일자,1,6) AS CONTACTDT, A.보험사코드 AS ISRCORPCD,
																					   CASE WHEN A.보험사코드 = 'ISR204'  THEN SUM(A.월납P) 					        
																						ELSE 0 END		AS MONTHP 
																				 FROM	계약_장기신계약업로드 A WITH(NOLOCK) 
																				WHERE A.계약일자 BETWEEN @DT_FROM AND  @DT_TO   
																				  AND A.보험사코드 ='ISR204'
																				  AND A.접수상태 = '접수'
																				GROUP BY	  A.보험사코드,A.계약일자
																			   ) A GROUP BY A.CONTACTDT,A.ISRCORPCD,A.MONTHP
																	) B GROUP BY B.CONTACTDT,B.ISRCORPCD 
															 ) C
														) D)     
											ELSE 0 END		AS ISR204_MONTHP
									,		CASE WHEN A.보험사코드 = 'ISR205' THEN 
													  ISNULL(SUM(A.월납P),0) /
													  (SELECT CASE WHEN SUM(D.CNT) = 0 THEN 1 ELSE  iSNULL(SUM(D.CNT),1) END AS CNT
														 FROM (
														   SELECT CASE WHEN  ISNULL(C.[MONTH],0) = 0 THEN 0 ELSE 1 END AS CNT
															 FROM ( 
																	SELECT B.CONTACTDT,B.ISRCORPCD,SUM(B.MONTHP) AS [MONTH] FROM (
																		 SELECT A.CONTACTDT,A.ISRCORPCD,A.MONTHP
																		  FROM (
																				SELECT SUBSTRING(A.계약일자,1,6) AS CONTACTDT, A.보험사코드 AS ISRCORPCD,
																					   CASE WHEN A.보험사코드 = 'ISR205'  THEN SUM(A.월납P) 					        
																						ELSE 0 END		AS MONTHP 
																				 FROM	계약_장기신계약업로드 A WITH(NOLOCK) 
																				WHERE A.계약일자 BETWEEN @DT_FROM AND  @DT_TO   
																				  AND A.보험사코드 ='ISR205'
																				  AND A.접수상태 = '접수'
																				GROUP BY	  A.보험사코드,A.계약일자
																			   ) A GROUP BY A.CONTACTDT,A.ISRCORPCD,A.MONTHP
																	) B GROUP BY B.CONTACTDT,B.ISRCORPCD 
															 ) C
														) D)      
											ELSE 0 END		AS ISR205_MONTHP
									,		CASE WHEN A.보험사코드 = 'ISR206' THEN 
													  ISNULL(SUM(A.월납P),0) /
													  (SELECT CASE WHEN SUM(D.CNT) = 0 THEN 1 ELSE  iSNULL(SUM(D.CNT),1) END AS CNT
														 FROM (
														   SELECT CASE WHEN  ISNULL(C.[MONTH],0) = 0 THEN 0 ELSE 1 END AS CNT
															 FROM ( 
																	SELECT B.CONTACTDT,B.ISRCORPCD,SUM(B.MONTHP) AS [MONTH] FROM (
																		 SELECT A.CONTACTDT,A.ISRCORPCD,A.MONTHP
																		  FROM (
																				SELECT SUBSTRING(A.계약일자,1,6) AS CONTACTDT, A.보험사코드 AS ISRCORPCD,
																					   CASE WHEN A.보험사코드 = 'ISR206'  THEN SUM(A.월납P) 					        
																						ELSE 0 END		AS MONTHP 
																				 FROM	계약_장기신계약업로드 A WITH(NOLOCK) 
																				WHERE A.계약일자 BETWEEN @DT_FROM AND  @DT_TO   
																				  AND A.보험사코드 ='ISR206'
																				  AND A.접수상태 = '접수'
																				GROUP BY	  A.보험사코드,A.계약일자
																			   ) A GROUP BY A.CONTACTDT,A.ISRCORPCD,A.MONTHP
																	) B GROUP BY B.CONTACTDT,B.ISRCORPCD 
															 ) C
														) D)   
											ELSE 0 END		AS ISR206_MONTHP
									,		CASE WHEN A.보험사코드 = 'ISR207' THEN 
													  ISNULL(SUM(A.월납P),0) /
													  (SELECT CASE WHEN SUM(D.CNT) = 0 THEN 1 ELSE  iSNULL(SUM(D.CNT),1) END AS CNT
														 FROM (
														   SELECT CASE WHEN  ISNULL(C.[MONTH],0) = 0 THEN 0 ELSE 1 END AS CNT
															 FROM ( 
																	SELECT B.CONTACTDT,B.ISRCORPCD,SUM(B.MONTHP) AS [MONTH] FROM (
																		 SELECT A.CONTACTDT,A.ISRCORPCD,A.MONTHP
																		  FROM (
																				SELECT SUBSTRING(A.계약일자,1,6) AS CONTACTDT, A.보험사코드 AS ISRCORPCD,
																					   CASE WHEN A.보험사코드 = 'ISR207'  THEN SUM(A.월납P) 					        
																						ELSE 0 END		AS MONTHP 
																				 FROM	계약_장기신계약업로드 A WITH(NOLOCK) 
																				WHERE A.계약일자 BETWEEN @DT_FROM AND  @DT_TO   
																				  AND A.보험사코드 ='ISR207'
																				  AND A.접수상태 = '접수'
																				GROUP BY	  A.보험사코드,A.계약일자
																			   ) A GROUP BY A.CONTACTDT,A.ISRCORPCD,A.MONTHP
																	) B GROUP BY B.CONTACTDT,B.ISRCORPCD 
															 ) C
														) D)    
											ELSE 0 END		AS ISR207_MONTHP
									,		CASE WHEN A.보험사코드 = 'ISR208' THEN 
													  ISNULL(SUM(A.월납P),0) /
													  (SELECT CASE WHEN SUM(D.CNT) = 0 THEN 1 ELSE  iSNULL(SUM(D.CNT),1) END AS CNT
														 FROM (
														   SELECT CASE WHEN  ISNULL(C.[MONTH],0) = 0 THEN 0 ELSE 1 END AS CNT
															 FROM ( 
																	SELECT B.CONTACTDT,B.ISRCORPCD,SUM(B.MONTHP) AS [MONTH] FROM (
																		 SELECT A.CONTACTDT,A.ISRCORPCD,A.MONTHP
																		  FROM (
																				SELECT SUBSTRING(A.계약일자,1,6) AS CONTACTDT, A.보험사코드 AS ISRCORPCD,
																					   CASE WHEN A.보험사코드 = 'ISR208'  THEN SUM(A.월납P) 					        
																						ELSE 0 END		AS MONTHP 
																				 FROM	계약_장기신계약업로드 A WITH(NOLOCK) 
																				WHERE A.계약일자 BETWEEN @DT_FROM AND  @DT_TO   
																				  AND A.보험사코드 ='ISR208'
																				  AND A.접수상태 = '접수'
																				GROUP BY	  A.보험사코드,A.계약일자
																			   ) A GROUP BY A.CONTACTDT,A.ISRCORPCD,A.MONTHP
																	) B GROUP BY B.CONTACTDT,B.ISRCORPCD 
															 ) C
														) D)    
											ELSE 0 END		AS ISR208_MONTHP
									,		CASE WHEN A.보험사코드 = 'ISR209' THEN 
													  ISNULL(SUM(A.월납P),0) /
													  (SELECT CASE WHEN SUM(D.CNT) = 0 THEN 1 ELSE  iSNULL(SUM(D.CNT),1) END AS CNT
														 FROM (
														   SELECT CASE WHEN  ISNULL(C.[MONTH],0) = 0 THEN 0 ELSE 1 END AS CNT
															 FROM ( 
																	SELECT B.CONTACTDT,B.ISRCORPCD,SUM(B.MONTHP) AS [MONTH] FROM (
																		 SELECT A.CONTACTDT,A.ISRCORPCD,A.MONTHP
																		  FROM (
																				SELECT SUBSTRING(A.계약일자,1,6) AS CONTACTDT, A.보험사코드 AS ISRCORPCD,
																					   CASE WHEN A.보험사코드 = 'ISR209'  THEN SUM(A.월납P) 					        
																						ELSE 0 END		AS MONTHP 
																				 FROM	계약_장기신계약업로드 A WITH(NOLOCK) 
																				WHERE A.계약일자 BETWEEN @DT_FROM AND  @DT_TO   
																				  AND A.보험사코드 ='ISR209'
																				  AND A.접수상태 = '접수'
																				GROUP BY	  A.보험사코드,A.계약일자
																			   ) A GROUP BY A.CONTACTDT,A.ISRCORPCD,A.MONTHP
																	) B GROUP BY B.CONTACTDT,B.ISRCORPCD 
															 ) C
														) D)  
											ELSE 0 END		AS ISR209_MONTHP
									,		CASE WHEN A.보험사코드 = 'ISR210' THEN 
													  ISNULL(SUM(A.월납P),0) /
													  (SELECT CASE WHEN SUM(D.CNT) = 0 THEN 1 ELSE  iSNULL(SUM(D.CNT),1) END AS CNT
														 FROM (
														   SELECT CASE WHEN  ISNULL(C.[MONTH],0) = 0 THEN 0 ELSE 1 END AS CNT
															 FROM ( 
																	SELECT B.CONTACTDT,B.ISRCORPCD,SUM(B.MONTHP) AS [MONTH] FROM (
																		 SELECT A.CONTACTDT,A.ISRCORPCD,A.MONTHP
																		  FROM (
																				SELECT SUBSTRING(A.계약일자,1,6) AS CONTACTDT, A.보험사코드 AS ISRCORPCD,
																					   CASE WHEN A.보험사코드 = 'ISR210'  THEN SUM(A.월납P) 					        
																						ELSE 0 END		AS MONTHP 
																				 FROM	계약_장기신계약업로드 A WITH(NOLOCK) 
																				WHERE A.계약일자 BETWEEN @DT_FROM AND  @DT_TO   
																				  AND A.보험사코드 ='ISR210'
																				  AND A.접수상태 = '접수'
																				GROUP BY	  A.보험사코드,A.계약일자
																			   ) A GROUP BY A.CONTACTDT,A.ISRCORPCD,A.MONTHP
																	) B GROUP BY B.CONTACTDT,B.ISRCORPCD 
															 ) C
														) D) 
											ELSE 0 END		AS ISR210_MONTHP
									,		CASE WHEN A.보험사코드 = 'ISR212' THEN 
													  ISNULL(SUM(A.월납P),0) /
													  (SELECT CASE WHEN SUM(D.CNT) = 0 THEN 1 ELSE  iSNULL(SUM(D.CNT),1) END AS CNT
														 FROM (
														   SELECT CASE WHEN  ISNULL(C.[MONTH],0) = 0 THEN 0 ELSE 1 END AS CNT
															 FROM ( 
																	SELECT B.CONTACTDT,B.ISRCORPCD,SUM(B.MONTHP) AS [MONTH] FROM (
																		 SELECT A.CONTACTDT,A.ISRCORPCD,A.MONTHP
																		  FROM (
																				SELECT SUBSTRING(A.계약일자,1,6) AS CONTACTDT, A.보험사코드 AS ISRCORPCD,
																					   CASE WHEN A.보험사코드 = 'ISR212'  THEN SUM(A.월납P) 					        
																						ELSE 0 END		AS MONTHP 
																				 FROM	계약_장기신계약업로드 A WITH(NOLOCK) 
																				WHERE A.계약일자 BETWEEN @DT_FROM AND  @DT_TO   
																				  AND A.보험사코드 ='ISR212'
																				  AND A.접수상태 = '접수'
																				GROUP BY	  A.보험사코드,A.계약일자
																			   ) A GROUP BY A.CONTACTDT,A.ISRCORPCD,A.MONTHP
																	) B GROUP BY B.CONTACTDT,B.ISRCORPCD 
															 ) C
														) D)   
											ELSE 0 END		AS ISR211_MONTHP
									FROM	계약_장기신계약업로드 A WITH(NOLOCK) LEFT OUTER JOIN 사원마스터V B 
									  On    A.모집인사원코드 = B.사원코드
									WHERE	-- A.ACCYYMM	=		@업적년월
											/* 직전 3개월 조회 조상인 추가 2011.11.22  */
											A.계약일자 BETWEEN @DT_FROM AND  @DT_TO  
									GROUP BY	B.지점, A.보험사코드
									 
									) A
							GROUP BY	A.CD_BRANCH
						) B
				ON	A.CD_BRANCH		= B.CD_BRANCH
	
	INNER JOIN	F_ORG_TopDown_과거시점조직연동(@점포코드, @업적년월) CD ON A.점포코드 = CD.점포코드

	ORDER BY	순서3, 점포레벨
	;

END

