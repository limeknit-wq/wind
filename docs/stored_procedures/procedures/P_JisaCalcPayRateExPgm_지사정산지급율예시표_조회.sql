-- =============================================
-- Author:		S.H.J
-- Create date: 2016.07.05
-- Description:	지사정산 지급율 예시표 조회

-- exec P_JisaCalcPayRateExPgm_지사정산지급율예시표_조회 '','201501','201607'
-- =============================================
CREATE PROCEDURE [dbo].[P_JisaCalcPayRateExPgm_지사정산지급율예시표_조회]
@보험사코드		AS NVARCHAR(10)
, @시작년월		AS NVARCHAR(6)
, @종료년월		AS NVARCHAR(6)

AS
BEGIN
	
	SET NOCOUNT ON;

	SELECT	IDX				AS 일련번호
			, CATEGORY		AS 보험사코드
			, NOTICEFROM	AS 업적년월
			, TITLE			AS 제목
			, CONTENTS		AS 내용
			, NO_EMP		AS 등록자
			, REGDATE		AS 등록일자
			, EDIT_NO_EMP	AS 수정자
			, EDITDATE		AS 수정일자

	FROM	BO_BOARD_PayEx
	
	WHERE	CATEGORY	LIKE @보험사코드 +'%'
	AND		NOTICEFROM	BETWEEN @시작년월 AND @종료년월

END


