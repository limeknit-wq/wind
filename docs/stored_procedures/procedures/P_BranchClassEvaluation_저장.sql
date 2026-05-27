
 
CREATE PROCEDURE [dbo].[P_BranchClassEvaluation_저장]
/*========================================================*/
-- 작성일	:	2016.05.28
-- 작성자	:	
-- 설명		:	점포등급사정평가(지점단위) - 저장
-- 변경이력	:	
/*========================================================*/
 @MOD				AS	NVARCHAR(1)		=	'U'
,@EVAL_YYYY			AS	NVARCHAR(4)		=	''
,@QUARTER			AS	NVARCHAR(1)		=	''
,@CD_BRANCH			AS	NVARCHAR(10)	=	''
,@NM_BRANCH			AS	NVARCHAR(30)	=	''

,@YN_ACHIEVE		AS	NVARCHAR(1)		=	''
,@EVAL_GRADE		AS	NVARCHAR(10)	=	''

,@NO_REGIST			AS	NVARCHAR(10)	=	''
AS

BEGIN
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON

	IF @MOD = 'U'
		BEGIN
			UPDATE	점포_등급사정_지점
			SET		NM_BRANCH		= @NM_BRANCH

			,		YN_ACHIEVE		= @YN_ACHIEVE
			,		EVAL_GRADE		= UPPER(@EVAL_GRADE)

			,		NO_MODIFY		= @NO_REGIST
			,		DT_MODIFY		= GETDATE()
			
			WHERE	EVAL_YYYY = @EVAL_YYYY
			AND		[QUARTER] = @QUARTER
			AND		CD_BRANCH = @CD_BRANCH
			;
		END

/*
	ELSE IF @MOD = 'D'
		BEGIN
			DELETE	점포_등급사정_지점
			WHERE	EVAL_YYYY = @EVAL_YYYY
			AND		[QUARTER] = @QUARTER
			AND		CD_BRANCH = @CD_BRANCH
			;
		END
*/

END

