-- =============================================
-- Author:		오종민
-- Create date: 2015.10.22
-- Description:	수수료계약 엑셀업로드 조회

-- select * from 수수료계약업로드 where 적용월 = '201606' and 지급구분 = '0000016' order by 시스템일자 desc

-- delete from 수수료계약업로드 where 적용월 = '201509' and 지급구분 = '0000016'
-- exec P_수수료계약엑셀업로드_조회 '20160731', '전체', '0000001', '', '', '', 'undefined' 
-- exec P_수수료계약엑셀업로드_조회 '20160731', '전체', '0000001', '', '', '', '' 
-- exec P_수수료계약엑셀업로드_조회 '20170701', '보험사', '0000001', '', '', '', '00002' 
-- exec P_조직트리 '130001'
--  exec P_수수료계약엑셀업로드_조회 '20161101', '보험사', '0000016', '', '', '', '00001' 
--  exec P_수수료계약엑셀업로드_조회 '20161001', '보험사', '0000012', '', '', '', '' 
-- =============================================
CREATE PROCEDURE [dbo].[P_수수료계약엑셀업로드_조회](
@마감월			varchar(8)		= ''
, @검색구분		varchar(4)		= ''
, @본부코드		varchar(20)		= ''
, @지사코드		varchar(20)		= ''
, @지점코드		varchar(20)		= ''
, @팀코드		varchar(20)		= ''
, @보험사코드	varchar(15)		= ''
)
AS
BEGIN
	SET NOCOUNT ON;
	--select @보험사코드 = case when @보험사코드	= 'undefined' then '' else '%' + @보험사코드		+ '%' end

	declare
		@n마감월		varchar(8)
		, @n본부코드	varchar(20)
		, @n지사코드	varchar(20)
		, @n지점코드	varchar(20)
		, @n팀코드		varchar(20)
		, @n보험사코드	varchar(15)

	select @n본부코드	= case when @본부코드	= ''		then '%%' else  @본부코드	+ '%' end
	select @n지사코드	= case when @지사코드	= ''		then '%%' else  @지사코드	+ '%' end
	select @n지점코드	= case when @지점코드	= ''		then '%%' else  @지점코드	+ '%' end
	select @n팀코드		= case when @팀코드		= ''		then '%%' else  @팀코드		+ '%' end
	select @n보험사코드 = case when @검색구분	= '전체'	then '%%' else  @보험사코드	+ '%' end

	select @n마감월 = convert(varchar(8), dateadd(dd, -1, dateadd(mm, 1, left(@마감월, 6) + '01')), 112)

	print @n마감월

	if @본부코드 <> '0000000012' --2018.01.09 메가웰스('0000012') 조회조건 제외 
	begin 
		if not exists (select 'X' from 수수료계약업로드 (nolock) where 지급구분 = @본부코드 and 적용월 = left(@n마감월, 6))
		begin

			exec P_지급수수료계산_계약조회 @n마감월,@본부코드,@보험사코드;
			return;
		end
	end 
	
	select a.적용월 as 마감월, a.수수료직급 as 구분
	       , a.수금사원 as 사원코드
		   , isnull(b.사원명, '오류') as 사원명
	       , isnull(c.CD_CODE, '오류') as 보험사코드
		   , isnull(c.NM_CODE, a.보험사) as 보험사명
	       , a.증권번호 ,a.상품명 ,a.계약자 , a.계약일자
           , a.분급회차 as 회차, a.보험료, a.환산보험료, a.상품종류 as 상품보종
           , a.환수수수료 , a.지급구분
		   , b.사업단명 본부명, b.본부명 지사명, b.지점명, b.센터명 ,b.팀명 
		   , a.수납구분 , a.계약구분 , a.납입방법 , a.납기
	  into #tmp결과
	  from 수수료계약업로드 a (nolock)
	       left outer join 사원마스터V b (nolock) on a.수금사원 = b.사원코드
		   left outer join SY_HRCODE c (nolock) on C.CL_CODE = 'IS01' AND C.CD_CODE = a.보험사
	 where a.본부코드 = @본부코드
	   and a.적용월 = left(@n마감월, 6)
	   and a.보험사 like @n보험사코드


	select 마감월, 구분, 사원코드, 사원명, 보험사코드, 보험사명
	       , 증권번호 ,상품명 ,계약자 ,계약일자
           , 회차, 보험료, 환산보험료, 상품보종, 환수수수료, 지급구분 , 수납구분 ,계약구분 ,납입방법 ,납기
		   , case when 사원명 = '오류' or 보험사코드 = '오류' then 0 else 1 end as idx
	  from #tmp결과
     order by idx
END