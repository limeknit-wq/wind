-- =============================================
-- Author:		오종민
-- Create date: 2017.09.08
-- Description:	급여명세표(조직)

-- exec P_수수료리스트3 '201704', '201704', '0000000001', '', '조직', '회사', '재직'
-- =============================================
CREATE PROCEDURE [dbo].[P_수수료리스트3](
	@업적시작년월	varchar(8)	= ''
	, @업적종료년월	varchar(8)	= ''
	, @점포코드		varchar(10)	= ''
	, @사원코드		varchar(10)	= ''
	, @구분			varchar(20)	= ''
	, @권한			varchar(20)	= ''
	, @재직여부		varchar(10)	= '재직'
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
		@n오늘일자					varchar(8)
        , @n조회가능_최종_마감년월	varchar(6)

	select @n오늘일자	= convert(varchar(8), getdate(), 112)
	select @사원코드	= isnull(@사원코드, '')

	if @권한 <> '회사'
	begin
		if @구분 = '개인' -- 시작일자 체크
			select @n조회가능_최종_마감년월 = max(업적년월) from 마감마스터 where 급여개인오픈일 <= @n오늘일자

		if @구분 = '조직'  
			select @n조회가능_최종_마감년월 = max(업적년월) from 마감마스터 where 급여조직오픈일 <= @n오늘일자

		if @n조회가능_최종_마감년월 < @업적시작년월
			select	@업적시작년월 = '999999'
					, @업적종료년월 = '000000' -- 조회불가.

		if @n조회가능_최종_마감년월 < @업적종료년월
			select @업적종료년월 = @n조회가능_최종_마감년월 -- 개인오픈일 이전 max 일자.
	end

	if @재직여부 = '퇴직'
		set @재직여부 = ''

	create table #수수료_집계(
		idx					int				identity
		, 업적년월			varchar(10)
		, 사원코드			varchar(20)
		, 사원명			varchar(30)
		, 직책				varchar(100)
		, 신계약건수		numeric(18, 0)	default 0
		, 신계약보험료		numeric(18, 0)	default 0
		, 유지계약건수		numeric(18, 0)	default 0
		, 유지계약보험료	numeric(18, 0)	default 0
		, 해약건수			numeric(18, 0)	default 0
		, 지급수수료		numeric(18, 0)	default 0
		, 세전지급액		numeric(18, 0)	default 0
		, 세금				numeric(18, 0)	default 0
		, 실지급액			numeric(18, 0)	default 0
		, 재직여부			varchar(10) 
	)

	insert into #수수료_집계(업적년월, 사원코드, 사원명, 직책, 신계약건수, 신계약보험료, 유지계약건수, 유지계약보험료
			, 해약건수, 지급수수료, 세전지급액, 세금, 실지급액, 재직여부)
	select	업적년월, a.사원코드, b.사원명, 직책, 신계약건수, 신계약보험료, 유지계약건수, 유지계약보험료
			, 해약건수, 지급수수료, 세전지급액, 소득세+주민세 as 세금, 실지급액, b.재직여부
	from	수수료집계_사원 as a (nolock)
			
			inner join 사원마스터v as b (nolock)
			on a.사원코드 = b.사원코드

			inner join F_ORG_TopDown_현시점(@점포코드) as c
			on b.직상점포코드 = c.점포코드

	where	업적년월 between @업적시작년월 and @업적종료년월
	and		a.사원코드 like @사원코드 + '%'
	and		b.재직여부 like @재직여부 + '%'
    
	select	업적년월, 사원코드, 사원명, 신계약건수, 신계약보험료, 유지계약건수, 유지계약보험료
			, 해약건수, 지급수수료, 세전지급액, 세금, 실지급액, 재직여부
			, 사원명 + ' (' + 직책 + ')' as 직책명
	from	#수수료_집계 as a
	order by 업적년월 desc, 사원코드
END
