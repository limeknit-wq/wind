-- =============================================
-- Author:		손혜진
-- Create date: 2019.11.14
-- Description:	
-- EXEC P_사원_문서수발관리_조회 '행랑발송일','',''
-- select * from 사원_문서수발관리
-- =============================================
CREATE PROCEDURE [dbo].[P_사원_문서수발관리_조회]
 @일자구분		VARCHAR(10) = ''
,@시작일자		VARCHAR(10) = ''
,@종료일자		VARCHAR(10) = ''
,@수령여부		VARCHAR(10) = ''
,@점포코드		VARCHAR(20) = ''
,@로그인사원	VARCHAR(15) = ''
AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	SELECT	  A.일련번호
			, A.행랑발송일
			, A.수령예정일
			, B.사업단명
			, B.본부명 
			, B.지점명
			, A.발송사원코드
			, B.사원명 AS 발송사원명
			, A.발송형태
			, A.발송건수
			, A.발송상세사항
			, A.수령구분
			, F.사업단명 AS 수령사업단
			, F.본부명 AS 수령본부
			, F.지점명 AS 수령지점
			, A.수령점포코드
			, A.수령상세
			, A.수령인
			, A.수령비고
			, A.수령여부
			, A.수령일자
			, A.확인비고
			, A.확인사원코드
			, C.사원명 AS 확인사원명
			, A.등록사원코드
			, A.등록일자
			, A.수정사원코드
			, A.수정일자
			, 0 as 체크
	FROM	사원_문서수발관리 A
	INNER JOIN
			사원마스터v B
	ON		A.발송사원코드 = B.사원코드
	INNER JOIN
			F_ORG_TopDown(@점포코드) AS D
	ON		B.직상점포코드 = D.점포코드
	INNER JOIN
			점포마스터V AS F
	ON		A.수령점포코드 = F.점포코드
	LEFT OUTER JOIN
			사원마스터 C
	ON		A.확인사원코드 = C.사원코드
	WHERE	CASE WHEN @일자구분 = '행랑발송일' THEN A.행랑발송일
				 WHEN @일자구분 = '수령예정일' THEN A.수령예정일
				 ELSE A.수령일자
			END	 BETWEEN @시작일자 AND @종료일자
	AND		A.수령여부 LIKE @수령여부 +'%'
	ORDER BY A.행랑발송일 DESC

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
