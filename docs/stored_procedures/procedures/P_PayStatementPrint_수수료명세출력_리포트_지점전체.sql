-- =============================================
-- Author:		S.H.J
-- Create date: 2016.09.09
-- Description:	수수료 명세서 리포트
-- 수정사항:	2017.02.08 본사시상 은 회사계만 출력 BSPARK

-- EXEC P_PayStatementPrint_수수료명세출력_리포트_지점전체 '201611','ISR101','0000000176'
-- =============================================
CREATE PROCEDURE [dbo].[P_PayStatementPrint_수수료명세출력_리포트_지점전체]
 @업적년월		AS NVARCHAR(6)
,@보험사코드	AS NVARCHAR(10)
,@점포코드		AS NVARCHAR(10)
 


AS
BEGIN
 
	SET NOCOUNT ON;

	/************************************************************************************************************************************************************************************
	 0. 본문
	************************************************************************************************************************************************************************************/
 
	SELECT	점포코드
	
	FROM	(
	
			SELECT @점포코드 AS 점포코드, 1 AS 순서

			UNION ALL 
			SELECT	DISTINCT IC.CD_COMPANY	AS 점포코드
			,		CD.순서3
				 
			FROM	IS_INCOMETOTAL												   IC
					INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) CD			ON IC.CD_COMPANY = CD.점포코드
			WHERE	IC.ACCYYMM    = @업적년월
			AND		IC.CD_COMPANY <> '0000000001' -- (SELECT VAL1 FROM dbo.[FN_SPLIT](@점포코드,','))
			AND		IC.ISRCORPCD  = @보험사코드
			) AA
	ORDER BY AA.순서
	;
	
	/************************************************************************************************************************************************************************************
	 1. 총소득
	************************************************************************************************************************************************************************************/
	SELECT  IC.ACCYYMM						AS 업적년월,	        
			IC.CD_COMPANY					AS 점포코드,			    
	        '<![CDATA['+CD.점포명+']]>'		AS 점포명,
			'<![CDATA['+SY.NM_CODE+' 수수료명세서'+']]>'		AS 보험사명,
	        ISNULL(IC.PAYTOTAL,0)			AS 지급총액,
			ISNULL(IC.INCOMEAMT,0)			AS 소득금액,
			ISNULL(IC.RETURNAMT,0)			AS 공제금액
	 INTO	#TEMP_총소득
	 FROM	IS_INCOMETOTAL			IC WITH(NOLOCK) 
			INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) CD			ON IC.CD_COMPANY = CD.점포코드
			--INNER JOIN 점포마스터	CM ON IC.CD_COMPANY = CM.점포코드
			INNER JOIN SY_HRCODE	SY ON SY.CL_CODE = 'IS01' AND IC.ISRCORPCD = SY.CD_CODE

	 WHERE	IC.ACCYYMM    = @업적년월
	 AND	IC.CD_COMPANY <> '0000000001' -- (SELECT VAL1 FROM dbo.[FN_SPLIT](@점포코드,','))
	 AND	IC.ISRCORPCD  = @보험사코드

	 ORDER BY CD.순서3 
	


	SELECT  MAX(업적년월)			AS 업적년월
	,		@점포코드				AS 점포코드
	,		(SELECT '<![CDATA['+점포명+']]>'		AS 점포명 FROM 점포마스터 WHERE 점포코드 = @점포코드) AS 점포명
	,		MAX(보험사명)			AS 보험사명
	,		ISNULL(SUM(지급총액),0)	AS 지급총액
	,		ISNULL(SUM(소득금액),0)	AS 소득금액
	,		ISNULL(SUM(공제금액),0)	AS 공제금액
							
	FROM	#TEMP_총소득		
	
	UNION ALL
	
	SELECT	*
	FROM	#TEMP_총소득
					
	;
	/************************************************************************************************************************************************************************************
	 2. 실적
	************************************************************************************************************************************************************************************/

	 SELECT A.CD_COMPANY          AS 점포코드,    
			(CASE WHEN ISNULL(B.INITEMNM,'') = '' THEN A.INITEMCD ELSE '<![CDATA['+B.INITEMNM+']]>' END) AS 항목명,
	        ISNULL(SUM(A.CONTACTAMT),0)    AS 금액,
			B.SORTNUM					   AS 순서
	   INTO	#TEMP_실적    	
	   FROM	IS_INCOMERESULT A (NOLOCK)
	        INNER JOIN IS_INCOMEITEMCODE B (NOLOCK) ON A.ISRCORPCD = B.ISRCORPCD AND A.INITEMGBCD = B.INITEMGBCD AND A.INITEMCD = B.INITEMCD
				                                            AND B.YN_RPT_INCOME = 'T' --지사수수료 명세서 출력여부
			INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) CD			ON A.CD_COMPANY = CD.점포코드

	  WHERE	A.ACCYYMM     =  @업적년월
	    AND	A.CD_COMPANY  <> '0000000001' -- IN (SELECT VAL1 FROM dbo.[FN_SPLIT](@점포코드,','))
	    AND	A.ISRCORPCD   =  @보험사코드
	    AND	A.INITEMGBCD = 'C01'       --실적 (C01)
		
		GROUP BY A.CD_COMPANY, A.INITEMCD, B.INITEMNM, CD.순서3, B.SORTNUM 
      ORDER BY CD.순서3, B.SORTNUM  ASC



	SELECT	@점포코드			AS 점포코드
	,		항목명				AS 항목명
	,		ISNULL(SUM(금액),0)	AS 금액
		,순서					
	FROM	#TEMP_실적	
	GROUP BY 항목명, 순서
	
	UNION ALL
	
	SELECT	점포코드,항목명,금액,순서
	FROM	#TEMP_실적
	ORDER BY 순서


	;

	/************************************************************************************************************************************************************************************
	 3. 소득
	************************************************************************************************************************************************************************************/
	
	SELECT  	A.CD_COMPANY    AS 점포코드,    		
				(CASE WHEN ISNULL(B.INITEMNM,'') = '' THEN A.INITEMCD ELSE '<![CDATA['+B.INITEMNM+']]>' END) AS 항목명,  	        
				ISNULL(SUM(A.INCOMEAMT),0)               AS 금액,
				CASE WHEN @보험사코드 = 'ISR117' THEN 
							CASE WHEN A.INITEMCD = '101' THEN 0		--효율
							     WHEN A.INITEMCD = '102' THEN 0		--보장성우대
								 WHEN A.INITEMCD = '105' THEN 0		--임차지원
								 ELSE ISNULL(SUM(A.INCOMEAMT),0)
								 END
				     WHEN @보험사코드 = 'ISR112' THEN
							CASE WHEN A.INITEMCD = '126' THEN 0		--이월BC
								 ELSE ISNULL(SUM(A.INCOMEAMT),0)
								 END
					  WHEN @보험사코드 = 'ISR101' THEN
							CASE WHEN A.INITEMCD = '104' THEN 0		--고객설계커미션(합계)
								 WHEN A.INITEMCD = '109' THEN 0		--계약유지서비스커미션(합계)
								 ELSE ISNULL(SUM(A.INCOMEAMT),0)
								 END
					 ELSE ISNULL(SUM(A.INCOMEAMT),0)
					 END				AS 금액1,
				B.SORTNUM				AS 순서
	 INTO		#TEMP_소득   
	   FROM		IS_INCOMEDETAIL A (NOLOCK)
				INNER JOIN IS_INCOMEITEMCODE B (NOLOCK) ON A.ISRCORPCD = B.ISRCORPCD AND A.INITEMGBCD = B.INITEMGBCD AND A.INITEMCD = B.INITEMCD 
				                                                AND B.YN_RPT_INCOME = 'T' --지사수수료 명세서 출력여부
				INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) CD			ON A.CD_COMPANY = CD.점포코드

	  WHERE		A.ACCYYMM    =  @업적년월
	    AND		A.CD_COMPANY <> '0000000001' -- IN (SELECT VAL1 FROM dbo.[FN_SPLIT](@점포코드,','))
	    AND		A.ISRCORPCD  =  @보험사코드
	    AND		A.INITEMGBCD = 'C02' 
		AND     CASE WHEN LEFT(@보험사코드,3) = 'ISR' THEN A.INITEMCD		--본사시상은 회사계만 출력
				ELSE '1'
				END
				<>
				CASE @보험사코드
				WHEN 'ISR101' THEN '121'		--본사promotion
				WHEN 'ISR102' THEN '126'		--본사Promotion
				WHEN 'ISR103' THEN '113'		--Promotion(본사용)
				WHEN 'ISR105' THEN '301'		--시책비
				WHEN 'ISR106' THEN '121'		--Promotion(본사용)
				WHEN 'ISR107' THEN '111'		--본사시상
				WHEN 'ISR108' THEN '125'		--본사시상
				WHEN 'ISR109' THEN '301'		--본사promotion
				WHEN 'ISR110' THEN '111'		--본사promotion
				WHEN 'ISR111' THEN '121'		--본사시상
				WHEN 'ISR112' THEN '301'		--본사시상
				WHEN 'ISR113' THEN '301'		--본사promotion
				WHEN 'ISR114' THEN '107'		--본사promotion
				WHEN 'ISR115' THEN '107'		--본사promotion
				WHEN 'ISR117' THEN '107'		--본사시상
				WHEN 'ISR118' THEN '110'		--본사시상
				WHEN 'ISR119' THEN '109'		--본사시상
				WHEN 'ISR201' THEN '310'		--promotion본사
				WHEN 'ISR202' THEN '115'		--Promotion(본사용)
				WHEN 'ISR203' THEN '109'		--본사시상
				WHEN 'ISR204' THEN '103'		--본사시상
				WHEN 'ISR205' THEN '143'		--Promotion(본사)
				WHEN 'ISR206' THEN '123'		--본사시상
				WHEN 'ISR209' THEN '302'		--프로모션(본사)
				WHEN 'ISR210' THEN '308'		--Promotion(본사용)
				WHEN 'ISR212' THEN '111'		--본사시상
				ELSE '0'
				END
		GROUP BY A.CD_COMPANY, A.INITEMCD, B.INITEMNM, CD.순서3, B.SORTNUM  
      ORDER BY CD.순서3, B.SORTNUM  ASC

	 
	
	SELECT	@점포코드			AS 점포코드
	,		항목명				AS 항목명
	,		ISNULL(SUM(금액),0)	AS 금액
	,		ISNULL(SUM(금액1),0)	AS 금액1
	,		순서						
	FROM	#TEMP_소득	
	GROUP BY 항목명, 순서
	
	UNION ALL
	
	SELECT	점포코드,항목명,금액,금액1,순서
	FROM	#TEMP_소득
	ORDER BY 순서

	;

	/************************************************************************************************************************************************************************************
	 4. 공제
	************************************************************************************************************************************************************************************/
	
	SELECT   	
				A.CD_COMPANY    AS 점포코드,    		
				(CASE WHEN ISNULL(B.INITEMNM,'') = '' THEN A.INITEMCD ELSE '<![CDATA['+B.INITEMNM+']]>' END) AS 항목명,  	        
				ISNULL(SUM(A.INCOMEAMT),0)               AS 금액,
				B.SORTNUM								 AS 순서
	INTO		#TEMP_공제   
	   FROM		IS_INCOMEDETAIL A (NOLOCK)
				INNER JOIN IS_INCOMEITEMCODE B (NOLOCK) ON A.ISRCORPCD = B.ISRCORPCD AND A.INITEMGBCD = B.INITEMGBCD AND A.INITEMCD = B.INITEMCD 
				                                                AND B.YN_RPT_INCOME = 'T' --지사수수료 명세서 출력여부
				INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) CD			ON A.CD_COMPANY = CD.점포코드

	  WHERE		A.ACCYYMM    =  @업적년월
	    AND		A.CD_COMPANY <> '0000000001' --IN (SELECT VAL1 FROM dbo.[FN_SPLIT](@점포코드,','))
	    AND		A.ISRCORPCD  =  @보험사코드
	    AND		A.INITEMGBCD = 'C04'

     GROUP BY A.CD_COMPANY, A.INITEMCD, B.INITEMNM, CD.순서3, B.SORTNUM 
      ORDER BY CD.순서3, B.SORTNUM  ASC

	 SELECT	@점포코드			AS 점포코드
	,		항목명				AS 항목명
	,		ISNULL(SUM(금액),0)	AS 금액
	,		순서
							
	FROM	#TEMP_공제	
	GROUP BY 항목명, 순서
	
	UNION ALL
	
	SELECT	점포코드,항목명,금액,순서
	FROM	#TEMP_공제
	ORDER BY 순서


	;
  
END

