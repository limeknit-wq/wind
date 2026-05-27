-- Type: SQL_SCALAR_FUNCTION


/******************************************************************
-- 작성일		: 2019.03.19
-- 작성자		: 백성흠
-- 최종수정일   : 
-- 최종수정자   : 
-- 설명			: Acting MP ALLOWANCE 적립지금 계산

-- select dbo.UFN_GET_MPALLOWANCE적립지금총액('000694','201812','ISR112','MT00017')
******************************************************************/ 
CREATE FUNCTION [dbo].[UFN_GET_MPALLOWANCE적립지금총액]
(
 @사원코드 	   AS  VARCHAR(10) = ''
,@지급년월	   AS  VARCHAR(6)  = ''
,@보험사코드   AS  VARCHAR(10) = ''
,@수수료코드   AS  VARCHAR(10) = ''  --Acting MP ALLOWANCE(MT00017)
)
RETURNS NUMERIC(18,0)
AS
BEGIN
    DECLARE  @MP적립지금총액 NUMERIC(18,0) = 0;

   --업적년월 없을 경우 오늘날자 기준
   IF @지급년월 = '' SET @지급년월 = CONVERT(VARCHAR(6),GETDATE(),112);

   IF @수수료코드 = '' SET @수수료코드 = 'MT00017';   --Acting MP ALLOWANCE(MT00017)

   --1.총액
   --합계(지급액) - 합계(적립지급)
   SELECT @MP적립지금총액 = SUM(CASE WHEN 구분 = 'Allowance적립' THEN 지급액 ELSE 지급액 * -1 END)
     FROM Pay_지급수수료_인명별항목 (NOLOCK)
    WHERE 사원코드 = @사원코드
      AND 수수료코드 = @수수료코드
      AND 보험사코드 = @보험사코드
      AND 지급년월 < @지급년월   --7차월인 경우 당월 지급(적립) 존재함으로
	  AND 구분 NOT IN ('지급','환수')
        ;
   
   RETURN ISNULL(@MP적립지금총액,0);
END


