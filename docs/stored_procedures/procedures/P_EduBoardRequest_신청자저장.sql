

CREATE PROC [dbo].[P_EduBoardRequest_신청자저장]
/*========================================================*/
-- 작성일	:	2016.06.13
-- 작성자	:	
-- 설명		:	교육신청 - 선청자 등록
-- 변경이력	:	 
--
/*========================================================*/
 @MOD				AS	NVARCHAR(1)		= 'I'
,@SEQNO				AS	BIGINT
,@EDU_IDX			AS	BIGINT
,@NO_EMP			AS	NVARCHAR(10)
,@NO_HP				AS	NVARCHAR(15)
,@DT_REQUEST		AS	NVARCHAR(8)
,@YN_APPLY			AS	NVARCHAR(1)		=	''
,@YN_ATTEND			AS	NVARCHAR(1)		=	''
,@BIGO				AS	NVARCHAR(100)	=	''

,@NO_REGIST			AS	NVARCHAR(10)
AS

BEGIN
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON
	
	declare @MSG varchar(200);
		
	IF @MOD IN ('I','U')
	BEGIN
		UPDATE	IS_EDUCATION_REQUEST
		SET		EDU_IDX			= @EDU_IDX
		,		NO_EMP			= @NO_EMP
		,		NO_HP			= @NO_HP
		,		DT_REQUEST		= @DT_REQUEST
		,		YN_APPLY		= @YN_APPLY
		,		YN_ATTEND		= @YN_ATTEND
		,		BIGO			= @BIGO

		,		NO_MODIFY		= @NO_REGIST
		,		DT_MODIFY		= GETDATE()
		WHERE	SEQNO = @SEQNO
		;
	END
	
	IF @@ROWCOUNT = 0 -- 신규등록 ============================================================================================================== 
	BEGIN
	    if exists(select 'x' from IS_EDUCATION_REQUEST where EDU_IDX = @EDU_IDX and NO_EMP = @NO_EMP ) begin
		        
				SET @MSG = ' 사원번호 [' + @NO_EMP + '] 은 이미 신청한 교육건이 존재합니다 ! ';
				 
		        RAISERROR(@MSG,16,-1);             
				RETURN;   
		   
		end 

		else begin


			INSERT INTO IS_EDUCATION_REQUEST
					(	EDU_IDX
					,	NO_EMP
					,	NO_HP
					,	DT_REQUEST
					,	YN_APPLY
					,	YN_ATTEND
					,	BIGO

					,	NO_REGIST
					,	DT_REGIST
					,	NO_MODIFY
					,	DT_MODIFY
					)
			VALUES	(	@EDU_IDX
					,	@NO_EMP
					,	@NO_HP
					,	@DT_REQUEST
					,	@YN_APPLY
					,	@YN_ATTEND
					,	@BIGO

					,	@NO_REGIST
					,	GETDATE()
					,	@NO_REGIST
					,	GETDATE()
					)
       end
		;
	END

/*
	ELSE IF @MOD = 'D'
	BEGIN
		DELETE	
		FROM	IS_EDUCATION_REQUEST
		WHERE	SEQNO = @SEQNO
		;
	END
*/

END

