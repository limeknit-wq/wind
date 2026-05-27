-- =============================================
-- Author:		S.H.J
-- Create date: 2016.03.04
-- Description:	문서수발대장 삭제
-- =============================================
create PROCEDURE [dbo].[P_DocumentMaster_ET_DOCUMENT_D]
 @TabGbn		AS	NVARCHAR(2)
,@APT_DATE		AS	NVARCHAR(8)
,@DRF_DATE		AS	NVARCHAR(8)
,@SEQNO			AS	BIGINT
,@NO_EMP		AS	NVARCHAR(10)
,@SND_YEAR		AS	NVARCHAR(4)
,@SEQ_NUM		AS	NVARCHAR(5)



AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	IF @TabGbn = '0'	-- 문서 수발 접수부
	begin
		DELETE FROM ET_DOCUMENT_RECEIVE
		WHERE		APT_DATE = @APT_DATE
		AND			SEQNO = @SEQNO	
	end

	IF @TabGbn = '1'	-- 문서 수발 발신부
	begin
		DELETE FROM ET_DOCUMENT_SENDING
		WHERE		SND_YEAR = @SND_YEAR
		AND			SEQ_NUM = @SEQ_NUM
		
		
	end

	IF @TabGbn = '2'	-- 내부 결재 문서
	begin
		DELETE FROM ET_DOCUMENT_DRAFT
		WHERE		DRF_DATE = @DRF_DATE
		AND			SEQNO = @SEQNO

	end


END

