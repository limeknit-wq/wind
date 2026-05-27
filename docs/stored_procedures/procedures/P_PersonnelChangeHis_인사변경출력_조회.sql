-- =============================================
-- Author:		김정기
-- Create date: 2019.01.28
-- Description:	직책변경 신청 및 승인

-- exec P_PersonnelChangeHis_인사변경출력_조회 '0000000001','20190101','20190331','','' 

-- =============================================
CREATE PROCEDURE [dbo].[P_PersonnelChangeHis_인사변경출력_조회] 
	 @점포코드		VARCHAR(10)	= ''
	, @시작일자		VARCHAR(10)	= ''
	, @종료일자		VARCHAR(10)	= ''
	, @변경구분		VARCHAR(2)  = ''
	, @사원코드		VARCHAR(10) = ''
AS
BEGIN
	
	SET NOCOUNT ON;

	SELECT	A.신청일자
			, A.사원코드
			, B.사원명
			, A.신청자사번
			, hu.사원명  AS 신청자사번명
			, A.변경전_본부
			, j1.점포명 AS 변경전_본부명
			, A.변경전_지점
			, j2.점포명 AS 변경전_지점명
			, B.위촉일자
			, A.변경전_직책
			, A.변경전_MP사번
			, hu2.사원명  AS 변경전_MP사번명
			, A.변경전_MT사번
			, hu3.사원명 AS 변경전_MT사번명
			, A.요청서류명
			, A.요청서류경로
			, A.적용일자
			, A.변경구분
			, A.변경후_직책
			, A.변경후_본부
			, j3.점포명 AS 변경후_본부명
			, A.변경후_지점
			, j4.점포명 AS 변경후_지점명
			, A.변경후_팀
			, j5.점포명 AS 변경후_팀명
			, A.변경후_MT사번
			, hu4.사원명  AS 변경후_MT사번명
			, A.위임월
			, A.승인상태
			, A.승인일자
			, A.승인자사번
			, A.비고
	INTO	#TMP_직책변경관리
	FROM	사원_직책변경관리 AS A (NOLOCK)
	INNER JOIN 
			사원마스터v AS B (NOLOCK) 
	ON		A.사원코드 = B.사원코드 
	INNER JOIN
			F_ORG_TopDown(@점포코드) AS DT
	ON		B.직상점포코드 = DT.점포코드
	left outer join 사원마스터 hu(nolock) on A.신청자사번 = hu.사원코드 
	left outer join 점포마스터 j1(nolock) on A.변경전_본부 = j1.점포코드 
	left outer join 점포마스터 j2(nolock) on A.변경전_지점 = j2.점포코드 
	left outer join 사원마스터 hu2(nolock) on A.변경전_MP사번 = hu2.사원코드
	left outer join 사원마스터 hu3(nolock) on A.변경전_MT사번 = hu3.사원코드 
	left outer join 점포마스터 j3(nolock) on A.변경후_본부 = j3.점포코드 
	left outer join 점포마스터 j4(nolock) on A.변경후_지점 = j4.점포코드 
	left outer join 점포마스터 j5(nolock) on A.변경후_팀 = j5.점포코드 
    left outer join 사원마스터 hu4(nolock) on A.변경후_MT사번 = hu4.사원코드

	--INNER JOIN
	--		사원_평가관리_멘티평가 AS C
	--ON		A.사원코드 = C.대상사원코드
	--AND		C.본사처리_본사승인 = 'Y'
	--INNER JOIN	
	--		사원_평가관리_멘토자격 AS D
	--ON		A.사원코드 = D.대상사원코드
	--AND		D.결과반영여부 = 'Y'
	--INNER JOIN
	--		사원_평가관리_독립FP자격 AS E
	--ON		A.사원코드 = E.대상사원코드
	--AND		E.결과반영여부 = 'Y'
	WHERE	A.신청일자 BETWEEN @시작일자 AND @종료일자
	AND		A.승인상태 = '02'

	SELECT	X.*
	FROM	#TMP_직책변경관리 AS X (NOLOCK)
	WHERE	X.사원코드	LIKE @사원코드 + '%'
	AND		X.변경구분	LIKE @변경구분 + '%'

END
