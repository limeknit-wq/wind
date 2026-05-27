



-- =============================================
-- Author:		Y.H.Y
-- Create date: 2019.04.05
-- Description:	MDRT 관리


-- =============================================
CREATE PROCEDURE [dbo].[P_Promotion_MDRT_Management_저장]
@MOD				AS VARCHAR(2)
, @달성년도			AS VARCHAR(4)
, @사원코드			AS VARCHAR(10)
, @Grade			AS VARCHAR(4)		--MDRT, COT, TOT
, @NMC				AS NUMERIC(18, 0)
, @FYC				AS NUMERIC(18, 0)
, @FYP				AS NUMERIC(18, 0)
, @AGI				AS NUMERIC(18, 0)
, @비고				AS VARCHAR(500)
, @등록사원코드		AS VARCHAR(10)
, @등록일자			AS DATETIME
, @수정사원코드		AS VARCHAR(10)
, @수정일자			AS DATETIME


AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	IF @MOD = 'IU'
	BEGIN
		IF NOT EXISTS ( --중복체크
				SELECT '1'
				FROM Promotion_MDRT_관리
				WHERE 달성년도 = @달성년도 
				  AND 사원코드 = @사원코드
		)
		BEGIN
			INSERT INTO 
				Promotion_MDRT_관리 
			( 
				달성년도	, 사원코드	
				, Grade			
				, NMC		, FYC			, FYP
				, AGI		, 비고		, 등록사원코드	, 등록일자	
			) VALUES (
				@달성년도	, @사원코드	
				, (
					SELECT CD_CODE FROM SY_HRCODE
					WHERE CL_CODE = 'IS187' AND NM_CODE = UPPER(@Grade)		--MDRT Grade(M:MDRT,C:COT,T:TOT), Grid로 엑셀 업로드 된 데이터 중 소문자로 들어온 Grade 대문자 변경처리
				)--Grade
				, @NMC		, @FYC		, @FYP
				, @AGI		, @비고		, @등록사원코드	, GETDATE()	
			)
		END
			
		ELSE
		BEGIN
			UPDATE 
			Promotion_MDRT_관리
		SET 
			Grade =	(
						SELECT CD_CODE AS Grade FROM SY_HRCODE
						WHERE CL_CODE = 'IS187' AND NM_CODE = UPPER(@Grade)	--MDRT Grade(M:MDRT,C:COT,T:TOT), Grid로 엑셀 업로드 된 데이터 중 소문자로 들어온 Grade 대문자 변경처리
					)--Grade
			, NMC = @NMC
			, FYC = @FYC
			, FYP = @FYP
			, AGI = @AGI
			, 비고 = @비고
			, 수정사원코드	= @등록사원코드
			, 수정일자		= GETDATE()
		WHERE 달성년도 = @달성년도 
		  AND 사원코드 = @사원코드
		END
	END--END IF @MOD = 'IU'

	IF @MOD = 'U'
	BEGIN
			UPDATE 
				Promotion_MDRT_관리
			SET 
				Grade =	(
							SELECT CD_CODE AS Grade FROM SY_HRCODE
							WHERE CL_CODE = 'IS187' AND NM_CODE = UPPER(@Grade)		--MDRT Grade(M:MDRT,C:COT,T:TOT), Grid로 엑셀 업로드 된 데이터 중 소문자로 들어온 Grade 대문자 변경처리
						)--Grade
				, NMC = @NMC
				, FYC = @FYC
				, FYP = @FYP
				, AGI = @AGI
				, 비고 = @비고
				, 수정사원코드	= @등록사원코드
				, 수정일자		= GETDATE()
			WHERE 달성년도 = @달성년도 
			  AND 사원코드 = @사원코드

	END--END IF @MOD = 'U'

	IF @MOD = 'D'
	BEGIN

		DELETE 
			Promotion_MDRT_관리 
		WHERE 달성년도 = @달성년도 
		  AND 사원코드 = @사원코드

		
	END--END IF @MOD = 'D'
   
   SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END

