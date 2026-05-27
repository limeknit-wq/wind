-- Type: SQL_SCALAR_FUNCTION



CREATE FUNCTION [dbo].[UFN_GET_DEPT_LEVEL]
/*========================================================
-- 작성일		: 2010.10.21
-- 작성자		: HA
-- 최종수정일   : 
-- 최종수정자   : 
-- 설명			: 부서 레벨 조회
--SELECT UFN_GET_DEPT_LEVEL @ID_USER
==================================================== */ 
(
	@ID_USER				AS      NVARCHAR(15)
)
RETURNS VARCHAR(100)

AS

BEGIN

DECLARE	@RTN_VAL		INT
,		@CD_AUTHORITY	AS NVARCHAR(10)
,		@CD_JOBRES		AS NVARCHAR(10)
,		@CD_COMPANY_TMP AS NVARCHAR(10)
;

    --권한 체크
	SELECT	@CD_AUTHORITY	= A.CD_AUTHORITY
	,		@CD_JOBRES		= B.CD_JOBRES
	,		@CD_COMPANY_TMP = B.CD_COMPANY
	FROM	SY_SYSUSER A
			LEFT OUTER JOIN HU_PERSON B	ON	A.NO_EMP = B.NO_EMP
	WHERE	A.NO_EMP = @ID_USER
	;
	/*
	--0 레벨
	--	@NO_REGIST = 'ADMIN' : 관리자
	--	@CD_COMPANY_TMP = 'AAKG' : 본사소속
	--	@CD_JOBRES IN ('B00', 'B01') 지역본부(본부장)(본부총무)
	--3 레벨
	--@관리지사(C00)(C01)(C02)
	--4 레벨
	--@관리지점(E00)(E01)(E02)
	--5 레벨
	--@FP팀장(F00)
	*/
	SET @RTN_VAL	=	CASE	
						WHEN @ID_USER = 'ADMIN' OR @CD_COMPANY_TMP = 'AAKG'
							  OR @CD_AUTHORITY IN ('B00','B01')
							THEN 0
						WHEN @CD_AUTHORITY IN ('C00','C01','C02')
							THEN 3
						WHEN @CD_AUTHORITY IN ('E00','E01','E02')
							THEN 4
						WHEN @CD_AUTHORITY IN ('F00','F00')
							THEN 5
						ELSE 6
						END
    RETURN @RTN_VAL;

END


