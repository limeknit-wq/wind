-- =============================================
-- Author:		박지영
-- Create date: 20200221
-- Description:	
-- SELECT * FROM 점포_임대료_통계
-- SELECT * FROM 점포_임대료_마스터
-- EXEC [dbo].[P_StoreLeaseManagement_점포_임대료_마스터_통계저장] '0000000004', '30000000', '', 'admin'

-- =============================================
CREATE PROCEDURE [dbo].[P_StoreLeaseManagement_점포_임대료_마스터_통계저장]
(
	 @사업단_점포코드	AS VARCHAR(10)	  = '' 
	, @총대출한도		AS NUMERIC(13, 0) = 0
	, @비고				AS VARCHAR(200)	  =''	
	, @등록수정사번		AS VARCHAR(10)	  =''	
)   
AS
BEGIN
	SET NOCOUNT ON;

	IF NOT EXISTS (
		SELECT 사업단_점포코드 FROM 점포_임대료_통계 WHERE 사업단_점포코드=@사업단_점포코드
	)
	BEGIN
		INSERT INTO 점포_임대료_통계(
						사업단_점포코드
						, 총대출한도
						, 비고
						, 등록사원코드
						, 등록일자
						)
				VALUES(
						@사업단_점포코드
						, @총대출한도
						, @비고
						, @등록수정사번
						, GETDATE()
				)
	END

	ELSE 
	BEGIN
		update a
		set 사업단_점포코드 = @사업단_점포코드			
			, 총대출한도 = @총대출한도
			, 비고 = @비고
			, 수정사원코드 = @등록수정사번
			, 수정일자 = GETDATE()
		from 점포_임대료_통계 as a
		where 사업단_점포코드 = @사업단_점포코드
	END
end