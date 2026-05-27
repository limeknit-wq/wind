 
/*========================================================*/
-- 작성일	:	2020/02/19
-- 작성자	:	김진영
-- 설명		:	FP보수교육 갱신 - 조회
-- 변경내용	:	
-- SELECT * FROM 사원_보수교육관리
-- TRUNCATE TABLE 사원_보수교육관리
-- EXEC P_FPBosuEducationRenewal_보수교육관리_조회 '0000000000','','20000101','29991212'
/*========================================================*/
CREATE PROCEDURE [dbo].[P_FPBosuEducationRenewal_보수교육관리_조회]
	@점포코드					VARCHAR(10) = ''
	, @협회고유번호				VARCHAR(50) = ''
	, @조회시작일				VARCHAR(8) = ''
	, @조회종료일				VARCHAR(8) = ''

AS

BEGIN
SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON;
	SELECT	A.사원코드
	,		A.협회고유번호
	,		A.이수기간
	,		A.이수시작일
	,		A.이수종료일
	,		생보_보수교육수료일		
	,		손보_보수교육수료일		
	,		제3보_보수교육수료일
	,		공통외부_보수교육수료일
	,		공통내부_보수교육수료일

	,		CASE WHEN ISNULL(A.생보_보수교육수료일,'')=''
			THEN '미이수'
			WHEN ISNULL(A.생보_보수교육수료일,'')='해당없음'
			THEN A.생보_보수교육수료일
			ELSE '이수'
			END AS 생보_수료여부
	,		CASE WHEN ISNULL(A.손보_보수교육수료일,'')=''
			THEN '미이수'
			WHEN ISNULL(A.손보_보수교육수료일,'')='해당없음'
			THEN A.손보_보수교육수료일
			ELSE '이수'
			END AS 손보_수료여부
	,		CASE WHEN ISNULL(A.제3보_보수교육수료일,'')=''
			THEN '미이수'
			WHEN ISNULL(A.제3보_보수교육수료일,'')='해당없음'
			THEN A.제3보_보수교육수료일
			ELSE '이수'
			END AS 제3보_수료여부
	,		CASE WHEN ISNULL(A.공통외부_보수교육수료일,'')=''
			THEN '미이수'
			WHEN ISNULL(A.공통외부_보수교육수료일,'')='해당없음'
			THEN A.공통외부_보수교육수료일
			ELSE '이수'
			END AS 공통외부_수료여부
	,		CASE WHEN ISNULL(A.공통내부_보수교육수료일,'')=''
			THEN '미이수'
			WHEN ISNULL(A.공통내부_보수교육수료일,'')='해당없음'
			THEN A.공통내부_보수교육수료일
			ELSE '이수'
			END AS 공통내부_수료여부

	,		A.수정일자 AS 최종업로드일

	,		SM.사업단명
	,		SM.본부명
	,		SM.지점명
	,		SM.사원명

	FROM 사원_보수교육관리 AS A (NOLOCK)
	INNER JOIN 
		사원마스터V AS SM (NOLOCK)
	ON	SM.사원코드 = A.사원코드
	INNER JOIN 
		F_ORG_TOPDOWN(@점포코드) AS C
	ON C.점포코드 = SM.직상점포코드

	WHERE	A.이수시작일 BETWEEN @조회시작일 AND @조회종료일
	AND		A.협회고유번호 LIKE @협회고유번호 + '%' 

END
