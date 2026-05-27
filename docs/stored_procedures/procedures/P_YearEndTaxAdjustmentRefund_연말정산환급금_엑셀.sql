-- =============================================
-- Author:		  S.H.J
-- Create date: 2017.02.23
-- Description:	  연말정산 엑셀 매칭 데이터 조회
-- =============================================
CREATE PROCEDURE [dbo].[P_YearEndTaxAdjustmentRefund_연말정산환급금_엑셀]

AS
BEGIN

	SET NOCOUNT ON;

	SELECT	HU.단축본부명	
	,			HU.본부			 
	,			HU.지사명				 
	,			HU.지사
	,			HU.점포코드				 
	,			HU.점포명		AS 지점명			
	,			HU.사원코드						 
	,			HU.사원명				 
	,			HU.직책코드					 
	,			ISNULL(HU.퇴직여부, 'F')		AS 퇴직여부
	,			HU.주민번호
	,			HU.계좌번호
	,			HU.은행						 
	,			HU.예금주
	FROM		사원마스터V						HU with(nolock)
				
	--WHERE	ISNULL(HU.퇴직여부, 'F') = 'F'
	--AND		LEFT(HU.과거조직코드, 3) <> 'A00'


END

