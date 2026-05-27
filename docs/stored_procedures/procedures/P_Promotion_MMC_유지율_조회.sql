






-- ==================================================
-- Author:      Y.H.Y
-- Create date: 2019-04-11
-- Description: MMC 유지율 상세리스트 팝업조회
-- 참고사항 : 
-- exec P_Promotion_MMC_유지율_조회 '000064','201907','0000000001'
-- ==================================================
CREATE PROCEDURE [dbo].[P_Promotion_MMC_유지율_조회]
@사원코드			AS VARCHAR(10)	= ''
,@업적년월			AS VARCHAR(6)	= ''	
,@점포코드			AS VARCHAR(10)	= ''

AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;


		BEGIN	
			-- 기존 인트라 기준으로 맞추기 위해 @업적년월 = 아래 sp 내부에서 @산출년월 - 1 로 계산된다.
			EXEC P_ContractKeepRatePer_유지율상세_조회 @점포코드, @사원코드, @업적년월, '확정', 2, 13
			
		END
		
	
    --MMC 유지율 상세리스트 팝업조회 ------------------------------//끝
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END

