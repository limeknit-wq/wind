-- Type: SQL_SCALAR_FUNCTION



/******************************************************************
-- 작성일		: 2019.04.11
-- 작성자		: 백성흠
-- 최종수정일   : 
-- 최종수정자   : 
-- 설명			: PB1 총적립금 계산

-- select dbo.UFN_GET_PB1총적립지급총액_시점별('000694','201811','ISR112','MT00002','신인성과적립')
******************************************************************/ 
CREATE FUNCTION [dbo].[UFN_GET_PB1총적립지급총액_시점별]
(
 @사원코드 	   AS  VARCHAR(10) = ''
,@지급년월	   AS  VARCHAR(6)  = ''
,@보험사코드   AS  VARCHAR(10) = ''
,@수수료코드   AS  VARCHAR(10) = ''  --PB I  (MT00002)
,@구분         AS  VARCHAR(20) = ''  --'신인성과적립','적립','분급적립'
)
RETURNS NUMERIC(18,0)
AS
BEGIN
    DECLARE  @PB1적립지급총액 NUMERIC(18,0) = 0;

   --업적년월 없을 경우 오늘날자 기준
   IF @지급년월 = '' SET @지급년월 = CONVERT(VARCHAR(6),GETDATE(),112);

   IF @수수료코드 = '' SET @수수료코드 = 'MT00002';   --PB I  (MT00002)

   --1.총액
   --합계(지급액) - 합계(적립지급)
   IF @구분 = '신인성과적립'
   BEGIN
        SELECT @PB1적립지급총액 = SUM(CASE WHEN 구분 = '신인성과적립' THEN 지급액 ELSE 지급액 * -1 END)
          FROM Pay_지급수수료_인명별항목 (NOLOCK)
         WHERE 사원코드 = @사원코드
           AND 수수료코드 = @수수료코드
           AND 보험사코드 = @보험사코드
		   AND 지급년월 <= @지급년월
		   AND 구분 IN ('신인성과적립','신인성과적립지급')
   END
   ELSE IF @구분 = '적립'
   BEGIN
        SELECT @PB1적립지급총액 = SUM(CASE WHEN 구분 = '적립' THEN 지급액 ELSE 지급액 * -1 END)
          FROM Pay_지급수수료_인명별항목 (NOLOCK)
         WHERE 사원코드 = @사원코드
           AND 수수료코드 = @수수료코드
           AND 보험사코드 = @보험사코드
		   AND 지급년월 <= @지급년월
		   AND 구분 IN ('적립','적립지급')
   END
   ELSE IF @구분 = '분급적립'
   BEGIN
        SELECT @PB1적립지급총액 = SUM(CASE WHEN 구분 = '분급적립' THEN 지급액 ELSE 지급액 * -1 END)
          FROM Pay_지급수수료_인명별항목 (NOLOCK)
         WHERE 사원코드 = @사원코드
           AND 수수료코드 = @수수료코드
           AND 보험사코드 = @보험사코드
		   AND 지급년월 <= @지급년월
		   AND 구분 IN ('분급적립','분급적립지급')
   END
   ELSE IF @구분 = '갱신적립'
   BEGIN
        SELECT @PB1적립지급총액 = SUM(CASE WHEN 구분 = '갱신적립' THEN 지급액 ELSE 지급액 * -1 END)
          FROM Pay_지급수수료_인명별항목 (NOLOCK)
         WHERE 사원코드 = @사원코드
           AND 수수료코드 = @수수료코드
           AND 보험사코드 = @보험사코드
		   AND 지급년월 <= @지급년월
		   AND 구분 IN ('갱신적립','갱신적립지급')
   END

  IF @PB1적립지급총액 < 0 SET @PB1적립지급총액 = 0;
     
   RETURN ISNULL(@PB1적립지급총액,0);
END



