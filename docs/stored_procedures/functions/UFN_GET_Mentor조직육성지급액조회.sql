-- Type: SQL_SCALAR_FUNCTION


/******************************************************************
-- 작성일		: 2019.03.22
-- 작성자		: 백성흠
-- 최종수정일   : 
-- 최종수정자   : 
-- 설명			: Mentor 조직육성 AA(MT00006) 7차월, 8차월 지급액 계산
     Mentor 조직육성 AA (7차월, 8차월 지급액) 기준
     : 6차월 평가시 반영된 지급액 7,8차월 반영함

-- select dbo.UFN_GET_Mentor조직육성지급액조회('000549','201811','ISR112','MT00006')
******************************************************************/ 
CREATE FUNCTION [dbo].[UFN_GET_Mentor조직육성지급액조회]
(
 @사원코드 	      AS  VARCHAR(10) = ''  --Mentor
,@지급년월	      AS  VARCHAR(6)  = ''
,@보험사코드      AS  VARCHAR(10) = ''
,@수수료코드      AS  VARCHAR(10) = ''
)
RETURNS FLOAT
AS
BEGIN
    DECLARE  @육성지급액   FLOAT = 0
	        ,@이전지급년월 VARCHAR(6) = ''

   --지급년월기준 -1달 (전월) 지급액 없을 경우 오늘날자 기준
   IF @지급년월 = '' SET @지급년월 = CONVERT(VARCHAR(6),GETDATE(),112);

   SET @이전지급년월 = CONVERT(VARCHAR(6),DATEADD(DD,-1,@지급년월+'01'),112);

   IF @수수료코드 = '' SET @수수료코드 = 'MT00006';   --DEFAULT VALUE(Mentor 조직육성 AA)

   --1.지급년월기준 -1달 (전월) 지급액 조회
   SELECT @육성지급액 = ISNULL(지급액,0)
     FROM Pay_지급수수료_인명별항목 (NOLOCK)
    WHERE 사원코드 = @사원코드
	  AND 수수료코드 = @수수료코드
	  AND 보험사코드 = @보험사코드
	  AND 지급년월 = @이전지급년월
      ;


   RETURN ISNULL(@육성지급액,0);
END




