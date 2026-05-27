-- =============================================
-- Author:		S.H.J
-- Create date: 2016.06.17
-- Description:	기타공제항목관리_저장
-- =============================================
CREATE PROCEDURE [dbo].[P_EtcDeductItemListPgm_기타공제항목관리_저장]
@MOD				AS NVARCHAR(2)
, @GBN				AS NVARCHAR(2)
, @일련번호			AS BIGINT
, @공제_대분류코드	AS NVARCHAR(10)
, @공제_항목코드	AS NVARCHAR(10)
, @공제_상세코드	AS NVARCHAR(10)
, @공제구분			AS NVARCHAR(50)
, @공제항목명		AS NVARCHAR(50)
, @사용여부			AS NVARCHAR(1)
, @단가				AS NUMERIC(18, 0)
, @배송비			AS NUMERIC(18, 0)
, @최소수량			AS NUMERIC(18, 0)
, @최소금액			AS NUMERIC(18, 0)
, @내용				AS NVARCHAR(100)
, @비고				AS NVARCHAR(100)
, @업체직접신청		AS NVARCHAR(50)
, @순서				AS INT
, @과거코드			AS NVARCHAR(50)

, @등록수정사번		AS NVARCHAR(10)

AS
BEGIN
	
	SET NOCOUNT ON;

	IF @MOD ='IU'
		BEGIN
			 IF NOT EXISTS	(
							SELECT	1
							FROM	지사공제_기타공제_항목관리
							WHERE	일련번호 = @일련번호
							)

				INSERT INTO 지사공제_기타공제_항목관리
							(
							  공제_대분류코드
							, 공제_항목코드
							, 공제_상세코드
							, 공제구분
							, 공제항목명
							, 사용여부
							, 단가
							, 배송비
							, 최소수량
							, 최소금액
							, 내용
							, 비고
							, 업체직접신청
							, 순서
							, 과거코드
							, 등록사원코드
							, 등록일자
							, 수정사원코드
							, 수정일자
							)
				VALUES		(
							  @공제_대분류코드
							, @공제_항목코드
							, @공제_상세코드
							, @공제구분
							, @공제항목명
							, (case when @사용여부 = 1 then 'T' else 'F' end)
							, @단가
							, @배송비
							, @최소수량
							, @최소금액
							, @내용
							, @비고
							, (case when @업체직접신청 = 1 then 'T' else 'F' end)
							, @순서
							, @과거코드

							, @등록수정사번
							, GETDATE()
							, @등록수정사번
							, GETDATE()

							)
			ELSE
				UPDATE	지사공제_기타공제_항목관리
				SET		  공제항목명	= @공제항목명
						, 사용여부		= (case when @사용여부 = 1 then 'T' else 'F' end)
						, 단가			= @단가
						, 배송비		= @배송비
						, 최소수량		= @최소수량
						, 최소금액		= @최소금액
						, 내용			= @내용
						, 비고			= @비고
						, 업체직접신청	= (case when @업체직접신청 = 1 then 'T' else 'F' end)
						, 순서			= @순서

						, 수정사원코드	= @등록수정사번
						, 수정일자		= GETDATE()
				
				WHERE	일련번호		= @일련번호

		END

	ELSE IF @MOD = 'D' 
		BEGIN
			IF @GBN = 'M'
				DELETE FROM 지사공제_기타공제_항목관리
				WHERE		공제_대분류코드		= @공제_대분류코드
			
			ELSE IF @GBN = 'L'
				DELETE FROM 지사공제_기타공제_항목관리
				WHERE		공제_대분류코드		= @공제_대분류코드
				AND			공제_항목코드		= @공제_항목코드

			ELSE IF @GBN = 'DT'
				DELETE FROM 지사공제_기타공제_항목관리
				WHERE		일련번호		= @일련번호
		END
	
END

