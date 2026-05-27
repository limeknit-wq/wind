
CREATE PROCEDURE [dbo].[P_StoreClassEvaluation_저장]
/*========================================================*/
-- 작성일	:	2016.05.25
-- 작성자	:	OH.J.S
-- 설명		:	점포등급사정평가 - 저장
-- 변경이력	:	
/*========================================================*/
 @MOD				AS	NVARCHAR(1)		=	'U'
,@EVAL_YYYY			AS	NVARCHAR(4)		=	''
,@QUARTER			AS	NVARCHAR(1)		=	''
,@CD_DIVISION		AS	NVARCHAR(10)	=	''
,@NM_DIVISION		AS	NVARCHAR(30)	=	''

--,@YN_ACHIEVE		AS	NVARCHAR(1)
,@EVAL_GRADE		AS	NVARCHAR(10)	=	''

,@NO_REGIST			AS	NVARCHAR(10)	=	''
AS

BEGIN
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON

	IF @MOD = 'U'
		BEGIN
			UPDATE	점포_등급사정
			SET		NM_DIVISION		= @NM_DIVISION

			--,		YN_ACHIEVE		= @YN_ACHIEVE
			,		EVAL_GRADE		= UPPER(@EVAL_GRADE)

			,		NO_MODIFY		= @NO_REGIST
			,		DT_MODIFY		= GETDATE()
			
			WHERE	EVAL_YYYY = @EVAL_YYYY
			AND		[QUARTER] = @QUARTER
			AND		CD_DIVISION = @CD_DIVISION
			;
		END
/*
	ELSE IF @MOD = 'D'
		BEGIN
			DELETE	점포_등급사정
			WHERE	EVAL_YYYY = @EVAL_YYYY
			AND		[QUARTER] = @QUARTER
			AND		CD_DIVISION = @CD_DIVISION
			;
		END
*/

END

