/*========================================================*/
-- 작성일	:	2017.02.08
-- 작성자	:	서정배
-- 설명		:	교육신청 - 교육신청저장
-- 변경이력	:	
-- EXEC P_EducationRequest_교육과정저장 ~~~~
/*========================================================*/
CREATE PROCEDURE [dbo].[P_EducationRequest_p01_교육신청저장]
	-- Add the parameters for the stored procedure here
 @MOD				AS	NVARCHAR(1)
,@일정일련번호		AS	BIGINT
,@사원코드			AS	NVARCHAR(10)
,@연락처			AS	NVARCHAR(20)
,@비고				AS	NVARCHAR(500)	=	''

,@NO_REGIST			AS	NVARCHAR(10)
AS
BEGIN
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON

		
	IF @MOD IN ('I','U') 
	BEGIN
		UPDATE	IS_교육신청
		SET		연락처				= @연락처
		,		비고				= @비고

		,		수정사원			= @NO_REGIST
		,		수정일자			= GETDATE()
		WHERE	일정_일련번호 = @일정일련번호
		AND		사원코드 = @사원코드
		;
	END

	IF @@ROWCOUNT = 0 -- 신규등록 ==============================================================================================================
	BEGIN
		INSERT INTO IS_교육신청
				(	일정_일련번호
				,	사원코드
				,	참석여부
				,	연락처
				,	비고

				,	등록사원
				,	등록일자
				,	수정사원
				,	수정일자
				)
		VALUES	(	@일정일련번호
				,	@사원코드
				,	NULL
				,	@연락처
				,	@비고

				,	@NO_REGIST
				,	GETDATE()
				,	@NO_REGIST
				,	GETDATE()
				)
		;
	END
END

