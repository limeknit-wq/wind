-- Type: SQL_SCALAR_FUNCTION




/******************************************************************
-- 작성일		: 2019.04.01
-- 작성자		: 백성흠
-- 최종수정일   : 
-- 최종수정자   : 
-- 설명			: 타생보 Mentoring Bonus 환수하기 위한 평균 지급율 계산
   타생보 Mentoring Bonus 환수 기준
     : 산하 Mentee NMC가 음수(-)일 경우 [(-)NMC * 직전월까지 평균 일정율] 환수

-- select dbo.UFN_GET_타생보MentorBonus평균지급율('000023','000466','201811','ISR112','MT00014')
******************************************************************/ 
CREATE FUNCTION [dbo].[UFN_GET_타생보MentorBonus평균지급율]
(
 @사원코드 	      AS  VARCHAR(10) = ''  --mentor
,@기여자사원코드  AS  VARCHAR(10) = ''  --mentee
,@지급년월	      AS  VARCHAR(6)  = ''
,@보험사코드      AS  VARCHAR(10) = ''
,@수수료코드      AS  VARCHAR(10) = ''
)
RETURNS FLOAT
AS
BEGIN
    DECLARE  @총건수        FLOAT = 0
	        ,@총지급율      FLOAT = 0
	        ,@평균지급율    FLOAT = 0
			;

   --업적년월 없을 경우 오늘날자 기준
   IF @지급년월 = '' SET @지급년월 = CONVERT(VARCHAR(6),GETDATE(),112);

   IF @수수료코드 = '' SET @수수료코드 = 'MT00014';   --DEFAULT VALUE(Mentoring Bonus)

   --1.최근 6개월내 지급건수 및 지급율 조회
   SELECT @총건수 = ISNULL(COUNT(*),0), @총지급율 = ISNULL(SUM(지급율),0)
     FROM
	      (SELECT 지급년월, SUM(지급율) AS 지급율
             FROM Pay_지급수수료_인명별항목 (NOLOCK)
            --WHERE 사원코드 = @사원코드
			--  AND 기여자사원코드 = @기여자사원코드
			WHERE 기여자사원코드 = @기여자사원코드
	          AND 보험사코드 <> 'ISR112'  --메트라이프 제외한 생명보험사
	          AND 지급년월 < @지급년월
	          AND 수수료코드 = @수수료코드  --타생보 Mentoring Bonus
	          AND 구분 IN ('지급','분급적립')
			GROUP BY 지급년월) AA
			;


   IF @총건수 <> 0 SET @평균지급율 = @총지급율 / @총건수;

   RETURN ISNULL(@평균지급율,0);
END




