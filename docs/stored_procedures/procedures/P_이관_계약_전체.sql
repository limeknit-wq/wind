-- =============================================
-- Author:		오종민
-- Create date: 2019.03.12
-- Description:	계약 전체 데이터 이관

-- EXEC P_이관_계약_전체 ''
-- =============================================
CREATE PROCEDURE [dbo].[P_이관_계약_전체](
	@작업일자 VARCHAR(10) = ''
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	EXEC P_이관_계약_보유계약 @작업일자;
	EXEC P_이관_계약_상품보종 @작업일자;
	EXEC P_이관_계약_수금 @작업일자;
	EXEC P_이관_계약_신계약 @작업일자;
	EXEC P_이관_계약_유지율_보험사 @작업일자;

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
