-- =============================================
-- Author:		S.H.J
-- Create date: 2016.05.10
-- Description:	수수료 입금내역 확인(지사별) - 리쿠르팅수수료 팝업
-- EXEC P_RecruitingPay_p01_리쿠르팅수수료 '201611','0000000234'
-- =============================================
CREATE PROCEDURE [dbo].[P_RecruitingPay_p01_리쿠르팅수수료]
 @ACCYYMM			AS	NVARCHAR(6)
,@CD_BRANCH			AS	NVARCHAR(10)

AS
BEGIN

	SET NOCOUNT ON;

    

	SELECT	PO.ACCYYMM
	,		B1.점포명		AS NM_BRANCH
	
	,       SUM(ISNULL(PO.RECRUITAMOUNT,0))		AS RECRUITAMOUNT	--리쿠르팅 금액
	,		SUM(ISNULL(PO.RESERVEAMOUNT1,0))	AS RESERVEAMOUNT1	--위험 충당금(II) 

	FROM	IS_PAYINGOUT					PO
			--배출된지사 
			LEFT OUTER JOIN 점포마스터			B1	ON	PO.CD_COMPANY = B1.점포코드			--지점 
			--배출지사 
			LEFT OUTER JOIN 점포마스터 	B2	ON	PO.CD_OUT_COMPANY = B2.점포코드		--지점 

	WHERE	PO.ACCYYMM = @ACCYYMM
	AND		B1.점포코드 <> @CD_BRANCH	--배출지사는 제외
	AND		B2.점포코드 = @CD_BRANCH

	GROUP BY PO.ACCYYMM, B1.순서3, B1.점포명
	;
 
 
END 

