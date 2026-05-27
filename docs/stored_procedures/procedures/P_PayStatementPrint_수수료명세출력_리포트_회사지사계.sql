-- =============================================
-- Author:		S.H.J
-- Create date: 2016.09.09
-- Description:	수수료 명세서 리포트
-- 수정사항:	2017.02.08 본사시상 은 회사계만 출력 BSPARK

-- P_PayStatementPrint_수수료명세출력_리포트_회사지사계 '201612','ISR106','0000000001'
-- P_PayStatementPrint_수수료명세출력_리포트_회사지사계 '201612','ISR119','JISA'
-- EXEC dbo.P_PayStatementPrint_수수료명세출력_리포트_회사지사계 N'201611',N'ISR101',N'JISA'
-- =============================================
CREATE PROCEDURE [dbo].[P_PayStatementPrint_수수료명세출력_리포트_회사지사계]
 @업적년월		AS NVARCHAR(6)
,@보험사코드	AS NVARCHAR(10)
,@점포코드		AS NVARCHAR(10)

AS
BEGIN
	 
	SET NOCOUNT ON;


	/************************************************************************************************************************************************************************************
	 0. 본문
	************************************************************************************************************************************************************************************/
 
	SELECT	@점포코드	AS 점포코드
	;
	
	/************************************************************************************************************************************************************************************
	 1. 총소득
	************************************************************************************************************************************************************************************/
	
	IF @점포코드 = '0000000001'
	BEGIN
		SELECT  IC.ACCYYMM						AS 업적년월,	        
				'0000000001'					AS 점포코드,			    
		        '회사계'						AS 점포명,
				'<![CDATA['+SY.NM_CODE+' 수수료명세서'+']]>'		AS 보험사명,
		        ISNULL(SUM(IC.PAYTOTAL),0)			AS 지급총액,
				ISNULL(SUM(IC.INCOMEAMT),0)			AS 소득금액,
				ISNULL(SUM(IC.RETURNAMT),0)			AS 공제금액

		 FROM	IS_INCOMETOTAL			IC WITH(NOLOCK) 
				INNER JOIN SY_HRCODE	SY  (NOLOCK) ON SY.CL_CODE = 'IS01' AND IC.ISRCORPCD = SY.CD_CODE

		 WHERE	IC.ACCYYMM    = @업적년월
		 AND	IC.CD_COMPANY = '0000000001' -- (SELECT VAL1 FROM dbo.[FN_SPLIT](@점포코드,','))
		 AND	IC.ISRCORPCD  = @보험사코드

		 GROUP BY IC.ACCYYMM, SY.NM_CODE
	END
	
	ELSE IF @점포코드 = 'JISA'
	BEGIN
		SELECT  IC.ACCYYMM						AS 업적년월,	        
				'JISA'							AS 점포코드,			    
		        '지사계'						AS 점포명,
				'<![CDATA['+SY.NM_CODE+' 수수료명세서'+']]>'		AS 보험사명,
		        ISNULL(SUM(IC.PAYTOTAL),0)		AS 지급총액,
				ISNULL(SUM(IC.INCOMEAMT),0)		AS 소득금액,
				ISNULL(SUM(IC.RETURNAMT),0)		AS 공제금액

		 FROM	IS_INCOMETOTAL			IC WITH(NOLOCK) 
				INNER JOIN SY_HRCODE	SY  (NOLOCK) ON SY.CL_CODE = 'IS01' AND IC.ISRCORPCD = SY.CD_CODE

		 WHERE	IC.ACCYYMM    = @업적년월
		 AND	IC.CD_COMPANY <> '0000000001' -- (SELECT VAL1 FROM dbo.[FN_SPLIT](@점포코드,','))
		 AND	IC.ISRCORPCD  = @보험사코드
		 
		 GROUP BY IC.ACCYYMM, SY.NM_CODE
	END
	;
 
	/************************************************************************************************************************************************************************************
	 2. 실적
	************************************************************************************************************************************************************************************/

	IF @점포코드 = '0000000001'
	BEGIN
	 SELECT '0000000001'          AS 점포코드,    
			(CASE WHEN ISNULL(B.INITEMNM,'') = '' THEN A.INITEMCD ELSE '<![CDATA['+B.INITEMNM+']]>' END) AS 항목명,
	        ISNULL(SUM(A.CONTACTAMT),0)    AS 금액
	 --  INTO	#TEMP_실적    	
	   FROM	IS_INCOMERESULT A (NOLOCK)
	        INNER JOIN IS_INCOMEITEMCODE B (NOLOCK) ON A.ISRCORPCD = B.ISRCORPCD AND A.INITEMGBCD = B.INITEMGBCD AND A.INITEMCD = B.INITEMCD
				                                            AND B.YN_RPT_INCOME = 'T' --지사수수료 명세서 출력여부

	  WHERE	A.ACCYYMM     =  @업적년월
	    AND	A.CD_COMPANY  = '0000000001' -- IN (SELECT VAL1 FROM dbo.[FN_SPLIT](@점포코드,','))
	    AND	A.ISRCORPCD   =  @보험사코드
	    AND	A.INITEMGBCD = 'C01'       --실적 (C01)
		
		GROUP BY A.INITEMCD, B.INITEMNM, B.SORTNUM
      ORDER BY B.SORTNUM ASC


	END

	ELSE IF @점포코드 = 'JISA'
	BEGIN
		SELECT	'JISA'	AS 점포코드,    
				(CASE WHEN ISNULL(B.INITEMNM,'') = '' THEN A.INITEMCD ELSE '<![CDATA['+B.INITEMNM+']]>' END) AS 항목명,
				ISNULL(SUM(A.CONTACTAMT),0)    AS 금액
  	
		FROM	IS_INCOMERESULT A (NOLOCK)
	    INNER JOIN IS_INCOMEITEMCODE B (NOLOCK) ON A.ISRCORPCD = B.ISRCORPCD AND A.INITEMGBCD = B.INITEMGBCD AND A.INITEMCD = B.INITEMCD
				                                            AND B.YN_RPT_INCOME = 'T' --지사수수료 명세서 출력여부

		WHERE	A.ACCYYMM     =  @업적년월
	    AND		A.CD_COMPANY  <> '0000000001' 
	    AND		A.ISRCORPCD   =  @보험사코드
	    AND		A.INITEMGBCD = 'C01'       --실적 (C01)
		
		GROUP BY A.INITEMCD, B.INITEMNM, B.SORTNUM
		 ORDER BY B.SORTNUM ASC
	END
 
	;

	/************************************************************************************************************************************************************************************
	 3. 소득
	************************************************************************************************************************************************************************************/
	

	IF @점포코드 = '0000000001'
	BEGIN
		SELECT  '0000000001' AS 점포코드,  		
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
					 END				AS 금액1
 
		FROM	IS_INCOMEDETAIL A (NOLOCK)
				INNER JOIN IS_INCOMEITEMCODE B (NOLOCK) ON A.ISRCORPCD = B.ISRCORPCD AND A.INITEMGBCD = B.INITEMGBCD AND A.INITEMCD = B.INITEMCD 
				                                                AND B.YN_RPT_INCOME = 'T' --지사수수료 명세서 출력여부
			 
		WHERE	A.ACCYYMM    =  @업적년월
		AND		A.CD_COMPANY = '0000000001' -- IN (SELECT VAL1 FROM dbo.[FN_SPLIT](@점포코드,','))
		AND		A.ISRCORPCD  =  @보험사코드
		AND		A.INITEMGBCD = 'C02' 
		GROUP BY A.INITEMCD, B.INITEMNM, B.SORTNUM
		 ORDER BY B.SORTNUM ASC
 
	END

	ELSE IF @점포코드 = 'JISA'
	BEGIN
		SELECT  'JISA'	AS 점포코드,    		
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
					 ELSE ISNULL(SUM(A.INCOMEAMT),0)
					 END				AS 금액1
 
		FROM	IS_INCOMEDETAIL A (NOLOCK)
				INNER JOIN IS_INCOMEITEMCODE B (NOLOCK) ON A.ISRCORPCD = B.ISRCORPCD AND A.INITEMGBCD = B.INITEMGBCD AND A.INITEMCD = B.INITEMCD 
				                                                AND B.YN_RPT_INCOME = 'T' --지사수수료 명세서 출력여부
			 
		WHERE	A.ACCYYMM    =  @업적년월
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

		GROUP BY A.INITEMCD, B.INITEMNM, B.SORTNUM
		 ORDER BY B.SORTNUM ASC
	END

	
	

	/************************************************************************************************************************************************************************************
	 4. 공제
	************************************************************************************************************************************************************************************/
	

	IF @점포코드 = '0000000001'
	BEGIN
		SELECT  '0000000001' AS 점포코드,   		
				(CASE WHEN ISNULL(B.INITEMNM,'') = '' THEN A.INITEMCD ELSE '<![CDATA['+B.INITEMNM+']]>' END) AS 항목명,  	        
				ISNULL(SUM(A.INCOMEAMT),0)               AS 금액
  
		FROM	IS_INCOMEDETAIL A (NOLOCK)
				INNER JOIN IS_INCOMEITEMCODE B (NOLOCK) ON A.ISRCORPCD = B.ISRCORPCD AND A.INITEMGBCD = B.INITEMGBCD AND A.INITEMCD = B.INITEMCD 
				                                                AND B.YN_RPT_INCOME = 'T' --지사수수료 명세서 출력여부
		WHERE	A.ACCYYMM    =  @업적년월
		AND		A.CD_COMPANY = '0000000001' --IN (SELECT VAL1 FROM dbo.[FN_SPLIT](@점포코드,','))
		AND		A.ISRCORPCD  =  @보험사코드
		AND		A.INITEMGBCD = 'C04'

		GROUP BY A.INITEMCD, B.INITEMNM, B.SORTNUM
		ORDER BY B.SORTNUM ASC
		
	END

	ELSE IF @점포코드 = 'JISA'
	BEGIN
		SELECT  'JISA'	AS 점포코드,    		
				(CASE WHEN ISNULL(B.INITEMNM,'') = '' THEN A.INITEMCD ELSE '<![CDATA['+B.INITEMNM+']]>' END) AS 항목명,  	        
				ISNULL(SUM(A.INCOMEAMT),0)               AS 금액

		FROM	IS_INCOMEDETAIL A (NOLOCK)
				INNER JOIN IS_INCOMEITEMCODE B (NOLOCK) ON A.ISRCORPCD = B.ISRCORPCD AND A.INITEMGBCD = B.INITEMGBCD AND A.INITEMCD = B.INITEMCD 
				                                                AND B.YN_RPT_INCOME = 'T' --지사수수료 명세서 출력여부
		WHERE	A.ACCYYMM    =  @업적년월
		AND		A.CD_COMPANY <> '0000000001' --IN (SELECT VAL1 FROM dbo.[FN_SPLIT](@점포코드,','))
		AND		A.ISRCORPCD  =  @보험사코드
		AND		A.INITEMGBCD = 'C04'

		GROUP BY A.INITEMCD, B.INITEMNM, B.SORTNUM
		ORDER BY B.SORTNUM ASC
		
	END
	;
  
END

