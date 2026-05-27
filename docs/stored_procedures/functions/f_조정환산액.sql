-- Type: SQL_SCALAR_FUNCTION
 
-- select dbo.f_조정환산액('20141001','00001','종신','',25000000,20000000,'00011','')
create FUNCTION [dbo].[f_조정환산액](
  @계약일자	  varchar(10),
  @보험사코드 varchar(10),
  @상품구분	  varchar(20),
  @상품명	  varchar(200),
  @환산보험료 float,
  @보험료	  float,
  @본부코드	  varchar(10),
  @지사코드   varchar(10)
)
RETURNS float
AS
BEGIN

  declare @조정환산 float, @기준금액 float

  select @상품구분 = 구분1 from 공용코드 where 대표코드 = '05060' and 상세명칭 = @상품구분 

  -- 지사레벨
  select @조정환산 = FLOOR(isnull((select case 지급기준 when '보험료'   then @보험료*조정율/100. 
                                                        when '원수환산' then @환산보험료*조정율/100. 
														else 0 end
                                     from 수수료환산규정(nolock) 
                                    where 본부			= @본부코드 
									  and 지사	        = @지사코드
									  and 보험사코드	= @보험사코드
									  and 상품구분		= isnull(@상품구분,'')
									  and 상품명		= @상품명 
									  and @계약일자 between 시작일자 and 종료일자 ),0)) 

  if @조정환산 = 0
  select @조정환산 = FLOOR(isnull((select case 지급기준 when '보험료'   then @보험료*조정율/100. 
                                                        when '원수환산' then @환산보험료*조정율/100. 
														else 0 end
                                     from 수수료환산규정(nolock) 
                                    where 본부			= @본부코드
									  and 지사          = @지사코드 
									  and 보험사코드	= @보험사코드 
									  and 상품구분		= isnull(@상품구분,'')
									  and 상품명		= '' 
									  and @계약일자 between 시작일자 and 종료일자),0)) 

  -- 본부레벨
  if @조정환산 = 0
  select @조정환산 = FLOOR(isnull((select case 지급기준 when '보험료'   then @보험료*조정율/100. 
                                                        when '원수환산' then @환산보험료*조정율/100. 
														else 0 end
                                     from 수수료환산규정(nolock) 
                                    where 본부			= @본부코드 
									  and 보험사코드	= @보험사코드
									  and 상품구분		= isnull(@상품구분,'')
									  and 상품명		= @상품명 
									  and @계약일자 between 시작일자 and 종료일자 ),0)) 

  if @조정환산 = 0
  select @조정환산 = FLOOR(isnull((select case 지급기준 when '보험료'   then @보험료*조정율/100. 
                                                        when '원수환산' then @환산보험료*조정율/100. 
														else 0 end
                                     from 수수료환산규정(nolock) 
                                    where 본부			= @본부코드 
									  and 보험사코드	= @보험사코드 
									  and 상품구분		= isnull(@상품구분,'')
									  and 상품명		= '' 
									  and @계약일자 between 시작일자 and 종료일자),0)) 

  RETURN @조정환산

END



--select * from 계약마스터2V where 증권번호 = '6065962526'


