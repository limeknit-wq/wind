-- =============================================
-- Author:		S.H.J
-- Create date: 2016.05.23
-- Description:	FP코드 등록 신청
-- =============================================
CREATE PROCEDURE [dbo].[P_FPCodeRegistRequestPgm_FP코드등록신청_저장]
@MOD				AS NVARCHAR(2)
,@코드부여예정일	AS NVARCHAR(8)
,@보험사코드		AS NVARCHAR(10)
,@대상FP사원코드	AS NVARCHAR(10)
,@대상FP지점코드	AS NVARCHAR(10)
,@대상FP사원명		AS NVARCHAR(30)
,@신청일자			AS NVARCHAR(8)
,@FP코드			AS NVARCHAR(20)
,@FP코드부여일		AS NVARCHAR(8)
,@미부여사유		AS NVARCHAR(100)

,@등록수정사번		AS NVARCHAR(10)

AS
BEGIN
SET NOCOUNT ON
	
	IF @MOD = 'IU'
	BEGIN
		IF EXISTS	(
					SELECT	1
					FROM	사원_FP코드등록신청
					WHERE	코드부여예정일	= @코드부여예정일
					AND		보험사코드		= @보험사코드
					AND		대상FP사원코드	= @대상FP사원코드
					)
			BEGIN
				UPDATE	사원_FP코드등록신청
				SET		FP코드			= @FP코드
				,		FP코드부여일	= @FP코드부여일
				,		미부여사유		= @미부여사유

				,		수정사원코드	= @등록수정사번
				,		수정일자		= GETDATE()

				WHERE	코드부여예정일	= @코드부여예정일
				AND		보험사코드		= @보험사코드
				AND		대상FP사원코드	= @대상FP사원코드
				;
			END
		ELSE
			BEGIN
				INSERT INTO 사원_FP코드등록신청
						(	코드부여예정일
							, 보험사코드
							, 대상FP사원코드
							, 대상FP지점코드
							, 대상FP사원명
							, 신청일자
							, FP코드
							, FP코드부여일
							, 미부여사유
							, 등록사원코드
							, 등록일자
							, 수정사원코드
							, 수정일자
						)
				VALUES	(	 @코드부여예정일
							, @보험사코드
							, @대상FP사원코드
							, @대상FP지점코드
							, @대상FP사원명
							, @신청일자
							, @FP코드
							, @FP코드부여일
							, @미부여사유
							, @등록수정사번
							, GETDATE()
							, @등록수정사번
							, GETDATE()
						)
				;
			END
	END

	ELSE IF  @MOD = 'D' 
	BEGIN
		DELETE
		FROM	사원_FP코드등록신청
		WHERE	코드부여예정일	= @코드부여예정일
		AND		보험사코드		= @보험사코드
		AND		대상FP사원코드	= @대상FP사원코드
		;
	END


END

