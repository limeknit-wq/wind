/*========================================================*/
-- 작성일	:	2017.02.07
-- 작성자	:	서정배
-- 설명		:	교육신청 - 교육일정 저장
-- 변경이력	:	
-- EXEC P_EducationSchedule_교육일정저장 ~~~~
/*========================================================*/
CREATE PROCEDURE [dbo].[P_EducationSchedule_교육일정저장]
 @MOD				AS	NVARCHAR(1)
,@일련번호			AS	BIGINT
,@과정_일련번호		AS	BIGINT
,@교육일자			AS	NVARCHAR(8)
,@시작시간			AS	NVARCHAR(4)
,@종료시간			AS	NVARCHAR(4)
,@신청시작일자		AS	NVARCHAR(8)
,@신청종료일자		AS	NVARCHAR(8)
,@정원				AS	INT
,@장소				AS	NVARCHAR(500)

,@NO_REGIST			AS	NVARCHAR(10)
AS
BEGIN
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON

		
	IF @MOD IN ('I','U') 
	BEGIN
		UPDATE	IS_교육일정
		SET		교육일자			= @교육일자
		,		시작시간			= @시작시간
		,		종료시간			= @종료시간
		,		신청시작일자		= @신청시작일자
		,		신청종료일자		= @신청종료일자
		,		정원				= @정원
		,		@장소				= @장소

		,		수정사원			= @NO_REGIST
		,		수정일자			= GETDATE()
		WHERE	일련번호 = @일련번호
		;
	END

	IF @@ROWCOUNT = 0 -- 신규등록 ==============================================================================================================
	BEGIN
		INSERT INTO IS_교육일정
				(	과정_일련번호
				,	교육일자
				,	시작시간
				,	종료시간
				,	신청시작일자
				,	신청종료일자
				,	정원
				,	장소

				,	등록사원
				,	등록일자
				,	수정사원
				,	수정일자
				)
		VALUES	(	@과정_일련번호
				,	@교육일자
				,	@시작시간
				,	@종료시간
				,	@신청시작일자
				,	@신청종료일자
				,	@정원
				,	@장소

				,	@NO_REGIST
				,	GETDATE()
				,	@NO_REGIST
				,	GETDATE()
				)
		;
	END
END

