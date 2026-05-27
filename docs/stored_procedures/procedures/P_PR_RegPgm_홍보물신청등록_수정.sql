
 

CREATE PROC [dbo].[P_PR_RegPgm_홍보물신청등록_수정]
/*========================================================*/
-- 작성일	:	2011.05.31
-- 작성자	:	bseungkoo
-- 설명		:	홍보물 신청 현황 수정 - 저장
/*========================================================*/
 
 @SEQNO				AS	BIGINT

,@DT_SUBMIT			AS	NVARCHAR(8)
,@DT_DELIVERY		AS	NVARCHAR(8)
,@NO_DELIVERY		AS	NVARCHAR(10)
,@MEMO				AS	NVARCHAR(255)
 
,@NO_MODIFY			AS	NVARCHAR(10)
AS

BEGIN
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON	

	--
	UPDATE	IS_BROCHURE
	SET		DT_SUBMIT		= @DT_SUBMIT
	,		DT_DELIVERY		= @DT_DELIVERY
	,		NO_DELIVERY		= @NO_DELIVERY
	,		MEMO			= @MEMO

	,		NO_MODIFY		= @NO_MODIFY
	,		DT_MODIFY		= GETDATE()
	WHERE	SEQNO = @SEQNO
	;

END

