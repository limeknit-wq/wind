-- =============================================
-- Author:		유정목
-- Create date: 2023-12-28
-- Description:	후보자 삭제리스트
-- EXEC P_후보자_삭제리스트 '202401'
-- =============================================
CREATE PROCEDURE [dbo].[P_후보자_삭제리스트]
	@기준년월	VARCHAR(10) = ''
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @기준일자	VARCHAR(10) = ''
	
	SET @기준일자 = CONCAT(@기준년월, '01')

	CREATE TABLE #TMP_삭제대상자(
		사원코드   varchar(10),
		계약유무   varchar(1) default 'N',
		사용인유무 varchar(1) default 'N',
		수수료지급여부 varchar(1) default 'N'
	)

	INSERT INTO #TMP_삭제대상자
	SELECT	사원코드
			, 'N' AS 계약유무
			, 'N' AS 사용인유무
			, 'N' AS 수수료지급여부
	FROM	사원_후보자_영업사원(NOLOCK)
	WHERE	사업단_진행상태 = '01'  -- 신청건
	AND		신청일자 < CONVERT(VARCHAR(8), DATEADD(M,-3,@기준일자),112) -- 3개월이전자료.
	 
	INSERT INTO	#TMP_삭제대상자
	SELECT	사원코드
			, 'N' AS 계약유무
			, 'N' AS 사용인유무
			, 'N' AS 수수료지급여부
	FROM	사원_후보자_임직원
	WHERE	진행상태 = '01'  -- 01:본사승인, 03:반려
	AND		신청일자 < CONVERT(VARCHAR(8), DATEADD(M,-3,@기준일자),112) -- 3개월이전자료.
	   
	-- 계약체크
	UPDATE	A 
	SET		A.계약유무 ='Y'
	FROM	#TMP_삭제대상자 AS A
	INNER JOIN 계약마스터(NOLOCK) AS B 
		ON	A.사원코드 = B.모집사원코드

	-- 사용인코드 체크 
	UPDATE	A 
	SET		A.사용인유무 ='Y'
	FROM	#TMP_삭제대상자 AS A
	INNER JOIN 사원_사용인코드(NOLOCK) AS B 
		ON	A.사원코드 = B.사원코드

	-- 수수료데이터 체크
	UPDATE	A
	SET		A.수수료지급여부 ='Y'
	FROM	#TMP_삭제대상자 AS A
	INNER JOIN 수수료집계_사원(NOLOCK) AS B 
		ON	A.사원코드 = B.사원코드

	-- 수수료데이터 체크, 메가리치확인
	UPDATE A
	SET    A.수수료지급여부 ='Y'
	FROM   #TMP_삭제대상자 AS A
	INNER JOIN 수수료집계_사원_메가리치(NOLOCK) AS B
		ON	A.사원코드 = B.사원코드
	WHERE  A.수수료지급여부 <> 'Y'

	-- 수수료 지급대상자 일경우 삭제 안되게
	/* 
	UPDATE	A
	SET		A.수수료지급여부 ='Y'
	FROM	#TMP_삭제대상자 AS A
	INNER JOIN SY_마감_사원마스터(NOLOCK) AS B 
		ON	A.사원코드 = B.사원코드  
	*/
	
	-- 최종결과 후보자 삭제리스트 임시 테이블 생성
	SELECT	사원코드 
            , 계약유무
            , 사용인유무
            , 수수료지급여부
	INTO	#삭제사원
	FROM	#TMP_삭제대상자 
	WHERE	계약유무 ='N' 
	AND		사용인유무 = 'N' 
	AND		수수료지급여부 = 'N'

	-- 최종 결과 후보자 삭제리스트
	SELECT	A.사원코드
			, B.사원명
			, B.회사명
			, B.사업단명
			, B.본부명
			, B.지점명
			, B.센터명
			, B.팀명
			, B.입사일자
			, B.위촉일자
			, B.해촉일자
            , A.계약유무
            , A.사용인유무
            , A.수수료지급여부
	FROM	#삭제사원 AS A
		LEFT JOIN 사원마스터V(NOLOCK) B ON A.사원코드 = B.사원코드
	
	DROP TABLE #TMP_삭제대상자
	DROP TABLE #삭제사원
END

