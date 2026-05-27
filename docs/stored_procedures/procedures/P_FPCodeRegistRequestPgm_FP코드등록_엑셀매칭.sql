-- =============================================
-- Author:		S.H.J
-- Create date: 2016.05.23
-- Description:	FP코드 등록신청 엑셀 업로드시 정보 가져오기
--  exec [P_FPCodeRegistRequestPgm_FP코드등록_엑셀매칭] 
-- =============================================
CREATE PROCEDURE [dbo].[P_FPCodeRegistRequestPgm_FP코드등록_엑셀매칭]

AS
BEGIN
	
	SET NOCOUNT ON;

		-- 사원
		SELECT  사원코드, 사원명, 점포코드 as 지점, 점포명 as 지점명, 주민번호
		FROM	사원마스터V
		where	본부 <> '0000000010'
	 
		-- 코드
		SELECT	CD_CODE AS ISRCORPCD
		,		NM_CODE AS ISRCORPNM
		,		NO_SORT
		FROM	SY_HRCODE
		WHERE	CL_CODE = 'IS01'
		AND		CD_CODE <> '*'
		AND		STR_RELATION4 = 'T'

 
    
END

