/*========================================================*/
-- 작성일	:	2017.02.06
-- 작성자	:	서정배
-- 설명		:	교육신청 - 교육과정 저장
-- 변경이력	:	
-- EXEC P_EducationRequest_교육과정저장 ~~~~
/*========================================================*/
CREATE PROCEDURE [dbo].[P_EducationRequest_교육과정저장]
	-- Add the parameters for the stored procedure here
 @MOD				AS	NVARCHAR(1)
,@일련번호			AS	BIGINT
,@교육주체			AS	NVARCHAR(10)
,@교육과정			AS	NVARCHAR(250)
,@신청대상			AS	NVARCHAR(300)	=	''
,@교육내용			AS	NVARCHAR(500)	=	''

,@NO_REGIST			AS	NVARCHAR(10)
AS
BEGIN
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON

		
	IF @MOD IN ('I','U') 
	BEGIN
		UPDATE	IS_교육과정
		SET		교육주체			= @교육주체
		,		교육과정			= @교육과정
		,		신청대상			= @신청대상
		,		교육내용			= @교육내용

		,		수정사원			= @NO_REGIST
		,		수정일자			= GETDATE()
		WHERE	일련번호 = @일련번호
		;
	END

	IF @@ROWCOUNT = 0 -- 신규등록 ==============================================================================================================
	BEGIN
		INSERT INTO IS_교육과정
				(	교육주체
				,	교육과정
				,	신청대상
				,	교육내용

				,	등록사원
				,	등록일자
				,	수정사원
				,	수정일자
				)
		VALUES	(	@교육주체
				,	@교육과정
				,	@신청대상
				,	@교육내용

				,	@NO_REGIST
				,	GETDATE()
				,	@NO_REGIST
				,	GETDATE()
				)
		;
	END
END

