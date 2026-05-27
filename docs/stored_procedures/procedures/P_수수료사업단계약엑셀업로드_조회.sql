

 -- 신전산 MegaNet 반영 완료

-- =============================================
-- Author:		오종민
-- Create date: 2015.12.03
-- Description:	수수료 사업단 계약 엑셀업로드 조회

-- delete from 지급_사업단계약업로드 where 업적년월 = '202001'
-- exec P_수수료사업단계약엑셀업로드_조회 '20151001', '전체', '0000001', '00001'

-- =============================================
CREATE PROCEDURE [dbo].[P_수수료사업단계약엑셀업로드_조회](
	@마감일자		varchar(10)	= ''
	, @검색구분		varchar(4)	= ''
	, @본부코드		varchar(10)	= ''
	, @보험사코드	varchar(10)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

    declare
		@n마감일자		varchar(10) = ''
		, @n보험사코드	varchar(10) = ''

	select @n보험사코드	= case when @검색구분 = '전체'	then '%%' else @보험사코드	+ '%' end

	select @n마감일자 = convert(varchar(8), dateadd(dd, -1, dateadd(mm, 1, left(@마감일자, 6) + '01')), 112);

	select	a.업적년월, a.사원코드
	        , isnull((select 사원명 from 사원마스터 (nolock) where 사원코드 = a.사원코드), '사원코드오류') as 사원명
			, isnull(c.CD_CODE,'오류') as 보험사코드
			, isnull(LTRIM(RTRIM(c.NM_CODE)),a.보험사코드) as 보험사명
			, a.증권번호, a.상품명, a.상품종류, a.보종, a.계약자, a.피보험자, a.차량번호
			, a.계약일자, a.영수일자, a.납입구분, a.납입방법, a.납입회차
			, a.보험료, a.환산보험료, a.초회수수료, a.유지수수료, a.환수수수료
			, a.일반성과, a.자동차비례, a.자동차성과, a.자동차지급율
	into	#tmp결과
	from	지급_사업단계약업로드 a (nolock)
			left outer join SY_HRCODE c (nolock) on c.CD_CODE = a.보험사코드 and c.CL_CODE = 'is01'
	where	a.본부코드 = @본부코드
	and		a.업적년월 = LEFT(@n마감일자,6)
	and		a.보험사코드 like @n보험사코드


	select	업적년월 as 마감월, 사원코드, 사원명, 보험사코드, 보험사명
			, 증권번호, 상품명, 상품종류, 보종, 계약자, 피보험자, 차량번호
			, 계약일자, 영수일자, 납입구분, 납입방법, 납입회차
			, 보험료, 환산보험료, 초회수수료, 유지수수료, 환수수수료
			, 일반성과, 자동차비례, 자동차성과, 자동차지급율
			, (case when 사원명 = '사원코드오류' or 보험사코드 = '보험사코드오류' then 0 else 1 end) as idx
	from	#tmp결과
	order by idx
END
