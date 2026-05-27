-- Type: SQL_SCALAR_FUNCTION

-- 신전산 MegaNet 반영 완료

/*************************************************************
                 f_지급_규정정의_표준

  --1.2017.05.18 백성흠
 *************************************************************/
CREATE FUNCTION [dbo].[f_지급_규정정의_표준]
(
	 @계약일자	    varchar(8)
	,@본부코드	    varchar(10)
	,@지사코드	    varchar(10)
	,@지점코드	    varchar(10)
	,@보험사구분	varchar(10)
	,@보험사코드	varchar(10)
	,@상품종류		varchar(20)   --보종
	--,@상품명		varchar(200)
	,@납입방법		varchar(20)
	,@수수료직급	varchar(10)
	,@상품구분		varchar(20)   --장기/일반/자동차
	,@규정시작일자	varchar(8)    --사업단별 규정(지급수수료) 시작일자가 상이할 수 있음
)
RETURNS int
AS
BEGIN

	declare 
		 @n상품보종	varchar(20)
		,@n본부코드	varchar(10)
		,@n지사코드	varchar(10)
		,@n지점코드	varchar(10)
		,@n수수료직급 varchar(20)
		,@nSeq		int
		,@nRowCnt	int

	set @nSEQ = 0;

	
	set @계약일자		= isnull(@계약일자,'');
	set @본부코드		= isnull(@본부코드,'');
	set @지사코드		= isnull(@지사코드,'');
	set @지점코드		= isnull(@지점코드,'');	
	set @보험사구분		= isnull(@보험사구분,'');	
	set @보험사코드		= isnull(@보험사코드,'');	
	set @상품종류		= isnull(@상품종류,'');		
	set @납입방법		= isnull(@납입방법,'');	
	set @수수료직급		= isnull(@수수료직급,'');	
	set @상품구분		= isnull(@상품구분,'');
	set @규정시작일자	= isnull(@규정시작일자,'');

	--※보험사별 납입방법 정규화 작업을 하지 않아... 규정 미매칭됨에 따라 우선적으로 '일시납'이 아닌 자료는 모두 '월납' 처리함
	--추후 논의 해야 할 사항임
	IF isnull(@납입방법,'') <> '일시납' SET @납입방법 = '월납';

	--상품구분(일반/자동차 ) -> 납입방법 = 월납 처리함.
	IF isnull(@상품구분,'') IN ('자동차','일반') SET @납입방법 = '월납';

	--※ 계약일자 < @규정시작일자[지급수수료 반영시작 일자] 인 경우에는 상품보종 = '' 처리함
	--※ 지급수수료 반영시작 일자 이전 지급수수료 규정에는 상품보종으로 구분되어 있지 않음(유지수수료에 대한 지급율이므로)
	--※ 표준(푸른에셋사업단) 경우, @규정시작일자(20170401) 이전 계약건도 상품구분이 들어올수 있어 
	--   푸른에셋을 제외한 영업조직만 규정정의하도록 수정 (20180316 정경윤)
	IF (@n본부코드 <> '0000000017') --푸른에셋
	BEGIN
		IF @계약일자 < @규정시작일자 SET @상품종류 = '';
	END 
	--select @n상품보종 = 구분3 from 공용코드 where 대표코드 = '07001' and 구분1 = @보험사구분 and 구분4 = @상품종류
	select @n상품보종 = @상품종류;

	-- Step 1-1 : 영업조직 정의 ----------------------------------------------------------------//시작
	if exists(select	'X' 
			  from		지급_유지규정_표준 (NOLOCK)
			  where		보험사코드 = @보험사코드
			  AND		(@계약일자 BETWEEN 시작일자 AND 종료일자)
			  and		본부 = @본부코드
			  and		지사 = @지사코드
			  and		지점 = @지점코드)
	begin
		select	@n본부코드 = @본부코드
		select	@n지사코드 = @지사코드
		select	@n지점코드 = @지점코드
	end 
	else begin
		select	@nRowCnt = count(*)
		from	지급_유지규정_표준 (NOLOCK)
		where	보험사코드 = @보험사코드
		AND		(@계약일자 BETWEEN 시작일자 AND 종료일자)
		and		본부 = @본부코드

		if @nRowCnt >= 2
		begin
			if exists(select 'X' 
					  from	 지급_유지규정_표준 (NOLOCK)
					  where	 보험사코드 = @보험사코드
					  and    본부 = @본부코드
					  and	 지사 = @지사코드
					  and	 지점 = '')
			begin
				select	@n본부코드 = @본부코드
				select	@n지사코드 = @지사코드
				select	@n지점코드 = ''
			end
			else begin
				select	@n본부코드 = @본부코드
				select	@n지사코드 = ''
				select	@n지점코드 = ''
			end
		end
		else
		begin
			select	@n본부코드 = @본부코드
			select	@n지사코드 = ''
			select	@n지점코드 = ''
		end
	end -- end of Step 1-1
	-- Step 1-1 : 영업조직 정의 ----------------------------------------------------------------//끝

	-- Step 1-2 : 수수료직급 ----------------------------------------------------------------//시작
	set @n수수료직급 = '';
	if exists(select	'X' 
			  from		지급_유지규정_표준 (NOLOCK) 
			  where		보험사코드	= @보험사코드
			  AND		(@계약일자 BETWEEN 시작일자 AND 종료일자)
			  and		본부		= @n본부코드
			  and		수수료직급	= @수수료직급)
	begin
		select	@n수수료직급 = @수수료직급
	end -- end of Step 1-2
	-- Step 1-2 : 수수료직급 ----------------------------------------------------------------//끝
			
    -- 상품명 사용하지 않음
	-- Step 2 : 상품에 대한 규정 찾기 = 있을경우 상품규정 -----------------------------------------//시작
	/*
	if exists(select	'X'
			  from		지급_유지규정_표준 (NOLOCK)
			  where		보험사코드 = @보험사코드
			  AND		(@계약일자 BETWEEN 시작일자 AND 종료일자)
			  and		본부 = @n본부코드
			  and		지사 = @n지사코드
			  and		지점 = @n지점코드
			  and		상품명 = @상품명)
	begin

		select	@nSeq = SEQ
		from	지급_유지규정_표준 (NOLOCK)
		where	보험사코드  = @보험사코드
		AND		(@계약일자 BETWEEN 시작일자 AND 종료일자)
		and		본부		= @n본부코드
		and		지사		= @n지사코드
		and		지점		= @n지점코드
		and		상품명	= @상품명
		and		isnull(납입주기,'')	= @납입방법
		and		isnull(수수료직급,'') = @n수수료직급

		if @nSeq = 0
			select	@nSeq = SEQ
			from	지급_유지규정_표준 (NOLOCK)
			where	보험사코드  = @보험사코드
			AND		(@계약일자 BETWEEN 시작일자 AND 종료일자)
			and		본부		= @n본부코드
			and		지사		= @n지사코드
			and		지점		= @n지점코드
			and		상품명	= @상품명
			and		isnull(납입주기,'')	= ''
			and		isnull(수수료직급,'') = @n수수료직급

		goto rtnSEQ;
	end
	-- Step 2 : 상품에 대한 규정 찾기 = 있을경우 상품규정 -----------------------------------------//끝
   */

	-- Step 3 : 상품보종 ---------------------------------------------------------------------------//시작
	if @nSeq = 0
		select	@nSeq = SEQ
		from	지급_유지규정_표준 (NOLOCK)
		where	보험사코드  = @보험사코드
		AND		(@계약일자 BETWEEN 시작일자 AND 종료일자)
		and		본부		= @n본부코드
		and		지사		= @n지사코드
		and		지점		= @n지점코드
		and		isnull(상품구분,'')	= @n상품보종
		and		isnull(납입주기,'')	= @납입방법
		and		isnull(수수료직급,'') = @n수수료직급

	if @nSeq = 0
		select	@nSeq = SEQ
		from	지급_유지규정_표준 (NOLOCK)
		where	보험사코드  = @보험사코드
		AND		(@계약일자 BETWEEN 시작일자 AND 종료일자)
		and		본부		= @n본부코드
		and		지사		= @n지사코드
		and		지점		= @n지점코드
		and		isnull(상품구분,'')	= @n상품보종
		and		isnull(납입주기,'')	= ''
		and		isnull(수수료직급,'') = @n수수료직급
	-- Step 3 : 상품보종 ---------------------------------------------------------------------------//끝

	-- Step 4 : 영업조직 만 규정 정의 ---------------------------------------------------------------//시작
	if @nSeq = 0
		select	@nSeq = SEQ
		from	지급_유지규정_표준 (NOLOCK)
		where	보험사코드 = @보험사코드
		AND		(@계약일자 BETWEEN 시작일자 AND 종료일자)
		and		본부	   = @n본부코드
		and		지사	   = @n지사코드
		and		지점	   = @n지점코드
		and		isnull(상품구분,'')	= ''
		and		isnull(납입주기,'')	= @납입방법
		and		isnull(수수료직급,'') = @n수수료직급

	if @nSeq = 0
		select	@nSeq = SEQ
		from	지급_유지규정_표준 (NOLOCK)
		where	보험사코드 = @보험사코드
		AND		(@계약일자 BETWEEN 시작일자 AND 종료일자)
		and		본부	   = @n본부코드
		and		지사	   = @n지사코드
		and		지점	   = @n지점코드
		and		isnull(상품구분,'')	= ''
		and		isnull(납입주기,'')	= ''
		and		isnull(수수료직급,'') = @n수수료직급
	-- Step 4 : 영업조직 만 규정 정의 ---------------------------------------------------------------//끝


	--※ 계약일자 < @규정시작일자[지급수수료 반영시작 일자] 인 경우에는 상품보종 = '' 처리함
	--※ 지급수수료 반영시작 일자 이전 지급수수료 규정에는 상품보종으로 구분되어 있지 않음(유지수수료에 대한 지급율이므로)
	
	-- Step 5 : 영업조직 만 규정 정의 ---------------------------------------------------------------//시작

		if (@nSeq = 0 AND @계약일자 < @규정시작일자)
			select	@nSeq = SEQ
			from	지급_유지규정_표준 (NOLOCK)
			where	보험사코드 = @보험사코드
			AND		(@계약일자 BETWEEN 시작일자 AND 종료일자)
			and		본부	   = @n본부코드
			and		지사	   = @n지사코드
			and		지점	   = @n지점코드
			--and		isnull(상품구분,'')	= ''  --지급수수료 규정 시작일자 이전 자료중에서 상품구분값이 필요없는데.. 입력 될 수 있으므로
			and		isnull(납입주기,'')	  = @납입방법
			and		isnull(수수료직급,'') = @n수수료직급
	
	-- Step 5 : 영업조직 만 규정 정의 ---------------------------------------------------------------//끝

    
    -- 2022-11-18, 나진화부장 요청
	-- Step 6 : 표준규정 - 모든 내용 해당안하는 경우에만 처리 --------------------------------------//시작

    -- if (@nSeq = 0 AND @계약일자 >= @규정시작일자 AND isnull(@n상품보종,'') <> '')
    if (@nSeq = 0 AND @계약일자 >= @규정시작일자)
		select	@nSeq = SEQ
		from	지급_유지규정_표준 (NOLOCK)
		where	보험사코드  = @보험사코드
		AND		(@계약일자 BETWEEN 시작일자 AND 종료일자)
		and		본부		= @n본부코드
		and		지사		= @n지사코드
		and		지점		= @n지점코드
		and		isnull(상품구분,'')	= '전상품'
		and		isnull(납입주기,'')	= @납입방법
		and		isnull(수수료직급,'') = @n수수료직급

	-- if (@nSeq = 0 AND @계약일자 >= @규정시작일자 AND isnull(@n상품보종,'') <> '')
    if (@nSeq = 0 AND @계약일자 >= @규정시작일자)
		select	@nSeq = SEQ
		from	지급_유지규정_표준 (NOLOCK)
		where	보험사코드  = @보험사코드
		AND		(@계약일자 BETWEEN 시작일자 AND 종료일자)
		and		본부		= @n본부코드
		and		지사		= @n지사코드
		and		지점		= @n지점코드
		and		isnull(상품구분,'')	= '전상품'
		and		isnull(납입주기,'')	= ''
		and		isnull(수수료직급,'') = @n수수료직급

    -- Step 6 : 표준규정 - 모든 내용 해당안하는 경우에만 처리 --------------------------------------//끝

	goto rtnSEQ;

rtnSEQ:
	return @nSeq
END
