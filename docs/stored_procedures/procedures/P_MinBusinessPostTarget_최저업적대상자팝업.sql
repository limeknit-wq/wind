-- =============================================
-- Author:		김정기
-- Create date: 2019.05.07
-- Description:	최접업적대상자 팝업

-- exec P_MinBusinessPostTarget_최저업적대상자팝업 '201903','001138'

-- exec P_MinBusinessPostTarget_최저업적대상자팝업 '201903','000205'
-- =============================================
CREATE PROCEDURE [dbo].[P_MinBusinessPostTarget_최저업적대상자팝업] 
	@기준년월	VARCHAR(6) = ''
	,@사원코드	VARCHAR(10) = '' 
AS
BEGIN

	SET NOCOUNT ON;
	
	DECLARE
		@ONE_YEAR		VARCHAR(6) = ''
		,@TWO_YEAR		VARCHAR(6) = ''
		,@THREE_YEAR	VARCHAR(6) = ''
		,@FOUR_YEAR		VARCHAR(6) = ''
		,@FIVE_YEAR		VARCHAR(6) = ''
		,@SIX_YEAR		VARCHAR(6) = ''

	SELECT @ONE_YEAR	= CONVERT(VARCHAR(6), DATEADD(MONTH,-6,@기준년월+'01'),112)
	SELECT @TWO_YEAR	= CONVERT(VARCHAR(6), DATEADD(MONTH,-5,@기준년월+'01'),112)
	SELECT @THREE_YEAR	= CONVERT(VARCHAR(6), DATEADD(MONTH,-4,@기준년월+'01'),112)
	SELECT @FOUR_YEAR	= CONVERT(VARCHAR(6), DATEADD(MONTH,-3,@기준년월+'01'),112)
	SELECT @FIVE_YEAR	= CONVERT(VARCHAR(6), DATEADD(MONTH,-2,@기준년월+'01'),112)
	SELECT @SIX_YEAR	= CONVERT(VARCHAR(6), DATEADD(MONTH,-1,@기준년월+'01'),112)

	--리스트 TMP생성
	-- DROP TABLE #TMP_상세
	CREATE TABLE #TMP_상세(
		사원코드			VARCHAR(10)
		,년월1				VARCHAR(6)
		,년월1_건수			NUMERIC(18,1) DEFAULT 0
		,년월2				VARCHAR(6)
		,년월2_건수			NUMERIC(18,1) DEFAULT 0
		,년월3				VARCHAR(6)
		,년월3_건수			NUMERIC(18,1) DEFAULT 0
		,년월4				VARCHAR(6)
		,년월4_건수			NUMERIC(18,1) DEFAULT 0
		,년월5				VARCHAR(6)
		,년월5_건수			NUMERIC(18,1) DEFAULT 0
		,년월6				VARCHAR(6)
		,년월6_건수			NUMERIC(18,1) DEFAULT 0
		,유예횟수			INT DEFAULT 0
	)

	--사원정보 추출
	SELECT  사원코드
			, 입사일자
			, 위촉일자
	        , DBO.UFN_GET_위촉차월수(A.사원코드, @기준년월+'01') AS 시점_위촉차월
			, CONVERT(NUMERIC(5,1),0) AS 공유계약건수
			, CONVERT(INT,0) AS 유예횟수
 	INTO	#TMP_최저_대상자  -- DROP TABLE #TMP_최저_대상자
 	FROM	사원마스터V AS A 
	WHERE	사원코드 = @사원코드 
	/*and 재직구분 = '001'      -- 위촉자만.
	AND		내근여부 NOT IN ('T') -- 내근제외
	and     직책 = 'FP'           -- 설계사만.(직급=>FP)
	*/

	--유예횟수 카운트
	UPDATE A
	SET 유예횟수 = B.유예횟수
	FROM #TMP_최저_대상자 A
	INNER JOIN (  
					SELECT 사원코드, COUNT(*) 유예횟수 FROM 사원_최저업적대상
					WHERE 기준년월 < @기준년월
					AND 해촉유예 = 'Y'
					GROUP BY 사원코드 
			   ) B ON A.사원코드 = B.사원코드

	--여기서부터 기준년월 -6개월 데이터 생성
	-------------------------------------------------------------------- 1.... 공유제외 계약...(잠시빼놈)
	-- 월납환산 25000 원 미만건 제외.(비월납포함)
	-- 일시납 2,500,000 미만건 제외
	-- 본인계약 제외 (계약자 및 피보험자가 본인인경우 제외)
	-- 생보만 대상.
	INSERT INTO #TMP_상세(사원코드, 년월1, 년월1_건수, 유예횟수)
	 
	SELECT	A.사원코드, @ONE_YEAR, B.공유건, A.유예횟수
	FROM	#TMP_최저_대상자 A
	LEFT OUTER JOIN ( 
				 SELECT	A.사원코드
							 , CONVERT(NUMERIC(13,1), SUM(C.공유율 / 100)) AS 공유건  
					FROM	 #TMP_최저_대상자 AS A 
					inner join 수수료공유자 C on A.사원코드 = C.사원코드 
					INNER JOIN 계약마스터 AS B
					ON	B.보험사코드 = C.보험사코드 and B.증권번호 = C.증권번호 
					AND		LEFT(B.계약일자,6) = @ONE_YEAR
					AND		B.계약상태 IN ('C01')  -- 정상 
					and     본인계약정보 = 0  -- 1: 본인계약임.
					and    B.보험사코드 like 'ISR1%'   
	           GROUP BY A.사원코드 
         ) B ON A.사원코드 = B.사원코드

	INSERT INTO #TMP_상세(사원코드, 년월2, 년월2_건수, 유예횟수)
	SELECT	A.사원코드, @TWO_YEAR, B.공유건, A.유예횟수
	FROM	#TMP_최저_대상자 A
	LEFT OUTER JOIN (
				 SELECT	A.사원코드
							 , CONVERT(NUMERIC(13,1), SUM(C.공유율 / 100)) AS 공유건  
					FROM	 #TMP_최저_대상자 AS A 
					inner join 수수료공유자 C on A.사원코드 = C.사원코드 
					INNER JOIN 계약마스터 AS B
					ON	B.보험사코드 = C.보험사코드 and B.증권번호 = C.증권번호 
					AND		LEFT(B.계약일자,6) = @TWO_YEAR
					AND		B.계약상태 IN ('C01')  -- 정상 
					and     본인계약정보 = 0  -- 1: 본인계약임.
					and    B.보험사코드 like 'ISR1%'   
	              GROUP BY A.사원코드 
               ) B ON A.사원코드 = B.사원코드

	INSERT INTO #TMP_상세(사원코드, 년월3, 년월3_건수, 유예횟수)
	SELECT	A.사원코드, @THREE_YEAR, B.공유건, A.유예횟수
	FROM	#TMP_최저_대상자 A
	LEFT OUTER JOIN (
				SELECT	A.사원코드
							 , CONVERT(NUMERIC(13,1), SUM(C.공유율 / 100)) AS 공유건  
					FROM	 #TMP_최저_대상자 AS A 
					inner join 수수료공유자 C on A.사원코드 = C.사원코드 
					INNER JOIN 계약마스터 AS B
					ON	B.보험사코드 = C.보험사코드 and B.증권번호 = C.증권번호 
					AND		LEFT(B.계약일자,6) = @THREE_YEAR
					AND		B.계약상태 IN ('C01')  -- 정상 
					and     본인계약정보 = 0  -- 1: 본인계약임.
					and    B.보험사코드 like 'ISR1%'   
	              GROUP BY A.사원코드 
               ) B ON A.사원코드 = B.사원코드

	INSERT INTO #TMP_상세(사원코드, 년월4, 년월4_건수, 유예횟수)
	SELECT	A.사원코드, @FOUR_YEAR, B.공유건, A.유예횟수
	FROM	#TMP_최저_대상자 A
	LEFT OUTER JOIN (
					SELECT	A.사원코드
							 , CONVERT(NUMERIC(13,1), SUM(C.공유율 / 100)) AS 공유건  
					FROM	 #TMP_최저_대상자 AS A 
					inner join 수수료공유자 C on A.사원코드 = C.사원코드 
					INNER JOIN 계약마스터 AS B
					ON	B.보험사코드 = C.보험사코드 and B.증권번호 = C.증권번호 
					AND		LEFT(B.계약일자,6) = @FOUR_YEAR
					AND		B.계약상태 IN ('C01')  -- 정상 
					and     본인계약정보 = 0  -- 1: 본인계약임.
					and    B.보험사코드 like 'ISR1%'   
	              GROUP BY A.사원코드 
               ) B ON A.사원코드 = B.사원코드

	INSERT INTO #TMP_상세(사원코드, 년월5, 년월5_건수, 유예횟수)
	SELECT	A.사원코드, @FIVE_YEAR, B.공유건, A.유예횟수
	FROM	#TMP_최저_대상자 A
	LEFT OUTER JOIN (
			SELECT	A.사원코드
							 , CONVERT(NUMERIC(13,1), SUM(C.공유율 / 100)) AS 공유건  
					FROM	 #TMP_최저_대상자 AS A 
					inner join 수수료공유자 C on A.사원코드 = C.사원코드 
					INNER JOIN 계약마스터 AS B
					ON	B.보험사코드 = C.보험사코드 and B.증권번호 = C.증권번호 
					AND		LEFT(B.계약일자,6) = @FIVE_YEAR
					AND		B.계약상태 IN ('C01')  -- 정상 
					and     본인계약정보 = 0  -- 1: 본인계약임.
					and    B.보험사코드 like 'ISR1%'   
	              GROUP BY A.사원코드 
               ) B ON A.사원코드 = B.사원코드

	INSERT INTO #TMP_상세(사원코드, 년월6, 년월6_건수, 유예횟수)
	SELECT	A.사원코드, @SIX_YEAR, B.공유건, A.유예횟수
	FROM	#TMP_최저_대상자 A
	LEFT OUTER JOIN (
				SELECT	A.사원코드
							 , CONVERT(NUMERIC(13,1), SUM(C.공유율 / 100)) AS 공유건  
					FROM	 #TMP_최저_대상자 AS A 
					inner join 수수료공유자 C on A.사원코드 = C.사원코드 
					INNER JOIN 계약마스터 AS B
					ON	B.보험사코드 = C.보험사코드 and B.증권번호 = C.증권번호 
					AND		LEFT(B.계약일자,6) = @SIX_YEAR
					AND		B.계약상태 IN ('C01')  -- 정상 
					and     본인계약정보 = 0  -- 1: 본인계약임.
					and    B.보험사코드 like 'ISR1%'   
	              GROUP BY A.사원코드 
               ) B ON A.사원코드 = B.사원코드

	
	SELECT	A.사원코드
			,B.사원명
			,B.본부명
			,B.지점명
			,A.유예횟수
			,MAX(@ONE_YEAR)              AS 년도1
			,SUM(년월1_건수)		 AS 년도1_건수
			,MAX(@TWO_YEAR)              AS 년도2
			,SUM(년월2_건수)		 AS 년도2_건수
			,MAX(@THREE_YEAR)              AS 년도3
			,SUM(년월3_건수)		 AS 년도3_건수
			,MAX(@FOUR_YEAR)              AS 년도4
			,SUM(년월4_건수)		 AS 년도4_건수
			,MAX(@FIVE_YEAR)              AS 년도5
			,SUM(년월5_건수)		 AS 년도5_건수
			,MAX(@SIX_YEAR)              AS 년도6
			,SUM(년월6_건수)		 AS 년도6_건수
	INTO #TMP_결과
	FROM #TMP_상세 AS A
	INNER JOIN
			사원마스터V AS B
	ON		A.사원코드 = B.사원코드
	GROUP BY A.사원코드,B.사원명,B.본부명,B.지점명,A.유예횟수

	SELECT * FROM #TMP_결과

END
