-- =============================================
-- Author:		오종민
-- Create date: 2016.07.27
-- Description:	신계약 접수정산(건별) - 자동차 보험

-- exec P_NewReceiptionCalcLowData_자동차신계약_조회 '1', '0000000001', '접수', '20160501', '20160531', '', '', '201605', ''
-- =============================================
CREATE PROCEDURE [dbo].[P_NewReceiptionCalcLowData_자동차신계약접수정산건별_조회](
	@GBN				varchar(1)	= '2'
	, @점포코드			varchar(10)	= ''
	, @접수상태			varchar(10)	= ''
	, @계약시작일		varchar(8)	= ''
	, @계약종료일		varchar(8)	= ''
	, @보험사코드		varchar(10)	= ''
	, @사원코드			varchar(10)	= ''
	, @업적년월			varchar(6)	= ''
	, @차량번호			varchar(30)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
		@n접수상태		varchar(12)
		, @n보험사코드	varchar(12)
		, @n사원코드	varchar(12)
		, @n차량번호	varchar(32)

		, @n본부코드	varchar(10) = ''
		, @n지사코드	varchar(10) = ''
		, @n지점코드	varchar(10) = ''
		, @n팀코드		varchar(10) = ''

	select	@n접수상태		= case when isnull(@접수상태, '')	<> '' then '%' + @접수상태		+ '%' else '%%' end
	select	@n보험사코드	= case when isnull(@보험사코드, '')	<> '' then '%' + @보험사코드	+ '%' else '%%' end
	select	@n사원코드		= case when isnull(@사원코드, '')	<> '' then '%' + @사원코드		+ '%' else '%%' end
	select	@n차량번호		= case when isnull(@차량번호, '')	<> '' then '%' + @차량번호		+ '%' else '%%' end

	select	@계약시작일		= isnull(@계약시작일, '00000000')
	select	@계약종료일		= isnull(@계약종료일, '99991231')

	-- 해당 검색한 점포의 본부, 지사, 지점, 팀 각 코드 구하기
	select	@n본부코드		= isnull(본부, '')
			, @n지사코드	= isnull(지사, '')
			, @n지점코드	= isnull(지점, '')
			, @n팀코드		= isnull(팀, '')
	from	점포마스터_시점별v
	where	점포코드 = @점포코드
	and		@업적년월 between 시작년월 and 종료년월

	if @GBN = 'A'
	begin
		-- 최종작업일 
		select	'(' + CONVERT(NVARCHAR(22), DATEADD(d, 0, MAX(등록일자)), 120) + ' 현재)' as 최종작업일시
		from	계약_자동차신계약업로드 as a (nolock)
		where	a.영수일자 between @계약시작일 and @계약종료일
	end

	if @GBN = '1'
	begin -- 두번째탭, 자동차신계약조회 --------------------------------------
		-- 점포 부분 집계
		select	점포코드, 순서3
		into	#점포
		from	F_ORG_TopDown_과거시점조직연동('0000000001', @업적년월)
		order by 순서3

		select	a.본부명, a.단축본부명, a.지사명, a.지점명, a.팀명, a.본부, a.지사, a.지점, a.팀
				, a.보험사코드, a.보험사명, a.증권번호
				, a.모집사용인코드 as 사용인코드, a.모집사원코드 as 사원코드, a.모집사원명 as 사원명	
				, a.처리일자, a.보험개시일자, a.보험종기일자, a.영수일자
				, a.상품명, a.나눔특약, a.물건구분, a.피보험자 as 피보험자명, a.계약자 as 계약자명
				, a.차량번호, a.차량종류
				, convert(numeric(18, 0), a.보험료) as 영수보험료
				, convert(numeric(18, 0), a.책임보험료) as 책임보험료
				, convert(numeric(18, 0), a.임의보험료) as 임의보험료
				, a.마일리지, a.배서구분코드, a.계약구분, a.인수구분
				, a.수수료차등, a.결제방법, a.납입방법, a.영수구분
				, a.납입회차, a.전보험사명
				, convert(numeric(18, 3), a.할인할증) as 할인할증
				, c.순서3, 10 as 순서4, 1 as 건수
		into	#tmp_계약
		from	계약_자동차신계약업로드_시점별조직V as a (nolock)

				left outer join #점포 as c
				on a.직상점포코드 = c.점포코드

				left outer join 계약마스터_자동차 as G (nolock)
				on a.보험사코드 = G.보험사코드
				and a.증권번호 = G.증권번호
		where	--a.업적년월 = @업적년월
			a.영수일자 between @계약시작일 and @계약종료일
		and		a.보험사코드 like @n보험사코드
		and		a.모집사원코드 like @n사원코드
		order by 순서3
		--- 기초데이터 생성 완료


		-- 회사계
		select	'' as 본부명, '회사계' as 단축본부명, '' as 지사명, '' as 지점명, '' as 팀명, '' as 본부, '' as 지사, '' as 지점, '' as 팀
				, '' as 보험사코드, '' as 보험사명, '' as 증권번호
				, '' as 사용인코드, '' as 사원코드, '' as 사원명
				, '' as 처리일자, '' as 보험개시일자, '' as 보험종기일자, '' as 영수일자
				, '' as 상품명, '' as 나눔특약, '' as 물건구분, '' as 피보험자명, '' as 계약자명
				, '' as 차량번호, '' as 차량종류
				, convert(numeric(18, 0), sum(영수보험료)) as 영수보험료
				, convert(numeric(18, 0), sum(책임보험료)) as 책임보험료
				, convert(numeric(18, 0), sum(임의보험료)) as 임의보험료
				, '' as 마일리지, '' as 배서구분코드, '' as 계약구분, '' as 인수구분
				, '' as 수수료차등, '' as 결제방법, '' as 납입방법, '' as 영수구분
				, '' as 납입회차, '' as 전보험사명
				, 0.000 as 할인할증
				, convert(numeric(18, 0), 0) as 순서3, 0 as 순서4, count(*) as 건수
		into	#회사 -- drop table #회사
		from	#tmp_계약


		-- 본부별
		select	본부명, 단축본부명, '' as 지사명, '' as 지점명, '' as 팀명, 본부, '' as 지사, '' as 지점, '' as 팀
				, '' as 보험사코드, '' as 보험사명, '' as 증권번호
				, '' as 사용인코드, '' as 사원코드, '' as 사원명
				, '' as 처리일자, '' as 보험개시일자, '' as 보험종기일자, '' as 영수일자
				, '' as 상품명, '' as 나눔특약, '' as 물건구분, '' as 피보험자명, '' as 계약자명
				, '' as 차량번호, '' as 차량종류
				, convert(numeric(18, 0), sum(영수보험료)) as 영수보험료
				, convert(numeric(18, 0), sum(책임보험료)) as 책임보험료
				, convert(numeric(18, 0), sum(임의보험료)) as 임의보험료
				, '' as 마일리지, '' as 배서구분코드, '' as 계약구분, '' as 인수구분
				, '' as 수수료차등, '' as 결제방법, '' as 납입방법, '' as 영수구분
				, '' as 납입회차, '' as 전보험사명
				, 0.000 as 할인할증
				, convert(numeric(18, 0), 0) as 순서3, 1 as 순서4, count(*) as 건수
		into	#본부 -- drop table #본부
		from	#tmp_계약
		where	본부 like @n본부코드 + '%'
		group by 본부명, 단축본부명, 본부

		update	a
		set		순서3 = b.순서3
		from	#본부 as a
				inner join #점포 as b (nolock)
				on a.본부 = b.점포코드


		-- 지사별
		select	본부명, 단축본부명, 지사명, '' as 지점명, '' as 팀명, 본부, 지사, '' as 지점, '' as 팀
				, '' as 보험사코드, '' as 보험사명, '' as 증권번호
				, '' as 사용인코드, '' as 사원코드, '' as 사원명
				, '' as 처리일자, '' as 보험개시일자, '' as 보험종기일자, '' as 영수일자
				, '' as 상품명, '' as 나눔특약, '' as 물건구분, '' as 피보험자명, '' as 계약자명
				, '' as 차량번호, '' as 차량종류
				, convert(numeric(18, 0), sum(영수보험료)) as 영수보험료
				, convert(numeric(18, 0), sum(책임보험료)) as 책임보험료
				, convert(numeric(18, 0), sum(임의보험료)) as 임의보험료
				, '' as 마일리지, '' as 배서구분코드, '' as 계약구분, '' as 인수구분
				, '' as 수수료차등, '' as 결제방법, '' as 납입방법, '' as 영수구분
				, '' as 납입회차, '' as 전보험사명
				, 0.000 as 할인할증
				, convert(numeric(18, 0), 0) as 순서3, 2 as 순서4, count(*) as 건수
		into	#지사 -- drop table #지사
		from	#tmp_계약
		where	본부 like @n본부코드 + '%'
		and		지사 like @n지사코드 + '%'
		group by 본부명, 단축본부명, 지사명, 본부, 지사

		update	a
		set		순서3 = b.순서3
		from	#지사 as a
				inner join #점포 as b (nolock)
				on a.지사 = b.점포코드


		-- 지점별
		select	본부명, 단축본부명, 지사명, 지점명, '' as 팀명, 본부, 지사, 지점, '' as 팀
				, '' as 보험사코드, '' as 보험사명, '' as 증권번호
				, '' as 사용인코드, '' as 사원코드, '' as 사원명
				, '' as 처리일자, '' as 보험개시일자, '' as 보험종기일자, '' as 영수일자
				, '' as 상품명, '' as 나눔특약, '' as 물건구분, '' as 피보험자명, '' as 계약자명
				, '' as 차량번호, '' as 차량종류
				, convert(numeric(18, 0), sum(영수보험료)) as 영수보험료
				, convert(numeric(18, 0), sum(책임보험료)) as 책임보험료
				, convert(numeric(18, 0), sum(임의보험료)) as 임의보험료
				, '' as 마일리지, '' as 배서구분코드, '' as 계약구분, '' as 인수구분
				, '' as 수수료차등, '' as 결제방법, '' as 납입방법, '' as 영수구분
				, '' as 납입회차, '' as 전보험사명
				, 0.000 as 할인할증
				, convert(numeric(18, 0), 0) as 순서3, 3 as 순서4, count(*) as 건수
		into	#지점 -- drop table #지점
		from	#tmp_계약
		where	본부 like @n본부코드 + '%'
		and		지사 like @n지사코드 + '%'
		and		지점 like @n지점코드 + '%'
		group by 본부명, 단축본부명, 지사명, 지점명, 본부, 지사, 지점

		update	a
		set		순서3 = b.순서3
		from	#지점 as a
				inner join #점포 as b (nolock)
				on a.지점 = b.점포코드


		-- 팀별
		select	본부명, 단축본부명, 지사명, 지점명, 팀명, 본부, 지사, 지점, 팀
				, '' as 보험사코드, '' as 보험사명, '' as 증권번호
				, '' as 사용인코드, '' as 사원코드, '' as 사원명
				, '' as 처리일자, '' as 보험개시일자, '' as 보험종기일자, '' as 영수일자
				, '' as 상품명, '' as 나눔특약, '' as 물건구분, '' as 피보험자명, '' as 계약자명
				, '' as 차량번호, '' as 차량종류
				, convert(numeric(18, 0), sum(영수보험료)) as 영수보험료
				, convert(numeric(18, 0), sum(책임보험료)) as 책임보험료
				, convert(numeric(18, 0), sum(임의보험료)) as 임의보험료
				, '' as 마일리지, '' as 배서구분코드, '' as 계약구분, '' as 인수구분
				, '' as 수수료차등, '' as 결제방법, '' as 납입방법, '' as 영수구분
				, '' as 납입회차, '' as 전보험사명
				, 0.000 as 할인할증
				, convert(numeric(18, 0), 0) as 순서3, 4 as 순서4, count(*) as 건수
		into	#팀 -- drop table #팀
		from	#tmp_계약
		where	본부 like @n본부코드 + '%'
		and		지사 like @n지사코드 + '%'
		and		지점 like @n지점코드 + '%'
		and		팀 like @n팀코드 + '%'
		group by 본부명, 단축본부명, 지사명, 지점명, 팀명, 본부, 지사, 지점, 팀

		update	a
		set		순서3 = b.순서3
		from	#팀 as a
				inner join #점포 as b (nolock)
				on a.팀 = b.점포코드


		-- 최종결과... 
		select *,'1' sup_본부,'1' sup_지사,'1' sup_지점,'1' sup_팀 from (
			select * from #본부
			union  
			select * from #지사
			union  
			select * from #지점
			union  
			select * from #팀
			union
			select * from #회사
			union
			select * from #tmp_계약 where 본부 like @n본부코드 + '%' and isnull(지사,'') like @n지사코드 + '%' and isnull(지점,'') like @n지점코드 + '%' and isnull(팀,'') like @n팀코드 + '%'
		) AA
		order by 순서3, 순서4
	end
END
