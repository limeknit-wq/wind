-- Type: SQL_SCALAR_FUNCTION


/******************************************************************
-- 작성일		: 2019.04.04
-- 작성자		: 백성흠
-- 최종수정일   : 
-- 최종수정자   : 
-- 설명			: SpecialSubsidy수수료(HR00004) 환수하기 위한  총환수금액 계산
                  위촉 24차월 이내 해촉시 100%  환수
				  
	위촉 24차월 이내 해촉자인경우 : (지급액 - 총환수액) * -1 환수
	

-- select dbo.UFN_GET_SpecialSubsidy총금액조회('000223','201811','HR00004','지급')
******************************************************************/ 
CREATE FUNCTION [dbo].[UFN_GET_SpecialSubsidy총금액조회]
(
 @사원코드 	      AS  VARCHAR(10) = ''
,@지급년월	      AS  VARCHAR(6)  = ''
,@수수료코드      AS  VARCHAR(10) = ''
,@구분            AS  VARCHAR(10) = ''  --지급/환수
)
RETURNS FLOAT
AS
BEGIN
    DECLARE  @총금액   FLOAT = 0

   --지급년월 없을 경우 오늘날자 기준
   IF @지급년월 = '' SET @지급년월 = CONVERT(VARCHAR(6),GETDATE(),112);

   IF @수수료코드 = '' SET @수수료코드 = 'HR00004';   --DEFAULT VALUE(SpecialSubsidy)

   --1.총금액 조회
   SELECT @총금액 = ISNULL(SUM(확정금액),0)
     FROM Pay_지급수수료_인사 (NOLOCK)
    WHERE 사원코드 = @사원코드
	  AND 수수료코드 = @수수료코드
	  AND 지급년월 < @지급년월
      ;
	 
	 --이인향 : 수기 -150만 입금해서  조정작업함(2019.08.23 백성흠)
    IF (@구분 = '환수' AND @지급년월 = '201908' AND @사원코드 = '001345') SET @총금액 = 9000000;

    IF @구분 = '환수'
	BEGIN	 
	     SET @총금액 = @총금액 * -1; 
         IF @총금액 > 0 SET @총금액 = 0;
    END

    RETURN ISNULL(@총금액,0);
END




