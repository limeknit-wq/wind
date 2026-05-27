-- =============================================
-- Author:		김정기
-- Create date: 2019.05.02
-- Description:	내근 급여 조회

-- exec P_EmployeeSalaryPgm_내근급여_조회 's', '201711', '201711', '', '0000000001'
-- exec P_EmployeeSalaryPgm_내근급여_조회 'd', '201711', '', '150410002'

-- exec P_EmployeeSalaryPgm_내근급여_조회  N's',N'201904',N'201905','000002','0000000001'
-- exec P_EmployeeSalaryPgm_내근급여_조회  N'RE',N'201904',N'201905','000002',''
-- =============================================
Create PROCEDURE [dbo].[P_EmployeeSalaryPgm_내근급여_조회_bak2](
	@조회구분		VARCHAR(2)	= 'S'
	, @지급시작년월	VARCHAR(6)	= ''
	, @지급종료년월	VARCHAR(6)	= ''
	, @사원코드		VARCHAR(10)	= ''
	, @점포코드		VARCHAR(10)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;
	
	DECLARE
		@사업자등록번호	VARCHAR(50) = ''
		,@법인명			VARCHAR(50) = ''
		,@대표명			VARCHAR(50) = ''
		,@소재지주소		VARCHAR(100) = ''
		,@대표전화			VARCHAR(50) = ''
		,@FAX				VARCHAR(50) = ''
		,@도메인			VARCHAR(100) = ''
		,@영문_대표명		VARCHAR(50) = ''
		,@영문_법인명		VARCHAR(50) = ''
		,@담당자번호		VARCHAR(15) = ''

	--회사정보 가져오기
	SELECT	@사업자등록번호	= LTRIM(RTRIM(STR_RELATION1))
		   ,@법인명			= LTRIM(RTRIM(STR_RELATION2))
		   ,@대표명			= LTRIM(RTRIM(STR_RELATION3))
		   ,@소재지주소		= LTRIM(RTRIM(STR_RELATION4))
		   ,@대표전화		= LTRIM(RTRIM(STR_RELATION5))
		   ,@FAX			= LTRIM(RTRIM(STR_RELATION6))
	 	   ,@도메인			= LTRIM(RTRIM(STR_RELATION7))
		   ,@영문_대표명	= LTRIM(RTRIM(STR_RELATION8))
		   ,@영문_법인명	= LTRIM(RTRIM(STR_RELATION9))
	FROM	SY_HRCODE WHERE CL_CODE = 'HU210' AND CD_CODE = '01'

	IF @조회구분 = 'S'
	BEGIN
		SELECT @사원코드 = ISNULL(@사원코드, '')

		SELECT	A.지급년월, A.회차, A.사원코드,B.사원명, B.직책,B.본부명,B.지점명,B.팀명, B.직상점포코드
				, A.기본급, A.법정수당, A.중식대, A.교통비, A.교통비_과, A.연차휴가미사용수당, A.성과급, A.유류대_비, A.통신비, A.기타지급1, A.기타지급2, A.기타지급3
				, A.기본지급합계, A.국민연금, A.건강보험, A.고용보험, A.장기요양보험료, A.소득세, A.지방소득세, A.건강보험료정산, A.연말정산소득세, A.연말정산주민세, A.연금보험료정산
				, A.장기요양보험정산, A.공제합계, A.건강환급금이자, A.기타공제1, A.기타공제2, A.기타공제3, A.차인지급액, A.비고
		FROM	사원_근로자급여 AS A (NOLOCK)
		INNER JOIN 사원마스터V AS B (NOLOCK) ON A.사원코드 = B.사원코드
		INNER JOIN F_ORG_TOPDOWN(@점포코드) AS C ON B.직상점포코드 = C.점포코드
		WHERE	A.지급년월 BETWEEN @지급시작년월 AND @지급종료년월
		AND		CASE WHEN @사원코드 = '' THEN '1' ELSE A.사원코드 END
		=		CASE WHEN @사원코드 = '' THEN '1' ELSE @사원코드 END
	END -- END OF IF @조회구분 : S
	
	IF @조회구분 = 'RE'
	BEGIN
		SELECT	LEFT(A.지급년월,4) + '년 ' + RIGHT(A.지급년월,2) + '월 급여명세서' AS 제목
                ,@법인명 AS 법인명
				, A.회차, A.사원코드,B.사원명, B.직책,B.본부명,B.지점명,B.팀명, B.직상점포코드
				, A.기본급, A.법정수당, A.중식대, A.교통비, A.교통비_과, A.연차휴가미사용수당, A.성과급, A.유류대_비, A.통신비, A.기타지급1, A.기타지급2, A.기타지급3
				, A.기본지급합계, A.국민연금, A.건강보험, A.고용보험, A.장기요양보험료, A.소득세, A.지방소득세, A.건강보험료정산, A.연말정산소득세, A.연말정산주민세, A.연금보험료정산
				, A.장기요양보험정산, A.공제합계, A.건강환급금이자, A.기타공제1, A.기타공제2, A.기타공제3, A.차인지급액, A.비고
				FROM	사원_근로자급여 AS A (NOLOCK)
		INNER JOIN 사원마스터V AS B ON A.사원코드 = B.사원코드
		WHERE	A.지급년월	= @지급시작년월
		AND		A.사원코드	= @사원코드
	END -- END OF IF @조회구분 : D
END


