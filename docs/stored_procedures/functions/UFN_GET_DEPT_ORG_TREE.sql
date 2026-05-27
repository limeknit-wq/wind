-- Type: SQL_INLINE_TABLE_VALUED_FUNCTION

CREATE FUNCTION [dbo].[UFN_GET_DEPT_ORG_TREE]
/*========================================================
-- 작성일		: 2010.12.30
-- 작성자		: 김종필
-- 최종수정일	: 
-- 최종수정자	: 
-- 설명			: 부서조직 트리구조 생성


 SELECT * FROM DBO.[UFN_GET_DEPT_ORG_TREE]('A000001', '', '1')  ORDER BY SEQ_PATH
 SELECT * FROM DBO.[UFN_GET_DEPT_ORG_TREE]('A000001', '.', '0')  ORDER BY SEQ_PATH
 SELECT * FROM DBO.[UFN_GET_DEPT_ORG_TREE]('A000001', '.', '0')  ORDER BY SEQ_PATH
 SELECT * FROM DBO.[UFN_GET_DEPT_ORG_TREE]('', '.', '0')  ORDER BY SEQ_PATH			
 SELECT * FROM DBO.[UFN_GET_DEPT_ORG_TREE]('A500000', '.', '0')  ORDER BY SEQ_PATH
 SELECT * FROM DBO.[UFN_GET_DEPT_ORG_TREE]('A700000', '.', '0')  ORDER BY SEQ_PATH


exec USP_OG_SearchComboBox_Sel01 'A000001', 'A000001', 'G', 'admin'
exec USP_OG_SearchComboBox_Sel01 'A000001', 'A000001', 'F', 'admin'
exec USP_OG_SearchComboBox_Sel01 'A000001', 'A000001', 'H', 'admin'

USP_OG_SearchComboBox_Sel01

exec USP_OG_SearchComboBox_Sel02 'admin', ''
==================================================== */ 
(	
	 @CD_DEPT			AS      NVARCHAR(10)	--부서가 공백이면 전체 조직 로드
	,@DISGUBUN			AS		VARCHAR(1)	--조직 명 앞 구분자 
	,@ORGGUBUN			AS		VARCHAR(1)  --지역정보(1)  / 조직정보(0)
)
RETURNS TABLE 
AS
  
	RETURN 
	(  

		WITH DEPT_TREE(CD_DEPT, CD_DIVISION, NM_DEPT, NO_LEVEL, SEQ_PATH, YN_VIEW ) AS
		(	SELECT 
				 CD_DEPT
				,CD_DIVISION
				,NM_DEPT
				,NO_LEVEL
				,CONVERT(NVARCHAR(MAX), CD_DIVISION) + '/' + CONVERT(NVARCHAR(MAX), CD_DEPT)
				,YN_VIEW
			FROM OG_DEPT_MST
			WHERE CD_DEPT = (CASE WHEN @CD_DEPT = '' THEN '0000000001' ELSE @CD_DEPT END )
			UNION ALL
			SELECT 
				 A.CD_DEPT
				,A.CD_DIVISION
				,A.NM_DEPT
				,A.NO_LEVEL
				,B.SEQ_PATH + '/' + CONVERT(NVARCHAR(MAX), A.CD_DEPT)
				,A.YN_VIEW
			FROM OG_DEPT_MST				A 
			INNER JOIN DEPT_TREE		B 
			ON	A.CD_DIVISION	= B.CD_DEPT
			AND A.YN_USE		= 'T'
		)
		SELECT	SEQ_PATH, DBO.UFN_LPAD('', (LEN(SEQ_PATH) / 2)  ,@DISGUBUN) + NM_DEPT AS NM_DEPT, CD_DEPT, CD_DIVISION, NO_LEVEL , YN_VIEW
		FROM	DEPT_TREE
		WHERE	1=1
		AND		NO_LEVEL <>  '1'			--부회장1,  부회장2,  부회장3,  대표이사,  고문,  감사,   사외이사 제외 
		AND		(CASE WHEN @ORGGUBUN = '1' THEN LEN(SEQ_PATH) ELSE 1 END ) = (CASE WHEN @ORGGUBUN = '1' THEN 16 ELSE 1 END )
		AND		(CASE WHEN @ORGGUBUN = '1' THEN CD_DEPT ELSE '1' END ) >= (CASE WHEN @ORGGUBUN = '1' THEN '0000000001' ELSE '1' END ) 
	 
	 
	)
 

