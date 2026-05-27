-- Type: SQL_SCALAR_FUNCTION


/******************************************************************
-- 작성일		: 2019.04.11
-- 작성자		: 백성흠
-- 최종수정일   : 
-- 최종수정자   : 
-- 설명			: 커미션 총지급액 계산

--수수료코드
  Commission(MT00001), Commission적립(MT00023), Commission적립지급(MT00024)

-- select dbo.UFN_GET_커미션총지급총액('001117','201903','ISR112','0012352060','MT00001','지급')
******************************************************************/ 
CREATE FUNCTION [dbo].[UFN_GET_커미션총지급총액]
(
 @사원코드 	   AS  VARCHAR(10) = ''
,@지급년월	   AS  VARCHAR(6)  = ''
,@보험사코드   AS  VARCHAR(10) = ''
,@증권번호     AS  VARCHAR(30) = ''
,@수수료코드   AS  VARCHAR(10) = ''  --Commission(MT00001)
,@구분         AS  VARCHAR(20) = ''  --'지급','환수','적립','적립지급'
)
RETURNS NUMERIC(18,0)
AS
BEGIN
    DECLARE  @커미션지급총액 NUMERIC(18,0) = 0;

   --업적년월 없을 경우 오늘날자 기준
   IF @지급년월 = '' SET @지급년월 = CONVERT(VARCHAR(6),GETDATE(),112);

   IF @수수료코드 = '' SET @수수료코드 = 'MT00001';   --Commission(MT00001)

   --1.총액
   --합계(지급액) - 합계(적립지급)
   IF @구분 = '지급'
   BEGIN
        SELECT @커미션지급총액 = ISNULL(SUM(지급액),0)
          FROM Pay_지급수수료_증권번호별항목 (NOLOCK)
         WHERE 증권번호 = @증권번호
		   AND 보험사코드 = @보험사코드
		   AND 사원코드 = @사원코드
           AND 수수료코드 IN ('MT00001','MT00024')
		   AND 지급년월 <= @지급년월
   END
   ELSE IF @구분 = '적립'
   BEGIN
        SELECT @커미션지급총액 = ISNULL(SUM(지급액),0)
          FROM Pay_지급수수료_증권번호별항목 (NOLOCK)
         WHERE 증권번호 = @증권번호
		   AND 보험사코드 = @보험사코드
		   AND 사원코드 = @사원코드
           AND 수수료코드 = @수수료코드  --MT00023
		   AND 지급년월 <= @지급년월
   END
   ELSE IF @구분 = '적립지급'
   BEGIN
        SELECT @커미션지급총액 = ISNULL(SUM(지급액),0)
          FROM Pay_지급수수료_증권번호별항목 (NOLOCK)
         WHERE 증권번호 = @증권번호
		   AND 보험사코드 = @보험사코드
		   AND 사원코드 = @사원코드
           AND 수수료코드 = @수수료코드  --MT00024
		   AND 지급년월 <= @지급년월
   END
   ELSE IF @구분 = '해지'  --100% 환수시 적립금도 환수처리함
   BEGIN
        SELECT @커미션지급총액 = ISNULL(SUM(지급액),0)
          FROM Pay_지급수수료_증권번호별항목 (NOLOCK)
         WHERE 증권번호 = @증권번호
		   AND 보험사코드 = @보험사코드
		   AND 사원코드 = @사원코드
           AND 수수료코드 IN ('MT00001','MT00024','MT00023')
		   AND 지급년월 <= @지급년월
   END
  IF @커미션지급총액 < 0 SET @커미션지급총액 = 0;
     
   RETURN ISNULL(@커미션지급총액,0);
END


