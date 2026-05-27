-- Type: SQL_INLINE_TABLE_VALUED_FUNCTION

 
CREATE FUNCTION [dbo].[UFN_GET_SOCIETYREGIST_EMPLIST]
/*========================================================*/
-- 작성일	:	2016.08.09
-- 작성자	:	S.H.J
-- 설명		:	생보 또는 손보 협회 등록 사원 리스트(재적인)
-- 변경이력	:	

-- TAMS UFN_GET_SOCIETYREGIST_EMPLIST 인용

-- SELECT * FROM HU_PERSON WHERE YN_RETIRE='F'
-- SELECT * FROM [dbo].[UFN_GET_SOCIETYREGIST_EMPLIST]()
/*========================================================*/
(
)


RETURNS TABLE
AS
 
RETURN
	
	SELECT	LF.사원코드
	,		'T'							AS 재직
	,		ISNULL(LF.협회등록일자, '') AS 협회등록일자
	,		ISNULL(LF.협회말소일자,'')	AS 협회말소일자

	FROM	사원_생손보협회등록말소이력 LF
			INNER JOIN 사원마스터		HU ON LF.사원코드 = HU.사원코드

	WHERE	ISNULL(LF.사원코드, '') <> ''
	AND		ISNULL(LF.협회등록일자, '' ) <> '' 
	AND		(ISNULL(LF.협회말소일자, '') = '' OR ISNULL(LF.협회말소일자, '') > CONVERT(VARCHAR(8), GETDATE(), 112))
	AND		ISNULL(HU.퇴직여부, 'F') = 'F'


