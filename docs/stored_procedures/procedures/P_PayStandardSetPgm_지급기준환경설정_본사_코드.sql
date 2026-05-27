-- =============================================
-- Author:		S.H.J
-- Create date: 2016.04.27
-- Description:	지급기준 환경설정(본사) - 코드조회
-- =============================================
CREATE PROCEDURE [dbo].[P_PayStandardSetPgm_지급기준환경설정_본사_코드]
@gbn    AS NVARCHAR(10)

AS
BEGIN
	
	SET NOCOUNT ON;

	IF @gbn = 'A4'   
		BEGIN 
			SELECT	CD_CODE, NM_CODE 
			FROM	SY_HRCODE
			WHERE	CL_CODE = 'IS71'
			AND		CD_CODE <> '*'
			AND		YN_USE = 'T'
			AND		STR_RELATION5 = 'T'	--V5 사용유무
			AND		LEFT(CD_CODE, 2) <> 'F9'
			ORDER BY NO_SORT
		END
	
	ELSE IF @gbn = 'B4'
		BEGIN
			SELECT	REPLACE(CD_CODE, 'ISR', 'CAR') AS CD_CODE, NM_CODE
			FROM	  SY_HRCODE
			WHERE	 CL_CODE = 'IS01'
			AND	   CD_CODE <> '*'
			AND	   YN_USE = 'T'
			AND	   STR_RELATION2 = 'N'
			ORDER BY NO_SORT
		END

	
	ELSE IF @gbn = 'C1'
		BEGIN
			--신입도입지급타입
			SELECT	CD_PAYTYPE		AS CD_CODE
			,		CD_PAYTYPE		AS NM_CODE
			FROM	FAV5_INTRO_NEWCOMER_PAY_TABLE
			WHERE	CD_DEPT = '0000000001'
			GROUP BY CD_PAYTYPE
		END

	ELSE IF @gbn = 'F0209' -- 등급
		BEGIN
			SELECT  CD_CODE		as 등급코드
					, NM_CODE	as 등급명
			FROM	SY_HRCODE 
			WHERE	CL_CODE = 'IS892'
			AND		CD_CODE <> '*' 
		END
 

END

