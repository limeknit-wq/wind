-- =============================================
-- Author:      김정기
-- Create date: 2020.03.25
-- Description: 내근사원 관리 - 휴가조회

-- exec P_MyVacationApply_휴가신청_조회 'S1','2019','000001'
-- exec P_MyVacationApply_휴가신청_조회 'S1','2019','000456'

-- =============================================
CREATE PROCEDURE [dbo].[P_MyVacationApply_휴가신청_조회]
	@구분		VARCHAR(2)	= ''
	,@조회년월	VARCHAR(4)	= ''
	,@사원코드	VARCHAR(10)	= ''
AS
BEGIN
    SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	
	IF @구분 = 'S1'
	BEGIN

		SELECT	사원코드
				,CONVERT(NUMERIC(4, 1),0) AS 사용연차	
				,CONVERT(NUMERIC(4, 1),0) AS 사용복리
				,CONVERT(NUMERIC(4, 1),0) AS 사용연차2
				,CONVERT(NUMERIC(4, 1),0) AS 사용복리2
		INTO	#TMP_사용연차복리
		FROM	사원_휴가이력
		WHERE	대상년도 = @조회년월
		AND		사원코드 = @사원코드

		
		-- 2019/12/31까지만 데이터 필요함
		-- 사원_휴가이력 테이블에 사용연차, 사용복리는 2019 사용데이터를받아 강제로 업데이트해놓음
		UPDATE	A
		SET		A.사용연차 = ISNULL(X.사용연차,0)
		FROM	#TMP_사용연차복리 AS A 
		LEFT OUTER JOIN (SELECT A.사원코드
								, SUM(ISNULL(A.사용연차,0)) AS 사용연차
						  FROM	사원_휴가이력 AS A 
						  WHERE	A.대상년도 = @조회년월
						  GROUP BY A.사원코드) AS X
						  ON A.사원코드 = X.사원코드
		
		-- 2019/12/31까지만 데이터 필요함
		UPDATE	A
		SET		A.사용복리 = ISNULL(X.사용복리,0)
		FROM	#TMP_사용연차복리 AS A 
		LEFT OUTER JOIN (SELECT A.사원코드
								, SUM(ISNULL(A.사용복리,0)) AS 사용복리
						  FROM	사원_휴가이력 AS A 
						  WHERE	A.대상년도 = @조회년월
						  GROUP BY A.사원코드) AS X
						  ON A.사원코드 = X.사원코드


		UPDATE	A
		SET		A.사용연차2 = ISNULL(X.사용연차,0)
		FROM	#TMP_사용연차복리 AS A 
		LEFT OUTER JOIN (SELECT A.사원코드
								, SUM(ISNULL(A.휴가기간,0)) AS 사용연차
						  FROM	사원_휴가신청 AS A
						  WHERE	LEFT(휴가시작일자,4) = @조회년월
						  AND	A.휴가구분 IN ('A','C')
						  AND	A.승인상태 = '02' --승인
						  GROUP BY A.사원코드) AS X
						  ON @사원코드 = X.사원코드

		UPDATE	A
		SET		A.사용복리2 = ISNULL(X.사용복리,0)
		FROM	#TMP_사용연차복리 AS A 
		LEFT OUTER JOIN (SELECT A.사원코드
								, SUM(ISNULL(A.휴가기간,0)) AS 사용복리
						  FROM	사원_휴가신청 AS A
						  WHERE	LEFT(휴가시작일자,4) = @조회년월
						  AND	A.휴가구분 = 'B'
						  AND	A.승인상태 = '02' --승인
						  GROUP BY A.사원코드) AS X
						  ON @사원코드 = X.사원코드

		SELECT	A.연차
				,B.사용연차+B.사용연차2 AS 사용연차
				,A.연차 - (B.사용연차+B.사용연차2) AS 남은연차
				,A.복리
				,B.사용복리+B.사용복리2 AS 사용복리
				,A.복리 - (B.사용복리+B.사용복리2) AS 남은복리
		FROM	사원_휴가이력 AS A 
		INNER JOIN
			#TMP_사용연차복리 AS B
		ON		A.사원코드 = B.사원코드
		WHERE	A.대상년도 = @조회년월
		


		-- SELECT	사원코드
		-- 		, SUM(휴가기간) AS 사용연차
		-- INTO	#TMP_사용연차
		-- FROM	사원_휴가신청 (NOLOCK)
		-- WHERE	LEFT(휴가시작일자,4) = @조회년월
		-- AND		휴가구분 = 'A'
		-- AND		승인상태 = '02' --승인
		-- GROUP BY 사원코드
		-- 
		-- SELECT	사원코드
		-- 		, SUM(휴가기간) AS 사용복리
		-- INTO	#TMP_사용복리
		-- FROM	사원_휴가신청 (NOLOCK)
		-- WHERE	LEFT(휴가시작일자,4) = @조회년월
		-- AND		휴가구분 IN ('B','C')
		-- AND		승인상태 = '02' --승인
		-- GROUP BY 사원코드

		--	SELECT	A.사원코드
		--			, ISNULL(SD.연차, 0)								AS 연차
		--			, ISNULL(SD.복리, 0)								AS 복리
		--			, DATEDIFF(YEAR, A.입사일자, @조회년월) + 1			AS 입사년차
		--			, CASE WHEN SD.내근여부	= 'T' THEN '1' ELSE '0' END	AS 내근여부
		--			, A.위촉차월수
		--	INTO	#tmp_사원리스트
		--	FROM	사원마스터v AS A (NOLOCK)
		--	LEFT OUTER JOIN 
		--			사원_상세1 AS SD (NOLOCK)
		--	ON A.사원코드 = SD.사원코드
		--	WHERE	A.사원코드 = @사원코드
		--	
		--	SELECT	TOP 1
		--			ISNULL(C.연차,0) AS 연차
		--			, ISNULL(D.사용연차, 0) AS 사용연차
		--			, (ISNULL(C.연차,0) - ISNULL(D.사용연차, 0)) AS 남은연차
		--			, ISNULL(C.복리,0) AS 복리
		--			, ISNULL(E.사용복리, 0) AS 사용복리
		--			, (ISNULL(C.복리,0) - ISNULL(E.사용복리, 0)) AS 남은복리
		--	FROM	#tmp_사원리스트 AS A (NOLOCK)
		--	INNER JOIN
		--			사원_상세1 AS C (NOLOCK)
		--	ON		A.사원코드 = C.사원코드
		--	LEFT OUTER JOIN
		--			#TMP_사용연차 AS D (NOLOCK)
		--	ON		A.사원코드 = D.사원코드
		--	LEFT OUTER JOIN
		--			#TMP_사용복리 AS E (NOLOCK)
		--	ON		A.사원코드 = E.사원코드
		--	WHERE	A.사원코드 = @사원코드
	
	END

	IF @구분 = 'S2'
	BEGIN
		SELECT	A.휴가일련번호
				, A.신청일자
				--, B.본부명
				--, B.지점명
				--, B.팀명
				--, B.직책 AS 직급명
				--, B.재직구분명 AS 재직구분
				, A.사원코드
				--, B.사원명
				, A.휴가구분
				, A.휴가시작일자
				, A.휴가종료일자
				, A.휴가기간
				, A.승인상태
				, A.승인일자
				, A.승인자
				, C.사원명 AS 승인자명
				, A.비고
		FROM	사원_휴가신청 AS A
		INNER JOIN 
				사원마스터v AS B
		ON		A.사원코드 = B.사원코드
		LEFT OUTER JOIN 
				사원마스터v AS C
		ON		A.승인자 = C.사원코드 
		WHERE	LEFT(A.휴가시작일자,4) = @조회년월
		AND		A.사원코드 = @사원코드
	END

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
