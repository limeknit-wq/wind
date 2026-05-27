-- Type: SQL_TABLE_VALUED_FUNCTION

/***************************************************************
-- 작성일	:	2016.02.25
-- 작성자	:	B.S.H
-- 설명		:	지사수수료>원수사별 업적 및 수수료(세부)>한화생명 : 업적분 - 25회 통산유지율(%) R126

-- 변경이력	: 
-- 참고사항	: 

-- 구 PROC : SELECT * FROM [K-TAMS].[UFN_GET_ISR107_R]('201510', 'A601000')
-- 신 PROC : SELECT * FROM [KGA_MAIN].[UFN_GET_ISR107_R]('201510', 'A601000')

-- Drop FUNCTION UFN_GET_ISR107_R
***************************************************************/

CREATE FUNCTION [dbo].[UFN_GET_ISR107_R]
(	
 @ACCYYMM		AS	NVARCHAR(10)		--기준년월
,@CD_DEPT		AS	NVARCHAR(30)		--소속사코드(부서코드로변경)
)
RETURNS @Return_Table TABLE 
(
 CD_DEPT				NVARCHAR(10)
,C01_R126_R			NUMERIC(10, 4)
)

BEGIN 

	DECLARE @I_CD_DEPT AS	NVARCHAR(10);

	DECLARE @C01_R126_R		AS NUMERIC(10, 4);

	IF @CD_DEPT = '%' OR @CD_DEPT = ''
		SET @I_CD_DEPT = 'AAAA';
		
	--지사전체의 소속사명을 보여주기 위한 
	IF LEFT(@CD_DEPT ,2) = 'JI'
		SET @I_CD_DEPT = RTRIM(SUBSTRING(@CD_DEPT, 3, 20));
	ELSE
		SET @I_CD_DEPT = @CD_DEPT;

--2011.08.19 김진숙 bseungkoo
--	값		: 유지총환산월초(YUJICONVERTFEE) / 모집총환산월초(MOJIPCONVERTFEE)(소수점 1자리 까지 반올림)
--				단,  모집총환산월초가 0인 경우  결과값을 100%로 수정

--	SELECT	@C01_R126_R = CASE WHEN (ISNULL(SUM(YUJICMIP), 0) = 0 OR ISNULL(SUM(MOJIPCMIP), 0) = 0) THEN 0
--							   ELSE ISNULL(SUM(YUJICMIP), 0) / ISNULL(SUM(MOJIPCMIP), 0) END
	SELECT	@C01_R126_R = CASE WHEN ISNULL(SUM(모집총환산월초), 0) = 0 THEN 1
							   ELSE ISNULL(SUM(유지총환산월초), 0) / ISNULL(SUM(모집총환산월초), 0) END
	FROM	RAW_한화생명_건별유지율 A --IS_INCOMEISR107_TYPE6 A
		INNER JOIN [K-TAMS]..UFN_GET_DEPT_TO_COMPANY3(@I_CD_DEPT) B ON A.소속사코드= B.CD_COMPANY	--조회조건
	WHERE	마감년월 = @ACCYYMM
	AND		유지율산출대상제외여부 <> 'Y'
	;
	
	INSERT INTO @Return_Table	(	CD_DEPT
									,C01_R126_R
								)
						VALUES	(	@CD_DEPT,
									ISNULL(@C01_R126_R, 0)
								)
	;

	RETURN
END








