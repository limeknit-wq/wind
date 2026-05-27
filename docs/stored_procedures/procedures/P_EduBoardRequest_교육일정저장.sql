

CREATE PROC [dbo].[P_EduBoardRequest_교육일정저장]
/*========================================================*/
-- 작성일	:	2016.06.13
-- 작성자	:	
-- 설명		:	교육신청 - 교육일정 등록
-- 변경이력	:	 
--
/*========================================================*/
 @MOD				AS	NVARCHAR(1)
,@EDU_SEQ			AS	BIGINT
,@EDU_ISRCD			AS	NVARCHAR(10)
,@EDU_SDT			AS	NVARCHAR(8)
,@EDU_EDT			AS	NVARCHAR(8)
,@EDU_DT			AS	NVARCHAR(8)
,@EDU_STM			AS	NVARCHAR(4)
,@EDU_ETM			AS	NVARCHAR(4)
,@EDU_CURRICULUM	AS	NVARCHAR(250)
,@EDU_COURSEDETAIL  AS	NVARCHAR(500)	=	''
,@EDU_PLACE			AS	NVARCHAR(100)
,@TIMELIMIT_SDT		AS	NVARCHAR(8)
,@TIMELIMIT_EDT		AS	NVARCHAR(8)
,@MAX_PERSON		AS	INT
,@EDU_BIGO			AS	NVARCHAR(300)	=	''

,@NO_REGIST			AS	NVARCHAR(10)
AS

BEGIN
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON
		
	IF @MOD IN ('I','U') 
	BEGIN
		UPDATE	IS_EDUCATION_MAIN
		SET		EDU_ISRCD			= @EDU_ISRCD
		,		EDU_SDT				= @EDU_SDT
		,		EDU_EDT				= @EDU_EDT
		,		EDU_DT				= @EDU_DT
		,		EDU_STM				= @EDU_STM
		,		EDU_ETM				= @EDU_ETM
		,		EDU_CURRICULUM		= @EDU_CURRICULUM
		,		EDU_COURSEDETAIL	= @EDU_COURSEDETAIL
		,		EDU_PLACE			= @EDU_PLACE
		,		TIMELIMIT_SDT		= @TIMELIMIT_SDT
		,		TIMELIMIT_EDT		= @TIMELIMIT_EDT
		,		MAX_PERSON			= @MAX_PERSON
		,		EDU_BIGO			= @EDU_BIGO

		,		NO_MODIFY			= @NO_REGIST
		,		DT_MODIFY			= GETDATE()
		WHERE	EDU_SEQ = @EDU_SEQ
		;
	END

	IF @@ROWCOUNT = 0 -- 신규등록 ==============================================================================================================
	BEGIN
		INSERT INTO IS_EDUCATION_MAIN
				(	EDU_ISRCD
				,	EDU_SDT
				,	EDU_EDT
				,	EDU_DT
				,	EDU_STM
				,	EDU_ETM
				,	EDU_CURRICULUM
				,	EDU_COURSEDETAIL
				,	EDU_PLACE
				,	TIMELIMIT_SDT
				,	TIMELIMIT_EDT
				,	MAX_PERSON
				,	EDU_BIGO

				,	NO_REGIST
				,	DT_REGIST
				,	NO_MODIFY
				,	DT_MODIFY
				)
		VALUES	(	@EDU_ISRCD
				,	@EDU_SDT
				,	@EDU_EDT
				,	@EDU_DT
				,	@EDU_STM
				,	@EDU_ETM
				,	@EDU_CURRICULUM
				,	@EDU_COURSEDETAIL
				,	@EDU_PLACE
				,	@TIMELIMIT_SDT
				,	@TIMELIMIT_EDT
				,	@MAX_PERSON
				,	@EDU_BIGO

				,	@NO_REGIST
				,	GETDATE()
				,	@NO_REGIST
				,	GETDATE()
				)
		;
	END


	

/*
	ELSE IF @MOD = 'D'
	BEGIN
		--2015.10.30
		--신청자 리스트
		DELETE
		FROM	IS_EDUCATION_REQUEST
		WHERE	EDU_IDX = @EDU_SEQ
		;
		--메인
		DELETE	
		FROM	IS_EDUCATION_MAIN
		WHERE	EDU_SEQ = @EDU_SEQ
		;
	END
*/

END






