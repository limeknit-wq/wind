-- =============================================
-- Author:      김정기
-- Create date: 2019.03.28
-- Description: 내근사원 관리 - 휴가조회

-- exec P_MyVacationMag_휴가신청_조회 N'0000000001',N'2020',N'002390',N'',N''
-- exec P_MyVacationMag_휴가신청_조회 N'0000000001',N'2020',N'',N'박혜련',N''
-- =============================================
CREATE PROCEDURE [dbo].[P_MyVacationMag_휴가신청_조회]
	@점포코드		VARCHAR(10)	= ''
	, @조회년월		VARCHAR(4)	= ''
	, @사원코드		VARCHAR(10)	= ''
	, @사원명		VARCHAR(50)	= ''
	, @승인상태		VARCHAR(2)	= ''
AS
BEGIN
    SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	SELECT	A.휴가일련번호
			, A.신청일자
			, B.사업단명
			, B.본부명
			, B.지점명
			, B.센터명
			, B.팀명
			, B.직책
			, B.재직구분명
			, A.사원코드
			, B.사원명
			, A.휴가구분
			, A.휴가시작일자
			, A.휴가종료일자
			, A.휴가기간
			, A.승인상태
			, A.승인일자
			, A.승인자
			, D.사원명 AS 승인자명
			, ISNULL(E.연차,0) AS 연차
			, CONVERT(NUMERIC(4, 1),0) AS 사용연차
			, CONVERT(NUMERIC(4, 1),0) AS 사용연차2
			, CONVERT(NUMERIC(4, 1),0) AS 남은연차
			, ISNULL(E.복리,0) AS 복리
			, CONVERT(NUMERIC(4, 1),0) AS 사용복리
			, CONVERT(NUMERIC(4, 1),0) AS 사용복리2
			, CONVERT(NUMERIC(4, 1),0) AS 남은복리
			, A.비고
			, B.입사일자
	INTO	#TMP_사용연차복리
	FROM	사원_휴가신청 AS A
	INNER JOIN 
			사원마스터v AS B
	ON		A.사원코드 = B.사원코드 
	INNER JOIN 
			F_ORG_TopDown(@점포코드) AS DT
	ON		B.직상점포코드 = DT.점포코드
	LEFT OUTER JOIN
			사원_상세1 AS C
	ON		A.사원코드 = C.사원코드
	LEFT OUTER JOIN
			사원_휴가이력 AS E
	ON		E.대상년도 = @조회년월
	AND		A.사원코드 = E.사원코드
	LEFT OUTER JOIN 
			사원마스터v AS D
	ON		A.승인자 = D.사원코드 
	AND		C.내근여부 = 'T'
	WHERE	LEFT(A.휴가시작일자,4) = @조회년월
	AND		ISNULL(A.사원코드,'') LIKE @사원코드 + '%'
	AND		ISNULL(B.사원명,'')	  LIKE @사원명 + '%'

	-- 2019/12/31까지만 데이터 필요함
	-- 사원_휴가이력 테이블에 사용연차, 사용복리는 2019 사용데이터를받아 강제로 업데이트해놓음
	UPDATE	A
	SET		A.사용연차 = ISNULL(X.사용연차,0)
	FROM	#TMP_사용연차복리 AS A 
	LEFT OUTER JOIN (SELECT A.사원코드,B.사원명
							, SUM(ISNULL(A.사용연차,0)) AS 사용연차
					  FROM	사원_휴가이력 AS A
					  LEFT OUTER JOIN
							사원마스터 AS B
					  ON	A.사원코드 = B.사원코드
					  WHERE	A.대상년도 = @조회년월
					  GROUP BY A.사원코드,B.사원명) AS X
					  ON A.사원코드 = X.사원코드

					  

	-- 2019/12/31까지만 데이터 필요함
	UPDATE	A
	SET		A.사용복리 = ISNULL(X.사용복리,0)
	FROM	#TMP_사용연차복리 AS A 
	LEFT OUTER JOIN (SELECT A.사원코드,B.사원명
							, SUM(ISNULL(A.사용복리,0)) AS 사용복리
					  FROM	사원_휴가이력 AS A
					  LEFT OUTER JOIN
							사원마스터 AS B
					  ON	A.사원코드 = B.사원코드
					  WHERE	A.대상년도 = @조회년월
					  GROUP BY A.사원코드,B.사원명) AS X
					  ON A.사원코드 = X.사원코드

	

	UPDATE	A
	SET		A.사용연차2 = ISNULL(X.사용연차,0)
	FROM	#TMP_사용연차복리 AS A 
	LEFT OUTER JOIN (SELECT A.사원코드,B.사원명
							, SUM(ISNULL(A.휴가기간,0)) AS 사용연차
					  FROM	사원_휴가신청 AS A
					  LEFT OUTER JOIN
							사원마스터 AS B
					  ON	A.사원코드 = B.사원코드
					  WHERE	LEFT(휴가시작일자,4) = @조회년월
					  AND	A.휴가구분 IN ('A','C')
					  AND	A.승인상태 = '02' --승인
					  GROUP BY A.사원코드,B.사원명) AS X
					  ON	A.사원코드 = X.사원코드

	UPDATE	A
	SET		A.사용복리2 = ISNULL(X.사용복리,0)
	FROM	#TMP_사용연차복리 AS A 
	LEFT OUTER JOIN (SELECT A.사원코드,B.사원명
							, SUM(ISNULL(A.휴가기간,0)) AS 사용복리
					  FROM	사원_휴가신청 AS A
					  LEFT OUTER JOIN
							사원마스터 AS B
					  ON	A.사원코드 = B.사원코드
					  WHERE	LEFT(휴가시작일자,4) = @조회년월
					  AND	A.휴가구분 ='B'
					  AND	A.승인상태 = '02' --승인
					  GROUP BY A.사원코드,B.사원명) AS X
					  ON	A.사원코드 = X.사원코드



	SELECT	A.휴가일련번호
			, A.신청일자
			, A.사업단명
			, A.본부명
			, A.지점명
			, A.센터명
			, A.팀명
			, 직책 AS 직급명
			, 재직구분명 AS 재직구분
			, A.사원코드
			, A.사원명
			, A.휴가구분
			, A.휴가시작일자
			, A.휴가종료일자
			, A.휴가기간
			, A.승인상태
			, A.승인일자
			, A.승인자
			, A.승인자명
			, ISNULL(A.연차,0) AS 연차
			, ISNULL(A.사용연차+A.사용연차2, 0) AS 사용연차
			, (ISNULL(A.연차,0) - ISNULL(A.사용연차+A.사용연차2, 0)) AS 남은연차
			, ISNULL(A.복리,0) AS 복리
			, ISNULL(A.사용복리+A.사용복리2, 0) AS 사용복리
			, (ISNULL(A.복리,0) - ISNULL(A.사용복리+A.사용복리2, 0)) AS 남은복리
			, A.비고
			, A.입사일자
	FROM	#TMP_사용연차복리 AS A
	WHERE	LEFT(A.휴가시작일자,4) = @조회년월
	AND		ISNULL(A.사원코드,'') LIKE @사원코드 + '%'
	AND		ISNULL(A.사원명,'')	  LIKE @사원명 + '%'
	AND		A.승인상태 LIKE @승인상태 + '%'
	ORDER BY 휴가종료일자 DESC

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
