-- Type: SQL_SCALAR_FUNCTION


/******************************************************************
-- 작성일		: 2019.03.25
-- 작성자		: 백성흠
-- 최종수정일   : 
-- 최종수정자   : 
-- 설명			: Mentor 조직육성 AA(MT00006) 환수하기 위한 총지급액 계산
   Mentor 조직육성 AA 환수 기준
     : Mentor 위촉 9차월 평가 미달시, 기지급액 50% 환수(1/6씩 환수)

-- select dbo.UFN_GET_Mentor조직육성9차월환수금조회('000936','201811','ISR112','MT00006')
******************************************************************/ 
CREATE FUNCTION [dbo].[UFN_GET_Mentor조직육성9차월환수금조회]
(
 @사원코드 	      AS  VARCHAR(10) = ''  --Mentor
,@지급년월	      AS  VARCHAR(6)  = ''
,@보험사코드      AS  VARCHAR(10) = ''
,@수수료코드      AS  VARCHAR(10) = ''
)
RETURNS FLOAT
AS
BEGIN
    DECLARE  @총지급금액   NUMERIC(18,0) = 0
	        ,@총환수금액   NUMERIC(18,0) = 0

   --업적년월 없을 경우 오늘날자 기준
   IF @지급년월 = '' SET @지급년월 = CONVERT(VARCHAR(6),GETDATE(),112);

   IF @수수료코드 = '' SET @수수료코드 = 'MT00006';   --DEFAULT VALUE(Mentor 조직육성 AA)

   --1.총지급액 조회
   SELECT @총지급금액 = ISNULL(SUM(지급액),0)
     FROM Pay_지급수수료_인명별항목 (NOLOCK)
    WHERE 사원코드 = @사원코드
	  AND 수수료코드 = @수수료코드
	  AND 보험사코드 = @보험사코드
	  AND 지급년월 < @지급년월
      --AND 구분 IN ('지급','환수')
      ;

   --기지급액 50% 환수(1/6씩 환수)   
   IF @총지급금액 <> 0 SET @총환수금액 = ((@총지급금액 * 0.5) / 6.0) * -1;

   RETURN ISNULL(@총환수금액,0);
END



