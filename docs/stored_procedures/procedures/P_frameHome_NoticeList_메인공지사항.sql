/*
	=============================================
	Author:		손혜진
	Create date: 2020.05.07
	Description:	메인화면 공지사항 조회

	조회할 게시판 추가는 맨 하단에 추가할 것, 중간에 추가시 순서에 의해 데이터 결과 잘못 가져옴.. 
	중간에 추가하면 XP 데이터셋 OUTPUT 순서 변경 필요
	사용안하는 경우 주석처리 또는 쿼리 제거 및 XP 화면단 데이터셋 수정 필요
	============================================= 
*/
CREATE PROCEDURE [dbo].[P_frameHome_NoticeList_메인공지사항]
@MOD			AS NVARCHAR(10)
, @조직권한		AS NVARCHAR(10)
, @사원코드		AS NVARCHAR(10)

 
AS
BEGIN
	 
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	SET NOCOUNT ON;

	/****************************************************************************************************************
	 1.전사공지 - 회사공지 (커뮤니티 > 본사게시판 > 전사공지 > [회사]공지사항)
	****************************************************************************************************************/
	SELECT	TOP 10	
			A.PARENTIDX
	,		A.PARENTSEQ
	,		A.IDX 
	,		ISNULL(A.GSEQ,99) AS GSEQ 
	,		A.NO_EMP 
	,		B.사원명 NM_KORNAME
	,		LEFT(A.TITLE,34)+'...' AS TITLE
	,		A.MOVEGBN
	,		A.REGDATE
	,		'NOTICE'					AS BO_TYPE
	,		'GULIM,9,BOLD' AS BFONT
	
	-- 상세조회시 사용
	,       (select count(*) from MEGA2014_BBS..BO_BOARD_FILE where BOARD_ID = '07010301' and idx = a.idx) AS FILECOUNT 
	FROM	mega2014_bbs..BO_BOARD_07010301 A 
	INNER JOIN  
			사원마스터V B 
	ON		A.NO_EMP = B.사원코드 
	WHERE	A.USENOTICE = 1
	AND		ISNULL(A.DELYN,0) = 0 
	AND		CONVERT(VARCHAR(8),A.NOTICEFROM,112) <=  CONVERT(VARCHAR(8),GETDATE(),112)
	AND		CONVERT(VARCHAR(8),A.NOTICETO,112) >=  CONVERT(VARCHAR(8),GETDATE(),112)
	AND		(A.READLEVEL = '' OR A.READLEVEL IS NULL OR A.READLEVEL LIKE '%'+@조직권한+'%')
	ORDER BY  REGDATE DESC

	/****************************************************************************************************************
	 2.전사공지 - 준법 (커뮤니티 > 본사게시판 > 전사공지 > 준법)
	****************************************************************************************************************/
	SELECT	TOP 10	
	        A.PARENTIDX
	,       A.PARENTSEQ
	,		A.IDX 
	,		ISNULL(A.GSEQ,99) AS GSEQ 
	,		A.NO_EMP 
	,		B.사원명 NM_KORNAME
	,		LEFT(A.TITLE,34)+'...' AS TITLE
	,		A.MOVEGBN
	,		A.REGDATE
	,		'NOTICE'					AS BO_TYPE
	,		'GULIM,9,BOLD' AS BFONT
	,		(SELECT COUNT(*) FROM MEGA2014_BBS..BO_BOARD_FILE WHERE BOARD_ID = '07010304' AND IDX = A.IDX)  AS FILECOUNT
	
	FROM	mega2014_bbs..BO_BOARD_07010304 A 
	INNER JOIN 
			사원마스터 B 
	ON		A.NO_EMP = B.사원코드 
	WHERE	ISNULL(A.DELYN,0) = 0 
	ORDER BY REGDATE DESC

	/****************************************************************************************************************
	 3.전사공지 - 규정 (준법감시 > 준법게시판 > 준법게시판 > 규정관리)
	****************************************************************************************************************/
	SELECT	TOP 10	
	        A.PARENTIDX
	,       A.PARENTSEQ
	,		A.IDX 
	,		ISNULL(A.GSEQ,99) AS GSEQ 
	,		A.NO_EMP 
	,		B.사원명 NM_KORNAME
	,		LEFT(A.TITLE,34)+'...' AS TITLE
	,		A.MOVEGBN
	,		A.REGDATE
	,		'NOTICE'					AS BO_TYPE
	,		'GULIM,9,BOLD' AS BFONT
	,		(SELECT COUNT(*) FROM MEGA2014_BBS..BO_BOARD_FILE WHERE BOARD_ID = '07022210' AND IDX = A.IDX)  AS FILECOUNT
	
	FROM	mega2014_bbs..BO_BOARD_07022210 A 
	INNER JOIN 
			사원마스터 B 
	ON		A.NO_EMP = B.사원코드 
	WHERE	ISNULL(A.DELYN,0) = 0 
	ORDER BY REGDATE DESC

	/****************************************************************************************************************
	 4.업무알림방 - 인사자료 (커뮤니티 > 본사게시판 > 전사공지 > 인사자료)
	****************************************************************************************************************/
	SELECT	TOP 10	
	        A.PARENTIDX
	,       A.PARENTSEQ
	,		A.IDX 
	,		ISNULL(A.GSEQ,99) AS GSEQ 
	,		A.NO_EMP 
	,		B.사원명 NM_KORNAME
	,		LEFT(A.TITLE,34)+'...' AS TITLE
	,		A.MOVEGBN
	,		A.REGDATE
	,		'NOTICE'					AS BO_TYPE
	,		'GULIM,9,BOLD' AS BFONT
	,		(SELECT COUNT(*) FROM MEGA2014_BBS..BO_BOARD_FILE WHERE BOARD_ID = '07010308' AND IDX = A.IDX)  AS FILECOUNT
	
	FROM	mega2014_bbs..BO_BOARD_07010308 A 
	INNER JOIN 
			사원마스터 B 
	ON		A.NO_EMP = B.사원코드 
	WHERE	ISNULL(A.DELYN,0) = 0 
	ORDER BY REGDATE DESC

	/****************************************************************************************************************
	 5.업무알림방 - 준법양식 (준법감시 > 준법게시판 > 준법게시판 > 준법양식)
	****************************************************************************************************************/
	SELECT	TOP 10	
	        A.PARENTIDX
	,       A.PARENTSEQ
	,		A.IDX 
	,		ISNULL(A.GSEQ,99) AS GSEQ 
	,		A.NO_EMP 
	,		B.사원명 NM_KORNAME
	,		LEFT(A.TITLE,34)+'...' AS TITLE
	,		A.MOVEGBN
	,		A.REGDATE
	,		'NOTICE'					AS BO_TYPE
	,		'GULIM,9,BOLD' AS BFONT
	,		(SELECT COUNT(*) FROM MEGA2014_BBS..BO_BOARD_FILE WHERE BOARD_ID = '07022211' AND IDX = A.IDX)  AS FILECOUNT
	
	FROM	mega2014_bbs..BO_BOARD_07022211 A 
	INNER JOIN 
			사원마스터 B 
	ON		A.NO_EMP = B.사원코드 
	WHERE	ISNULL(A.DELYN,0) = 0 
	ORDER BY REGDATE DESC

	/****************************************************************************************************************
	 6.업무알림방 - 교육공지 (준법감시 > 교육운영 > 교육운영관리 > 교육과정이수현황)
	****************************************************************************************************************/
	SELECT	TOP 10	
	          A.교육번호
			, A.교육과정명
			, DBO.UFN_GET_NMCODE('HU252', A.교육유형) AS 교육유형
			, DBO.UFN_GET_NMCODE('HU253', A.교육대상) AS 교육대상
			, A.교육시작일
			, A.교육종료일
			, A.교육등록일
			, A.교육시간
			, A.교육강사
	FROM	점포_교육일정 A 
	ORDER BY 교육시작일 DESC

	/****************************************************************************************************************
	 7.전사공지 - 본사상품자료 (커뮤니티 > 본사게시판 > 상품(교육) > 본사상품자료)
	****************************************************************************************************************/
	SELECT	TOP 10	
	        A.PARENTIDX
	,       A.PARENTSEQ
	,		A.IDX 
	,		ISNULL(A.GSEQ,99) AS GSEQ 
	,		A.NO_EMP 
	,		B.사원명 NM_KORNAME
	,		LEFT(A.TITLE,34)+'...' AS TITLE
	,		A.MOVEGBN
	,		A.REGDATE
	,		'NOTICE'					AS BO_TYPE
	,		'GULIM,9,BOLD' AS BFONT
	,		(SELECT COUNT(*) FROM MEGA2014_BBS..BO_BOARD_FILE WHERE BOARD_ID = '07022205' AND IDX = A.IDX)  AS FILECOUNT
	
	FROM	mega2014_bbs..BO_BOARD_07022205 A 
	INNER JOIN 
			사원마스터 B 
	ON		A.NO_EMP = B.사원코드 
	WHERE	ISNULL(A.DELYN,0) = 0 
	ORDER BY REGDATE DESC

	/****************************************************************************************************************
	 8.전사공지 - 생명보험사 (커뮤니티 > 본사게시판 > 상품(교육) > 생명보험사)
	****************************************************************************************************************/
	SELECT	TOP 10	
	        A.PARENTIDX
	,       A.PARENTSEQ
	,		A.IDX 
	,		ISNULL(A.GSEQ,99) AS GSEQ 
	,		A.NO_EMP 
	,		B.사원명 NM_KORNAME
	,		LEFT(A.TITLE,34)+'...' AS TITLE
	,		A.MOVEGBN
	,		A.REGDATE
	,		'NOTICE'					AS BO_TYPE
	,		'GULIM,9,BOLD' AS BFONT
	,		(SELECT COUNT(*) FROM MEGA2014_BBS..BO_BOARD_FILE WHERE BOARD_ID = '07022206' AND IDX = A.IDX)  AS FILECOUNT
	
	FROM	mega2014_bbs..BO_BOARD_07022206 A 
	INNER JOIN 
			사원마스터 B 
	ON		A.NO_EMP = B.사원코드 
	WHERE	ISNULL(A.DELYN,0) = 0 
	ORDER BY REGDATE DESC

	/****************************************************************************************************************
	 9.전사공지 - 생명보험사 (커뮤니티 > 본사게시판 > 상품(교육) > 손해보험사)
	****************************************************************************************************************/
	SELECT	TOP 10	
	        A.PARENTIDX
	,       A.PARENTSEQ
	,		A.IDX 
	,		ISNULL(A.GSEQ,99) AS GSEQ 
	,		A.NO_EMP 
	,		B.사원명 NM_KORNAME
	,		LEFT(A.TITLE,34)+'...' AS TITLE
	,		A.MOVEGBN
	,		A.REGDATE
	,		'NOTICE'					AS BO_TYPE
	,		'GULIM,9,BOLD' AS BFONT
	,		(SELECT COUNT(*) FROM MEGA2014_BBS..BO_BOARD_FILE WHERE BOARD_ID = '07022207' AND IDX = A.IDX)  AS FILECOUNT
	
	FROM	mega2014_bbs..BO_BOARD_07022207 A 
	INNER JOIN 
			사원마스터 B 
	ON		A.NO_EMP = B.사원코드 
	WHERE	ISNULL(A.DELYN,0) = 0 
	ORDER BY REGDATE DESC

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END


