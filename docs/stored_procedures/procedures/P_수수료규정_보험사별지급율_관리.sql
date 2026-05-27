-- =============================================
-- Author:		이소연
-- Create date: 2023.08.28
-- Description:	수수료규정_보험사별지급율_관리
-- DROP  PROCEDURE [dbo].[P_수수료규정_보험사별지급율_관리]
-- =============================================
CREATE PROCEDURE [dbo].[P_수수료규정_보험사별지급율_관리]
@MOD			AS NVARCHAR(12)			= ''
, @업적년월		AS VARCHAR(8)			= ''
, @사업단코드	AS VARCHAR(15)			= ''
, @보험사코드	AS VARCHAR(15)			= ''
, @상품구분		AS VARCHAR(30)			= ''
, @사원코드		AS varchar(15)			= ''
, @지급율01		AS VARCHAR(20)			= ''
, @지급율15		AS VARCHAR(20)			= ''
, @지급율16		AS VARCHAR(20)			= ''
, @지급율17     AS VARCHAR(20)			= ''
, @비고			AS varchar(500)			= ''
, @등록사원코드　 AS varchar(15)			= ''
AS
BEGIN

	SET NOCOUNT ON;

	declare
	   @nMsg varchar(100),@n지급율01 float,@n지급율15 float,@n지급율16 float,@n지급율17 float

	-- 형변환
	begin TRY
		IF @지급율01	= '' SET @n지급율01		= 0	ELSE  SET @n지급율01	= CONVERT(float,@지급율01)
		IF @지급율15	= '' SET @n지급율15		= 0	ELSE  SET @n지급율15	= CONVERT(float,@지급율15)
		IF @지급율16	= '' SET @n지급율16		= 0	ELSE  SET @n지급율16	= CONVERT(float,@지급율16)
		IF @지급율17	= '' SET @n지급율17		= 0	ELSE  SET @n지급율17	= CONVERT(float,@지급율17)
	end TRY
	begin CATCH
	    SELECT @nMsg  = '보험사별지급율 등록에 실패 하였습니다.'
		Raiserror(@nMsg,16, 1, '', '', '')
		RETURN
	end CATCH

	IF @MOD = 'I'
		BEGIN
			-- 동일한 조건의 레코드가 있는지 확인
			IF EXISTS (
				SELECT 1
				FROM 수수료지급규정_생보성과_메가리치_백업_20230824
				WHERE 업적년월 = @업적년월
				AND 사업단코드 = @사업단코드
				AND 보험사코드 = @보험사코드
				AND 상품구분 = @상품구분
				AND 사원코드 = @사원코드
			)
			BEGIN
				Raiserror('동일한 조건의 레코드가 이미 존재합니다. 추가되지 않습니다.', 16, 1);
			END
			ELSE
			BEGIN
				INSERT INTO 수수료지급규정_생보성과_메가리치_백업_20230824(
						  업적년월
						, 사업단코드
						, 보험사코드
						, 상품구분
						, 사원코드
						, 지급율01
						, 지급율15
						, 지급율16
						, 지급율17
						, 비고
						, 등록사원코드
						, 등록일자
						, 수정사원코드
						, 수정일자
						)
				VALUES    (
						  @업적년월
						, @사업단코드
						, @보험사코드
						, @상품구분
						, @사원코드
						, @지급율01
						, @지급율15
						, @지급율16
						, @지급율17
						, @비고
						, @등록사원코드
						, GETDATE()
						, @등록사원코드
						, GETDATE()
						)
			END
	END



	
	ELSE IF @MOD = 'U'
	BEGIN
		UPDATE	수수료지급규정_생보성과_메가리치_백업_20230824
		
		SET		 
				지급율01			= @지급율01
				, 지급율15		= @지급율15
				, 지급율16		= @지급율16
				, 지급율17		= @지급율17
				, 비고			= @비고
				, 수정사원코드	= @등록사원코드
				, 수정일자		= GETDATE()
	
		WHERE	 업적년월			= @업적년월
			AND 사업단코드			= @사업단코드
			AND 보험사코드			= @보험사코드
			AND 상품구분				= @상품구분
			AND 사원코드				= @사원코드
	END

	ELSE IF @MOD = 'D'
	BEGIN
		DELETE FROM 수수료지급규정_생보성과_메가리치_백업_20230824
		WHERE	업적년월		= @업적년월
			AND 사업단코드		= @사업단코드
			AND 보험사코드		= @보험사코드
			AND 상품구분			= @상품구분
			AND 사원코드			 = @사원코드
	END
END
