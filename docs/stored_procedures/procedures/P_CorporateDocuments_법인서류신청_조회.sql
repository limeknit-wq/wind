-- =============================================
-- Author:		김정기
-- Create date: 2019-11-26
-- Description:	법인서류신청

-- =============================================
CREATE PROCEDURE [dbo].[P_CorporateDocuments_법인서류신청_조회]
	@점포코드		VARCHAR(10) = ''
	,@신청시작일자	VARCHAR(10) = ''
	,@신청종료일자	VARCHAR(10) = ''
	,@사원코드		VARCHAR(10) = ''
	,@신청상태구분	VARCHAR(10)	= ''
	,@신청상태		VARCHAR(3)	= ''

AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	SELECT	'0' AS 선택
			, A.일련번호
			, B.사업단명
			, B.본부명
			, B.지점명
			, B.센터명
			, B.팀명
			, A.신청자사원코드
			, B.사원명 AS 신청자명
			, A.신청일자
			, A.등기부등본서류
			, A.법인인감1부서류
			, A.법인인감2부서류
			, A.발급용도
			, A.제출처
			, A.서류금액
			, A.비고
			, ISNULL(A.사업단_처리상태,'')		AS 사업단_처리상태
			, ISNULL(A.사업단_승인사원코드,'')  AS 사업단_승인사원코드
			, ISNULL(A.사업단_처리상세,'')		AS 사업단_처리상세
			, ISNULL(A.본사_처리상태,'')		AS 본사_처리상태
			, ISNULL(A.본사_승인사원코드,'')	AS 본사_승인사원코드
			, ISNULL(A.본사_등본,0)				AS 본사_등본
			, ISNULL(A.본사_대표1,0)			AS 본사_대표1
			, ISNULL(A.본사_대표2,0)			AS 본사_대표2
			, ISNULL(A.본사_처리상세,'')		AS 본사_처리상세
	FROM	사원_법인서류신청 AS A
	INNER JOIN 
			사원마스터V_상세 AS B (NOLOCK) 
	ON		A.신청자사원코드 = B.사원코드 
	INNER JOIN 
			F_ORG_TopDown(@점포코드) AS DT
	ON		B.직상점포코드 = DT.점포코드
	WHERE	신청일자 BETWEEN @신청시작일자 AND @신청종료일자
	AND		CASE WHEN @사원코드 = '' THEN '1' ELSE A.신청자사원코드	END
	=		CASE WHEN @사원코드 = '' THEN '1' ELSE @사원코드		END
	AND		CASE	WHEN ISNULL(@신청상태구분,'') = ''
					THEN
						'1'
					ELSE
						CASE	WHEN ISNULL(@신청상태구분,'') = 'HU261'
								THEN
									A.사업단_처리상태
								ELSE
									A.본사_처리상태
								END
					END
	=		CASE	WHEN ISNULL(@신청상태구분,'') = ''
					THEN
						'1'
					ELSE
						ISNULL(@신청상태,'')
					END
	ORDER BY A.신청일자 DESC,DT.순서3

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
