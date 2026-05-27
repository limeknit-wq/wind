-- =============================================
-- Author:		김정기
-- Create date: 2019.04.24
-- Description:	연차수당생성_저장


-- =============================================
CREATE PROCEDURE [dbo].[P_AnnualPayMag_연차수당저장]
	@사원코드			VARCHAR(10)		= ''
	, @년도1			VARCHAR(4)		= ''
	, @년도1_미사용일수	INT				= 0
	, @년도1_지급액		NUMERIC(18, 0)	= 0
	, @년도2			VARCHAR(4)		= ''
	, @년도2_미사용일수	INT				= 0
	, @년도2_지급액		NUMERIC(18, 0)	= 0
	, @년도3			VARCHAR(4)		= ''
	, @년도3_미사용일수	INT				= 0
	, @년도3_지급액		NUMERIC(18, 0)	= 0
	, @수정사원코드		VARCHAR(10)		= ''
AS
BEGIN

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	
	UPDATE	A
	SET		A.미사용일수 = @년도1_미사용일수
			,A.지급액 = @년도1_지급액
			,A.수정사원코드 = @수정사원코드
			,A.수정일자 = GETDATE()
	FROM	사원_내근_연차수당관리 AS A
	WHERE	A.사원코드 = @사원코드
	AND		A.대상연차년도 = @년도1

	UPDATE	A
	SET		A.미사용일수 = @년도2_미사용일수
			,A.지급액 = @년도2_지급액
			,A.수정사원코드 = @수정사원코드
			,A.수정일자 = GETDATE()
	FROM	사원_내근_연차수당관리 AS A
	WHERE	A.사원코드 = @사원코드
	AND		A.대상연차년도 = @년도2

	UPDATE	A
	SET		A.미사용일수 = @년도3_미사용일수
			,A.지급액 = @년도3_지급액
			,A.수정사원코드 = @수정사원코드
			,A.수정일자 = GETDATE()
	FROM	사원_내근_연차수당관리 AS A
	WHERE	A.사원코드 = @사원코드
	AND		A.대상연차년도 = @년도3

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
