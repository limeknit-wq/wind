-- =============================================
-- Author:		S.H.J
-- Create date: 2016.08.03
-- Description:	설계사 신용조회 등록

-- EXEC P_FPCreditInquiryPgm_설계사신용정보_조회 N'',N'',N'',N'20160101',N'20160804',N'F'
-- =============================================
CREATE PROCEDURE [dbo].[P_FPCreditInquiryPgm_설계사신용정보_조회]
  @사원명			AS NVARCHAR(10)
, @주민번호			AS NVARCHAR(13)
, @신용등급			AS NVARCHAR(10)
, @시작일자			AS NVARCHAR(8)
, @종료일자			AS NVARCHAR(8)

, @등록일기준		AS NVARCHAR(1)
 
AS
BEGIN

	SET NOCOUNT ON;

	SELECT	HC.주민번호
			, HC.사원명
			, CASE WHEN ISNULL(HC.사원코드,'') = '' THEN HM.사원코드 ELSE HC.사원코드 END	AS 사원코드
			, HC.신용조회일
			, HC.신용등급
			, HC.특이사항
 
			, HC.일련번호
			, CASE WHEN ISNULL(HC.지점코드,'') = '' THEN  HM.점포코드 ELSE HC.지점코드 END AS 지점코드
			, CONVERT(VARCHAR, HC.등록일자, 112) AS 등록일자
			
			, HM2.사원명		AS 등록자

	
	FROM	사원_설계사신용조회	HC
			LEFT OUTER JOIN 사원마스터	HM	ON HC.주민번호 = HM.주민번호 AND ISNULL(퇴직여부,'F') = 'F'
			LEFT OUTER JOIN 사원마스터	HM2	ON HC.수정사원코드 = HM2.사원코드 
			--LEFT OUTER JOIN 사원_입사신청서요청 EA ON HC.주민번호 = EA.입사자주민번호앞+EA.입사자주민번호뒤 AND HC.지점코드 = EA.입사자소속지점코드
			 
	WHERE	HC.주민번호		LIKE @주민번호 +'%'
	AND		(CASE WHEN @등록일기준 = 'F' THEN HC.신용조회일 ELSE CONVERT(VARCHAR, HC.등록일자, 112) END)	BETWEEN @시작일자 AND @종료일자
	AND		HC.신용등급		LIKE @신용등급 +'%'
	AND		HC.사원명		LIKE @사원명 +'%'
	

	ORDER BY HC.신용조회일,HC.신용등급 , HC.일련번호

	 
END

