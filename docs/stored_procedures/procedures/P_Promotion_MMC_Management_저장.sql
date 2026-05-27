




-- =============================================
-- Author:		Y.H.Y
-- Create date: 2019.04.08
-- Description:	MMC 관리 저장

-- SELECT * FROM Promotion_MMC_관리
-- =============================================
CREATE PROCEDURE [dbo].[P_Promotion_MMC_Management_저장]
@MOD					AS VARCHAR(2)
, @달성년도				AS VARCHAR(4)
, @사원코드				AS VARCHAR(10)
, @Point				AS NUMERIC(18, 0)
, @통산유지율			AS NUMERIC(5, 2)
, @영윤위결과			AS VARCHAR(10)
, @남은점수_MMC			AS NUMERIC(18, 0)
, @남은점수_DMMC		AS NUMERIC(18, 0)
, @남은점수_COT			AS NUMERIC(18, 0)
, @남은점수_TOT			AS NUMERIC(18, 0)
, @남은점수_235MDRT		AS NUMERIC(18, 0)
, @비고					AS VARCHAR(500)
, @등록사원코드			AS VARCHAR(10)
, @등록일자				AS DATETIME
, @수정사원코드			AS VARCHAR(10)
, @수정일자				AS DATETIME


AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	IF @MOD = 'IU' 
	BEGIN
		IF NOT EXISTS (
				SELECT '1'
				FROM Promotion_MMC_관리
				WHERE 달성년도 = @달성년도 
				AND 사원코드 = @사원코드
		)
		BEGIN
			INSERT INTO 
				Promotion_MMC_관리 
			( 
				달성년도			, 사원코드			, Point			, 통산유지율		, 영윤위결과	
				, 남은점수_MMC		, 남은점수_DMMC		, 남은점수_COT	, 남은점수_TOT		, 남은점수_235MDRT	
				, 비고				, 등록사원코드		, 등록일자	
			) VALUES (
				@달성년도			, @사원코드			, @Point		, @통산유지율		, @영윤위결과
				, @남은점수_MMC		, @남은점수_DMMC	, @남은점수_COT	, @남은점수_TOT		, @남은점수_235MDRT	
				, @비고				, @등록사원코드		, GETDATE()
			)
		END--END IF NOT EXISTS
			
		ELSE
		BEGIN
			UPDATE 
				Promotion_MMC_관리
			SET 
				Point				=	@Point
				, 통산유지율		=	@통산유지율
				, 영윤위결과		=	@영윤위결과
				, 남은점수_MMC		=	@남은점수_MMC
				, 남은점수_DMMC		=	@남은점수_DMMC
				, 남은점수_COT		=	@남은점수_COT
				, 남은점수_TOT		=	@남은점수_TOT
				, 남은점수_235MDRT	=	@남은점수_235MDRT
				, 비고				=	@비고
				, 수정사원코드		=	@수정사원코드
				, 수정일자			=	GETDATE()
			WHERE 
				달성년도 = @달성년도 
				AND 사원코드 = @사원코드
		END--END ELSE
	END--END IF @MOD = 'IU'

	IF @MOD = 'U'
	BEGIN
		UPDATE 
				Promotion_MMC_관리
			SET 
				Point				=	@Point
				, 통산유지율		=	@통산유지율
				, 영윤위결과		=	@영윤위결과
				, 남은점수_MMC		=	@남은점수_MMC
				, 남은점수_DMMC		=	@남은점수_DMMC
				, 남은점수_COT		=	@남은점수_COT
				, 남은점수_TOT		=	@남은점수_TOT
				, 남은점수_235MDRT	=	@남은점수_235MDRT
				, 비고				=	@비고
				, 수정사원코드		=	@수정사원코드
				, 수정일자			=	GETDATE()
			WHERE 
				달성년도 = @달성년도 
				AND 사원코드 = @사원코드

	END--END IF @MOD = 'U'

	IF @MOD = 'D'
	BEGIN

		DELETE 
			Promotion_MMC_관리 
		WHERE 
			달성년도 = @달성년도 
			AND 사원코드 = @사원코드

		
	END--END IF @MOD = 'D'

   SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END

