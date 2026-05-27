










-- =============================================
-- Author:		Y.H.Y
-- Create date: 2019.08.09
-- Description: 신계약 수작업 등록시 증권번호 등록여부 체크.
-- 등록되어 있는 증번에 대해서는 수작업 데이터 저장을 제한.
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractUpload_신계약_증권번호_체크]
	@보험사코드			VARCHAR(15)		= ''
	,@증권번호			VARCHAR(50)		= ''
	,@모집사원코드		VARCHAR(10)		= ''

AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	
	declare @증번사용가능여부 varchar(1) = 'Y'
			,@모집자구분 varchar(2) = ''	-- 1 : 대표 , 2~5 : 쉐어
			,@ERR_MSG            as varchar(300)

         
	BEGIN

		IF EXISTS (
			SELECT 'EXISTS' 
			FROM 신계약마스터
			WHERE 보험사코드	 = @보험사코드
			  AND 증권번호		 = @증권번호
			  AND 모집인사원코드 = @모집사원코드
		)
		SELECT @증번사용가능여부 = 'N'

		--ELSE IF EXISTS (
		--	SELECT 'EXISTS' 
		--	FROM 계약마스터
		--	WHERE 보험사코드	= @보험사코드
		--	  AND 증권번호		= @증권번호
		--)
		--SELECT @증번사용가능여부 = 'N'
		--
		--ELSE IF EXISTS (
		--	SELECT 'EXISTS' 
		--	FROM 계약마스터_피보험자
		--	WHERE 보험사코드	= @보험사코드
		--	  AND 증권번호		= @증권번호
		--)
		--SELECT @증번사용가능여부 = 'N'
		--
		--ELSE IF EXISTS (
		--	SELECT 'EXISTS' 
		--	FROM 계약상태이력
		--	WHERE 보험사코드	= @보험사코드
		--	  AND 증권번호		= @증권번호
		--)
		--SELECT @증번사용가능여부 = 'N'
		--
		--ELSE IF EXISTS (
		--	SELECT 'EXISTS' 
		--	FROM 계약_수금마스터
		--	WHERE 보험사코드	= @보험사코드
		--	  AND 증권번호		= @증권번호
		--)
		--SELECT @증번사용가능여부 = 'N'
		--
		--ELSE IF EXISTS (
		--	SELECT 'EXISTS' 
		--	FROM 수수료공유자
		--	WHERE 보험사코드	= @보험사코드
		--	  AND 증권번호		= @증권번호
		--)
		--SELECT @증번사용가능여부 = 'N'

		ELSE IF EXISTS (
			SELECT 'EXISTS' 
			FROM 계약_수기입력계약
			WHERE 보험사코드	= @보험사코드
			  AND 증권번호		= @증권번호
			  AND 모집사원코드	= @모집사원코드
		)
		SELECT @증번사용가능여부 = 'N'

		--모집구분(대표,쉐어) 설정. 대표: 해당 증번으로 등록한 첫사원, 쉐어:해당 증번으로 2번째부터 등록한 사원
		IF NOT EXISTS (	--해당 증번으로 입력한 데이터가 없으면(=초기) 모집자구분 대표(=1) 로 설정.
			SELECT COUNT(*) AS 'EXISTS' 
			FROM 계약_수기입력계약
			WHERE 보험사코드	= @보험사코드
			  AND 증권번호		= @증권번호
		)
		SELECT @모집자구분 = '1'

		ELSE	--모집자구분 값 : 1 ->대표, 2~5 -> 쉐어
			SELECT @모집자구분 = (
			SELECT COUNT(*)+1 AS 'EXISTS' 
			FROM 계약_수기입력계약
			WHERE 보험사코드	= @보험사코드
			  AND 증권번호		= @증권번호
			)
		
		--신계약수기등록은 모집자구분이 대표,쉐어 포함하여 5명까지 등록이 가능하다. 초과시 등록 제어.
		IF CONVERT(NUMERIC,@모집자구분) > 5
		BEGIN
			set @ERR_MSG = '해당 보험사코드, 증권번호에 5명을 초과하여 신계약 수기등록을 할 수 없습니다.'
			Raiserror(@ERR_MSG,16, -1, '', '', '')
			return -1 
		END

		ELSE
		BEGIN
			SELECT @증번사용가능여부 AS 증번사용가능여부, @모집자구분 AS 모집자구분
		END
	END

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END

