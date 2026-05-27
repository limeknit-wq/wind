-- Type: SQL_SCALAR_FUNCTION




/******************************************************************
-- 작성일		: 2019.04.11
-- 작성자		: 백성흠
-- 최종수정일   : 
-- 최종수정자   : 
-- 설명			: PB1 총지급액 계산
	            : 지급수수료 건별조회 > PB I지급,해촉당월환수 화면 : (PayPB1GivePgm.xfdl) 

-- select dbo.UFN_GET_PB1총지급액_시점별('001274','201906','ISR112','MT00002','총지급')
******************************************************************/ 
CREATE FUNCTION [dbo].[UFN_GET_PB1총지급액_시점별]
(
 @사원코드 	   AS  VARCHAR(10) = ''
,@지급년월	   AS  VARCHAR(6)  = ''
,@보험사코드   AS  VARCHAR(10) = ''
,@수수료코드   AS  VARCHAR(10) = ''  --PB I  (MT00002)
,@구분         AS  VARCHAR(20) = ''  --'신인성과적립','적립','분급적립','총지급','지급','환수'
)
RETURNS NUMERIC(18,0)
AS
BEGIN
    DECLARE  @PB1지급총액 NUMERIC(18,0) = 0;

   --업적년월 없을 경우 오늘날자 기준
   IF @지급년월 = '' SET @지급년월 = CONVERT(VARCHAR(6),GETDATE(),112);

   IF @수수료코드 = '' SET @수수료코드 = 'MT00002';   --PB I  (MT00002)

   --1.총액
   IF @구분 = '총지급'   --지급+환수
   BEGIN
        SELECT @PB1지급총액 = SUM(지급액)
          FROM Pay_지급수수료_인명별항목 (NOLOCK)
         WHERE 사원코드 = @사원코드
           AND 수수료코드 = @수수료코드
           AND 보험사코드 = @보험사코드
		   AND 지급년월 < @지급년월
		   AND 구분 NOT IN ('적립','분급적립','Risk적립','신인성과적립')
   END

   --IF @PB1지급총액 < 0 SET @PB1지급총액 = 0;
     
   RETURN ISNULL(@PB1지급총액,0);
END




