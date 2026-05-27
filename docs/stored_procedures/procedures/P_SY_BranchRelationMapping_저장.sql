

CREATE PROC [dbo].[P_SY_BranchRelationMapping_저장]
/*========================================================*/
-- 작성일	:	2016.06.07
-- 작성자	:	
-- 설명		:	도입 및 연결부서 등록 저장
-- 변경이력	:	
/*========================================================*/
 @MOD					AS	NVARCHAR(1)
,@점포코드				AS	NVARCHAR(10)

,@이전점포코드			AS	NVARCHAR(10)
,@이전점포명			AS	NVARCHAR(50)
,@이전도입지사코드		AS	NVARCHAR(10)

,@점포명				AS	NVARCHAR(50)
,@본점코드				AS	NVARCHAR(10)
,@도입점포코드	        AS	NVARCHAR(50)  -- 배출지사

,@등록사원코드			AS	NVARCHAR(10)
AS

BEGIN
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON

DECLARE @조직변경월		AS	NVARCHAR(6);	--조직개편 및 변경월
DECLARE	@변경일자		AS	NVARCHAR(8)
;

SET @변경일자 = CONVERT(NVARCHAR(8), GETDATE(), 112);


	IF @MOD = 'U'
	BEGIN
		UPDATE 점포마스터
		SET	직할점포코드		= @본점코드
		,	도입점포코드		= @도입점포코드   --배출지사 
		
		,	수정사원코드		= @등록사원코드
		,	수정일자			= GETDATE()

		WHERE  점포코드 = @점포코드
		;

		--점포정보 변경이력 등록
		EXEC P_점포_이력_생성 @MOD, @변경일자, @점포코드
		,	@이전점포코드
		,	@이전점포명
		,	''
		,	''
		,	''
		,	''
		,	''
		,	''
		,	''
		,	''
		,	''
		,	''
		,	''
		,	''
		,	''
		,	''
		,	''
		,	''
		,	@이전도입지사코드

		,	@점포코드
		,	@점포명
		,	''
		,	''
		,	''
		,	''
		,	''
		,	''
		,	''
		,	''
		,	''
		,	''
		,	''
		,	''
		,	''
		,	''
		,	''
		,	''
		,	@도입점포코드
		
		,	@등록사원코드
		;
	END

	--시점별 회사정보 변경
	SET @조직변경월 = CONVERT(NVARCHAR(6), GETDATE(), 112);
	EXEC P_점포_시점별_생성 @조직변경월, @등록사원코드
	;

END

