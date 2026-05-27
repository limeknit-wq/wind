




-- =============================================
-- Author:		Y.H.Y
-- Create date: 2019.04.12
-- Description:	W-challenge 관리 유예기간 팝업 저장

-- 참고사항 : 예외기간 등록하여 해당 예외기간은 미포함하여 계약건수 처리를 위함.
-- exec P_Promotion_Wchallenge_Management_유예기간_저장 'U','000914','2019','02','20190518','20190518','test2'
-- =============================================
CREATE PROCEDURE [dbo].[P_Promotion_Wchallenge_Management_유예기간_저장]
@MOD					AS VARCHAR(1)
, @사원코드				AS VARCHAR(10)
, @적용년도				AS VARCHAR(4)
, @구분					AS VARCHAR(4)	--전체(회사:01), 개별(개인:02)
, @예외시작일자			AS VARCHAR(8)
, @예외종료일자			AS VARCHAR(8)
, @비고					AS VARCHAR(200)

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
						FROM Promotion_w_예외사항
						WHERE 적용년도 = @적용년도
						  AND 사원코드 = @사원코드 
						  AND 구분 = CASE
										WHEN @구분 = '회사' THEN '01'
										WHEN @구분 = '개인' THEN '02'
									 END
						  AND 예외시작일자 = @예외시작일자
						  AND 예외종료일자 = @예외종료일자
			)
			BEGIN
				INSERT INTO 
					Promotion_w_예외사항 
				( 
					적용년도, 구분, 사원코드, 예외시작일자, 예외종료일자, 비고
				) VALUES (
					@적용년도
					,CASE
						WHEN @구분 = '회사' THEN '01'
						WHEN @구분 = '개인' THEN '02'
					END
					, @사원코드, @예외시작일자, @예외종료일자, @비고
				)
			END

			ELSE IF EXISTS ( --중복체크
						SELECT '1'
						FROM Promotion_w_예외사항
						WHERE 적용년도 = @적용년도
						  AND 사원코드 = @사원코드 
						  AND 구분 = CASE
										WHEN @구분 = '회사' THEN '01'
										WHEN @구분 = '개인' THEN '02'
									 END
						  AND 예외시작일자 = @예외시작일자
						  AND 예외종료일자 = @예외종료일자
			)
			BEGIN
				SET @error = '이미 등록되어있는 유예기간 정보입니다.'
				RAISERROR(@error,16,1)
			END
		END
	END--END IF @MOD = 'I'

	IF @MOD = 'U'
	BEGIN
			UPDATE 
				Promotion_w_예외사항
			SET 
				예외시작일자	= @예외시작일자
				, 예외종료일자	= @예외종료일자
				, 비고			= @비고
			WHERE 
				  적용년도 = @적용년도
				  AND 사원코드 = @사원코드 
				  AND 구분 = CASE
								WHEN @구분 = '회사' THEN '01'
								WHEN @구분 = '개인' THEN '02'
							 END
				  AND 예외시작일자 = @예외시작일자
				  AND 예외종료일자 = @예외종료일자

	END--END IF @MOD = 'U'

	IF @MOD = 'D'
	BEGIN

		DELETE 
			Promotion_w_예외사항 
		WHERE 
			적용년도 = @적용년도
			AND 사원코드 = @사원코드 
			AND 구분 = CASE
						WHEN @구분 = '회사' THEN '01'
						WHEN @구분 = '개인' THEN '02'
					   END
			AND 예외시작일자 = @예외시작일자
			AND 예외종료일자 = @예외종료일자

		
	END--END IF @MOD = 'D'
   SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END

