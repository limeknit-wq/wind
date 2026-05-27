





-- =============================================
-- Author:		Y.H.Y
-- Create date: 2019.04.12
-- Description:	MMC 관리 Point기준 등록팝업 저장

-- 참고사항 : 시상기준 대상에 따라 영업개시월별 MMC Point 기준이 달라져 관리해야 함. 
--			  *시상기준 대상(MDRT Challenge(xxxx년 12월 위촉자 이전), New FP Challenge(xxxx년 1월 위촉자 이후)
-- =============================================
CREATE PROCEDURE [dbo].[P_Promotion_MMC_Management_Point기준_저장]
@MOD					AS VARCHAR(1)
, @등록사원코드			AS VARCHAR(10)
, @영업개시월시작		AS VARCHAR(6)
, @영업개시월종료		AS VARCHAR(6)
, @MMC_Point			AS NUMERIC(18,0)

AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	IF @MOD = 'I'
	BEGIN
	declare @error varchar(200)
		BEGIN
			IF NOT EXISTS (	--중복체크
						SELECT '1'
						FROM Promotion_MMC_Point기준
						WHERE 영업개시월시작 = @영업개시월시작
						  AND 영업개시월종료 = @영업개시월종료
			)
			BEGIN
				INSERT INTO 
					Promotion_MMC_Point기준 
				( 
					영업개시월시작		, 영업개시월종료		, MMC_Point		, 등록사원코드	, 등록일자			
				) VALUES (
					@영업개시월시작		, @영업개시월종료		, @MMC_Point	, @등록사원코드	,GETDATE()

				)
			END

			ELSE IF EXISTS (	--중복체크
						SELECT '1'
						FROM Promotion_MMC_Point기준
						WHERE 영업개시월시작 = @영업개시월시작
						  AND 영업개시월종료 = @영업개시월종료
			)
			BEGIN
				SET @error = '이미 등록되어있는 MMC Point 기준입니다.'
				RAISERROR(@error,16,1)
			END
		END
	END--END IF @MOD = 'I'

	IF @MOD = 'U'
	BEGIN
		UPDATE 
			Promotion_MMC_Point기준
		SET 
			MMC_Point		 = @MMC_Point
			, 수정사원코드	 = @등록사원코드
			, 수정일자		 = GETDATE()
		WHERE 영업개시월시작 = @영업개시월시작
		  AND 영업개시월종료 = @영업개시월종료

	END--END IF @MOD = 'U'

	IF @MOD = 'D'
	BEGIN

		DELETE 
			Promotion_MMC_Point기준 
		WHERE 영업개시월시작 = @영업개시월시작
		  AND 영업개시월종료 = @영업개시월종료

		
	END--END IF @MOD = 'D'

   SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END

