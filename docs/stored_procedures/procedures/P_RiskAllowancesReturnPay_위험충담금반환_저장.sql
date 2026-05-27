-- =============================================
-- Author:		S.H.J
-- Create date: 2016.10.05
-- Description:	위험충당금 반환 저장
-- =============================================
CREATE PROCEDURE [dbo].[P_RiskAllowancesReturnPay_위험충담금반환_저장]
@TABINDEX		AS NVARCHAR(1)
, @MOD			AS NVARCHAR(1)
, @지급년월		AS VARCHAR(6)
, @점포코드		AS VARCHAR(10)
, @지급일자		AS NVARCHAR(8)

, @비고			AS VARCHAR(50)

, @수정사원코드 AS VARCHAR(10)


 
AS
BEGIN
	 
	SET NOCOUNT ON;
	
	IF @TABINDEX = '0'
	BEGIN
		IF @MOD = 'U'
		BEGIN
			UPDATE	위험충당금반환

			SET		지급일자		= @지급일자
			,		수정사원코드	= @수정사원코드
			,		수정일자		= GETDATE()

			WHERE	지급년월 = @지급년월
			AND		점포코드 = @점포코드
		END

		ELSE IF @MOD = 'D'
		BEGIN
			DELETE FROM 위험충당금반환

			WHERE	지급년월 = @지급년월
			AND		점포코드 = @점포코드
		END
	END

	ELSE IF @TABINDEX = '1'
	BEGIN
		UPDATE	위험충당금선지급

		SET		비고 = @비고
		,		수정사원코드	= @수정사원코드
		,		수정일자		= GETDATE()

		WHERE	점포코드 = @점포코드
	END


END

