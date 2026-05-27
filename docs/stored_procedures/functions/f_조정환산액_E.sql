-- Type: SQL_SCALAR_FUNCTION


-- select dbo.f_조정환산액_E('20200428','ISR102','종신','(무) 간편가입 알행종 플러스 종신보험(해지환급금 일부지급형)(2001)(1종:기본형1형:간편심사형)',1918924,515840,'10','월납','0000000008','0000000028')
CREATE FUNCTION [dbo].[f_조정환산액_E](
  @계약일자	  varchar(10),
  @보험사코드 varchar(10),
  @보험사구분 varchar(10),
  @상품구분	  varchar(20),
  @상품명	  varchar(200),
  @환산보험료 float,
  @보험료	  float,
  @납입기간   int,
  @납입주기   varchar(10),
  @본부코드	  varchar(10),   -- 사업단
  @지사코드   varchar(10)    -- 본부
)
RETURNS float
AS
BEGIN

  declare 
	 @조정환산	numeric(18)
	,@기준금액	numeric(18)
	,@n보험료	numeric(18,2)
	,@n환산보험료 numeric(18,2)

  set @조정환산	= 0;
  set @기준금액	= 0;
  set @n보험료 = 0;
  set @n환산보험료 =0;

  if @납입주기 = '' set @납입주기='월납'


  if @납입주기 = '일시납'
  begin
	  RETURN 0
  end

  SET @보험사구분 = CASE WHEN @보험사구분 = 'L' THEN '생보'
						 WHEN @보험사구분 = 'N' THEN '손보'
						 ELSE @보험사구분
					END


  select @n보험료 = case when @납입주기='월납' then @보험료
						 when @납입주기='년납' then @보험료/12
						 when @납입주기='2월납' then @보험료/2
						 when @납입주기='3월납' then @보험료/3
						 when @납입주기='6월납' then @보험료/6
						 else @보험료
		            end

  select @n환산보험료 = case when @납입주기='월납' then @환산보험료
						 when @납입주기='년납' then @환산보험료/12
						 when @납입주기='2월납' then @환산보험료/2
						 when @납입주기='3월납' then @환산보험료/3
						 when @납입주기='6월납' then @환산보험료/6
						 else @환산보험료
		            end

  set @납입주기='월납'

  --기존 로직
  --select @상품구분 = 구분3 from 공용코드 with (nolock, index(idx_공용코드_대표코드_구분4))  where 대표코드 = '07001' and 구분4 = @상품구분 

  -- 2022.05.11 조경미과장 요청: 22년 4월 계약부터 문자관계5로 변경 및 보험사구분에 따라 조정률 셋팅
  IF @본부코드 <> '0000000008' OR (@계약일자 < '20220401' AND @본부코드 = '0000000008')
  BEGIN
	  --신전산(메가넷) : 중분류
	  SELECT @상품구분 = LTRIM(RTRIM(STR_RELATION3))
		FROM SY_HRCODE (NOLOCK)
	   WHERE CL_CODE = 'IS22' AND CD_CODE <> '*'
		AND  LTRIM(RTRIM(STR_RELATION5)) = @상품구분

	  -- 지사레벨
	  select @조정환산 = FLOOR(isnull((select case 지급기준 when '보험료'   then @n보험료*조정율/100. 
															when '원수환산' then @n환산보험료*조정율/100. 
															else 0 end
										 from 수수료환산규정 (nolock) --with (nolock, index(idx_수수료환산규정_시작종료일자)) 
										where 본부			= @본부코드 
										  and 지사	        = @지사코드
										  and 보험사코드	= @보험사코드
										  and 상품구분	= isnull(@상품구분,'')
										  and 상품명		= @상품명 
										  and 납입주기   = @납입주기
										  and @납입기간 between 납입시작 and 납입종료
										  and @계약일자 between 시작일자 and 종료일자 ),0)) 

	  if @조정환산 = 0
		 select @조정환산 = FLOOR(isnull((select case 지급기준 when '보험료'   then @n보험료*조정율/100. 
															when '원수환산' then @n환산보험료*조정율/100. 
															else 0 end
										 from 수수료환산규정 (nolock) --with (nolock, index(idx_수수료환산규정_시작종료일자))  
										where 본부			= @본부코드
										  and 지사          = @지사코드 
										  and 보험사코드	= @보험사코드
										  and 상품구분		= isnull(@상품구분,'')
										  and 상품명		= '' 
										  and 납입주기      = @납입주기
										  and @납입기간 between 납입시작 and 납입종료
										  and @계약일자 between 시작일자 and 종료일자),0)) 

	  -- 본부레벨
	  if @조정환산 = 0
		select @조정환산 = FLOOR(isnull((select case 지급기준 when '보험료'   then @n보험료*조정율/100. 
															when '원수환산' then @n환산보험료*조정율/100. 
															else 0 end
										 from 수수료환산규정 (nolock) --with (nolock, index(idx_수수료환산규정_시작종료일자))  
										where 본부			= @본부코드 
										  and 보험사코드	= @보험사코드
										  and 상품구분		= isnull(@상품구분,'')
										  and 상품명		= @상품명 
										  and 납입주기      = @납입주기
										  and @납입기간 between 납입시작 and 납입종료
										  and @계약일자 between 시작일자 and 종료일자 ),0)) 

	  if @조정환산 = 0
			select @조정환산 = FLOOR(isnull((select case 지급기준 when '보험료'   then @n보험료*조정율/100. 
															when '원수환산' then @n환산보험료*조정율/100. 
															else 0 end
										 from 수수료환산규정 (nolock) --with (nolock, index(idx_수수료환산규정_시작종료일자)) 
										where 본부			= @본부코드 
										  and 보험사코드	= @보험사코드
										  and 상품구분		= isnull(@상품구분,'')
										  and 상품명		= '' 
										  and 납입주기      = @납입주기
										  and @납입기간 between 납입시작 and 납입종료
										  and @계약일자 between 시작일자 and 종료일자),0)) 
  END
  ELSE 
  BEGIN
	-- 지사레벨
	 select @조정환산 = FLOOR(isnull((select case 지급기준 when '보험료'   then @n보험료*조정율/100. 
														when '원수환산' then @n환산보험료*조정율/100. 
														else 0 end
									 from 수수료환산규정 (nolock) --with (nolock, index(idx_수수료환산규정_시작종료일자)) 
									where 본부			= @본부코드 
									  and 지사	        = @지사코드
									  and 보험사구분	= @보험사구분
									  and isnull(보험사코드,'')	= ''
									  and 상품구분	= isnull(@상품구분,'')
									  and 상품명		= @상품명 
									  and 납입주기   = @납입주기
									  and @납입기간 between 납입시작 and 납입종료
									  and @계약일자 between 시작일자 and 종료일자 ),0)) 
  --
	 if @조정환산 = 0
	 select @조정환산 = FLOOR(isnull((select case 지급기준 when '보험료'   then @n보험료*조정율/100. 
														when '원수환산' then @n환산보험료*조정율/100. 
														else 0 end
									 from 수수료환산규정 (nolock) --with (nolock, index(idx_수수료환산규정_시작종료일자))  
									where 본부			= @본부코드
									  and 지사          = @지사코드 
									  and 보험사구분	= @보험사구분
									  and isnull(보험사코드,'')	= ''
									  and 상품구분		= isnull(@상품구분,'')
									  and 상품명		= '' 
									  and 납입주기      = @납입주기
									  and @납입기간 between 납입시작 and 납입종료
									  and @계약일자 between 시작일자 and 종료일자),0)) 
  --
	 -- 본부레벨
	 if @조정환산 = 0
	select @조정환산 = FLOOR(isnull((select case 지급기준 when '보험료'   then @n보험료*조정율/100. 
														when '원수환산' then @n환산보험료*조정율/100. 
														else 0 end
									 from 수수료환산규정 (nolock) --with (nolock, index(idx_수수료환산규정_시작종료일자))  
									where 본부			= @본부코드 
									  and 보험사구분	= @보험사구분
									  and isnull(보험사코드,'')	= ''
									  and 상품구분		= isnull(@상품구분,'')
									  and 상품명		= @상품명 
									  and 납입주기      = @납입주기
									  and @납입기간 between 납입시작 and 납입종료
									  and @계약일자 between 시작일자 and 종료일자 ),0)) 
  --
	 if @조정환산 = 0
		select @조정환산 = FLOOR(isnull((select case 지급기준 when '보험료'   then @n보험료*조정율/100. 
														when '원수환산' then @n환산보험료*조정율/100. 
														else 0 end
									 from 수수료환산규정 (nolock) --with (nolock, index(idx_수수료환산규정_시작종료일자)) 
									where 본부			= @본부코드 
									  and 보험사구분	= @보험사구분
									  and isnull(보험사코드,'')	= ''
									  and 상품구분		= isnull(@상품구분,'')
									  and 상품명		= '' 
									  and 납입주기      = @납입주기
									  and @납입기간 between 납입시작 and 납입종료
									  and @계약일자 between 시작일자 and 종료일자),0)) 
  
  END



  RETURN @조정환산

END

