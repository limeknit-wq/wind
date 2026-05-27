
-- =============================================
-- Author:		오종민
-- Create date: 2018.04.03
-- Description:	위촉 신청 리스트 조회

-- EXEC P_SawonAppointedRequest_사원_위촉관리_신청_조회 'M000008'
-- EXEC P_SawonAppointedRequest_사원_위촉관리_신청_조회 'M210164'
-- =============================================
CREATE PROCEDURE [dbo].[P_SawonAppointedRequest_사원_위촉관리_신청_조회](
	@사원코드 VARCHAR(10) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT	'0' AS CHK, D.접수일련번호, D.신청일련번호
			, M.보험사코드, M.일정년월 AS 위촉년월, M.차수 AS 위촉차수, M.처리일자 AS 위촉일자, M.신청시작일자, M.신청종료일자, D.사원코드
			, D.보험사_지점코드 AS 보험사지점코드
			-- , (SELECT MAX(ISNULL(보험사지점명,'')) FROM 보험사지점상세 (NOLOCK) WHERE 관리지점코드 = D.보험사_지점코드) AS 보험사지점명
            , (SELECT TOP 1 ISNULL(보험사지점명,'') FROM 점포_원수사등록지사코드 (NOLOCK) WHERE 등록지사코드 = D.보험사_지점코드) AS 보험사지점명
			, D.지점장코드, SWJ.사원명 AS 지점장명
			, D.변액신청여부, D.영문명, D.경력증명서제출여부
			, D.사업단_처리상태코드 AS 사업단처리상태
            , D.사업단_처리내용 AS 사업단처리내용
            , D.본사_처리상태코드 AS 본사처리상태
            , D.본사_처리내용 AS 본사처리내용
            , D.비고
			, D.협회신청유무
            , D.신청자격
			
	FROM	사원_위촉관리_신청 AS D (NOLOCK)
	LEFT OUTER JOIN 
			사원마스터V AS SWJ (NOLOCK)
	ON		D.지점장코드 = SWJ.사원코드

	INNER JOIN 
			사원_인사일정표 AS M (NOLOCK)
	ON		D.신청일련번호 = M.일련번호
	WHERE	D.사원코드 = @사원코드

END

