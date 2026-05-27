-- =============================================
-- Author:		손혜진
-- Create date: 2020.05.12
-- Description:	교육과정이수현황 - 교육일정 리스트
-- EXEC P_점포_교육일정_조회 '20200101','99991231',''
-- =============================================
CREATE PROCEDURE [dbo].[P_점포_교육일정_조회]
 @시작일자		VARCHAR(10) = ''
,@종료일자		VARCHAR(10) = ''
,@교육과정명	VARCHAR(200) = ''
,@일자구분		VARCHAR(2) = '' -- A : 교육일자 B: 교육등록일

AS
BEGIN
	
	SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	SELECT	  A.교육번호
			, A.교육과정명
			, A.교육유형
			, A.교육대상
			, A.교육시작일
			, A.교육종료일
			, A.교육등록일
			, A.교육시간
			, A.교육강사
			, A.비고
			, A.파일명
			, A.파일경로

			, A.등록사원코드
			, A.등록일자
			, A.수정사원코드
			, A.수정일자
			, CONVERT(VARCHAR(5),COUNT(CASE WHEN B.진행상태 = '03' THEN 1 END))+ ' / ' + CONVERT(VARCHAR(5),COUNT(*)) AS 완료현황
	FROM	점포_교육일정 A
	LEFT OUTER JOIN
			점포_교육결과 B
	ON		A.교육번호 = B.교육번호
	WHERE	(	CASE @일자구분	WHEN 'A' THEN 교육시작일
								WHEN 'B' THEN 교육등록일
				END
				BETWEEN @시작일자 AND @종료일자
	OR			CASE @일자구분	WHEN 'A' THEN 교육종료일
								WHEN 'B' THEN 교육등록일
				END
				BETWEEN @시작일자 AND @종료일자
			)
	AND		교육과정명 LIKE @교육과정명+'%'
	GROUP BY   A.교육번호
			, A.교육과정명
			, A.교육유형
			, A.교육대상
			, A.교육시작일
			, A.교육종료일
			, A.교육등록일
			, A.교육시간
			, A.교육강사
			, A.비고
			, A.파일명
			, A.파일경로

			, A.등록사원코드
			, A.등록일자
			, A.수정사원코드
			, A.수정일자
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

END
