-- Type: SQL_SCALAR_FUNCTION


/******************************************************************
-- 작성일		: 2019.03.05
-- 작성자		: 백성흠
-- 최종수정일   : 
-- 최종수정자   : 
-- 설명			: PB1 환수하기 위한 평균 지급율 계산
   PB 1 환수 기준
     : 해촉 전월말 미환수 MC * (PB 최근 지급월 기준) 직줜 6개월 평균 PB 지급율 환수

-- select dbo.UFN_GET_PB1평균지급율('000292','201810','ISR112','MT00002')
******************************************************************/ 
CREATE FUNCTION [dbo].[UFN_GET_PB1평균지급율]
(
 @사원코드 	   AS  VARCHAR(10) = ''
,@지급년월	   AS  VARCHAR(6)  = ''
,@보험사코드   AS  VARCHAR(10) = ''
,@수수료코드   AS  VARCHAR(10) = ''
)
RETURNS FLOAT
AS
BEGIN
    DECLARE  @총건수        FLOAT = 0
	        ,@총지급율      FLOAT = 0
	        ,@PB1평균지급율 FLOAT = 0
	        ,@PB최근지급월  VARCHAR(6) = ''
			,@PB직전6개월   VARCHAR(6) = ''
			;

   --업적년월 없을 경우 오늘날자 기준
   IF @지급년월 = '' SET @지급년월 = CONVERT(VARCHAR(6),GETDATE(),112);

   IF @수수료코드 = '' SET @수수료코드 = 'MT00002';   --DEFAULT VALUE(PB I)

   --1.PB1 가장 최근 지급년월 
   SELECT @PB최근지급월 = MAX(지급년월)
      FROM Pay_지급수수료_인명별항목 (NOLOCK)
     WHERE 사원코드 = @사원코드
	   AND 보험사코드 = @보험사코드
	   AND 지급년월 < @지급년월 
	   AND 수수료코드 = @수수료코드 --PB I
	   AND 구분 IN ('지급','적립','신인성과적립','Risk적립','분급적립','갱신적립')
	   --AND 구분 IN ('지급','신인성과적립')
      ;

   --2.PB직전6개월 설정
   SET @PB직전6개월 = CONVERT(VARCHAR(6),DATEADD(MM, -5, LEFT(@PB최근지급월,6)+'01'), 112);

   --3.최근 6개월내 지급건수 및 지급율 조회
   SELECT @총건수 = ISNULL(COUNT(*),0), @총지급율 = ISNULL(SUM(지급율),0)
     FROM
	      (SELECT 지급년월, SUM(지급율) AS 지급율
             FROM Pay_지급수수료_인명별항목 (NOLOCK)
            WHERE 사원코드 = @사원코드
	          AND 보험사코드 = @보험사코드
	          AND 지급년월 < @지급년월
	          AND 지급년월 BETWEEN @PB직전6개월 AND @PB최근지급월
	          AND 수수료코드 = @수수료코드 --PB I	   
	          AND 구분 IN ('지급','적립','신인성과적립','Risk적립','분급적립','갱신적립')
			GROUP BY 지급년월) AA      ;


   IF @총건수 <> 0  SET @PB1평균지급율 = @총지급율 / @총건수;

   RETURN ISNULL(@PB1평균지급율,0);
END


