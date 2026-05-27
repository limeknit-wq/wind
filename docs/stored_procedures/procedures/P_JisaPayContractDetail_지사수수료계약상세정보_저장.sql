-- =============================================
-- Author:		S.H.J
-- Create date: 2015.05.12
-- Description:	지사수수료계약상세정보 저장
-- =============================================
CREATE PROCEDURE [dbo].[P_JisaPayContractDetail_지사수수료계약상세정보_저장]
@MOD				AS	NVARCHAR(2)
, @일련번호			AS  BIGINT
, @보험사코드		AS	NVARCHAR(10)
, @구분				AS	NVARCHAR(20)
, @원수사계약상태	AS	NVARCHAR(100)
, @계약상태			AS	NVARCHAR(10)
, @계약상세			AS	NVARCHAR(50)
, @비고				AS	NVARCHAR(200)
, @담당자			AS	NVARCHAR(10)

, @사원코드			AS	NVARCHAR(10)

--,@항목구분코드		AS	NVARCHAR(10)
--,@항목코드			AS	NVARCHAR(10)

AS
BEGIN

	SET NOCOUNT ON;

	IF @MOD = 'IU'
			BEGIN
			IF @원수사계약상태 IS NULL  SET @원수사계약상태 = '';

			IF NOT EXISTS	(
								SELECT	1
								FROM	계약_계약상태값관리
								WHERE	일련번호 = @일련번호
								)
					INSERT INTO 계약_계약상태값관리( 
								 보험사코드
								, 구분
								, 원수사계약상태 
								, 계약상태
								, 계약상세
								, 비고
								, 담당자
								, 등록사원코드
								, 등록일자
								, 수정사원코드
								, 수정일자
							 ) VALUES ( 
								 @보험사코드
								, @구분
								, RTRIM(LTRIM(@원수사계약상태))
								, @계약상태
								, @계약상세
								, @비고
								, @담당자
								, @사원코드
								, GETDATE()
								, @사원코드
								, GETDATE()
							 ) 
										
				 ELSE
					UPDATE 
					 		계약_계약상태값관리
					SET		
							 원수사계약상태	= RTRIM(LTRIM(@원수사계약상태))
							, 계약상세      = @계약상세
							, 비고			= @비고
							, 담당자		= @담당자
							, 수정사원코드	= @사원코드
							, 수정일자		= GETDATE()
		
					WHERE	일련번호 = @일련번호
			END
	


	IF @MOD = 'D'
		BEGIN
			DELETE FROM 계약_계약상태값관리
			WHERE		일련번호 = @일련번호
		END
END

