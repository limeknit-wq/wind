

CREATE PROC [dbo].[P_PayWithdrawPgm_출금등록_추가비례경비총액]
/*========================================================*/
-- 작성일	:	2015.09.14
-- 작성자   :   OH.J.S
-- 수정자   :   IC,KIM
-- 설명     :   수수료 출금등록 Ver2 - 지사별 추가비례경비 총액 정보
-- 변경이력	:	
-- EXEC [P_PayWithdrawPgm_출금등록_추가비례경비총액] '201510', 'SACL'
/*========================================================*/
 @ACCYYMM			AS	NVARCHAR(6)
,@CD_COMPANY		AS	NVARCHAR(10)
AS

BEGIN
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON

--출금자료
	SELECT	ISNULL(SUM(PROPORAMOUNT), 0)	AS PROPORAMOUNT
	FROM	IS_PAYINGOUT
	WHERE	ACCYYMM = @ACCYYMM
	AND		CD_COMPANY = @CD_COMPANY
	
	

END

