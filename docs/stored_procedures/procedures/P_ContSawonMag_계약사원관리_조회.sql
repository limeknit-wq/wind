-- =============================================
-- Author:		김정기
-- Create date: 2019.03.05
-- Description:	계약사원관리_조회


-- exec P_ContSawonMag_계약사원관리_조회 '계약기간','20180101','20190401','','',''
-- =============================================
CREATE PROCEDURE [dbo].[P_ContSawonMag_계약사원관리_조회]
	@기간구분			VARCHAR(20)	= ''
	, @시작일자			VARCHAR(6)	= ''
	, @종료일자			VARCHAR(6)	= ''
	, @직군				VARCHAR(2)	= ''
	, @재직구분			VARCHAR(2)	= ''
	, @사원코드			VARCHAR(10)	= ''
	, @형태				VARCHAR(2)	= ''
AS
BEGIN

	SET NOCOUNT ON;

	--1.데이터 추출
	SELECT	B.본부명, B.지점명, B.팀명, A.사원코드, B.사원명
			,B.연차, B.입사일자, B.재직구분명, D.형태, D.직군코드, B.직책코드, E.사용인코드, B.주민번호, D.정규직전환일
			,MAX(C.차기승진예상년월)	AS 승진예정일
			,CONVERT(VARCHAR(10), '')	AS 계약일자1
			,CONVERT(VARCHAR(10), '')	AS 계약일자2
			,CONVERT(VARCHAR(10), '')	AS 계약일자3
			,CONVERT(VARCHAR(10), '')	AS 계약시작일1
			,CONVERT(VARCHAR(10), '')	AS 계약시작일2
			,CONVERT(VARCHAR(10), '')	AS 계약시작일3
			,CONVERT(VARCHAR(10), '')	AS 계약종료일1
			,CONVERT(VARCHAR(10), '')	AS 계약종료일2
			,CONVERT(VARCHAR(10), '')	AS 계약종료일3
	INTO	#사원_내근_계약직관리
	FROM	사원_내근_계약직관리 AS A (NOLOCK)
	INNER JOIN
			사원마스터V AS B (NOLOCK)
	ON		A.사원코드 = B.사원코드
	LEFT OUTER JOIN 
			사원_내근_승진대상자관리 AS C (NOLOCK)
	ON		A.사원코드 = C.사원코드
	LEFT OUTER JOIN 
			사원_내근상세정보V AS D (NOLOCK)
	ON		A.사원코드 = D.사원코드
	LEFT OUTER JOIN 
			사원_사용인코드 AS E (NOLOCK)
	ON		A.사원코드 = E.사원코드
	AND		E.보험사코드 = 'ISR112'
	AND		CONVERT(VARCHAR(8), GETDATE(),112) BETWEEN E.위촉일자 AND E.해촉일자
	WHERE	(CASE WHEN @기간구분 = '입사기간' THEN LEFT(B.입사일자,6) 
				  WHEN @기간구분 = '계약시작일' THEN LEFT(A.계약시작일,6) 
				  ELSE LEFT(A.계약종료일,6) END) BETWEEN @시작일자 AND @종료일자
	AND		ISNULL(A.사원코드,'') LIKE @사원코드 + '%'
	AND		ISNULL(D.직군코드,'') LIKE @직군 + '%'
	AND		ISNULL(B.재직구분,'') LIKE @재직구분 + '%'
	AND		ISNULL(D.형태,'')	   LIKE @형태 + '%'	
	GROUP BY B.본부명, B.지점명, B.팀명, A.사원코드, B.사원명
			,B.연차, B.입사일자, B.재직구분명, D.형태, D.직군코드, B.직책코드, E.사용인코드, B.주민번호, D.정규직전환일

	--2. 임시데이터추출
	SELECT  사원코드, 계약시작일, 계약종료일, 계약일자, 직책코드
			,ROW_NUMBER() OVER(PARTITION BY 사원코드 ORDER BY 계약시작일 DESC) AS ROWNUM
	INTO	#사원_내근_계약직관리_임시
	FROM	사원_내근_계약직관리

	--3. 1번과 2.번을 조인하여 현재년도 기준으로 -1년, 현재년도, +1년 추출
	UPDATE	A
	SET		 계약일자1	 = (SELECT 계약일자	  FROM #사원_내근_계약직관리_임시 WHERE 사원코드 = A.사원코드 AND ROWNUM = 1)
			,계약일자2	 = (SELECT 계약일자	  FROM #사원_내근_계약직관리_임시 WHERE 사원코드 = A.사원코드 AND ROWNUM = 2)
			,계약일자3	 = (SELECT 계약일자	  FROM #사원_내근_계약직관리_임시 WHERE 사원코드 = A.사원코드 AND ROWNUM = 3)
			,계약시작일1 = (SELECT 계약시작일 FROM #사원_내근_계약직관리_임시 WHERE 사원코드 = A.사원코드 AND ROWNUM = 1)
			,계약시작일2 = (SELECT 계약시작일 FROM #사원_내근_계약직관리_임시 WHERE 사원코드 = A.사원코드 AND ROWNUM = 2)
			,계약시작일3 = (SELECT 계약시작일 FROM #사원_내근_계약직관리_임시 WHERE 사원코드 = A.사원코드 AND ROWNUM = 3)
			,계약종료일1 = (SELECT 계약종료일 FROM #사원_내근_계약직관리_임시 WHERE 사원코드 = A.사원코드 AND ROWNUM = 1)
			,계약종료일2 = (SELECT 계약종료일 FROM #사원_내근_계약직관리_임시 WHERE 사원코드 = A.사원코드 AND ROWNUM = 2)
			,계약종료일3 = (SELECT 계약종료일 FROM #사원_내근_계약직관리_임시 WHERE 사원코드 = A.사원코드 AND ROWNUM = 3)
	FROM	#사원_내근_계약직관리 AS A
	
	--4. 결과생성
	SELECT  *
	FROM  #사원_내근_계약직관리
	ORDER BY 입사일자
	
	--5. 임시테이블 초기화
	DROP TABLE #사원_내근_계약직관리_임시;
	DROP TABLE #사원_내근_계약직관리;		

	--SELECT	ROW_NUMBER() OVER(PARTITION BY A.사원코드 ORDER BY A.사원코드,A.계약일자) AS NUM
	--		, A.사원코드
	--		, A.계약시작일
	--		, A.계약종료일
	--		, A.계약일자
	--INTO	#TEMP임시계약사원관리추출
	--FROM	사원_내근_계약직관리 AS A (NOLOCK)
	--INNER JOIN
	--		사원마스터V AS B (NOLOCK)
	--ON		A.사원코드 = B.사원코드
	--INNER JOIN
	--		사원_내근상세정보v AS C (NOLOCK) 
	--ON		A.사원코드 = C.사원코드
	--WHERE	(CASE WHEN @기간구분 = '입사기간' THEN LEFT(B.입사일자,6) ELSE LEFT(A.계약시작일,6) END) BETWEEN @시작일자 AND @종료일자
	--AND		A.사원코드 LIKE @사원코드 + '%'
	--AND		C.직군코드 LIKE @직군 + '%'
	--AND		C.재직상태 LIKE @재직상태 + '%'			
	--
	----2. 가로로 데이터를 조회하기위해 가공
	--SELECT	사원코드
	--		--계약일자
	--		,MAX(CASE WHEN NUM = 1 THEN 계약일자 ELSE '' END) AS 계약일자1
	--		,MAX(CASE WHEN NUM = 2 THEN 계약일자 ELSE '' END) AS 계약일자2
	--		,MAX(CASE WHEN NUM = 3 THEN 계약일자 ELSE '' END) AS 계약일자3
	--		--계약시작일자
	--		,MAX(CASE WHEN NUM = 1 THEN 계약시작일 ELSE '' END) AS 계약시작일1
	--		,MAX(CASE WHEN NUM = 2 THEN 계약시작일 ELSE '' END) AS 계약시작일2
	--		,MAX(CASE WHEN NUM = 3 THEN 계약시작일 ELSE '' END) AS 계약시작일3
	--		--계약종료일자
	--		,MAX(CASE WHEN NUM = 1 THEN 계약종료일 ELSE '' END) AS 계약종료일1
	--		,MAX(CASE WHEN NUM = 2 THEN 계약종료일 ELSE '' END) AS 계약종료일2
	--		,MAX(CASE WHEN NUM = 3 THEN 계약종료일 ELSE '' END) AS 계약종료일3
	--INTO	#결과
	--FROM	#TEMP임시계약사원관리추출
	--GROUP BY 사원코드
	--
	--SELECT	B.사원명
	--		, B.본부명
	--		, B.지점명
	--		, B.입사일자
	--		, B.연차
	--		, B.직군코드
	--		, B.직책코드 AS 직책코드
	--		, B.직책 AS 직책명
	--		, (SELECT 재직상태 FROM 사원_내근상세정보V WHERE 사원코드 = A.사원코드) AS 내근재직상태
	--		, A.*
	--FROM	#결과 AS A
	--INNER JOIN
	--		사원마스터V AS B
	--ON		A.사원코드 = B.사원코드

END
