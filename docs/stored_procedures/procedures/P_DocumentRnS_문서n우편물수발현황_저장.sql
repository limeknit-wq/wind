-- =============================================
-- Author:		S.H.J
-- Create date: 2016.05.03
-- Description:	문서n우편물수발현황_저장
-- =============================================
CREATE PROCEDURE [dbo].[P_DocumentRnS_문서n우편물수발현황_저장]
 @MOD				AS	NVARCHAR(1)
,@CD_BRANCH			AS	NVARCHAR(10)
,@SEQNO				AS	BIGINT

,@ISRCORP_NAME		AS	NVARCHAR(30)
,@DOC_NUMBER		AS	NVARCHAR(30)
,@RCV_DATE			AS	NVARCHAR(8)
,@DOC_CONTENT		AS	NVARCHAR(200)
,@ETC_BIGO			AS	NVARCHAR(100)

,@NO_REGIST			AS	NVARCHAR(10)
AS
BEGIN
	
	SET NOCOUNT ON;

    IF NOT EXISTS	(
						SELECT	1
						FROM	ET_BRANCH_DOC_SENDING
						WHERE	SEQNO = @SEQNO
						)

			INSERT INTO ET_BRANCH_DOC_SENDING
					(	CD_BRANCH
					,	ISRCORP_NAME

					,	DOC_NUMBER
					,	RCV_DATE
					,	DOC_CONTENT
					,	ETC_BIGO
					
					,	NO_REGIST
					,	DT_REGIST
					,	NO_MODIFY
					,	DT_MODIFY
					)
			VALUES	(	@CD_BRANCH
					,	@ISRCORP_NAME

					,	@DOC_NUMBER
					,	@RCV_DATE
					,	@DOC_CONTENT
					,	@ETC_BIGO

					,	@NO_REGIST
					,	GETDATE()
					,	@NO_REGIST
					,	GETDATE()
					)
	
		 ELSE
			UPDATE	ET_BRANCH_DOC_SENDING
			SET		ISRCORP_NAME	= @ISRCORP_NAME
			,		DOC_NUMBER		= @DOC_NUMBER
			,		RCV_DATE		= @RCV_DATE
			,		DOC_CONTENT		= @DOC_CONTENT
			,		ETC_BIGO		= @ETC_BIGO

			,		NO_MODIFY		= @NO_REGIST
			,		DT_MODIFY		= GETDATE()

			WHERE	SEQNO = @SEQNO

	IF @MOD = 'D'
		BEGIN
			DELETE
			FROM	ET_BRANCH_DOC_SENDING
			WHERE	SEQNO = @SEQNO
		END
END

