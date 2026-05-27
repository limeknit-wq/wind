-- Type: SQL_SCALAR_FUNCTION



/******************************************************************
-- 작성일		: 2019.02.27
-- 작성자		: 백성흠
-- 최종수정일   : 
-- 최종수정자   : 
-- 설명			: 직책차월수 계산
                  4.02 시작년월을 =>  직책위임월 로 변경함.
-- select dbo.UFN_GET_직책차월수_백업_20190425('000017','00021','20181031')
******************************************************************/ 
CREATE FUNCTION [dbo].[UFN_GET_직책차월수_백업_20190425]
(
  @사원코드 	AS  VARCHAR(10) = ''
 ,@직책코드 	AS  VARCHAR(10) = ''
 ,@기준일자	    AS  VARCHAR(8)  = ''
)
RETURNS INT
AS
BEGIN
    DECLARE @직책차월수 INT = 0;

   --기준일자 없을 경우 오늘날자 기준
   IF @기준일자 = '' SET @기준일자 = CONVERT(VARCHAR(8),GETDATE(),112);

   --1.직책코드 조회
   SELECT @직책차월수 =
     		         (CASE WHEN ISNULL(A.직책위임월,'') = '' THEN 0
				           ELSE DATEDIFF(M, LEFT(A.직책위임월,6)+'01', @기준일자)+1
				           END)
      FROM 사원점포변경이력 A (NOLOCK)
     WHERE A.사원코드 = @사원코드
	   AND A.직책코드 = @직책코드
	   and A.직책위임월 = (SELECT MAX(직책위임월) 
	                         FROM 사원점포변경이력 (NOLOCK)
						    WHERE 사원코드 = A.사원코드 
							  AND 직책코드 = A.직책코드)
      ;

     RETURN ISNULL(@직책차월수,0);
END


