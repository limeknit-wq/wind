

CREATE proc [dbo].[P_PayWithdrawPgm_출금등록_출금액체크]
/*========================================================*/
-- 작성일	:	2015.09.14
-- 작성자   :   OH.J.S
-- 수정자   :   IC,KIM  2016.04.26
-- 설명     :   수수료 출금등록 Ver2 - 출금액 체크
-- 변경이력	:	
/*========================================================*/
 @ACCYYMM			AS	NVARCHAR(6)
,@CD_COMPANY		AS  NVARCHAR(10)
,@ISRCORPCD			AS  NVARCHAR(10)
AS

DECLARE	@R_CAPITALRATE	AS NUMERIC(10, 4)	--본사운영경비(비례)
,		@R_EXPENSERATE	AS NUMERIC(10, 4)	--자본적립
,		@R_RESERVERATE	AS NUMERIC(10, 4)	--위험충당
;

BEGIN
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON

/*
	SELECT	@R_CAPITALRATE	=	MAX(A.R_CAPITALRATE) * 100	--본사운영경비(비례)	C03 -> C09
	,		@R_EXPENSERATE	=	MAX(A.R_EXPENSERATE) * 100	--자본적립
															--2011.02.17 김진숙 BY AHN.SM
															-- 업적년월 2011-01 이전 데이터는 0.5%
															--                  이후 데이터는 0%
	,		@R_RESERVERATE	=	MAX(A.R_RESERVERATE) * 100	--위험충당
															--2011.02.17 김진숙 BY AHN.SM
															-- 업적년월 2011-01 이전 데이터는 0.5%
															--                  이후 데이터는 0%
	FROM	(
			SELECT  CASE WHEN CD_CODE = 'C09' THEN NUM_RELATION1 ELSE 0 END	AS R_CAPITALRATE
			,		CASE WHEN CD_CODE = 'C10' THEN NUM_RELATION1 ELSE 0 END	AS R_PROPORRATE
			,		CASE WHEN CD_CODE = 'C04' THEN NUM_RELATION1 ELSE 0 END	AS R_EXPENSERATE
			,		CASE WHEN CD_CODE = 'C05' THEN NUM_RELATION1 ELSE 0 END	AS R_RESERVERATE
			FROM    SY_HRCODE
			WHERE   CL_CODE = 'IS30'
			)	A
	;
*/
 SET @R_EXPENSERATE = 0
 SET @R_EXPENSERATE = 0

                 SELECT @R_RESERVERATE = ISNULL((BC.위험충당금1*100),0) 
	               FROM (
                                          SELECT	A.점포코드
											,		A.점포구분   --AS GB_COMPANY
											,		A.지사등급
											,	 case
												  when A.차월수 <= 24 then 'K5'
												  when A.차월수 >= 25 and A.차월수 <= 48 then 'K6'
												  when A.차월수 >= 49 and A.차월수 <= 60 then 'K7' 
												  else 'K8'
												 end as 차월적용등급
											,		A.차월수 
											,		ISNULL(A.평가공제율, 0) 	AS EVAL_RATE
											FROM	(
													SELECT	점포코드
													,       점포구분
													,		지사등급													
													,		차월수 =	
                                                                   DATEDIFF(MONTH	, CONVERT(DATETIME, SUBSTRING(ov개시년월, 1, 4) + '-' + SUBSTRING(ov개시년월, 5, 2) + '-01', 120)
							                                                        , CONVERT(DATETIME, SUBSTRING(@ACCYYMM, 1, 4) + '-' + SUBSTRING(@ACCYYMM, 5, 2) + '-01', 120)) 
													,		평가공제율		
													FROM	점포마스터  (NOLOCK) 
												   WHERE    점포코드 = @CD_COMPANY
													)	A
													
													--LEFT OUTER JOIN IS_RECRUITRATE_FER_GRADE B	ON	A.지사등급 = B.GR_COMPANY AND A.CD_YEAR = B.CD_YEAR
													--LEFT OUTER JOIN 점포_경과차별리쿠르팅비율 B ON A.지사등급 = B.점포등급코드 AND A.CD_YEAR = B.경과차년도코드 AND @ACCYYMM BETWEEN B.시작년월 AND B.종료년월 
											)	AC	--ON	AA.CD_COMPANY = AC.점포코드 
											LEFT OUTER JOIN 점포_규정관리 BC  (NOLOCK)  on BC.점포구분 = AC.점포구분 
											                                    and BC.등급 = ( case when AC.지사등급 >= AC.차월적용등급 then AC.지사등급 else AC.차월적용등급 end)
											                                    and @ACCYYMM between BC.시작년월 and BC.종료년월 

	----본사운영경비(비례)
	--SELECT	@R_CAPITALRATE = ISNULL(NUM_RELATION1, 0)
	--FROM	SY_HRCODE
	--WHERE	CL_CODE = 'IS30'
	--AND		CD_CODE = 'C03'
	--;


	--Promotion 제외 원수사
	--흥국생명
	IF @ISRCORPCD = 'ISR104'
		SELECT	AA.PAYTOTAL - ISNULL(DD.S_PROMOTION, 0)		AS PAYTOTAL
		,		BB.ACCOUNTNUM								AS ACCOUNTNUM
		,		CC.BANKNM									AS BANKNM
		,		CC.DEPOSITOR								AS DEPOSITOR
		,		@R_CAPITALRATE								AS CAPITALRATE	--본사운영경비(비례)
		,		0											AS PROPORRATE	--추가경비
		,		0											AS PROPORAMOUNT	--추가경비
		,		@R_EXPENSERATE								AS EXPENSERATE	--자본적립
		,		@R_RESERVERATE								AS RESERVERATE	--위험충당
		,		3.3											AS TAXRATE 
		,		0											AS LOANRATE		--차입금이자율
		FROM	(
				SELECT	CD_COMPANY
				,		SUM(PAYTOTAL) AS PAYTOTAL
				FROM	IS_INCOMETOTAL (NOLOCK) 
				WHERE	ACCYYMM = @ACCYYMM
				AND		CD_COMPANY = @CD_COMPANY
				AND		ISRCORPCD = @ISRCORPCD
				AND		SENDYN = 'F'
				GROUP BY CD_COMPANY
				HAVING	SUM(PAYTOTAL) <> 0
				) AA
				LEFT OUTER JOIN (
								SELECT  CD_COMPANY  
								,		ISNULL(SUM(INCOMEAMT), 0) AS S_PROMOTION  
								FROM	IS_INCOMEDETAIL (NOLOCK) 
								WHERE	ACCYYMM = @ACCYYMM  
								AND		CD_COMPANY = @CD_COMPANY
								AND		ISRCORPCD = @ISRCORPCD  
								AND		INITEMGBCD = 'C02'
								AND		INITEMCD = '118'
								GROUP BY CD_COMPANY
								) DD
					ON	AA.CD_COMPANY = DD.CD_COMPANY
				LEFT OUTER JOIN 점포_계좌정보	BB	 (NOLOCK) ON	AA.CD_COMPANY = BB.CD_COMPANY AND BB.ACC_ITEMCD = 'A01'
				LEFT OUTER JOIN 점포_계좌마스터	CC	 (NOLOCK) ON	BB.ACCOUNTNUM = CC.ACCOUNTNUM  
	
		;
	--동부생명
	IF @ISRCORPCD = 'ISR102'
		SELECT	AA.PAYTOTAL - ISNULL(DD.S_PROMOTION, 0)		AS PAYTOTAL
		,		BB.ACCOUNTNUM								AS ACCOUNTNUM
		,		CC.BANKNM									AS BANKNM
		,		CC.DEPOSITOR								AS DEPOSITOR
		,		@R_CAPITALRATE								AS CAPITALRATE	--본사운영경비(비례)
		,		0											AS PROPORRATE	--추가경비
		,		0											AS PROPORAMOUNT	--추가경비
		,		@R_EXPENSERATE								AS EXPENSERATE	--자본적립
		,		@R_RESERVERATE								AS RESERVERATE	--위험충당
		,		3.3											AS TAXRATE
		,		0											AS LOANRATE		--차입금이자율
		FROM	(
				SELECT	CD_COMPANY
				,		SUM(PAYTOTAL) AS PAYTOTAL
				FROM	IS_INCOMETOTAL (NOLOCK) 
				WHERE	ACCYYMM = @ACCYYMM
				AND		CD_COMPANY = @CD_COMPANY
				AND		ISRCORPCD = @ISRCORPCD
				AND		SENDYN = 'F'
				GROUP BY CD_COMPANY
				HAVING	SUM(PAYTOTAL) <> 0
				) AA
				LEFT OUTER JOIN (
								SELECT  CD_COMPANY  
								,		ISNULL(SUM(INCOMEAMT), 0) AS S_PROMOTION  
								FROM	IS_INCOMEDETAIL (NOLOCK) 
								WHERE	ACCYYMM = @ACCYYMM  
								AND		CD_COMPANY = @CD_COMPANY
								AND		ISRCORPCD = @ISRCORPCD  
								AND		INITEMGBCD = 'C02'
								AND		INITEMCD = '119'
								GROUP BY CD_COMPANY
								) DD
					ON	AA.CD_COMPANY = DD.CD_COMPANY
				LEFT OUTER JOIN 점포_계좌정보	BB	 (NOLOCK) ON	AA.CD_COMPANY = BB.CD_COMPANY AND BB.ACC_ITEMCD = 'A01'
				LEFT OUTER JOIN 점포_계좌마스터	CC	 (NOLOCK) ON	BB.ACCOUNTNUM = CC.ACCOUNTNUM  
	
		;
	--삼성화재
	IF @ISRCORPCD = 'ISR210'
		SELECT	AA.PAYTOTAL - ISNULL(DD.S_PROMOTION, 0)		AS PAYTOTAL
		,		BB.ACCOUNTNUM								AS ACCOUNTNUM
		,		CC.BANKNM									AS BANKNM
		,		CC.DEPOSITOR								AS DEPOSITOR
		,		@R_CAPITALRATE								AS CAPITALRATE	--본사운영경비(비례)
		,		0											AS PROPORRATE	--추가경비
		,		0											AS PROPORAMOUNT	--추가경비
		,		@R_EXPENSERATE								AS EXPENSERATE	--자본적립
		,		@R_RESERVERATE								AS RESERVERATE	--위험충당
		,		3.3											AS TAXRATE
		,		0											AS LOANRATE		--차입금이자율
		FROM	(
				SELECT	CD_COMPANY
				,		SUM(PAYTOTAL) AS PAYTOTAL
				FROM	IS_INCOMETOTAL (NOLOCK) 
				WHERE	ACCYYMM = @ACCYYMM
				AND		CD_COMPANY = @CD_COMPANY
				AND		ISRCORPCD = @ISRCORPCD
				AND		SENDYN = 'F'
				GROUP BY CD_COMPANY
				HAVING	SUM(PAYTOTAL) <> 0
				) AA
				LEFT OUTER JOIN (
								SELECT  CD_COMPANY  
								,		ISNULL(SUM(INCOMEAMT), 0) AS S_PROMOTION  
								FROM	IS_INCOMEDETAIL (NOLOCK) 
								WHERE	ACCYYMM = @ACCYYMM  
								AND		CD_COMPANY = @CD_COMPANY
								AND		ISRCORPCD = @ISRCORPCD  
								AND		INITEMGBCD = 'C02'
								AND		INITEMCD = '107'
								GROUP BY CD_COMPANY
								) DD
					ON	AA.CD_COMPANY = DD.CD_COMPANY
				LEFT OUTER JOIN 점포_계좌정보	BB	 (NOLOCK) ON	AA.CD_COMPANY = BB.CD_COMPANY AND BB.ACC_ITEMCD = 'A01'
				LEFT OUTER JOIN 점포_계좌마스터	CC	 (NOLOCK) ON	BB.ACCOUNTNUM = CC.ACCOUNTNUM  
	
		;
	--기타
	ELSE
		--수수료 합계
		SELECT	A.PAYTOTAL

		,		B.ACCOUNTNUM		AS ACCOUNTNUM
		,		C.BANKNM			AS BANKNM
		,		C.DEPOSITOR			AS DEPOSITOR

		,		@R_CAPITALRATE		AS CAPITALRATE	--본사운영경비(비례)
		,		0											AS PROPORRATE	--추가경비
		,		0											AS PROPORAMOUNT	--추가경비
		,		@R_EXPENSERATE		AS EXPENSERATE	--자본적립
		,		@R_RESERVERATE		AS RESERVERATE	--위험충당
		,		3.3					AS TAXRATE
		,		0					AS LOANRATE		--차입금이자율
		FROM	(
				SELECT	CD_COMPANY
				,		SUM(PAYTOTAL)		AS PAYTOTAL 
				FROM	IS_INCOMETOTAL (NOLOCK) 
				WHERE	ACCYYMM = @ACCYYMM
				AND		CD_COMPANY = @CD_COMPANY
				AND		ISRCORPCD = @ISRCORPCD
				AND		SENDYN = 'F'
				GROUP BY CD_COMPANY
				HAVING	SUM(PAYTOTAL) <> 0
				)									A
				LEFT OUTER JOIN 점포_계좌정보	B	 (NOLOCK) ON	A.CD_COMPANY = B.CD_COMPANY AND B.ACC_ITEMCD = 'A01'
				LEFT OUTER JOIN 점포_계좌마스터	C	 (NOLOCK) ON	B.ACCOUNTNUM = C.ACCOUNTNUM  

		;

END

