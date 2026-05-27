-- Type: SQL_SCALAR_FUNCTION

/******************************************************************
-- 작성일		: 2019.02.27
-- 작성자		: 백성흠
-- 최종수정일   : 
-- 최종수정자   : 
-- 설명			: 해촉차월수 계산

-- select dbo.UFN_GET_해촉차월수('000002','20190501')
******************************************************************/ 
CREATE FUNCTION [dbo].[UFN_GET_해촉차월수]
(
 @사원코드 	AS  VARCHAR(10) = ''
,@기준일자	AS  VARCHAR(8)  = ''
)
RETURNS INT
AS
BEGIN
    DECLARE @해촉차월수 INT = 0;

   --기준일자 없을 경우 오늘날자 기준
   IF @기준일자 = '' SET @기준일자 = CONVERT(VARCHAR(8),GETDATE(),112);

   --1.사원정보 조회
   SELECT @해촉차월수 =
          (CASE WHEN (ISNULL(B.내근여부,'') = 'T' AND ISNULL(A.해촉일자,'') = '')
	            THEN (CASE WHEN ISNULL(A.퇴직일자,'') = '' THEN 0
				           WHEN ISNULL(A.퇴직일자,'') <> '' AND LEFT(A.퇴직일자,6) > LEFT(@기준일자,6) THEN 0
				           ELSE DATEDIFF( M, ISNULL(A.퇴직일자,''), @기준일자)+1
				           END)
			    ELSE 
			         (CASE WHEN ISNULL(A.해촉일자,'') = '' THEN 0
					       WHEN ISNULL(A.해촉일자,'') <> '' AND LEFT(A.해촉일자,6) > LEFT(@기준일자,6) THEN 0
				           ELSE DATEDIFF( M, ISNULL(A.해촉일자,''), @기준일자)+1
				           END)
			    END)
      FROM 사원마스터 A (NOLOCK)
           LEFT OUTER JOIN 사원_상세1 B (NOLOCK) ON A.사원코드 = B.사원코드 
     WHERE A.사원코드 = @사원코드
      ;

     RETURN ISNULL(@해촉차월수,0);
END

