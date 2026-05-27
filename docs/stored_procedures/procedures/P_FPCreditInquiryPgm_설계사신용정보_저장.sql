-- =============================================
-- Author:		S.H.J
-- Create date: 2016.08.03
-- Description:	설계사 신용조회 등록
-- =============================================
CREATE PROCEDURE [dbo].[P_FPCreditInquiryPgm_설계사신용정보_저장]
@MOD				AS NVARCHAR(2)
, @주민번호			AS NVARCHAR(13)
, @일련번호			AS BIGINT
, @신용조회일		AS NVARCHAR(8)
, @신용등급			AS INT
, @특이사항			AS NVARCHAR(1000)
, @사원명			AS NVARCHAR(20)
, @사원코드			AS NVARCHAR(10)
, @지점코드			AS NVARCHAR(10)
, @등록사원코드		AS NVARCHAR(10)

AS
BEGIN
	
	SET NOCOUNT ON;
	
	IF @MOD = 'IU'
	BEGIN
		IF NOT EXISTS	(
				SELECT	1
				FROM	사원_설계사신용조회
				WHERE	주민번호 = @주민번호
				AND		지점코드 = @지점코드
				AND		일련번호 = @일련번호
			)

			INSERT INTO 사원_설계사신용조회 (
						  주민번호
						 
						, 신용조회일
						, 신용등급
						, 특이사항
						, 사원명
						, 사원코드
						, 지점코드
						, 등록사원코드
						, 등록일자
						, 수정사원코드
						, 수정일자
						)

			VALUES		( @주민번호
						 
						, @신용조회일
						, @신용등급
						, @특이사항
						, @사원명
						, @사원코드
						, @지점코드
						, @등록사원코드
						, GETDATE()
						, @등록사원코드
						, GETDATE()
						)
		ELSE
		BEGIN
			UPDATE	사원_설계사신용조회
			SET		  신용조회일	= @신용조회일
					, 신용등급		= @신용등급
					, 특이사항		= @특이사항
					, 사원명		= @사원명
					, 사원코드		= @사원코드
					, 지점코드		= @지점코드
					, 수정사원코드	= @등록사원코드
					, 수정일자		= GETDATE()
			WHERE	주민번호 = @주민번호
			AND		지점코드 = @지점코드
			AND		일련번호 = @일련번호
		END
	END

	ELSE IF @MOD = 'D'
	BEGIN
		DELETE FROM 사원_설계사신용조회
		WHERE	주민번호 = @주민번호
		AND		지점코드 = @지점코드
		AND		일련번호 = @일련번호
	END
	
END

