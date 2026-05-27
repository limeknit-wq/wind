-- Type: SQL_SCALAR_FUNCTION


CREATE FUNCTION [dbo].[UFN_GET_DEPT_CODE]
/*========================================================
-- 작성일		: 2010-02-11
-- 작성자		: C.H.S
-- 최종수정일	: 현재 부서코드로 상위 부서코드 조회
-- 최종수정자	: 
-- 설명			:
==================================================== */ 
(	
	@CD_DEPT			AS      NVARCHAR(10) 
,	@CD_GUBUN			AS      INT -- 회사전체 : 0, 지역본부 : 2,  관리지사 : 3, 지점 : 4
)
RETURNS NVARCHAR(20)
AS
BEGIN
	DECLARE @NO_LEVEL NVARCHAR(20);

	SELECT @NO_LEVEL = NO_LEVEL
	FROM OG_DEPT 
	WHERE CD_DEPT = @CD_DEPT;

	IF @NO_LEVEL = '4' -- 지점
		BEGIN
			SELECT @CD_DEPT = CASE @CD_GUBUN 
								WHEN 0 THEN OG2.CD_DIVISION		-- 회사
								WHEN 2 THEN OG2.CD_DEPT			-- 지역본부
								WHEN 3 THEN OG3.CD_DEPT			-- 관리지사
								ELSE OG4.CD_DEPT END			-- 지점
			FROM OG_DEPT OG4
				INNER JOIN OG_DEPT OG3 ON OG4.CD_DIVISION = OG3.CD_DEPT
				INNER JOIN OG_DEPT OG2 ON OG3.CD_DIVISION = OG2.CD_DEPT
			WHERE OG4.CD_DEPT = @CD_DEPT
		END;
	ELSE IF @NO_LEVEL = '3' -- 관리지사 
		BEGIN
			SELECT @CD_DEPT = CASE @CD_GUBUN 
								WHEN 0 THEN OG2.CD_DIVISION		-- 회사
								WHEN 2 THEN OG2.CD_DEPT			-- 지역본부
								WHEN 3 THEN OG3.CD_DEPT			-- 관리지사
								ELSE @CD_DEPT END				-- 지점
			FROM OG_DEPT OG3
				INNER JOIN OG_DEPT OG2 ON OG3.CD_DIVISION = OG2.CD_DEPT
			WHERE OG3.CD_DEPT = @CD_DEPT
		END;
	ELSE IF @NO_LEVEL IN ('2') -- 지역본부
		BEGIN
			SELECT @CD_DEPT = CASE @CD_GUBUN 
								WHEN 0 THEN OG2.CD_DIVISION		-- 회사
								WHEN 2 THEN OG2.CD_DEPT			-- 지역본부
								WHEN 3 THEN @CD_DEPT			-- 관리지사
								ELSE @CD_DEPT END				-- 지점
			FROM OG_DEPT OG2
			WHERE OG2.CD_DEPT = @CD_DEPT
		END;
	ELSE IF @NO_LEVEL IN ('0') -- 회사전체
		BEGIN
			SELECT @CD_DEPT = CASE @CD_GUBUN 
								WHEN 0 THEN OG2.CD_DEPT			-- 회사
								WHEN 2 THEN @CD_DEPT			-- 지역본부
								WHEN 3 THEN @CD_DEPT			-- 관리지사
								ELSE @CD_DEPT END				-- 지점
			FROM OG_DEPT OG2
			WHERE OG2.CD_DEPT = @CD_DEPT
		END;

	RETURN @CD_DEPT;
END


