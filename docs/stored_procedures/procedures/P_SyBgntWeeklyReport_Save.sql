



CREATE PROC [dbo].[P_SyBgntWeeklyReport_Save]
/*========================================================*/
-- 작성일  : 2010-11-16
-- 작성자  : HA 
-- 최종수정일   : 
-- 최종수정자   : 
-- 설명			: 주간업무보고 저장
-- 변경
/*========================================================*/ 
 @MOD  					AS NVARCHAR(1)
,@SEQNO					AS NVARCHAR(8)
,@DT_S_THISWEEK			AS NVARCHAR(10)
,@DT_E_THISWEEK			AS NVARCHAR(10)
,@CON_THISWEEK			AS NVARCHAR(MAX)
,@DT_S_NEXTWEEK			AS NVARCHAR(10)
,@DT_E_NEXTWEEK			AS NVARCHAR(10)
,@CON_NEXTWEEK			AS NVARCHAR(MAX)
,@CON_ISSUE				AS NVARCHAR(MAX)
,@CON_HELP				AS NVARCHAR(MAX)
,@DEPT_HELP				AS NVARCHAR(100)
,@DT_HELP				AS NVARCHAR(10)

,@NO_REGIST				AS NVARCHAR(10)
AS

DECLARE @MSG	AS  NVARCHAR(200);

BEGIN
SET QUOTED_IDENTIFIER ON
Set NOCOUNT on


	IF	@MOD = 'I'
	BEGIN
		INSERT INTO SY_BGNTWEEKLYREPORT (	DT_S_THISWEEK	
										,	DT_E_THISWEEK	
										,	CON_THISWEEK	
										,	DT_S_NEXTWEEK	
										,	DT_E_NEXTWEEK	
										,	CON_NEXTWEEK	
										,	CON_ISSUE		
										,	CON_HELP		
										,	DEPT_HELP		
										,	DT_HELP	
										,	NO_REGIST
										,	DT_REGIST
										,	NO_MODIFY
										,	DT_MODIFY
										)
							VALUES		(	REPLACE(REPLACE(@DT_S_THISWEEK, '-', ''), '.', '')	
										,	REPLACE(REPLACE(@DT_E_THISWEEK, '-', ''), '.', '')	
										,	@CON_THISWEEK	
										,	REPLACE(REPLACE(@DT_S_NEXTWEEK, '-', ''), '.', '')	
										,	REPLACE(REPLACE(@DT_E_NEXTWEEK, '-', ''), '.', '')	
										,	@CON_NEXTWEEK	
										,	@CON_ISSUE		
										,	@CON_HELP		
										,	@DEPT_HELP		
										,	REPLACE(REPLACE(@DT_HELP, '-', ''), '.', '')
										,	@NO_REGIST
										,	GETDATE()
										,	@NO_REGIST
										,	GETDATE()
										)						
		;
	END

	ELSE IF @MOD = 'U'
	BEGIN
		--작성자와 등록된 글이 같은 경우만 저장
		IF EXISTS	(
					SELECT	1
					FROM	SY_BGNTWEEKLYREPORT
					WHERE	SEQNO = @SEQNO
					AND		NO_REGIST = @NO_REGIST
					)
			UPDATE	SY_BGNTWEEKLYREPORT
			SET		DT_S_THISWEEK		=	REPLACE(REPLACE(@DT_S_THISWEEK, '-', ''), '.', '')
			,		DT_E_THISWEEK	=	REPLACE(REPLACE(@DT_E_THISWEEK, '-', ''), '.', '')
			,		CON_THISWEEK	=	@CON_THISWEEK
			,		DT_S_NEXTWEEK	=	REPLACE(REPLACE(@DT_S_NEXTWEEK, '-', ''), '.', '')
			,		DT_E_NEXTWEEK	=	REPLACE(REPLACE(@DT_E_NEXTWEEK, '-', ''), '.', '')	
			,		CON_NEXTWEEK	=	@CON_NEXTWEEK
			,		CON_ISSUE		=	@CON_ISSUE
			,		CON_HELP		=	@CON_HELP
			,		DEPT_HELP		=	@DEPT_HELP
			,		DT_HELP			=	REPLACE(REPLACE(@DT_HELP, '-', ''), '.', '')
			,		NO_MODIFY       =	@NO_REGIST
			,		DT_MODIFY       =	GETDATE()
			WHERE	SEQNO = @SEQNO
			;
		ELSE
		BEGIN
			SET @MSG = '자신의 작성글만 수정할 수 있습니다.';

			RAISERROR(@MSG,16,-1)             
			RETURN       
		END
	END

	ELSE IF @MOD = 'D'
	BEGIN
		--작성자와 등록된 글이 같은 경우만 저장
		IF EXISTS	(
					SELECT	1
					FROM	SY_BGNTWEEKLYREPORT
					WHERE	SEQNO = @SEQNO
					AND		NO_REGIST = @NO_REGIST
					)
			DELETE FROM	SY_BGNTWEEKLYREPORT
			WHERE	SEQNO           = @SEQNO
			;
			--첨부된 파일도 같이 삭제한다.
		ELSE
		BEGIN
			SET @MSG = '자신의 작성글만 삭제할 수 있습니다.';

			RAISERROR(@MSG,16,-1)             
			RETURN       
		END
	END
	;
	
END

