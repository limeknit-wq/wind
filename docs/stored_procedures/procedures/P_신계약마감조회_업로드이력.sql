-- =============================================
-- Author:		손혜진
-- Create date: 2020.10.06
-- Description:	
-- exec P_신계약마감조회_업로드이력
-- =============================================
CREATE PROCEDURE P_신계약마감조회_업로드이력

AS
BEGIN

	SET NOCOUNT ON;

	SELECT	공용.NM_CODE AS 보험사명,공용.STR_RELATION2 AS 보험사구분,NO_SORT AS 순서, convert(varchar(30),등록일자,120) as 등록일자
	INTO	#업로드내역
	FROM	SY_HRCODE AS 공용 (NOLOCK)
	LEFT OUTER JOIN
			(SELECT 보험사코드,MAX(등록일자) AS 등록일자
			 FROM	신계약마스터_업로드 (NOLOCK)
			 WHERE	접수상태 = '정산'
			 GROUP BY 보험사코드
			 ) AS 신계약
	ON		신계약.보험사코드 = 공용.CD_CODE
	WHERE	공용.CL_CODE = 'IS01'
	AND		CD_CODE <> '*'
	AND		YN_USE = 'T'

	SELECT	*
	FROM	#업로드내역
	WHERE	보험사구분 = 'L'
	ORDER BY  순서

	SELECT	*
	FROM	#업로드내역
	WHERE	보험사구분 = 'N'
	ORDER BY  순서

	drop table #업로드내역

END
