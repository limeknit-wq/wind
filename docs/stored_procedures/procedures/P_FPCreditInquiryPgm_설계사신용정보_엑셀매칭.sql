-- =============================================
-- Author:		S.H.J
-- Create date: 2016.08.24
-- Description:	설계사 신용조회 엑셀매칭

-- EXEC [P_FPCreditInquiryPgm_설계사신용정보_엑셀매칭]
-- =============================================
CREATE PROCEDURE [dbo].[P_FPCreditInquiryPgm_설계사신용정보_엑셀매칭]
 

AS
BEGIN
	 
	SET NOCOUNT ON;
	
	SELECT	ISNULL(HM.주민번호,'') AS 주민번호, HM.사원코드, HM.점포코드 AS 지점코드, EA.입사자소속지점코드 AS 입사지점코드
	FROM	사원마스터	HM
			FULL JOIN 사원_입사신청서요청 EA ON HM.주민번호 = EA.입사자주민번호앞+EA.입사자주민번호뒤 

	WHERE	ISNULL(HM.퇴직여부,'F') = 'F'
	

END

