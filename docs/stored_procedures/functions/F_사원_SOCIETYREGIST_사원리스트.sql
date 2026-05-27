-- Type: SQL_INLINE_TABLE_VALUED_FUNCTION

 
CREATE FUNCTION [dbo].[F_사원_SOCIETYREGIST_사원리스트]
/*========================================================*/
-- 작성일	:	2016.06.02
-- 작성자	:	
-- 설명		:	생보 또는 손보 협회 등록 사원 리스트(재적인)
-- 변경이력	:	
-- SELECT * FROM [dbo].[F_사원_SOCIETYREGIST_사원리스트]()
/*========================================================*/
(
)

RETURNS TABLE
AS
 
RETURN

	SELECT	A.사원코드
	,		'T'							AS YN_REGISTER
	,		MAX(입사신청일자)			AS 입사신청일자
	,		MAX(퇴사신청일자)			AS 퇴사신청일자
	,		(SELECT	MAX(HPD11.협회등록일자)	
			FROM	사원_생손보협회등록말소이력 HPD11
			WHERE	HPD11.협회구분 = 'H01'
			AND HPD11.사원코드 = A.사원코드) AS 생보협회등록일자
	,		(SELECT	MAX(HPD11.협회말소일자)	
			FROM	사원_생손보협회등록말소이력 HPD11
			WHERE	HPD11.협회구분 = 'H01'
			AND HPD11.사원코드 = A.사원코드) AS 생보협회말소일자
	,		(SELECT	MAX(HPD11.협회등록일자)	
			FROM	사원_생손보협회등록말소이력 HPD11
			WHERE	HPD11.협회구분 = 'H02'
			AND HPD11.사원코드 = A.사원코드) AS 손보협회등록일자
	,		(SELECT	MAX(HPD11.협회말소일자)	
			FROM	사원_생손보협회등록말소이력 HPD11
			WHERE	HPD11.협회구분 = 'H02'
			AND HPD11.사원코드 = A.사원코드) AS 손보협회말소일자
	,		MAX(변액자격번호)			AS 변액자격번호
	,		MAX(변액자격취득일자)		AS 변액자격취득일자
	,		MAX(기타자격)				AS 기타자격
	,		MAX(기타자격취득일자)		AS 기타자격취득일자
	,		MAX(FP이행보증가입일자)		AS FP이행보증가입일자
	,		MAX(FP이행보증만기일자)		AS FP이행보증만기일자
	,		MAX(위촉계약서접수일)		AS 위촉계약서접수일
	,		(SELECT	MAX(보수교육시작일자)	
			FROM	사원_보수교육이력 HPED11
			WHERE	HPED11.생손보구분 = 'ED0101'
			AND HPED11.사원코드 = 사원코드) AS 생보교육시작일자
	,		(SELECT	MAX(보수교육종료일자)	
			FROM	사원_보수교육이력 HPED11
			WHERE	HPED11.생손보구분 = 'ED0101'
			AND HPED11.사원코드 = 사원코드) AS 생보교육종료일자
	,		(SELECT	MAX(보수교육시작일자)	
			FROM	사원_보수교육이력 HPED11
			WHERE	HPED11.생손보구분 = 'ED0102'
			AND HPED11.사원코드 = 사원코드) AS 손보교육시작일자
	,		(SELECT	MAX(보수교육종료일자)	
			FROM	사원_보수교육이력 HPED11
			WHERE	HPED11.생손보구분 = 'ED0102'
			AND HPED11.사원코드 = 사원코드) AS 손보교육종료일자
	,		MAX(생보교육이수여부)		AS 생보교육이수여부
	,		MAX(손보교육이수여부)		AS 손보교육이수여부
	FROM	사원_상세2 A, 사원_생손보협회등록말소이력 B		--select * from 사원_상세2 select * from [dbo].[사원_생손보협회등록말소이력]
	WHERE	1=1
	AND		ISNULL(퇴사신청일자, '') = ''
	AND		(
				(ISNULL(B.협회등록일자, '') <> '' AND ISNULL(B.협회말소일자, '') = '' AND B.협회구분 = 'H01')
		OR
				(ISNULL(B.협회등록일자, '') <> '' AND ISNULL(B.협회말소일자, '') = '' AND B.협회구분 = 'H02')
			)
	AND		ISNULL(A.사원코드, '') <> ''
	AND		A.사원코드 = B.사원코드
	GROUP BY A.사원코드

/*

select A.사원코드
,		(SELECT	MAX(HPD11.협회등록일자)	
			FROM	사원_생손보협회등록말소이력 HPD11
			WHERE	HPD11.협회구분 = 'H01'
			AND HPD11.사원코드 = A.사원코드) AS 생보협회등록일자
,		(SELECT	MAX(HPD11.협회등록일자)	
			FROM	사원_생손보협회등록말소이력 HPD11
			WHERE	HPD11.협회구분 = 'H02'
			AND HPD11.사원코드 = A.사원코드) AS 손보협회등록일자
FROM 사원_상세2 A
LEFT JOIN 사원_생손보협회등록말소이력 B
ON A.사원코드 = B.사원코드
ORDER BY A.사원코드

select * from 사원_생손보협회등록말소이력
where (
				(ISNULL(협회등록일자, '') <> '' AND ISNULL(협회말소일자, '') = '' AND 협회구분 = 'H01')
		OR
				(ISNULL(협회등록일자, '') <> '' AND ISNULL(협회말소일자, '') = '' AND 협회구분 = 'H02')
			)

select * from 사원_상세2 A
where ISNULL(퇴사신청일자, '') = ''

*/

