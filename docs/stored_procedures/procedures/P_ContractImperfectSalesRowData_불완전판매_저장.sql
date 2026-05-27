
-- =============================================
-- Author:		박지영
-- Create date: 2020.01.06
-- Description:	불완전판매 저장

-- select * from 리스크_불완전판매
-- EXEC P_ContractImperfectSalesRowData_불완전판매_저장 'I','','20200105','ISR114','1139880577','','05','','admin'
-- =============================================

-- 생성
CREATE PROCEDURE [dbo].[P_ContractImperfectSalesRowData_불완전판매_저장]
(
	@MOD			VARCHAR(2)		= ''
	, @접수번호		INT				= ''
	, @처리일자		VARCHAR(8)		= ''	
	, @보험사코드	VARCHAR(10)		= ''
	, @증권번호		VARCHAR(50)		= ''
	, @관련사원코드	VARCHAR(8)		= ''
	, @불판사유코드	VARCHAR(10)		= ''
	, @비매칭확정	VARCHAR(1)		= ''
	, @비고			VARCHAR(200)	= ''
	, @등록수정사번	VARCHAR(10) = ''
)   
AS
BEGIN
	SET NOCOUNT ON;

	IF @MOD = 'U'
	BEGIN 
		--수정
		UPDATE	리스크_불완전판매

		SET		  처리일자			= @처리일자		
				, 보험사코드		= @보험사코드	
				, 증권번호			= @증권번호		
				, 관련사원코드		= @관련사원코드
				, 불판사유코드		= @불판사유코드	
				, 비매칭확정		= CASE WHEN @비매칭확정 = '1' THEN 'Y' ELSE 'N' END
				, 비고				= @비고
				, 수정사원코드		= @등록수정사번
				, 수정일자			= GETDATE()
		WHERE	접수번호			= @접수번호
	END

	ELSE IF @MOD = 'I'
	BEGIN
		
		declare @nErrMsg varchar(500) = '';

		SET @처리일자 = isnull(REPLACE(REPLACE(REPLACE(@처리일자,'-',''),'.',''),'/',''),'');

		IF ISDATE(@처리일자) = 0
		BEGIN
			SET @NERRMSG = '처리일자가 잘못되었습니다.' + CHAR(10)
                         + '대상 증권번호 : ' + @증권번호  + CHAR(10)
                         + '입력 처리일자 : ' + @처리일자
			RAISERROR(@NERRMSG,16, 1, '', '', '')
			RETURN
		END

		IF ISNULL(@관련사원코드,'') = ''
		BEGIN
			SELECT	@관련사원코드 = CASE WHEN ISNULL(모집사원코드,'') <> '' THEN 모집사원코드 ELSE 수금사원코드 END
			FROM	계약마스터(NOLOCK) 
			WHERE	증권번호 = @증권번호 
			AND		보험사코드 = @보험사코드
		END

		INSERT INTO 리스크_불완전판매
					(
					  처리일자
					, 보험사코드
					, 증권번호
					, 관련사원코드
					, 불판사유코드
					, 비매칭확정
					, 비고
					, 등록사원코드
					, 등록일자
					)
		VALUES		(
					  @처리일자
					, @보험사코드
					, @증권번호
					, @관련사원코드
					, @불판사유코드
					, CASE WHEN @비매칭확정 = '1' THEN 'Y' ELSE 'N' END
					, @비고
					, @등록수정사번
					, GETDATE()
					)
	
	END 

	ELSE IF @MOD = 'D' 
	BEGIN
		DELETE FROM 리스크_불완전판매
		WHERE		접수번호		= @접수번호
	END

end
