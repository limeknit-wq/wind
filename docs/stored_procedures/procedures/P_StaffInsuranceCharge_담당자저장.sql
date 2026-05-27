

CREATE PROC [dbo].[P_StaffInsuranceCharge_담당자저장]
 /*========================================================*/
-- 작성일	:	2013.06.19
-- 작성자	:	OH.J.S
-- 설명		:	담당자별 담당 원수사 - 저장
-- 변경이력	:	
/*========================================================*/
 @MOD				AS	NVARCHAR(1) =''
,@NO_EMP			AS	NVARCHAR(10) =''
,@ISRCORPCD			AS	NVARCHAR(10) =''
,@CHARGE_TASK		AS	NVARCHAR(30) =''

,@NO_MODIFY			AS  NVARCHAR(10) =''
AS

BEGIN
	
	IF @MOD = 'I'
	BEGIN
		UPDATE	SY_보험사별업무담당자
		SET		담당업무		= @CHARGE_TASK

		,		수정사원코드		= @NO_MODIFY
		,		수정일자		= GETDATE()
		WHERE	사원코드 = @NO_EMP
		AND		보험사코드 = @ISRCORPCD
		;
		if (@@ROWCOUNT = 0)
			BEGIN
			INSERT INTO SY_보험사별업무담당자
				(	사원코드
				,	보험사코드
				,	담당업무
				
				,	등록사원코드
				,	등록일자
				,	수정사원코드
				,	수정일자
				)
			VALUES	(	@NO_EMP
				,	@ISRCORPCD
				,	@CHARGE_TASK
				
				,	@NO_MODIFY
				,	GETDATE()
				,	@NO_MODIFY
				,	GETDATE()
				)
			;
		END
	END
	ELSE IF  @MOD = 'D' 
	BEGIN
		DELETE
		FROM	SY_보험사별업무담당자
		WHERE	사원코드 = @NO_EMP
		AND		보험사코드 = @ISRCORPCD
		;
	END

END

