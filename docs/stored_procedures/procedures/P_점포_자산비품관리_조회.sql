-- =============================================
-- Author:		손혜진
-- Create date: 2019.11.14
-- Description:	점포_자산비품관리
-- EXEC P_점포_자산비품관리_조회 '','','','',''
-- =============================================
CREATE PROCEDURE [dbo].[P_점포_자산비품관리_조회]
 @구분		VARCHAR(10)	= ''
,@구분상세	VARCHAR(10)	= ''
,@항목		VARCHAR(10)	= ''
,@시작년월	VARCHAR(6)	= ''
,@종료년월	VARCHAR(6)	= ''
,@상태		VARCHAR(10) = ''
AS
BEGIN

	SET NOCOUNT ON;

	SELECT	  A.일련번호
			, A.구분
			, A.구분상세
			, A.구분상세2 --추가
			, A.항목
			, A.자산번호
			, A.구입년월
			, A.사용부서
			, A.사용사원코드
			, B.사원명 AS 사용사원명
 			, A.상태
			, A.담당사원코드
			, C.사원명 AS 담당사원명
			, A.비고
			, A.등록사원코드
			, CONVERT(VARCHAR(10),A.등록일자,112) AS 등록일자
			, A.수정사원코드
			, CONVERT(VARCHAR(10),A.수정일자,112) AS 수정일자
	FROM	점포_자산비품관리 A
	LEFT OUTER JOIN
			사원마스터 B
	ON		A.사용사원코드 = B.사원코드
	LEFT OUTER JOIN
			사원마스터 C
	ON		A.담당사원코드 = C.사원코드
	WHERE	구입년월 BETWEEN @시작년월 AND @종료년월
	AND		ISNULL(구분,'')		LIKE @구분 +'%'
	AND		ISNULL(구분상세,'')	LIKE @구분상세 +'%'
	AND		ISNULL(항목,'')		LIKE @항목 +'%'
	AND		ISNULL(상태,'')		LIKE @상태 +'%'
	order by a.구입년월
	
END
