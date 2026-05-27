-- =============================================
-- Author:		오종민
-- Create date: 2018.02.13
-- Description:	사원 내근자 항목 수정
-- =============================================
CREATE PROCEDURE [dbo].[P_SawonDeskDutyListF_내근자리스트_저장](
	@사원코드				VARCHAR(10)	= ''
	, @내근여부				VARCHAR(1)	= ''
	, @사대보험가입여부		VARCHAR(1)	= ''
	, @장애인여부			VARCHAR(2)	= ''
	, @고용촉진대상자여부	VARCHAR(1)	= ''
	, @연차					INT			= 0
	, @복리					INT			= 0
	, @연차기준년도			VARCHAR(4)	= ''
	, @등록사원코드			VARCHAR(10)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT	@내근여부			= CASE WHEN @내근여부			= '1' THEN 'T' ELSE 'F' END
	SELECT	@사대보험가입여부	= CASE WHEN @사대보험가입여부	= '1' THEN 'T' ELSE 'F' END
	--SELECT	@장애인여부			= CASE WHEN @장애인여부			= '1' THEN 'T' ELSE 'F' END
	SELECT	@고용촉진대상자여부	= CASE WHEN @고용촉진대상자여부	= '1' THEN 'T' ELSE 'F' END

	UPDATE	A
	SET		내근여부			= @내근여부		
	,		사대보험가입여부	= @사대보험가입여부
	,		장애인구분_HU58		= @장애인여부
	,		고용촉진대상자여부	= @고용촉진대상자여부
	,		연차				= @연차
	,		복리				= @복리
	,		수정사원코드		= @등록사원코드
	,		수정일자			= GETDATE()
	FROM	사원_상세1 AS A
	WHERE	사원코드			= @사원코드

	UPDATE	A
	SET		연차				= @연차
	,		복리				= @복리
	,		수정사원코드		= @등록사원코드
	,		수정일자			= GETDATE()
	FROM	사원_휴가이력 AS A
	WHERE	대상년도			= @연차기준년도	
	AND		사원코드			= @사원코드
END
