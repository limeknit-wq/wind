-- =============================================
-- Author:		S.H.J
-- Create date: 2016.10.17
-- Description:	S.H.J
-- EXEC P_OverRedemptionContractReport_환수금과다점포 '0000000001','201510'
-- =============================================
CREATE PROCEDURE [dbo].[P_OverRedemptionContractReport_환수금과다점포]
@점포코드		AS NVARCHAR(10)
, @업적년월		AS NVARCHAR(8)

AS
BEGIN
	 
	SET NOCOUNT ON;

	/************************************************************************************************************************************************************************************
	  0.집계성 테이블
	*************************************************************************************************************************************************************************************/
	   CREATE TABLE #TEMP_최종결과(
		-- 	점포코드			VARCHAR(10)
		    본부                VARCHAR(10)
		,	본부명              VARCHAR(100)
		,	지사                VARCHAR(10)
		,	지사명              VARCHAR(100)
		,	지점                VARCHAR(10)
		,	지점명              VARCHAR(100)
		--,	팀					VARCHAR(10)
		--,	팀명				VARCHAR(100)
		,	레벨                INT 
		,   순서                BIGINT 

		,	수수료총액			NUMERIC(18,0)
		,	환수총액			NUMERIC(18,0)
		,	환수비율			NUMERIC(18,1)

		,	ISR101				NUMERIC(18,0)
		,	ISR102				NUMERIC(18,0)
		,	ISR103				NUMERIC(18,0)
		,	ISR104				NUMERIC(18,0)
		,	ISR105				NUMERIC(18,0)
		,	ISR106				NUMERIC(18,0)
		,	ISR107				NUMERIC(18,0)
		,	ISR108				NUMERIC(18,0)
		,	ISR109				NUMERIC(18,0)
		,	ISR110				NUMERIC(18,0)
		,	ISR111				NUMERIC(18,0)
		,	ISR112				NUMERIC(18,0)
		,	ISR113				NUMERIC(18,0)
		,	ISR114				NUMERIC(18,0)
		,	ISR115				NUMERIC(18,0)
		,	ISR116				NUMERIC(18,0)
		,	ISR117				NUMERIC(18,0)
		,	ISR118				NUMERIC(18,0)
		,	ISR119				NUMERIC(18,0)
								 
		,	ISR201				NUMERIC(18,0)
		,	ISR202				NUMERIC(18,0)
		,	ISR203				NUMERIC(18,0)
		,	ISR204				NUMERIC(18,0)
		,	ISR205				NUMERIC(18,0)
		,	ISR206				NUMERIC(18,0)
		,	ISR207				NUMERIC(18,0)
		,	ISR208				NUMERIC(18,0)
		,	ISR209				NUMERIC(18,0)
		,	ISR210				NUMERIC(18,0)
		,	ISR212				NUMERIC(18,0)
								 
		,	CAR000				NUMERIC(18,0)

		)
	 
		  
	/************************************************************************************************************************************************************************************
	  1. 기본자료 집계....
	*************************************************************************************************************************************************************************************/	
	
	--수수료총액, 환수
	SELECT	CM.본부
	,		CM.본부명
	,		CM.지사
	,		CM.지사명
	,		CM.지점
	,		CM.지점명
	,		CM.순서3
					
	,		SUM(RD.F01)		AS 수수료총액
	,		SUM(RD.F02)		AS 환수총액
	,		SUM(RD.F03)		AS 환수비율

	,		SUM(RD.ISR101)	AS ISR101
	,		SUM(RD.ISR102)	AS ISR102
	,		SUM(RD.ISR103)	AS ISR103
	,		SUM(RD.ISR104)	AS ISR104
	,		SUM(RD.ISR105)	AS ISR105
	,		SUM(RD.ISR106)	AS ISR106
	,		SUM(RD.ISR107)	AS ISR107
	,		SUM(RD.ISR108)	AS ISR108
	,		SUM(RD.ISR109)	AS ISR109
	,		SUM(RD.ISR110)	AS ISR110
	,		SUM(RD.ISR111)	AS ISR111
	,		SUM(RD.ISR112)	AS ISR112
	,		SUM(RD.ISR113)	AS ISR113
	,		SUM(RD.ISR114)	AS ISR114
	,		SUM(RD.ISR115)	AS ISR115
	,		SUM(RD.ISR116)	AS ISR116
	,		SUM(RD.ISR117)	AS ISR117
	,		SUM(RD.ISR118)	AS ISR118
	,		SUM(RD.ISR119)	AS ISR119
					 
	,		SUM(RD.ISR201)	AS ISR201
	,		SUM(RD.ISR202)	AS ISR202
	,		SUM(RD.ISR203)	AS ISR203
	,		SUM(RD.ISR204)	AS ISR204
	,		SUM(RD.ISR205)	AS ISR205
	,		SUM(RD.ISR206)	AS ISR206
	,		SUM(RD.ISR207)	AS ISR207
	,		SUM(RD.ISR208)	AS ISR208
	,		SUM(RD.ISR209)	AS ISR209
	,		SUM(RD.ISR210)	AS ISR210
	,		SUM(RD.ISR212)	AS ISR212
						 
	,		SUM(RD.CAR000)	AS CAR000

	INTO	#TEMP_기본자료
	FROM	(
			--수수료총액, 환수
			SELECT	CD_DEPT	=	DP.CD_BRANCH
					
			,		F01		=	SUM(DP.PREMIUM_TOTAL)
			,		F02		=	SUM(DP.RETURN_AMT)
			--,		F03		=	CASE WHEN SUM(DP.PREMIUM_TOTAL) = 0 THEN 0 ELSE ABS(SUM(DP.RETURN_AMT)) * 1.0 / SUM(DP.PREMIUM_TOTAL) * 100 END
			,		F03		=	0
			,		ISR101	=	0
			,		ISR102	=	0
			,		ISR103	=	0
			,		ISR104	=	0
			,		ISR105	=	0
			,		ISR106	=	0
			,		ISR107	=	0
			,		ISR108	=	0
			,		ISR109	=	0
			,		ISR110	=	0
			,		ISR111	=	0
			,		ISR112	=	0
			,		ISR113	=	0
			,		ISR114	=	0
			,		ISR115	=	0
			,		ISR116	=	0
			,		ISR117	=	0
			,		ISR118	=	0
			,		ISR119	=	0

			,		ISR201	=	0
			,		ISR202	=	0
			,		ISR203	=	0
			,		ISR204	=	0
			,		ISR205	=	0
			,		ISR206	=	0
			,		ISR207	=	0
			,		ISR208	=	0
			,		ISR209	=	0
			,		ISR210	=	0
			,		ISR212	=	0

			,		CAR000	=	0

			FROM	BR_DIVISION_PREMIUM_ACCOUNT		DP
			WHERE	DP.ACCYYMM = '201510'
			AND		DP.CD_COMPANY NOT IN  ('0000000001','0000000010','0000000271')

			GROUP BY DP.CD_BRANCH
		--	ORDER BY  DP.CD_BRANCH
	 
			UNION ALL

			SELECT	CD_DEPT	=	AC.점포코드
	
			,		F01		=	0
			,		F02		=	0
			,		F03		=	0

			,		ISR101	=	ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR101' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)
			,		ISR102	=	ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR102' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)
			,		ISR103	=	ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR103' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)
			,		ISR104	=	ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR104' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)
			,		ISR105	=	ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR105' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)
			,		ISR106	=	ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR106' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)
			,		ISR107	=	ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR107' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)
			,		ISR108	=	ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR108' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)
			,		ISR109	=	ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR109' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)
			,		ISR110	=	ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR110' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)
			,		ISR111	=	ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR111' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)
			,		ISR112	=	ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR112' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)
			,		ISR113	=	ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR113' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)
			,		ISR114	=	ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR114' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)
			,		ISR115	=	ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR115' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)
			,		ISR116	=	ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR116' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)
			,		ISR117	=	ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR117' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)
			,		ISR118	=	ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR118' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)
			,		ISR119	=	ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR119' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)

			,		ISR201	=	ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR201' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)
			,		ISR202	=	ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR202' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)
			,		ISR203	=	ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR203' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)
			,		ISR204	=	ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR204' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)
			,		ISR205	=	ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR205' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)
			,		ISR206	=	ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR206' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)
			,		ISR207	=	ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR207' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)
			,		ISR208	=	ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR208' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)
			,		ISR209	=	ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR209' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)
			,		ISR210	=	ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR210' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)
			,		ISR212	=	ISNULL(SUM(CASE WHEN CT.ISRCORPCD = 'ISR212' THEN ISNULL(CT.PAYTOTAL, 0) ELSE 0 END), 0)

			,		CAR000	=	ISNULL(SUM(CASE WHEN LEFT(CT.ISRCORPCD, 3) = 'CAR'  THEN ISNULL(CT.PAYTOTAL,0) ELSE 0 END), 0)

			FROM	IS_INCOMETOTAL					CT	WITH (NOLOCK)
					LEFT OUTER JOIN 점포마스터	AC	ON	CT.CD_COMPANY = AC.점포코드
			WHERE	CT.ACCYYMM = '201510'
			--AND		CT.CD_COMPANY NOT IN ('AAAA','AAKG','AAKH','ECTA','ECTB','ECTC','ECTD','ECTE')
			AND		CT.CD_COMPANY NOT IN ('0000000001','0000000010','0000000271') --'AAAA','AAKG','AAKH' AAKH = 0000000271 자동차업무팀..
			GROUP BY AC.점포코드
			
			)							RD
	LEFT OUTER JOIN 점포마스터V			CM ON RD.CD_DEPT = CM.점포코드
		 
	GROUP BY CM.본부, CM.본부명, CM.지사, CM.지사명, CM.지점, CM.지점명, CM.순서3
	



	/************************************************************************************************************************************************************************************
	  1. 회사계....레벨=0, 순서=0
	*************************************************************************************************************************************************************************************/	
	INSERT INTO #TEMP_최종결과
	SELECT  ''											AS 본부	
	,		'회사계'      								AS 본부명
	,		''        									AS 지사  
	,		CONVERT(varchar(100),COUNT(DISTINCT 지사))	AS 지사명
	,		''											AS 지점	
	,		CONVERT(varchar(100),COUNT(DISTINCT 지점))	AS 지점명
 
	,		0				AS 레벨
	,		0				AS 순서       

	,		SUM(수수료총액)	AS 수수료총액
	,		SUM(환수총액)	AS 환수총액
	--,		SUM(환수비율)	AS 환수비율
	,		CASE WHEN ISNULL(SUM(수수료총액), 0) = 0 THEN 0 ELSE ISNULL(SUM(환수총액), 0) * 1.0 / ISNULL(SUM(수수료총액), 0) * 100 END AS 환수비율
						 	   		 
	,		SUM(ISR101)		AS ISR101
	,		SUM(ISR102)		AS ISR102
	,		SUM(ISR103)		AS ISR103
	,		SUM(ISR104)		AS ISR104
	,		SUM(ISR105)		AS ISR105
	,		SUM(ISR106)		AS ISR106
	,		SUM(ISR107)		AS ISR107
	,		SUM(ISR108)		AS ISR108
	,		SUM(ISR109)		AS ISR109
	,		SUM(ISR110)		AS ISR110
	,		SUM(ISR111)		AS ISR111
	,		SUM(ISR112)		AS ISR112
	,		SUM(ISR113)		AS ISR113
	,		SUM(ISR114)		AS ISR114
	,		SUM(ISR115)		AS ISR115
	,		SUM(ISR116)		AS ISR116
	,		SUM(ISR117)		AS ISR117
	,		SUM(ISR118)		AS ISR118
	,		SUM(ISR119)		AS ISR119
						 	   		 
	,		SUM(ISR201)		AS ISR201
	,		SUM(ISR202)		AS ISR202
	,		SUM(ISR203)		AS ISR203
	,		SUM(ISR204)		AS ISR204
	,		SUM(ISR205)		AS ISR205
	,		SUM(ISR206)		AS ISR206
	,		SUM(ISR207)		AS ISR207
	,		SUM(ISR208)		AS ISR208
	,		SUM(ISR209)		AS ISR209
	,		SUM(ISR210)		AS ISR210
	,		SUM(ISR212)		AS ISR212

	,		SUM(CAR000)		AS CAR000
							
	FROM	#TEMP_기본자료

	/************************************************************************************************************************************************************************************
	  2. 본부계....레벨=1
	*************************************************************************************************************************************************************************************/	
	INSERT INTO #TEMP_최종결과
	SELECT  본부
	,		본부명  
	,		''												AS 지사
	,		CONVERT(varchar(100),COUNT(DISTINCT 지사))		AS 지사명
	,		''												AS 지점	
	,		CONVERT(varchar(100),COUNT(DISTINCT 지점))		AS 지점명

	,		1												AS 레벨
	,		0												AS 순서

	,		SUM(수수료총액)	AS 수수료총액
	,		SUM(환수총액)	AS 환수총액
	--,		SUM(환수비율)	AS 환수비율
	,		CASE WHEN ISNULL(SUM(수수료총액), 0) = 0 THEN 0 ELSE ISNULL(SUM(환수총액), 0) * 1.0 / ISNULL(SUM(수수료총액), 0) * 100 END AS 환수비율
						 	   		 
	,		SUM(ISR101)		AS ISR101
	,		SUM(ISR102)		AS ISR102
	,		SUM(ISR103)		AS ISR103
	,		SUM(ISR104)		AS ISR104
	,		SUM(ISR105)		AS ISR105
	,		SUM(ISR106)		AS ISR106
	,		SUM(ISR107)		AS ISR107
	,		SUM(ISR108)		AS ISR108
	,		SUM(ISR109)		AS ISR109
	,		SUM(ISR110)		AS ISR110
	,		SUM(ISR111)		AS ISR111
	,		SUM(ISR112)		AS ISR112
	,		SUM(ISR113)		AS ISR113
	,		SUM(ISR114)		AS ISR114
	,		SUM(ISR115)		AS ISR115
	,		SUM(ISR116)		AS ISR116
	,		SUM(ISR117)		AS ISR117
	,		SUM(ISR118)		AS ISR118
	,		SUM(ISR119)		AS ISR119
						 	   		 
	,		SUM(ISR201)		AS ISR201
	,		SUM(ISR202)		AS ISR202
	,		SUM(ISR203)		AS ISR203
	,		SUM(ISR204)		AS ISR204
	,		SUM(ISR205)		AS ISR205
	,		SUM(ISR206)		AS ISR206
	,		SUM(ISR207)		AS ISR207
	,		SUM(ISR208)		AS ISR208
	,		SUM(ISR209)		AS ISR209
	,		SUM(ISR210)		AS ISR210
	,		SUM(ISR212)		AS ISR212

	,		SUM(CAR000)		AS CAR000
							
	FROM	#TEMP_기본자료
	WHERE	본부  LIKE CASE WHEN @점포코드 = '0000000001' THEN '' ELSE ( SELECT 본부 FROM 점포마스터 WHERE 점포코드 = @점포코드) END +'%'
	GROUP BY 본부, 본부명 

	-- 합계로 만든 본부 순서값 셋팅
	UPDATE	A
	SET		A.순서 = B.순서3 
	FROM	#TEMP_최종결과 A, 점포마스터 B
	WHERE	A.본부 = B.점포코드 
	AND		A.지사 = '' AND A.지점 ='' AND A.레벨 = 1 AND A.순서 = 0


	/************************************************************************************************************************************************************************************
	  3. 지사계....레벨=2
	*************************************************************************************************************************************************************************************/	

	INSERT INTO #TEMP_최종결과

	SELECT  본부
	,		본부명  
	,		지사								 
	,		지사명								 
	,		''											AS 지점	
	,		CONVERT(varchar(100),COUNT(DISTINCT 지점))	AS 지점명
	,		2											AS 레벨
	,		0											AS 순서

	,		SUM(수수료총액)	AS 수수료총액
	,		SUM(환수총액)	AS 환수총액
	--,		SUM(환수비율)	AS 환수비율
	,		CASE WHEN ISNULL(SUM(수수료총액), 0) = 0 THEN 0 ELSE ISNULL(SUM(환수총액), 0) * 1.0 / ISNULL(SUM(수수료총액), 0) * 100 END AS 환수비율
						 	   		 
	,		SUM(ISR101)		AS ISR101
	,		SUM(ISR102)		AS ISR102
	,		SUM(ISR103)		AS ISR103
	,		SUM(ISR104)		AS ISR104
	,		SUM(ISR105)		AS ISR105
	,		SUM(ISR106)		AS ISR106
	,		SUM(ISR107)		AS ISR107
	,		SUM(ISR108)		AS ISR108
	,		SUM(ISR109)		AS ISR109
	,		SUM(ISR110)		AS ISR110
	,		SUM(ISR111)		AS ISR111
	,		SUM(ISR112)		AS ISR112
	,		SUM(ISR113)		AS ISR113
	,		SUM(ISR114)		AS ISR114
	,		SUM(ISR115)		AS ISR115
	,		SUM(ISR116)		AS ISR116
	,		SUM(ISR117)		AS ISR117
	,		SUM(ISR118)		AS ISR118
	,		SUM(ISR119)		AS ISR119
						 	   		 
	,		SUM(ISR201)		AS ISR201
	,		SUM(ISR202)		AS ISR202
	,		SUM(ISR203)		AS ISR203
	,		SUM(ISR204)		AS ISR204
	,		SUM(ISR205)		AS ISR205
	,		SUM(ISR206)		AS ISR206
	,		SUM(ISR207)		AS ISR207
	,		SUM(ISR208)		AS ISR208
	,		SUM(ISR209)		AS ISR209
	,		SUM(ISR210)		AS ISR210
	,		SUM(ISR212)		AS ISR212

	,		SUM(CAR000)		AS CAR000
							
	FROM	#TEMP_기본자료
	WHERE	본부  LIKE CASE WHEN @점포코드 = '0000000001' THEN '' ELSE ( SELECT 본부 FROM 점포마스터 WHERE 점포코드 = @점포코드) END +'%'
	AND		지사  LIKE CASE WHEN @점포코드 = '0000000001' THEN '' ELSE ( SELECT 지사 FROM 점포마스터 WHERE 점포코드 = @점포코드) END +'%'
	group by 본부, 본부명, 지사, 지사명

	-- 합계로 만든 본부 순서값 셋팅
	UPDATE	A
	SET		A.순서 = B.순서3 
	FROM	#TEMP_최종결과 A, 점포마스터 B
	WHERE	A.지사 = B.점포코드 
	AND		A.지점 ='' AND A.레벨 = 2 AND A.순서 = 0

	/************************************************************************************************************************************************************************************
	  4. 지점....레벨=3
	*************************************************************************************************************************************************************************************/	

	INSERT INTO #TEMP_최종결과

	SELECT  본부
	,		본부명  
	,		지사						 
	,		지사명						 
	,		지점						 
	,		지점명						 

	,		3											AS 레벨
	,		순서3										AS 순서

	,		수수료총액
	,		환수총액
	--,		환수비율
	,		CASE WHEN ISNULL(수수료총액, 0) = 0 THEN 0 ELSE ISNULL(환수총액, 0) * 1.0 / ISNULL(수수료총액, 0) * 100 END	환수비율	 
					 
	,		ISR101
	,		ISR102
	,		ISR103
	,		ISR104
	,		ISR105
	,		ISR106
	,		ISR107
	,		ISR108
	,		ISR109
	,		ISR110
	,		ISR111
	,		ISR112
	,		ISR113
	,		ISR114
	,		ISR115
	,		ISR116
	,		ISR117
	,		ISR118
	,		ISR119
					 
	,		ISR201
	,		ISR202
	,		ISR203
	,		ISR204
	,		ISR205
	,		ISR206
	,		ISR207
	,		ISR208
	,		ISR209
	,		ISR210
	,		ISR212

	,		CAR000

	FROM	#TEMP_기본자료

	WHERE	본부  LIKE CASE WHEN @점포코드 = '0000000001' THEN '' ELSE ( SELECT 본부 FROM 점포마스터 WHERE 점포코드 = @점포코드) END +'%'
	AND		지사  LIKE CASE WHEN @점포코드 = '0000000001' THEN '' ELSE ( SELECT 지사 FROM 점포마스터 WHERE 점포코드 = @점포코드) END +'%'
	AND		지점  LIKE CASE WHEN @점포코드 = '0000000001' THEN '' ELSE ( SELECT 지점 FROM 점포마스터 WHERE 점포코드 = @점포코드) END +'%'

	

	 
	
-- EXEC P_OverRedemptionContractReport_환수금과다점포 '0000000001','201510'
	

 
	/************************************************************************************************************************************************************************************
	  6.최종결과
	*************************************************************************************************************************************************************************************/	

	SELECT  (CASE WHEN 레벨 = 3 THEN CONVERT(VARCHAR(MAX),(ROW_NUMBER() OVER(PARTITION BY 레벨 ORDER BY 순서))) ELSE '' END) AS [NO]
	,		본부
	,		본부명  
	,		지사						 
	,		지사명						 
	,		지점						 
	,		지점명						 

	,		레벨									 
	,		순서									 
	
	,		수수료총액
	,		환수총액
	,		환수비율
	--,		(CASE WHEN 레벨 <> 3 THEN ROUND(환수비율 / CONVERT(INT, 지점),2) ELSE 환수비율 END)	AS 환수비율 
	--,		CASE WHEN ISNULL(수수료총액, 0) = 0 THEN 0 ELSE ROUND(ISNULL(환수총액, 0) * 1.0 / ISNULL(수수료총액, 0) * 100,1) END	환수비율	 
	,		ISR101
	,		ISR102
	,		ISR103
	,		ISR104
	,		ISR105
	,		ISR106
	,		ISR107
	,		ISR108
	,		ISR109
	,		ISR110
	,		ISR111
	,		ISR112
	,		ISR113
	,		ISR114
	,		ISR115
	,		ISR116
	,		ISR117
	,		ISR118
	,		ISR119
					 
	,		ISR201
	,		ISR202
	,		ISR203
	,		ISR204
	,		ISR205
	,		ISR206
	,		ISR207
	,		ISR208
	,		ISR209
	,		ISR210
	,		ISR212

	,		CAR000
	
	FROM	#TEMP_최종결과 
	
	ORDER BY 순서, 레벨
 

END

