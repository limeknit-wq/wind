

CREATE PROC [dbo].[P_FPBosuEducationRenewalPopup_선택]
/*========================================================*/
-- 작성일	:	2016.06.03
-- 작성자	:	
-- 설명		:	FP보수교육 이력 - 조회
-- 변경내용	:	메가에맞게변경
-- EXEC P_FPBosuEducationRenewalPopup_선택 '20200304'
/*========================================================*/
--@사원코드			AS VARCHAR(10)
 @업로드시작일			AS VARCHAR(8)
 ,@업로드종료일			AS VARCHAR(8)
AS

BEGIN
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON; 


	SELECT	A.협회고유번호
	,		A.이수기간
	,		A.이수시작일
	,		A.이수종료일
	,		A.생보_보수교육수료일		
	,		A.손보_보수교육수료일		
	,		A.제3보_보수교육수료일
	,		A.공통외부_보수교육수료일
	,		A.공통내부_보수교육수료일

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

	,		A.반영일자
	,		A.매칭여부
	FROM	사원_보수교육관리_업로드 A
	WHERE	A.반영일자 BETWEEN @업로드시작일 AND @업로드종료일
	
--	--생보이력
--	SELECT	ED.사원코드
--	,		HU.사원명
--	,		ED.생손보구분
--	,		ED.보수교육시작일자
--	,		ED.보수교육종료일자
--	,		ED.보수교육이수여부
--	FROM	사원_보수교육이력			ED
--			LEFT OUTER JOIN 사원마스터	HU	ON	ED.사원코드 = HU.사원코드
--			LEFT OUTER JOIN SY_HRCODE	SY	ON	SY.CL_CODE = 'ED01' AND ED.생손보구분 = SY.CD_CODE
--
--	WHERE	ED.생손보구분 = 'ED0101'
--	AND		ED.사원코드 = @사원코드
--	ORDER BY ED.보수교육종료일자 DESC
--	;
--	
--	--손보이력
--	SELECT	ED.사원코드
--	,		HU.사원명
--	,		ED.생손보구분
--	,		ED.보수교육시작일자
--	,		ED.보수교육종료일자
--	,		ED.보수교육이수여부
--	FROM	사원_보수교육이력			ED
--			LEFT OUTER JOIN 사원마스터	HU	ON	ED.사원코드 = HU.사원코드
--			LEFT OUTER JOIN SY_HRCODE	SY	ON	SY.CL_CODE = 'ED01' AND ED.생손보구분 = SY.CD_CODE
--	WHERE	ED.생손보구분 = 'ED0102'
--	AND		ED.사원코드 = @사원코드
--	ORDER BY ED.보수교육종료일자 DESC
--	;
	
END

