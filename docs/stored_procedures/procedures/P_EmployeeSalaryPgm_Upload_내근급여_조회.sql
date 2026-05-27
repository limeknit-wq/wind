-- =============================================
-- Author:		김정기
-- Create date: 2019.05.02
-- Description:	내근 급여 조회

-- exec P_EmployeeSalaryPgm_내근급여_조회 'S','0000000001','201907', '',''
-- exec P_EmployeeSalaryPgm_내근급여_조회 'RE','','201905', '','000006'


-- select * from 사원점포변경이력_시점별V where 직책위임월 between '201812' AND '201906' order by 사원코드

-- -- -- select	B.지급년월,E.직책,*
-- -- -- from	사원마스터V AS A
-- -- -- inner JOIN
-- -- -- 		수수료집계_사원 AS B
-- -- -- ON		A.사원코드 = B.사원코드
-- -- -- LEFT OUTER JOIN
-- -- -- 		사원점포변경이력_시점별V AS E
-- -- -- ON		A.사원코드 = E.사원코드
-- -- -- AND		B.지급년월 >= E.직책위임월
-- -- -- where	A.사원코드 = '001060'
-- -- -- 
-- -- -- select * from 사원점포변경이력_시점별V where 사원코드 = '001060'
-- -- -- select * from 수수료집계_사원 where 사원코드 = '001060'

--exec P_EmployeeSalaryPgm_내근급여_조회 'S','0000000001','201901', '1',''
--exec P_EmployeeSalaryPgm_내근급여_조회 'S','0000000001','201902', '1',''
--exec P_EmployeeSalaryPgm_내근급여_조회 'S','0000000001','201903', '1',''
--exec P_EmployeeSalaryPgm_내근급여_조회 'S','0000000001','201904', '1',''
--exec P_EmployeeSalaryPgm_내근급여_조회 'S','0000000001','201905', '1',''
--exec P_EmployeeSalaryPgm_내근급여_조회 'S','0000000001','201906', '1',''
--exec P_EmployeeSalaryPgm_내근급여_조회 'S','0000000001','201907', '1',''
--select * from 사원점포변경이력_시점별V where 사원코드 in ('001451','001348','001381','001245','001762','001367')
--select * from 사원점포변경이력_시점별V where 직책위임월 = '201905' AND 본부 = '0000000180'
-- exec P_EmployeeSalaryPgm_내근급여_조회 'S','0000000001','201907', '1','000211'
-- select 직책명_new,* From 사원마스터V where 사원코드 = '000211'


---- =============================================
Create PROCEDURE [dbo].[P_EmployeeSalaryPgm_Upload_내근급여_조회](
	@조회구분		VARCHAR(2)	= ''
	, @점포코드		VARCHAR(10)	= ''
	, @지급년월		VARCHAR(6)	= ''
	, @회차			VARCHAR(1)	= ''
	, @사원코드		VARCHAR(10)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	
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

		SELECT	A.지급년월
				, A.회차
				, A.사원코드
				, B.사원명
				, B.직책명_new AS 직급
				, ISNULL(B.입사일자,'') AS 입사일
				, ISNULL(B.퇴직일자,'') AS 퇴사일
				, ISNULL(B.지점명,B.본부명) AS 부서
				, A.기본급
				, A.법정수당
				, A.중식대
				, A.교통비
				, A.교통비_과
				, A.연차휴가미사용수당
				, A.성과급
				, A.유류대_비
				, A.통신비
				, A.소급액
				, A.기타지급1
				, A.기타지급2
				, A.기타지급3
				, A.기타지급4
				, A.기본지급합계
				, A.국민연금
				, A.건강보험
				, A.고용보험
				, A.장기요양보험료
				, A.소득세
				, A.지방소득세
				, A.건강보험료정산
				, A.연말정산소득세
				, A.연말정산주민세
				, A.연금보험료정산
				, A.장기요양보험정산
				, A.공제합계
				, A.건강환급금이자
				, A.기타공제1
				, A.기타공제2
				, A.기타공제3
				, A.기타공제4
				, A.차인지급액
				, A.비고
				, '' AS 상세보기
				, D.계좌번호
				, D.은행코드
				, E.NM_CODE AS 은행명
				, D.예금주
		INTO	#TMP_사원근로자급여_기초
		FROM	사원_근로자급여 AS A
		INNER JOIN
				사원마스터V AS B
		ON		A.사원코드 = B.사원코드
		INNER JOIN
				F_ORG_TOPDOWN(@점포코드) AS C 
		ON		B.직상점포코드 = C.점포코드
		LEFT OUTER JOIN
				사원_계좌정보 AS D
		ON		A.사원코드 = D.사원코드
		AND		D.계좌구분 = '01' 
		AND		D.종료일자 = '99991231'
		LEFT OUTER JOIN
				SY_HRCODE AS E
		ON		D.은행코드 = E.CD_CODE
		AND		E.CL_CODE = 'SY24'
		WHERE	A.지급년월 = @지급년월
		AND		A.회차 LIKE ISNULL(@회차,'') + '%'
		AND		CASE WHEN @사원코드 = '' THEN '1' ELSE A.사원코드 END
		=		CASE WHEN @사원코드 = '' THEN '1' ELSE @사원코드 END
		
		UPDATE	A
		--SET		A.부서 = case when A.지급년월 BETWEEN D.시작년월 AND D.종료년월 then ISNULL(D.지점명,D.본부명) else A.직급 end
		SET		A.부서 = ISNULL(D.지점명,D.본부명)
		FROM	#TMP_사원근로자급여_기초 AS A
		LEFT OUTER JOIN
				사원점포변경이력_시점별V AS D
		ON		A.사원코드 = D.사원코드
		AND		A.지급년월 BETWEEN D.시작년월 AND D.종료년월

		UPDATE	A
		--SET		A.직급 = case when A.지급년월 >= E.직책위임월 then E.직책 else A.직급 end
		SET		A.직급 = E.직책
		FROM	#TMP_사원근로자급여_기초 AS A
		LEFT OUTER JOIN
				사원점포변경이력_시점별V AS E
		ON		A.사원코드 = E.사원코드
		AND		A.지급년월 BETWEEN E.시작년월 AND E.종료년월


		-- exec P_EmployeeSalaryPgm_내근급여_조회 'S','0000000001','201907', '',''
		-- exec P_EmployeeSalaryPgm_내근급여_조회 'S','0000000001','201907', '1',''
		-- exec P_EmployeeSalaryPgm_내근급여_조회 'S','0000000001','201907', '2',''

		IF @회차 = ''
		BEGIN
			SELECT	지급년월
					, 사원코드
					, 사원명
					, 직급
					, 입사일
					, 퇴사일
					, 부서
					, 계좌번호
					, 은행코드
					, 은행명
					, 예금주
					, SUM(기본급)				AS	기본급
					, SUM(법정수당)				AS	법정수당
					, SUM(중식대)				AS	중식대
					, SUM(교통비)				AS	교통비
					, SUM(교통비_과)			AS	교통비_과
					, SUM(연차휴가미사용수당)	AS	연차휴가미사용수당
					, SUM(성과급)				AS	성과급
					, SUM(유류대_비)			AS	유류대_비
					, SUM(통신비)				AS	통신비
					, SUM(소급액)				AS	소급액
					, SUM(기타지급1)			AS	기타지급1
					, SUM(기타지급2)			AS	기타지급2
					, SUM(기타지급3)			AS	기타지급3
					, SUM(기타지급4)			AS	기타지급4
					, SUM(기본지급합계)			AS  기본지급합계
					, SUM(국민연금)				AS	국민연금
					, SUM(건강보험)				AS	건강보험
					, SUM(고용보험)				AS	고용보험
					, SUM(장기요양보험료)		AS	장기요양보험료
					, SUM(소득세)				AS	소득세
					, SUM(지방소득세)			AS	지방소득세
					, SUM(건강보험료정산)		AS	건강보험료정산
					, SUM(연말정산소득세)		AS	연말정산소득세
					, SUM(연말정산주민세)		AS	연말정산주민세
					, SUM(연금보험료정산)		AS	연금보험료정산
					, SUM(장기요양보험정산)		AS	장기요양보험정산
					, SUM(공제합계)				AS	공제합계
					, SUM(건강환급금이자)		AS	건강환급금이자
					, SUM(기타공제1)			AS	기타공제1
					, SUM(기타공제2)			AS	기타공제2
					, SUM(기타공제3)			AS	기타공제3
					, SUM(기타공제4)			AS	기타공제4
					, SUM(차인지급액)			AS	차인지급액
					, 비고
			FROM	#TMP_사원근로자급여_기초 
			GROUP BY 지급년월
					, 사원코드
					, 사원명
					, 직급
					, 입사일
					, 퇴사일
					, 부서
					, 계좌번호
					, 은행코드
					, 은행명
					, 예금주
					, 비고

		END ELSE
		BEGIN
			SELECT * FROM #TMP_사원근로자급여_기초 ORDER BY 사원코드
		END
	END

	IF @조회구분 = 'RE'
	BEGIN
		SELECT	LEFT(A.지급년월,4) + '년 ' + RIGHT(A.지급년월,2) + '월 급여명세서' AS 제목
                , @법인명 AS 법인명
				, A.*
				, B.사원명
				, B.입사일자
				, B.퇴직일자
				, B.위촉일자
				, B.해촉일자
				, B.본부명
				, B.지점명
		INTO	#TMP_사원근로자급여
		FROM	사원_근로자급여 AS A
		INNER JOIN
				사원마스터V AS B
		ON		A.사원코드 = B.사원코드
		WHERE	A.지급년월 = @지급년월
		AND		A.사원코드 = @사원코드
	
		SELECT  A.사원코드
				, A.사원명
				, ISNULL(A.비고,'')			AS 비고
				, ISNULL(A.입사일자,'')		AS 입사일
				, ISNULL(A.퇴직일자,'')		AS 퇴사일
				, ISNULL(A.지점명,A.본부명)	AS 부서
				, SUM(A.기본급)				AS 기본급
				, SUM(A.법정수당)			AS 법정수당
				, SUM(A.중식대)				AS 중식대
				, SUM(A.교통비)				AS 교통비
				, SUM(A.교통비_과)			AS 교통비_과
				, SUM(A.연차휴가미사용수당)	AS 연차휴가미사용수당
				, SUM(A.성과급)				AS 성과급
				, SUM(A.유류대_비)			AS 유류대_비
				, SUM(A.통신비)				AS 통신비
				, SUM(A.소급액)				AS 소급액
				, SUM(A.기타지급1)			AS 기타지급1
				, SUM(A.기타지급2)			AS 기타지급2
				, SUM(A.기타지급3)			AS 기타지급3
				, SUM(A.기타지급4)			AS 기타지급4
				, SUM(A.기본지급합계)		AS 기본지급합계
				, SUM(A.국민연금)			AS 국민연금
				, SUM(A.건강보험)			AS 건강보험
				, SUM(A.고용보험)			AS 고용보험
				, SUM(A.장기요양보험료)		AS 장기요양보험료
				, SUM(A.소득세)				AS 소득세
				, SUM(A.지방소득세)			AS 지방소득세
				, SUM(A.건강보험료정산)		AS 건강보험료정산
				, SUM(A.연말정산소득세)		AS 연말정산소득세
				, SUM(A.연말정산주민세)		AS 연말정산주민세
				, SUM(A.연금보험료정산)		AS 연금보험료정산
				, SUM(A.장기요양보험정산)	AS 장기요양보험정산
				, SUM(A.공제합계)			AS 공제합계
				, SUM(A.건강환급금이자)		AS 건강환급금이자
				, SUM(A.기타공제1)			AS 기타공제1
				, SUM(A.기타공제2)			AS 기타공제2
				, SUM(A.기타공제3)			AS 기타공제3
				, SUM(A.기타공제4)			AS 기타공제4
				, SUM(A.차인지급액)			AS 차인지급액
		FROM	#TMP_사원근로자급여 AS A
		GROUP BY A.지급년월, A.사원코드, A.사원명, A.입사일자, A.퇴직일자, A.본부명, A.지점명, A.비고
	
	END

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END


