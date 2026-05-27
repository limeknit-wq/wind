-- Type: SQL_SCALAR_FUNCTION


/******************************************************************
-- 작성일		: 2019.03.22
-- 작성자		: 백성흠
-- 최종수정일   : 
-- 최종수정자   : 
-- 설명			: Mentor 조직육성 AA(MT00006) 환수하기 위한 총지급액 계산
   Mentor 조직육성 AA 환수 기준
     : Mentor 위촉 12차월 이내 해촉시, 기지급액 100% 환수

-- select dbo.UFN_GET_Mentor조직육성환수금조회('000549','201811','ISR112','MT00006')
******************************************************************/ 
CREATE FUNCTION [dbo].[UFN_GET_Mentor조직육성환수금조회]
(
 @사원코드 	      AS  VARCHAR(10) = ''  --Mentor
,@지급년월	      AS  VARCHAR(6)  = ''
,@보험사코드      AS  VARCHAR(10) = ''
,@수수료코드      AS  VARCHAR(10) = ''
)
RETURNS FLOAT
AS
BEGIN
    DECLARE  @총환수금액   FLOAT = 0

   --업적년월 없을 경우 오늘날자 기준
   IF @지급년월 = '' SET @지급년월 = CONVERT(VARCHAR(6),GETDATE(),112);

   IF @수수료코드 = '' SET @수수료코드 = 'MT00006';   --DEFAULT VALUE(Mentor 조직육성 AA)

   --1.총환수액 조회
   SELECT @총환수금액 = ISNULL(SUM(지급액),0) * -1
     FROM Pay_지급수수료_인명별항목 (NOLOCK)
    WHERE 사원코드 = @사원코드
	  AND 수수료코드 = @수수료코드
	  AND 보험사코드 = @보험사코드
	  AND 지급년월 < @지급년월
     -- AND 구분 IN ('지급','환수')
      ;

   --환수금액인데 (+)금액일 경우 0 처리
   IF @총환수금액 > 0 SET @총환수금액 = 0

   RETURN ISNULL(@총환수금액,0);
END



