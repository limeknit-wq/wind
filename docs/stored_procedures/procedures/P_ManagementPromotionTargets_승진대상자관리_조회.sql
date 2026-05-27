-- =============================================
-- Author:		김정기
-- Create date: 2019.03.05
-- Description:	승진대상자관리 조회

-- exec P_ManagementPromotionTargets_승진대상자관리_조회 '입사기간','201606','201906','','','','',''
-- =============================================
CREATE PROCEDURE [dbo].[P_ManagementPromotionTargets_승진대상자관리_조회] 
	@기간구분			VARCHAR(20)	= ''
	, @시작일자			VARCHAR(8)	= ''
	, @종료일자			VARCHAR(8)	= ''
	, @직군				VARCHAR(2)	= ''
	, @재직구분			VARCHAR(2)	= ''
	, @승진구분			VARCHAR(3)	= ''
	, @사원코드			VARCHAR(10)	= ''
	, @형태				VARCHAR(2)	= ''

AS
BEGIN
	
	SET NOCOUNT ON;

	--1.데이터 추출
	SELECT	B.본부명, B.지점명, B.팀명, A.사원코드, B.사원명
			,B.연차, B.입사일자, B.재직구분명, D.형태, D.직군코드, B.직책코드, C.사용인코드, B.주민번호, '' AS 정규직전환일
			,MAX(A.차기승진예상년월) AS 승진예정일
			,MAX(A.승진일자) AS 최초승진일자
			,CONVERT(VARCHAR(10), '')	AS 최초직책코드
			,CONVERT(VARCHAR(10), '')	AS 최초승진구분

			,CONVERT(VARCHAR(10), '')	AS 승진일자1
			,CONVERT(VARCHAR(10), '')	AS 승진일자2
			,CONVERT(VARCHAR(10), '')	AS 승진일자3
			,CONVERT(VARCHAR(10), '')	AS 승진일자4
			,CONVERT(VARCHAR(10), '')	AS 승진일자5

			,CONVERT(VARCHAR(10), '')	AS 승진구분1
			,CONVERT(VARCHAR(10), '')	AS 승진구분2
			,CONVERT(VARCHAR(10), '')	AS 승진구분3
			,CONVERT(VARCHAR(10), '')	AS 승진구분4
			,CONVERT(VARCHAR(10), '')	AS 승진구분5

			,CONVERT(VARCHAR(10), '')	AS 직책코드1
			,CONVERT(VARCHAR(10), '')	AS 직책코드2
			,CONVERT(VARCHAR(10), '')	AS 직책코드3
			,CONVERT(VARCHAR(10), '')	AS 직책코드4
			,CONVERT(VARCHAR(10), '')	AS 직책코드5
	INTO	#사원_내근_승진대상자관리
	FROM	사원_내근_승진대상자관리 AS A
	INNER JOIN
			사원마스터V AS B
	ON		A.사원코드 = B.사원코드
	LEFT OUTER JOIN 
			사원_사용인코드 AS C (NOLOCK)
	ON		A.사원코드 = C.사원코드
	AND		C.보험사코드 = 'ISR112'
	AND		CONVERT(VARCHAR(8), GETDATE(),112) BETWEEN C.위촉일자 AND C.해촉일자
	LEFT OUTER JOIN 
			사원_내근상세정보V AS D
	ON		A.사원코드 = D.사원코드
	WHERE	(CASE WHEN @기간구분 = '입사기간' THEN LEFT(B.입사일자,6) ELSE LEFT(A.차기승진예상년월,6) END) BETWEEN @시작일자 AND @종료일자
	AND		ISNULL(A.사원코드,'') LIKE @사원코드 + '%'
	--AND		A.승진구분 LIKE @승진구분 + '%'
	AND		ISNULL(D.직군코드,'') LIKE @직군 + '%'
	AND		ISNULL(B.재직구분,'') LIKE @재직구분 + '%'
	AND		ISNULL(D.형태,'')	   LIKE @형태 + '%'
	GROUP BY B.본부명, B.지점명, B.팀명, A.사원코드, B.사원명
			,B.연차, B.입사일자, B.재직구분명, D.형태, D.직군코드, B.직책코드, C.사용인코드, B.주민번호



	--2. 임시데이터추출
	SELECT  사원코드, 승진구분, 직책코드, 승진일자, 차기승진예상년월
			,MIN(직책코드) AS 최초직책코드
			,MIN(승진구분) AS 최초승진구분
			,ROW_NUMBER() OVER(PARTITION BY 사원코드 ORDER BY 승진일자) AS ROWNUM
	INTO	#사원_내근_승진대상자관리_임시
	FROM	사원_내근_승진대상자관리
	GROUP BY 사원코드, 승진구분, 직책코드, 승진일자 , 차기승진예상년월 

	--3. 1번과 2.번을 조인하여 현재년도 기준으로 -1년, 현재년도, +1년 추출
	UPDATE	A
	SET		최초직책코드  = (select 최초직책코드 FROM #사원_내근_승진대상자관리_임시 WHERE 사원코드 = A.사원코드 AND ROWNUM = 1)
			,최초승진구분 = (select 최초승진구분 FROM #사원_내근_승진대상자관리_임시 WHERE 사원코드 = A.사원코드 AND ROWNUM = 1)
	
			,승진일자1 = (SELECT 승진일자 FROM #사원_내근_승진대상자관리_임시 WHERE 사원코드 = A.사원코드 AND ROWNUM = 1)
			,승진일자2 = (SELECT 승진일자 FROM #사원_내근_승진대상자관리_임시 WHERE 사원코드 = A.사원코드 AND ROWNUM = 2)
			,승진일자3 = (SELECT 승진일자 FROM #사원_내근_승진대상자관리_임시 WHERE 사원코드 = A.사원코드 AND ROWNUM = 3)
			,승진일자4 = (SELECT 승진일자 FROM #사원_내근_승진대상자관리_임시 WHERE 사원코드 = A.사원코드 AND ROWNUM = 4)
			,승진일자5 = (SELECT 승진일자 FROM #사원_내근_승진대상자관리_임시 WHERE 사원코드 = A.사원코드 AND ROWNUM = 5)

			,승진구분1 = (SELECT 승진구분 FROM #사원_내근_승진대상자관리_임시 WHERE 사원코드 = A.사원코드 AND ROWNUM = 1)
			,승진구분2 = (SELECT 승진구분 FROM #사원_내근_승진대상자관리_임시 WHERE 사원코드 = A.사원코드 AND ROWNUM = 2)
			,승진구분3 = (SELECT 승진구분 FROM #사원_내근_승진대상자관리_임시 WHERE 사원코드 = A.사원코드 AND ROWNUM = 3)
			,승진구분4 = (SELECT 승진구분 FROM #사원_내근_승진대상자관리_임시 WHERE 사원코드 = A.사원코드 AND ROWNUM = 4)
			,승진구분5 = (SELECT 승진구분 FROM #사원_내근_승진대상자관리_임시 WHERE 사원코드 = A.사원코드 AND ROWNUM = 5)

			,직책코드1 = (SELECT 직책코드 FROM #사원_내근_승진대상자관리_임시 WHERE 사원코드 = A.사원코드 AND ROWNUM = 1)
			,직책코드2 = (SELECT 직책코드 FROM #사원_내근_승진대상자관리_임시 WHERE 사원코드 = A.사원코드 AND ROWNUM = 2)
			,직책코드3 = (SELECT 직책코드 FROM #사원_내근_승진대상자관리_임시 WHERE 사원코드 = A.사원코드 AND ROWNUM = 3)
			,직책코드4 = (SELECT 직책코드 FROM #사원_내근_승진대상자관리_임시 WHERE 사원코드 = A.사원코드 AND ROWNUM = 4)
			,직책코드5 = (SELECT 직책코드 FROM #사원_내근_승진대상자관리_임시 WHERE 사원코드 = A.사원코드 AND ROWNUM = 5)
	FROM	#사원_내근_승진대상자관리 AS A
	
	--4. 결과생성
	SELECT  *
	FROM  #사원_내근_승진대상자관리
	ORDER BY 입사일자
	
	--5. 임시테이블 초기화
	DROP TABLE #사원_내근_승진대상자관리_임시;
	DROP TABLE #사원_내근_승진대상자관리;		

	----1. 기간구분으로 데이터 추출
	--SELECT	ROW_NUMBER() OVER(PARTITION BY A.사원코드 ORDER BY A.사원코드,A.승진일자 desc) AS NUM
	--		, A.사원코드
	--		, A.직책코드 AS 직책코드
	--		, A.승진구분
	--		, A.승진일자
	--		, A.차기승진예상년월
	--INTO	#TMP임시승진대상자추출
	--FROM	사원_내근_승진대상자관리 AS A
	--INNER JOIN
	--		사원마스터V AS B (NOLOCK) 
	--ON		A.사원코드 = B.사원코드
	--INNER JOIN
	--		사원_내근상세정보v AS C (NOLOCK) 
	--ON		A.사원코드 = C.사원코드
	--WHERE	(CASE WHEN @기간구분 = '입사기간' THEN LEFT(B.입사일자,6) ELSE LEFT(A.차기승진예상년월,6) END) BETWEEN @시작일자 AND @종료일자
	--AND		C.직군코드 LIKE @직군 + '%'
	--AND		C.재직상태 LIKE @재직상태 + '%'
	----AND		승진구분 LIKE @승진구분 + '%'
	--AND		A.사원코드 LIKE @사원코드+ '%'
	--
	----2. 가로로 데이터를 조회하기위해 가공
	--SELECT	사원코드
	--		,MAX(차기승진예상년월) AS 승진예정일
	--		,MIN(승진일자) AS 최초승진일자
	--		,MIN(직책코드) AS 최초직책코드
	--		,MIN(승진구분) AS 최초승진구분
	--		--승진일자
	--		,MAX(CASE WHEN NUM = 1 THEN 승진일자 ELSE '' END) AS 승진일자1
	--		,MAX(CASE WHEN NUM = 2 THEN 승진일자 ELSE '' END) AS 승진일자2
	--		,MAX(CASE WHEN NUM = 3 THEN 승진일자 ELSE '' END) AS 승진일자3
	--		,MAX(CASE WHEN NUM = 4 THEN 승진일자 ELSE '' END) AS 승진일자4
	--		,MAX(CASE WHEN NUM = 5 THEN 승진일자 ELSE '' END) AS 승진일자5
	--		--승진구분
	--		,MAX(CASE WHEN NUM = 1 THEN 승진구분 ELSE '' END) AS 승진구분1
	--		,MAX(CASE WHEN NUM = 2 THEN 승진구분 ELSE '' END) AS 승진구분2
	--		,MAX(CASE WHEN NUM = 3 THEN 승진구분 ELSE '' END) AS 승진구분3
	--		,MAX(CASE WHEN NUM = 4 THEN 승진구분 ELSE '' END) AS 승진구분4
	--		,MAX(CASE WHEN NUM = 5 THEN 승진구분 ELSE '' END) AS 승진구분5
	--		--직책
	--		,MAX(CASE WHEN NUM = 1 THEN 직책코드 ELSE '' END) AS 직책코드1
	--		,MAX(CASE WHEN NUM = 2 THEN 직책코드 ELSE '' END) AS 직책코드2
	--		,MAX(CASE WHEN NUM = 3 THEN 직책코드 ELSE '' END) AS 직책코드3
	--		,MAX(CASE WHEN NUM = 4 THEN 직책코드 ELSE '' END) AS 직책코드4
	--		,MAX(CASE WHEN NUM = 5 THEN 직책코드 ELSE '' END) AS 직책코드5
	--INTO	#승진결과
	--FROM	#TMP임시승진대상자추출
	--GROUP BY 사원코드
	--
	--SELECT	B.사원명
	--		, B.본부명
	--		, B.지점명
	--		, B.입사일자
	--		, B.연차
	--		, B.직군코드
	--		, B.직책코드 AS 직책코드
	--		, (SELECT 재직상태 FROM 사원_내근상세정보V WHERE 사원코드 = A.사원코드) AS 내근재직상태
	--		, A.*
	--FROM	#승진결과 AS A
	--INNER JOIN
	--		사원마스터V AS B
	--ON		A.사원코드 = B.사원코드

END
