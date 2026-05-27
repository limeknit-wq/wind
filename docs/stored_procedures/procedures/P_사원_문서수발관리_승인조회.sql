-- =============================================
-- Author:		오원준
-- Create date: 2020.06.08
-- Description:	문서수발관리_문서수령확인

--- exec P_사원_문서수발관리_승인조회 '행랑발송일','20191114','20200609','','0000000003','01'
-- =============================================
CREATE PROCEDURE [dbo].[P_사원_문서수발관리_승인조회]
	 @일자구분		VARCHAR(10) = ''
	,@시작일자		VARCHAR(10) = ''
	,@종료일자		VARCHAR(10) = ''
	,@수령여부		VARCHAR(10) = ''
	,@점포코드		VARCHAR(20) = ''
	,@조직권한코드	VARCHAR(15) = ''
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	
	DECLARE	  @수령구분 varchar(20) = ''

	SET	@수령구분 = CASE WHEN @조직권한코드 = '00' THEN '본사' ELSE '' END;
	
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
			, D.사업단명 AS 수령사업단
			, D.본부명	AS 수령본부
			, D.지점명	AS 수령지점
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
			, A.수령여부		as 이전_수령여부
			, A.수령일자		as 이전_수령일자
			, A.확인비고		as 이전_확인비고
			, A.확인사원코드	as 이전_확인사원코드
	FROM	사원_문서수발관리 A
	INNER JOIN
			사원마스터v B
	ON		A.발송사원코드 = B.사원코드
	INNER JOIN
			F_ORG_TopDown(@점포코드) AS D
	ON		A.수령점포코드 = D.점포코드
	LEFT OUTER JOIN
			사원마스터 C
	ON		A.확인사원코드 = C.사원코드
	WHERE	CASE WHEN @일자구분 = '행랑발송일' THEN A.행랑발송일
				 WHEN @일자구분 = '수령예정일' THEN A.수령예정일
				 ELSE A.수령일자
			END	 BETWEEN @시작일자 AND @종료일자
	AND		A.수령구분 LIKE @수령구분 +'%'
	AND		A.수령여부 LIKE @수령여부 +'%'
	ORDER BY A.행랑발송일 DESC

   SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END;


