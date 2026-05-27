-- Type: SQL_INLINE_TABLE_VALUED_FUNCTION


CREATE FUNCTION [dbo].[UFN_GET_DEPT_TO_DEPT_ALL]
/*========================================================
-- 작성일		: 2009-11-16
-- 작성자		: OH.J.S
-- 최종수정일	: 부서코드로 사업장코드 조회
-- 최종수정자	: 
-- 설명			: 
--SELECT * FROM  UFN_GET_DEPT_TO_DEPT_ALL('A000001')


drop table OG_DEPT_TAMS

select *
into OG_DEPT_TAMS
from [ktams].[k-tams].[dbo].OG_DEPT
==================================================== */ 
(
 @CD_DEPT			AS	NVARCHAR(10) 
)
RETURNS TABLE 
AS
RETURN 
(  
		WITH DEPTCTE (CD_DEPT,NO_SORT)
		AS 
		(
			SELECT	OD.CD_DEPT
			,		OD.NO_SORT 
			FROM	OG_DEPT	OD
			WHERE	CD_DIVISION = @CD_DEPT
			UNION ALL
			SELECT	A.CD_DEPT
			,		A.NO_SORT
			FROM	OG_DEPT_TAMS				A
					INNER JOIN DEPTCTE	B	ON	A.CD_DIVISION = B.CD_DEPT 
		)
		
		SELECT  A.CD_DEPT
		,		MIN(A.NO_SORT)	AS NO_SORT
		FROM	(
				SELECT	CD_DEPT
				,		NO_SORT
				FROM	OG_DEPT_TAMS
				WHERE	CD_DEPT	= @CD_DEPT
				UNION ALL
				SELECT	CD_DEPT
				,		NO_SORT
				FROM	DEPTCTE
			)	A
		GROUP BY A.CD_DEPT
)

