


-- =============================================
-- Author:		Y.H.Y
-- Create date: 2019.04.04
-- Description:	MDRT 자격달성 성적기준 관리, 기준년도별 성적 MDRT Grade 설정 

-- P_Promotion_MDRT_Management_p01_저장 'U','2021','MDRT',11,22,33,'','2019-01-01','','2019-01-01'
-- =============================================
CREATE PROCEDURE [dbo].[P_Promotion_MDRT_Management_p01_저장]
@MOD				AS VARCHAR(1)
, @기준년도			AS VARCHAR(4)
, @구분				AS VARCHAR(4)
, @FYC				AS NUMERIC(18, 0)
, @FYP				AS NUMERIC(18, 0)
, @AGI				AS NUMERIC(18, 0)
, @등록사원코드		AS VARCHAR(10)
, @등록일자			AS DATETIME
, @수정사원코드		AS VARCHAR(10)
, @수정일자			AS DATETIME		


AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	IF @MOD = 'I'
	BEGIN
	declare @error varchar(200)
		BEGIN
			IF NOT EXISTS (	--자격달성 성적기준 등록유무 중복체크
					SELECT '1'
						FROM Promotion_MDRT_성적기준
						WHERE 기준년도 = @기준년도 
						AND 구분 = (
										SELECT CD_CODE FROM SY_HRCODE
										WHERE CL_CODE = 'IS187' AND NM_CODE = @구분		--MDRT Grade(M:MDRT,C:COT,T:TOT)
									)
			)
			BEGIN
				INSERT INTO 
					Promotion_MDRT_성적기준 
				( 
					기준년도		, 구분			, FYC		, FYP			, AGI
					, 등록사원코드	, 등록일자
				) VALUES (
					@기준년도 
					,(
					SELECT CD_CODE FROM SY_HRCODE
					WHERE CL_CODE = 'IS187' AND NM_CODE = @구분	--MDRT Grade(M:MDRT,C:COT,T:TOT)
					)--구분
					, @FYC	, @FYP	, @AGI
					, @등록사원코드	, GETDATE()
				)
			END

			ELSE IF EXISTS ( --자격달성 성적기준 등록유무 중복체크
				SELECT '1'
					FROM Promotion_MDRT_성적기준
					WHERE 기준년도 = @기준년도 
					AND 구분 = (
									SELECT CD_CODE FROM SY_HRCODE
									WHERE CL_CODE = 'IS187' AND NM_CODE = @구분	--MDRT Grade(M:MDRT,C:COT,T:TOT)
								)
			)
			BEGIN
				SET @error = '이미 등록되어있는 MDRT 성적기준입니다.'
				RAISERROR(@error,16,1)
			END
		END
	END--END IF @MOD = 'I'

	IF @MOD = 'U'
	BEGIN
			UPDATE 
				Promotion_MDRT_성적기준
			SET 
				기준년도 = @기준년도
				, 구분 = (
							SELECT CD_CODE FROM SY_HRCODE
							WHERE CL_CODE = 'IS187' AND NM_CODE = @구분	--MDRT Grade(M:MDRT,C:COT,T:TOT)
						 )--구분
				, FYC = @FYC
				, FYP = @FYP
				, AGI = @AGI
				, 수정사원코드 = @수정사원코드
				, 수정일자 = GETDATE()
			WHERE 
				기준년도 = @기준년도 
				AND 구분 =
				 (
					SELECT CD_CODE FROM SY_HRCODE
					WHERE CL_CODE = 'IS187' AND NM_CODE = @구분	--MDRT Grade(M:MDRT,C:COT,T:TOT)
				 )--구분

	END--END IF @MOD = 'U'

	IF @MOD = 'D'
	BEGIN

		DELETE 
			Promotion_MDRT_성적기준 
		WHERE 기준년도 = @기준년도 
		AND 구분 = 
			(
				SELECT CD_CODE FROM SY_HRCODE
				WHERE CL_CODE = 'IS187' AND NM_CODE = @구분	--MDRT Grade(M:MDRT,C:COT,T:TOT)
			)--구분

		
	END--END IF @MOD = 'D'
   
   SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END

