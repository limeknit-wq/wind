-- =============================================
-- Author:		오종민
-- Create date: 2017.09.11
-- Description:	지급명세표 상세 조회

/*
	exec P_지급명세표_상세조회 '201709', '151021', '과표'
	exec P_지급명세표_상세조회 '201709', '151021', '원천세기공제'
	exec P_지급명세표_상세조회 '201709', '151021', '기지급공제'
	exec P_지급명세표_상세조회 '201709', '151021', '비과표'
*/

-- =============================================
CREATE PROCEDURE [dbo].[P_지급명세표_상세조회](
	@업적년월	varchar(80)	= ''
	, @사원코드	varchar(10)	= ''
	, @수수료명	varchar(30)	= ''
	,@지급_공제항목 varchar(200) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

	if @수수료명 in ('과표')
	begin
	/*
		select	업적년월, left(convert(varchar(6), dateadd(month, 1, 업적년월+'01'), 112), 6) as 지급월
				, a.본부명, a.지사명, a.지점명, a.팀명, 사원명, a.증권번호, '' as 계약자, '' as 상품명
				, a.수수료구분, a.지급구분,  a.비고, a.지급액
		from	수수료상세_사원V as a (nolock)
		where	a.업적년월	=  @업적년월
		and		a.사원코드	= @사원코드
		and		a.지급구분	like @수수료명 + '%'
		*/
		select	업적년월, @업적년월 as 지급월, 본부명, 지사명,지점명,팀명,수금사원명 as 사원명,		
		        --(case when 해당사원직접반영='Y' then 수금사원명 else 지사장명 end) as 사원명
				  증권번호, '' 계약자, '' 상품명, '' 수수료구분 , 지급_공제항목 지급구분, 비고, 지급액
	 	from	pay_예외처리_수입v as a (nolock)
		where	업적년월			=  @업적년월 
		and		수금사원			= @사원코드
		--and		기지급공제여부		= 'Y'
		and		과표여부			= 'Y'
		and		isnull(지급액,0)	<> 0
		and		지급_공제항목 like @지급_공제항목 + '%'

		union 
		-- 공제건
		select	업적년월, @업적년월 as 지급월, 본부명, 지사명,지점명,팀명,수금사원명 as 사원명,		
		        --(case when 해당사원직접반영='Y' then 수금사원명 else 지사장명 end) as 사원명
				  증권번호, '' 계약자, '' 상품명, '' 수수료구분 , 지급_공제항목 지급구분, 비고, 공제액 * -1  --조회시 음수처리
	 	from	pay_예외처리_수입v as a (nolock)
		where	업적년월			=  @업적년월 
		and		수금사원			= @사원코드
		--and		기지급공제여부		= 'Y'
		and		과표여부			= 'Y'
		and		 isnull(공제액,0) <> 0
		and		지급_공제항목 like @지급_공제항목 + '%'

		union 

		select 업적년월, 업적년월 지급월, 본부명, 지사명, 지점명,팀명, '' 사원명,
		       '' 증권번호, '' 계약자, '' 상품명, 항목구분명 as 수수료구분, 수당항목명 as 지급구분, 비고, 금액 
		from	pay_예외처리_지급v as a (nolock)
		where	업적년월			= @업적년월 
		and		사원코드			=  @사원코드
		and     항목구분 = 'B'   -- 세전수당항목...  
	end
	if @수수료명 in ('비과표')
	begin
	/*
		select	업적년월, left(convert(varchar(6), dateadd(month, 1, 업적년월+'01'), 112), 6) as 지급월
				, a.본부명, a.지사명, a.지점명, a.팀명, 사원명, a.증권번호, '' as 계약자, '' as 상품명
				, a.수수료구분, a.지급구분,  a.비고, a.지급액
		from	수수료상세_사원V as a (nolock)
		where	a.업적년월	=  @업적년월
		and		a.사원코드	= @사원코드
		and		a.지급구분	like @수수료명 + '%'
		*/
		-- 지급액
		select	업적년월, @업적년월 as 지급월, 본부명, 지사명,지점명,팀명,수금사원명 as 사원명,		
		        --(case when 해당사원직접반영='Y' then 수금사원명 else 지사장명 end) as 사원명
				  증권번호, '' 계약자, '' 상품명, '' 수수료구분 , 지급_공제항목 지급구분, 비고, 지급액
	 	from	pay_예외처리_수입v as a (nolock)
		where	업적년월			=  @업적년월 
		and		수금사원			= @사원코드
		--and		기지급공제여부		= 'Y'
		and		과표여부		<>  'Y'
		and		isnull(지급액,0)	<> 0

		union 
		-- 공제액
		select	업적년월, @업적년월 as 지급월, 본부명, 지사명,지점명,팀명,수금사원명 as 사원명,		
		        --(case when 해당사원직접반영='Y' then 수금사원명 else 지사장명 end) as 사원명
				  증권번호, '' 계약자, '' 상품명, '' 수수료구분 , 지급_공제항목 지급구분, 비고, -1 * abs(공제액)
	 	from	pay_예외처리_수입v as a (nolock)
		where	업적년월			=  @업적년월 
		and		수금사원			= @사원코드
		--and		기지급공제여부		= 'Y'
		and		과표여부		<>  'Y'
		and		isnull(공제액,0)	<> 0

		union 

		select 업적년월, 업적년월 지급월, 본부명, 지사명, 지점명,팀명, '' 사원명,
		       '' 증권번호, '' 계약자, '' 상품명, 항목구분명 as 수수료구분,수당항목명 as 지급구분, 비고, 금액 
		from	pay_예외처리_지급v as a (nolock)
		where	업적년월			= @업적년월 
		and		사원코드			=  @사원코드
		and     항목구분 = 'C'   -- 세후...  

	end
	if @수수료명 = '원천세기공제'
	begin
		select	(case when 해당사원직접반영 = 'Y' then 수금사원명 else 지사장명 end) as 사원명
				, 지사명, 지점명, 증권번호, 보험사명, 지급_공제항목 as 지급공제항목, 비고
				, floor((isnull(지급액, 0) - isnull(공제액, 0)) * 1.0 * 3 / 1000) * 10 + floor((isnull(지급액, 0) - isnull(공제액, 0)) * 1.0 * 3 / 10000) * 10 as 공제세액
	  from	pay_예외처리_수입v as a (nolock)
		where	a.업적년월		    =  @업적년월
		and		수금사원			=  @사원코드
		and		과표여부			= 'Y'
		and		원천세공제여부		= 'Y'
		and		isnull(지급액, 0)	<> 0
	end
		 
	if @수수료명 = '기지급공제'
	begin
		select	(case when 해당사원직접반영='Y' then 수금사원명 else 지사장명 end) as 사원명
				, 지사명, 지점명, 증권번호, 보험사명, 지급_공제항목 as 지급공제항목, 비고, 지급액
		from	pay_예외처리_수입v as a (nolock)
		where	업적년월			=  @업적년월 
		and		수금사원			= @사원코드
		and		기지급공제여부		= 'Y'
		and		과표여부			= 'Y'
		and		isnull(지급액,0)	<> 0
	end

	
	if @수수료명 = '수당항목'
	begin
		select	b.수당항목명, a.금액, a.비고
		from	Pay_예외처리_지급 as a (nolock)
				left outer join Pay_예외처리_지급_마스터 as b (nolock)
				on a.항목코드 = b.항목코드
		where	a.업적년월	= @업적년월
		and		사원코드	= @사원코드
	end
END
