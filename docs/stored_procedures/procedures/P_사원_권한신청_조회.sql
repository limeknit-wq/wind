-- =============================================
-- Author:		손혜진
-- Create date: 2020.05.22
-- Description:	
-- exec P_사원_권한신청_조회 '0000000000','20200601','20200601','','','','','','',''
-- select * from 사원_권한신청
-- =============================================
CREATE PROCEDURE [dbo].[P_사원_권한신청_조회]
 @점포코드			VARCHAR(10) = ''
,@시작일자			VARCHAR(10) = ''
,@종료일자			VARCHAR(10) = ''
,@조회사원구분		VARCHAR(10) = '' -- 대상/신청/등록
,@사원코드			VARCHAR(10) = ''
,@조회조직권한구분	VARCHAR(10) = '' -- 기존/변경
,@조직권한코드		VARCHAR(10) = ''  
,@조회권한구분		VARCHAR(10) = '' -- 기존/변경
,@권한코드			VARCHAR(10) = ''
,@승인상태			VARCHAR(10) = '' -- 신청/승인/반려

AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	SELECT	  0 AS 체크
			, A.신청번호
			, EMP.사업단명, EMP.본부명, EMP.지점명, EMP.센터명, EMP.팀명
			, A.대상사원코드, EMP.사원명 AS 대상사원명, EMP.직책 AS 대상사원직책--, EMP.조직권한코드, EMP.조직권한명, EMP.권한코드, EMP.권한명
			, A.신청일자, A.요청사원코드, S.사원명 AS 요청사원명, S.직책 AS 요청사원직책
			, A.변경전조직권한코드 AS 조직권한코드, A.변경전권한코드 AS 권한코드, DBO.UFN_GET_NMCODE('OG25',A.변경전조직권한코드) AS 조직권한명,W.권한명 AS 권한명
			, A.변경조직권한코드, A.변경권한코드, A.등록사원코드, R.사원명 AS 등록사원명
			, A.비고
			, A.승인상태, a.승인일자, A.승인사원코드, O.사원명 AS 승인사원명, A.승인비고
	FROM	사원_권한신청 A 
	INNER JOIN
			사원마스터V S
	ON		A.요청사원코드 = S.사원코드
	INNER JOIN
			F_ORG_TopDown(@점포코드) ORG
	ON		S.직상점포코드 = ORG.점포코드
	INNER JOIN
			사원마스터V EMP
	ON		A.대상사원코드 = EMP.사원코드
	INNER JOIN
			사원마스터 R
	ON		A.등록사원코드 = R.사원코드
	LEFT OUTER JOIN
			사원마스터 O
	ON		A.승인사원코드 = O.사원코드
	LEFT OUTER JOIN
			SY_권한관리 W
	ON		A.변경전권한코드 = W.권한코드
	WHERE	A.신청일자 BETWEEN @시작일자 AND @종료일자
	AND		A.대상사원코드		LIKE @사원코드 +'%'
	--AND		A.변경조직권한코드	LIKE @조직권한코드 +'%'
	--AND		A.변경권한코드		LIKE @권한코드 +'%'
	AND		A.승인상태			LIKE @승인상태 +'%'

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

END