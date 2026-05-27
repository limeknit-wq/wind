-- Type: SQL_SCALAR_FUNCTION



/******************************************************************
-- 작성일		: 2019.04.26
-- 작성자		: 백성흠
-- 최종수정일   : 
-- 최종수정자   : 
-- 설명			: 조직변경여부 조회

-- select dbo.UFN_GET_조직변경여부조회('000003','201901','지점')
******************************************************************/ 
CREATE FUNCTION [dbo].[UFN_GET_조직변경여부조회]
(
  @사원코드 	AS  VARCHAR(10) = ''
 ,@기준년월	    AS  VARCHAR(6)  = ''  
 ,@구분     	AS  VARCHAR(10) = ''  --팀,지점,지사,본부

)
RETURNS VARCHAR(10)
AS
BEGIN
    DECLARE  @일련번호      NUMERIC(18,0) = 0
	        ,@조직변경여부  VARCHAR(1) = 'N'
			,@기준시작년월  VARCHAR(6) = ''
	        ,@이전조직코드  VARCHAR(10) = ''
			,@기준조직코드  VARCHAR(10) = '';

   --기준일자 없을 경우 오늘날자 기준
   IF @기준년월 = '' SET @기준년월 = CONVERT(VARCHAR(6),GETDATE(),112);
   
   --1.기준년월 : 조직코드 조회
   SELECT @일련번호 = 일련번호
         ,@기준시작년월 = LEFT(시작년월,6)
         ,@기준조직코드 = (CASE WHEN @구분 = '본부' THEN ISNULL(본부,'')
		                        WHEN @구분 = '지사' THEN ISNULL(지사,'')
								WHEN @구분 = '지점' THEN ISNULL(지점,'')
								WHEN @구분 = '팀'   THEN ISNULL(팀,'')
								ELSE ''
								END)
     FROM 사원점포변경이력 (NOLOCK) 
    WHERE 사원코드 = @사원코드
	  AND (@기준년월 BETWEEN LEFT(시작년월,6) AND LEFT(종료년월,6))
	  
	         
   --2.기준조직 바로 이전자료 1개만 조회
   SELECT TOP 1 
          @이전조직코드 = (CASE WHEN @구분 = '본부' THEN ISNULL(본부,'')
		                        WHEN @구분 = '지사' THEN ISNULL(지사,'')
								WHEN @구분 = '지점' THEN ISNULL(지점,'')
								WHEN @구분 = '팀'   THEN ISNULL(팀,'')
								ELSE ''
								END)
     FROM 사원점포변경이력 (NOLOCK) 
    WHERE 사원코드 = @사원코드
	  AND 일련번호 < @일련번호
    ORDER BY 시작년월 DESC
   
   --이전조직이 없을 경우 조직변경이 아님
   IF (@기준조직코드 <> @이전조직코드 AND @이전조직코드 <> '') SET @조직변경여부 = 'Y';

   --MP/AMP 지점이동 인정 시점은 2019.05월 이후부터 적용(과거 자료는 안 맞기 때문에)
   --이인숙 팀장과 협의 완료(2019.04.27)
   IF @구분 = '지점'
   BEGIN
        IF @기준시작년월 <= '201905' 
		BEGIN
		     --1.예외케이스 : 정수양(000005) (센트럴지점(0000000452) -> 더원지점(0000000341)) : 2018.08월 이동
		     IF @사원코드 <> '000005'  SET @조직변경여부 = 'N';
        END
   END

   RETURN @조직변경여부;
END


