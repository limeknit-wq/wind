-- =============================================
-- Author:		손혜진
-- Create date: 2019.11.15
-- Description:	사원_사용인감대장 조회
-- EXEC P_사원_사용인감대장_조회 '','','','','',''
-- =============================================
CREATE PROCEDURE [dbo].[P_사원_사용인감대장_조회]
 @등록구분	VARCHAR(10) = ''
,@점포코드	VARCHAR(15) = ''
,@시작일자	VARCHAR(10) = ''
,@종료일자	VARCHAR(10) = ''
,@사원코드	VARCHAR(10) = ''
,@처리상태	VARCHAR(10) = ''

AS
BEGIN

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	SELECT	  A.일련번호
			, A.등록구분
			, A.사용일자
			, B.사업단명 as 채널명 -- 사업단
			, B.본부명
			, B.지점명 as 지사명
			, A.사원코드
			, B.사원명
			, A.제출처구분
			, A.문서번호
			, A.항목
			, A.제출처
			, A.제출처상세
			, A.처리상태
			, A.처리상세
			, A.처리사원코드
			, B.사원명 AS 처리사원명
			, A.처리일자
			, A.비고
			, A.등록사원코드
			, A.등록일자
			, A.수정사원코드
			, A.수정일자
			, '0' as 체크
	FROM	사원_사용인감대장 A
	INNER JOIN
			사원마스터V B
	ON		A.사원코드 = B.사원코드
	INNER JOIN
			F_ORG_TopDown(@점포코드) ORG
	ON		B.직상점포코드 = ORG.점포코드
	LEFT OUTER JOIN
			사원마스터 C
	ON		A.처리사원코드 = C.사원코드
	WHERE	A.등록구분 = @등록구분
	AND		A.사용일자 BETWEEN @시작일자 AND @종료일자
	AND		A.사원코드 LIKE @사원코드 +'%'
	AND		A.처리상태 LIKE @처리상태 +'%'

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

END
