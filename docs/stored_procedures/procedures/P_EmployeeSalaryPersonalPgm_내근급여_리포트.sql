-- =============================================
-- Author:		김정기
-- Create date: 2019.04.30
-- Description:	내근 급여(본인) 조회

-- exec P_EmployeeSalaryPersonalPgm_내근급여_리포트 '201904' ,'000365'
-- =============================================
CREATE PROCEDURE [dbo].[P_EmployeeSalaryPersonalPgm_내근급여_리포트](
	@지급년월		varchar(6)	= ''
	, @사원코드		varchar(10)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT	A.본부명
			, A.지사명
			, A.지점명
			, A.팀명
			, A.지급년월
			, LEFT(지급년월,4)+'년 '+SUBSTRING(지급년월,5,2)+'월' AS 지급년월타이틀
			, A.사원코드
			, A.사원명
			, A.직책
			, A.차인지급액
			, A.급여계
			, A.기본급--
			, A.중식대
			, A.자가운전
			, A.육아수당
			, A.모집수당
			, A.기타지급1
			, A.기타지급2
			, A.기타지급3
			, A.공제계
			, A.국민연금
			, A.건강보험
			, A.노인장기요양
			, A.고용보험
			, A.갑근세
			, A.주민세
			, A.연말정산환급금
			, A.기타공제1
			, A.기타공제2
			, 0 AS 법정수당
			, 0 AS 교통비
			, 0 AS 교통비_과
			, 0 AS 휴가미사용
			, 0 AS 성과급
			, 0 AS 유류대_비
			, 0 AS 통신비
			, 0 AS 기타지급

			, 0 AS 소득세
			, 0 AS 지방소득세
			, 0 AS 건강보험료_정산
			, 0 AS 연금보험료_정산
			, 0 AS 장기요양보험_정산
			, 0 AS 연말정산_소득세
			, 0 AS 연말정산_주민세
			, 0 AS 건강환급금이자

			, 0 AS 지급합계
			, 0 AS 공제합계
			, 0 AS 차인합계

	FROM	사원_내근급여명세서V AS A (NOLOCK)
	WHERE	지급년월 = @지급년월
	AND		사원코드 = @사원코드
END
