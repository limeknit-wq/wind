-- =============================================
-- Author:		오종민
-- Create date: 2019.03.26
-- Description:	계약상태이력 저장 및 삭제
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractReg_p01_계약상태이력](
	@구분					VARCHAR(2)		= ''
	,@보험사코드			VARCHAR(10)		= ''
	,@증권번호				VARCHAR(30)		= ''
	,@일련번호				NUMERIC(18, 0)	= 0
	,@시작일자				VARCHAR(10)		= ''
	,@종료일자				VARCHAR(10)		= ''
	,@상품코드				VARCHAR(20)		= ''
	,@회차					INT				= 0
	,@계약상태				VARCHAR(20)		= ''
	,@계약상세상태			VARCHAR(50)		= ''
	,@납입보험료			NUMERIC(18, 0)	= 0
	,@실납입보험료			NUMERIC(18, 0)	= 0
	,@보험사환산P_1차년도	NUMERIC(18, 0)	= 0
	,@보험사환산P_2차년도	NUMERIC(18, 0)	= 0
	,@보험사환산P_3차년도	NUMERIC(18, 0)	= 0
	,@환산P_1차년도			NUMERIC(18, 0)	= 0
	,@환산P_2차년도			NUMERIC(18, 0)	= 0
	,@환산P_3차년도			NUMERIC(18, 0)	= 0
	,@MC_1차년도			NUMERIC(18, 0)	= 0
	,@MC_2차년도			NUMERIC(18, 0)	= 0
	,@MC_3차년도			NUMERIC(18, 0)	= 0
	,@등록사원코드			VARCHAR(10)		= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	IF @구분 = 'U'
	BEGIN
		UPDATE	A
		SET		시작일자 = @시작일자
				,종료일자 = @종료일자
				,상품코드 = @상품코드
				,회차 = @회차
				,계약상태 = @계약상태
				,계약상세상태 = @계약상세상태
				,납입보험료 = @납입보험료
				,실납입보험료 = @실납입보험료
				,보험사환산P_1차년도 = @보험사환산P_1차년도
				,MC_1차년도 = @MC_1차년도
				,수정사원코드 = @등록사원코드
				,수정일자 = GETDATE()
		FROM	계약상태이력 AS A
		WHERE	보험사코드 = @보험사코드
		AND		증권번호 = @증권번호
		AND		일련번호 = @일련번호

		IF @@ROWCOUNT = 0
		BEGIN
			UPDATE	A
			SET		종료일자 = CONVERT(VARCHAR(8), DATEADD(DAY, -1, @시작일자), 112)
			FROM	계약상태이력 AS A
			WHERE	보험사코드 = @보험사코드
			AND		증권번호 = @증권번호
			AND		종료일자 = '99991231'
			AND		일련번호 = (
									SELECT	MAX(일련번호)
									FROM	계약상태이력
									WHERE	보험사코드 = A.보험사코드
									AND		증권번호 = A.증권번호
									AND		시작일자 <= @시작일자
								)

			INSERT INTO 계약상태이력(보험사코드, 증권번호, 시작일자, 종료일자, 상품코드, 회차, 계약상태, 계약상세상태
					,납입보험료, 실납입보험료, 보험사환산P_1차년도, MC_1차년도
					,등록사원코드, 수정사원코드)
			VALUES (@보험사코드, @증권번호, @시작일자, @종료일자, @상품코드, @회차, @계약상태, @계약상세상태
					,@납입보험료, @실납입보험료, @보험사환산P_1차년도, @MC_1차년도
					,@등록사원코드, @등록사원코드)
		END
	END

	IF @구분 = 'D'
	BEGIN
		DELETE	A
		FROM	계약상태이력 AS A
		WHERE	보험사코드 = @보험사코드
		AND		증권번호 = @증권번호
		AND		일련번호 = @일련번호	
	END
END
