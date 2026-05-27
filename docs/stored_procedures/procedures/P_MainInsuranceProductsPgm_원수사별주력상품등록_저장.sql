-- =============================================
-- Author:		S.H.J
-- Create date: 2016.09.27
-- Description:	주력상품리스트등록 조회

-- EXEC P_MainInsuranceProductsPgm_원수사별주력상품등록_저장 'D','7010000002','테스트44','7010000000',7010000002,4,'G','<P>sdfadf</P>','0',NULL,'120006'
-- =============================================
CREATE PROCEDURE [dbo].[P_MainInsuranceProductsPgm_원수사별주력상품등록_저장]
@MOD				AS NVARCHAR(1)
, @상품분류코드		AS NVARCHAR(10)
, @상품분류명		AS NVARCHAR(100)
, @상위분류코드		AS NVARCHAR(10)
, @표시순서			AS NUMERIC(18, 0)
, @트리레벨			AS INT
, @폴더구분			AS NVARCHAR(1)
, @상품특징			AS NVARCHAR(MAX)
, @사용유무			AS NVARCHAR(1)

, @등록사원코드		AS NVARCHAR(10) 


AS

DECLARE	@Del_상품분류코드	AS	NVARCHAR(10)

BEGIN
	 
	SET NOCOUNT ON;

		-- 따옴표 처리
	set @상품특징 = REPLACE(@상품특징, CHAR(39), '`')	
	

	IF @MOD = 'I'
	BEGIN
		INSERT INTO BO_주력상품리스트
					( 상품분류코드
					, 상품분류명
					, 상위분류코드
					, 표시순서
					, 트리레벨
					, 폴더구분
					, 상품특징
					, 사용유무

					, 등록사원코드
					, 등록일자
					, 수정사원코드
					, 수정일자
					)
		VALUES		(
					  @상품분류코드
					, @상품분류명
					, @상위분류코드
					, @표시순서
					, @트리레벨
					, @폴더구분
					, @상품특징
					, (CASE WHEN @사용유무 = 1 THEN 'T' ELSE 'F' END)

					, @등록사원코드
					, GETDATE()
					, @등록사원코드
					, GETDATE()
					)			
	END

	ELSE IF @MOD = 'U'
	BEGIN
		UPDATE	BO_주력상품리스트
		
		SET		  상품분류명	= @상품분류명
				, 상위분류코드	= @상위분류코드
				, 표시순서		= @표시순서
				, 트리레벨		= @트리레벨
				, 폴더구분		= @폴더구분
				, 상품특징		= @상품특징
				, 사용유무		= (CASE WHEN @사용유무 = 1 THEN 'T' ELSE 'F' END)

				, 수정사원코드	= @등록사원코드
				, 수정일자		= GETDATE()

		WHERE	상품분류코드	= @상품분류코드
		
	END

	ELSE IF @MOD = 'D'
	BEGIN
		
		IF @트리레벨 = '2'
		BEGIN
			set @Del_상품분류코드 = left(@상품분류코드,1)
		END

		ELSE IF @트리레벨 = '3'
		BEGIN
			set @Del_상품분류코드 = left(@상품분류코드,3)
		END

		ELSE IF @트리레벨 = '4'
		BEGIN
			set @Del_상품분류코드 = @상품분류코드
		END
		

		DELETE FROM BO_주력상품리스트

		WHERE		상품분류코드 like @Del_상품분류코드 +'%'

		DELETE FROM BO_주력상품리스트_첨부파일
		
		WHERE		상품분류코드 like @Del_상품분류코드 +'%'

	END
 

END


