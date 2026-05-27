-- =============================================
-- Author:		S.H.J
-- Create date: 2016.12.02
-- Description: 지사수수료 정산결과 상세 조회 - 지사정산 지급율 예시표 팝업

-- exec P_IncomePgm_지사수수료정산조회_예시표 'ISR101','201611'
-- =============================================
CREATE PROCEDURE [dbo].[P_IncomePgm_지사수수료정산조회_예시표]
@보험사코드		AS NVARCHAR(10)
, @업적년월		AS NVARCHAR(6)
 
AS
DECLARE 
  @IDX_S	  AS INT

BEGIN
	
	SET NOCOUNT ON;

	SET @IDX_S = (	SELECT MAX(IDX)
					FROM	BO_BOARD_PayEx 
					WHERE	CATEGORY = @보험사코드 AND NOTICEFROM	<= @업적년월 )
	
	SELECT	NOTICEFROM	AS 업적년월
			, TITLE		AS 제목
			, CONTENTS	AS 내용

	FROM	BO_BOARD_PayEx
	
	WHERE	IDX	= @IDX_S  
 

END

