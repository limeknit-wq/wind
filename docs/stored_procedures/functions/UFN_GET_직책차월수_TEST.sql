-- Type: SQL_SCALAR_FUNCTION


/******************************************************************
-- 작성일		: 2019.02.27
-- 작성자		: 백성흠
-- 최종수정일   : 
-- 최종수정자   : 
-- 설명			: 직책차월수 계산
                  4.02 시작년월을 =>  직책위임월 로 변경함.
				  --MP/AMP(최초 직책위임월 찾음)

-- select dbo.UFN_GET_직책차월수_TEST('001015','00022','20190801')
******************************************************************/ 
CREATE FUNCTION [dbo].[UFN_GET_직책차월수_TEST]
(
  @사원코드 	AS  VARCHAR(10) = ''
 ,@직책코드 	AS  VARCHAR(10) = ''
 ,@기준일자	    AS  VARCHAR(8)  = ''
)
RETURNS INT
AS
BEGIN
    DECLARE  @직책차월수      INT = 0
	        ,@이전직책코드    VARCHAR(10) = ''
			,@조회직책코드    VARCHAR(10) = ''
			,@시작년월        VARCHAR(6) = ''
			,@기준직책위임월  VARCHAR(6) = ''
			,@직책위임월      VARCHAR(6) = ''
	;

   IF @직책코드 IS NULL SET @직책코드 = '';

   --기준일자 없을 경우 오늘날자 기준
   IF @기준일자 = '' SET @기준일자 = CONVERT(VARCHAR(8),GETDATE(),112);

   --1.직책코드 조회
   IF @직책코드 NOT IN ('00021','00022') --MP/AMP가 아닌경우
   BEGIN
        SELECT @직책차월수 =
     		         (CASE WHEN ISNULL(A.직책위임월,'') = '' THEN 0
				           ELSE DATEDIFF(M, LEFT(A.직책위임월,6)+'01', @기준일자)+1
				           END)
          FROM 사원점포변경이력 A (NOLOCK)
         WHERE A.사원코드 = @사원코드
	       AND A.직책코드 = @직책코드
	       AND A.직책위임월 = (SELECT MAX(직책위임월) 
	                             FROM 사원점포변경이력 (NOLOCK)
	  	  				        WHERE 사원코드 = A.사원코드 
	  	  					      AND 직책코드 = A.직책코드)
          ;
   END
   ELSE
   BEGIN   --MP/AMP(최초 직책위임월 찾음)
        DECLARE BB CURSOR FOR
        
        --종료년월이 기준년월 포함
		/*
        SELECT 시작년월,직책코드,직책위임월
          FROM 사원점포변경이력 (NOLOCK) 
         WHERE 사원코드 = @사원코드
          AND 종료년월 = LEFT(@기준일자,6)
        UNION ALL
	    SELECT 시작년월,직책코드,직책위임월
	      FROM 사원점포변경이력 (NOLOCK) 
	     WHERE 사원코드 = @사원코드
		   AND 시작년월 <= LEFT(@기준일자,6)
	     ORDER BY 시작년월 DESC
	    */
		SELECT A.시작년월,A.직책코드,A.직책위임월
          FROM 사원점포변경이력 A (NOLOCK) 
         WHERE 사원코드 = @사원코드
		   AND A.일련번호 <= (SELECT 일련번호
                              FROM 사원점포변경이력 B (NOLOCK) 
                             WHERE 사원코드 = @사원코드
                              AND LEFT(@기준일자,6) BETWEEN LEFT(B.시작년월,6) AND LEFT(B.종료년월,6)  )      
	     ORDER BY A.일련번호 DESC

	    OPEN BB;
	    
	    FETCH NEXT FROM BB INTO  @시작년월, @조회직책코드, @직책위임월
	         
        --print @이전직책코드 +' / '+ @시작년월 +' / '+ @조회직책코드 +' / '+ @직책위임월

	    WHILE (@@FETCH_STATUS = 0)
	    BEGIN
		     --1.제일 처음 데이터인 경우
		     IF ((@이전직책코드 = '') AND (@조회직책코드 IN ('00021','00022','00023')))
			 BEGIN
			     SET @기준직책위임월 = @직책위임월;
			 END
			 --2.두번째 데이터 이상인 경우
			 ELSE
			 BEGIN
		          IF ((@이전직책코드 IN ('00021','00022','00023')) AND (@조회직책코드 IN ('00021','00022')))
			      BEGIN
				       --기준 직책위임월이 현재 직책위임월보다 크면 현재직책위임월 대체(최초 직책위임월) 찾기 위함.
				       IF @기준직책위임월 > @직책위임월  SET @기준직책위임월 = @직책위임월;
			      END
			 END

			 SET @이전직책코드 = @조회직책코드;
			 IF @기준직책위임월 = '' SET @기준직책위임월 = @직책위임월;
			 
		     FETCH NEXT FROM BB INTO @시작년월, @조회직책코드, @직책위임월
	    END	

	    CLOSE BB;
	    DEALLOCATE BB;

		SELECT @직책차월수 = (DATEDIFF(M, LEFT(@기준직책위임월,6)+'01', @기준일자)+1);
   END

   RETURN ISNULL(@직책차월수,0);
END

