-- Type: SQL_SCALAR_FUNCTION



/******************************************************************
-- 작성일		: 2019.03.19
-- 작성자		: 백성흠
-- 최종수정일   : 
-- 최종수정자   : 
-- 설명			: Acting MP 정착지원금 총지원금 계산

-- select dbo.UFN_GET_MP정착지원금총액('000870','201811','ISR112','MT00100','총액')
******************************************************************/ 
CREATE FUNCTION [dbo].[UFN_GET_MP정착지원금총액]
(
 @사원코드 	   AS  VARCHAR(10) = ''
,@지급년월	   AS  VARCHAR(6)  = ''
,@보험사코드   AS  VARCHAR(10) = ''
,@수수료코드   AS  VARCHAR(10) = ''  --Acting MP 정착지원금(MT00100)
,@작업구분     AS  VARCHAR(10) = '총액'  --총액/당월환수
)
RETURNS NUMERIC(18,0)
AS
BEGIN
    DECLARE  @MP정착지원금총액 NUMERIC(18,0) = 0;

   --업적년월 없을 경우 오늘날자 기준
   IF @지급년월 = '' SET @지급년월 = CONVERT(VARCHAR(6),GETDATE(),112);

   IF @수수료코드 = '' SET @수수료코드 = 'MT00100';   --Acting MP 정착지원금(MT00100)

   --1.총액
   IF @작업구분 = '총액'
   BEGIN
        SELECT @MP정착지원금총액 = SUM(지급액)
          FROM Pay_지급수수료_수수료합계 (NOLOCK)
         WHERE 사원코드 = @사원코드
		   AND 수수료코드 = @수수료코드
           AND 보험사코드 = @보험사코드
           --AND 지급년월 < @지급년월
           ;
   END
   ELSE IF @작업구분 = '당월환수'
   BEGIN
        SELECT @MP정착지원금총액 = SUM(지급액)
          FROM Pay_지급수수료_수수료합계 (NOLOCK)
         WHERE 사원코드 = @사원코드
		   AND 수수료코드 = @수수료코드
           AND 보험사코드 = @보험사코드
           AND 지급년월 = @지급년월 
           AND 구분 = '환수'
           ;
   END  
   
   RETURN ISNULL(@MP정착지원금총액,0);
END



