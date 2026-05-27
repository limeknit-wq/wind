



-- =============================================
-- Author:		Y.H.Y
-- Create date: 2019.04.09
-- Description:	W-challenge 신청 저장

-- 해당 프로시저는 w-challenge 신청 화면에 사용하지만 내부회의로 보류.(미사용)
-- =============================================
CREATE PROCEDURE [dbo].[P_Promotion_WchallengeApplication_저장]
@MOD				AS VARCHAR(1)
, @신청일자			AS VARCHAR(8)
, @도전Mentee		AS VARCHAR(10)
, @도전부분			AS VARCHAR(3)
, @도전일자			AS VARCHAR(8)
, @신청사원코드		AS VARCHAR(10)
, @신청상태			AS VARCHAR(3)
, @승인사원코드		AS VARCHAR(10)
, @승인일자			AS VARCHAR(8)

AS
BEGIN
	
	SET NOCOUNT ON;

	IF @MOD = 'I'
	BEGIN
	declare @error varchar(200)
		BEGIN
			IF NOT EXISTS (
					SELECT '1'
						FROM Promotion_w_신청관리
						WHERE 사원코드 = @도전Mentee 
			)
			BEGIN
				INSERT INTO 
					Promotion_w_신청관리 
				( 
					사원코드		, 신청일자	, 도전부분		, 도전일자	, 신청상태
					, 등록사원코드	, 등록일자
				) VALUES (
					@도전Mentee		, @신청일자	, @도전부분		, @도전일자	,@신청상태
					, @신청사원코드	, GETDATE()
				)
			END

			ELSE IF EXISTS (
				SELECT '1'
						FROM Promotion_w_신청관리
						WHERE 사원코드 = @도전Mentee 
			)
			BEGIN
				SET @error = '이미 신청 처리되어있는 W-Challenge 정보입니다.'
				RAISERROR(@error,16,1)
			END
		END
	END--END IF @MOD = 'I'

	IF @MOD = 'U'
	BEGIN
			UPDATE 
				Promotion_w_신청관리
			SET 
				사원코드 = @도전Mentee
				, 신청일자 = @신청일자
				, 도전부분 = @도전부분
				, 도전일자 = @도전일자
				, 신청상태 = @신청상태
				, 수정사원코드 = @신청사원코드
				, 수정일자 = GETDATE()
			WHERE 
				사원코드 = @도전Mentee 

	END--END IF @MOD = 'U'

	IF @MOD = 'D'
	BEGIN

		DELETE 
			Promotion_w_신청관리 
		WHERE 
			사원코드 = @도전Mentee 

		
	END--END IF @MOD = 'D'
   
END

