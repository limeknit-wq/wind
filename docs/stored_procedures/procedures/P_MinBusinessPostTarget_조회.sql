-- =============================================
-- Author:		김정기
-- Create date: 2019.01.24
-- Description:	최저업적대상

-- select * from 사원_최저업적대상

-- SELECT convert(varchar(8),DATEADD(MM,-3,'201906'+'01'),112) AS '2개월후'
-- SELECT convert(varchar(8),DATEADD(MM,0,'201906'+'01')-1,112) AS '2개월후'

-- exec P_MinBusinessPostTarget_조회 '0000000001','201902','최저업적대상자','01',''
-- exec P_MinBusinessPostTarget_조회 '0000000001','201902','최저업적대상자','02',''
-- exec P_MinBusinessPostTarget_조회 '0000000001','201906','최저업적대상자','',''
-- exec P_MinBusinessPostTarget_조회 '0000000001','201902','최저업적예고자','',''
-- =============================================
CREATE PROCEDURE [dbo].[P_MinBusinessPostTarget_조회]
	 @점포코드		VARCHAR(10)	= ''
	, @기준년월		VARCHAR(6)	= ''
	, @업적구분		VARCHAR(20)	= '' -- A:최저업적대상자, B:최저업적예고자
	, @차월			VARCHAR(2)	= ''
	, @해촉유예		VARCHAR(1)	= ''
AS
BEGIN

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	
	DECLARE
		@3개월시작일자	VARCHAR(8) = CONVERT(VARCHAR(8),DATEADD(M,-3,@기준년월+'01'),112)
		,@3개월종료일자	VARCHAR(8) = CONVERT(VARCHAR(8),DATEADD(M,0,@기준년월+'01')-1,112)

	SET @차월 = CASE WHEN @차월 = '01' THEN 13 
					 WHEN @차월 = '02' THEN 14				
					 ELSE '' END

	SELECT	'' AS 순서
			, A.기준년월
			, B.본부명
			, B.지점명
			, B.권한명 AS 직책
			, B.위촉일자
			, B.해촉일자
			, A.사원코드
			, B.사원명
			, A.업적구분
			, A.승인상태
			, A.위촉차월
			, A.업적건수
			, A.MIP
			, C.신계약입력정지
			, A.해촉유예
			, A.해촉유예_파일명
			, A.해촉유예_파일경로
			, A.유예횟수
			, A.해촉예정일
			, D.활동중지시작일
			, D.활동중지종료일
			, D.활동중지해제일자
	INTO	#TMP_사원_최저업적대상결과
	FROM	사원_최저업적대상 AS A
	INNER JOIN 
			사원마스터V AS B (NOLOCK) 
	ON		A.사원코드 = B.사원코드 
	INNER JOIN 
			F_ORG_TOPDOWN(@점포코드) AS DT
	ON		B.직상점포코드 = DT.점포코드
	INNER JOIN
			사원마스터V_상세 AS C
	ON		A.사원코드 = C.사원코드
	LEFT OUTER JOIN
			사원_활동중지관리 AS D
	ON		A.사원코드 = D.사원코드
	AND		D.승인상태 = '02'
	--AND		D.활동중지해제일자 = (SELECT MAX(활동중지해제일자)  FROM 사원_활동중지관리 WHERE 사원코드 = A.사원코드)
	AND		D.활동중지해제일자 BETWEEN @3개월시작일자 AND @3개월종료일자

	IF @차월 = 13 --위촉차월 13개월 이하
	BEGIN
		SELECT	A.*
		FROM	#TMP_사원_최저업적대상결과 AS A
		WHERE	A.기준년월 = @기준년월
		AND		A.업적구분 = @업적구분
		AND		A.위촉차월 <= @차월
		AND		A.해촉유예 LIKE @해촉유예  + '%'
		
	
	END 
	ELSE IF @차월 = 14 --위촉차월 13개월 초과
	BEGIN
		SELECT	A.*
		FROM	#TMP_사원_최저업적대상결과 AS A
		WHERE	A.기준년월 = @기준년월
		AND		A.업적구분 = @업적구분
		AND		A.위촉차월 >= @차월
		AND		A.해촉유예 LIKE @해촉유예  + '%'	

	END ELSE -- 위촉차월 전체
	BEGIN
		SELECT	A.*
		FROM	#TMP_사원_최저업적대상결과 AS A
		WHERE	A.기준년월		= @기준년월
		AND		A.업적구분		= @업적구분
		AND		A.해촉유예		LIKE @해촉유예  + '%'
	END

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
