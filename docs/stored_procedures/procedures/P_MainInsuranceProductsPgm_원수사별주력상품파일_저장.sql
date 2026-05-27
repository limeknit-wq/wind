-- =============================================
-- Author:		S.H.J
-- Create date: 2016.09.28
-- Description:	원수사별주력상품파일_저장

-- EXEC P_MainInsuranceProductsPgm_원수사별주력상품파일_저장 ''
-- =============================================
CREATE PROCEDURE [dbo].[P_MainInsuranceProductsPgm_원수사별주력상품파일_저장]
@MOD				AS NVARCHAR(1)
, @상품분류코드		AS NVARCHAR(10)
, @파일증가번호		AS BIGINT
, @첨부파일명		AS NVARCHAR(MAX)
, @첨부파일사이즈	AS INT
, @첨부파일내용		AS NVARCHAR(MAX)
 
AS
BEGIN
	 
	SET NOCOUNT ON;


	IF @MOD = 'I'
	BEGIN
		INSERT INTO BO_주력상품리스트_첨부파일
					( 
					  상품분류코드
					, 첨부파일명
					, 첨부파일사이즈
					, 첨부파일내용

					)
		VALUES		(
					  @상품분류코드
					, @첨부파일명
					, @첨부파일사이즈
					, CONVERT(varbinary(max),@첨부파일내용)
					)			
	END

	ELSE IF @MOD = 'D'
	BEGIN
		DELETE FROM BO_주력상품리스트_첨부파일

		WHERE		상품분류코드 = @상품분류코드
		AND			파일증가번호 = @파일증가번호
	END
 
END


