-- =============================================
-- Author:		오종민
-- Create date: 2016.07.27
-- Description:	신계약 접수정산(건별) - 일반 보험

-- exec P_NewReceiptionCalcLowData_일반신계약접수정산건별_조회 '2', '0000000001', '접수', '20171201', '20171230', '', NULL
-- =============================================
CREATE PROCEDURE [dbo].[P_NewReceiptionCalcLowData_일반신계약접수정산건별_조회](
	@GBN			varchar(1)	= '2'
	, @점포코드		varchar(10)	= ''
	, @접수상태		varchar(10)	= ''
	, @계약시작일	varchar(8)	= ''
	, @계약종료일	varchar(8)	= ''
	, @보험사코드	varchar(10)	= ''
	, @사원코드		varchar(10)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
		@n본부코드		varchar(10) = ''
		, @n지사코드	varchar(10) = ''
		, @n지점코드	varchar(10) = ''
		, @n팀코드		varchar(10) = ''

	select	@접수상태		= isnull(@접수상태, '')
	select	@보험사코드		= isnull(@보험사코드, '')
	select	@사원코드		= isnull(@사원코드, '')

	-- 해당 검색한 점포의 본부, 지사, 지점, 팀 각 코드 구하기
	select	@n본부코드		= isnull(본부, '')
			, @n지사코드	= isnull(지사, '')
			, @n지점코드	= isnull(지점, '')
			, @n팀코드		= isnull(팀, '')
	from	점포마스터_시점별v
	where	점포코드 = @점포코드
	and		left(@계약종료일, 6) between 시작년월 and 종료년월


	if @GBN = 'A'
	begin
		-- 최종작업일 
		select	'(' + CONVERT(NVARCHAR(22), DATEADD(d, 0, MAX(등록일자)), 120) + ' 현재)' as 최종작업일시
		from	계약_일반계약업로드 as a (nolock)
		where	접수상태 like @접수상태 + '%'
		and		a.영수일자 between @계약시작일 and @계약종료일
	end

	if @GBN = '2'
	begin -- 세번째탭, 일반신계약조회 --------------------------------------
		-- 점포 부분 집계
		select	점포코드, 순서3
		into	#점포
		 from	F_ORG_TopDown('0000000001')
		-- from	F_ORG_TopDown_과거시점조직연동('0000000001', left(@계약종료일, 6))
		order by 순서3

		select	isnull(a.본부명,'') 본부명, isnull(a.단축본부명,'') 단축본부명, isnull(a.지사명,'') 지사명, isnull(a.지점명,'') 지점명
		        , isnull(a.팀명,'') 팀명, isnull(a.본부,'') 본부, isnull(a.지사,'') 지사, isnull(a.지점,'') 지점, isnull(a.팀,'') 팀
				, a.접수상태, a.보험사코드, a.보험사명, a.증권번호
				, a.모집인사용인코드 as 사용인코드, a.모집인사원코드 as 사원코드, isnull(a.모집인사원명, '') as 사원명
				, convert(numeric(18, 0), a.원보험료) as 영수보험료
				, a.계약일자, a.영수일자, a.계약자명, a.상품명, a.보종코드, S2.NM_CODE as 보종명
				, c.순서3, 10 as 순서4, 1 as 건수
		 into	#tmp_계약
		from	계약_일반계약업로드_시점별조직V as a (nolock)

				left outer join #점포 as c on a.직상점포코드 = c.점포코드

				left outer join SY_HRCODE as S2 (nolock)
				on S2.CL_CODE = 'IS22'
				and a.보종코드 = S2.CD_CODE
		where	a.접수상태 like @접수상태 + '%'
		and		a.영수일자 between @계약시작일 and @계약종료일
		and		a.보험사코드 like @보험사코드 + '%'
		and		isnull(a.모집인사원코드,'') like @사원코드 + '%'
		order by 순서3
		--- 기초데이터 생성 완료
   
    
		-- 회사계
		select	'' as 본부명, '회사계' as 단축본부명, '' as 지사명, '' as 지점명, '' as 팀명, '' as 본부, '' as 지사, '' as 지점, '' as 팀
				, '' as 접수상태, '' as 보험사코드, '' as 보험사명, '' as 증권번호
				, '' as 사용인코드, '' as 사원코드, '' as 사원명
				, convert(numeric(18, 0), sum(isnull(영수보험료, 0))) as 영수보험료
				, '' as 계약일자, '' as 영수일자, '' as 계약자명, '' as 상품명, '' as 보종코드, '' as 보종명
				, convert(numeric(18, 0), 0) as 순서3, 0 as 순서4, count(*) as 건수
		into	#회사 -- drop table #회사
		from	#tmp_계약
	    

		-- 본부별
		select	본부명, 단축본부명, '' as 지사명, '' as 지점명, '' as 팀명, 본부, '' as 지사, '' as 지점, '' as 팀
				, '' as 접수상태, '' as 보험사코드, '' as 보험사명, '' as 증권번호
				, '' as 사용인코드, '' as 사원코드, '' as 사원명
				, convert(numeric(18, 0), sum(isnull(영수보험료, 0))) as 영수보험료
				, '' as 계약일자, '' as 영수일자, '' as 계약자명, '' as 상품명, '' as 보종코드, '' as 보종명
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
				, '' as 접수상태, '' as 보험사코드, '' as 보험사명, '' as 증권번호
				, '' as 사용인코드, '' as 사원코드, '' as 사원명
				, convert(numeric(18, 0), sum(isnull(영수보험료, 0))) as 영수보험료
				, '' as 계약일자, '' as 영수일자, '' as 계약자명, '' as 상품명, '' as 보종코드, '' as 보종명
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
				, '' as 접수상태, '' as 보험사코드, '' as 보험사명, '' as 증권번호
				, '' as 사용인코드, '' as 사원코드, '' as 사원명
				, convert(numeric(18, 0), sum(isnull(영수보험료, 0))) as 영수보험료
				, '' as 계약일자, '' as 영수일자, '' as 계약자명, '' as 상품명, '' as 보종코드, '' as 보종명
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
				, '' as 접수상태, '' as 보험사코드, '' as 보험사명, '' as 증권번호
				, '' as 사용인코드, '' as 사원코드, '' as 사원명
				, convert(numeric(18, 0), sum(isnull(영수보험료, 0))) as 영수보험료
				, '' as 계약일자, '' as 영수일자, '' as 계약자명, '' as 상품명, '' as 보종코드, '' as 보종명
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
			select * from #본부 where 순서3 <> 0
			union  
			select * from #지사 where 순서3 <> 0
			union  
			select * from #지점 where 순서3 <> 0
			union  
			select * from #팀 where 순서3 <> 0
			union
			select * from #회사
			union
			select * from #tmp_계약 where 본부 like @n본부코드 + '%' and isnull(지사,'') like @n지사코드 + '%' and isnull(지점,'') like @n지점코드 + '%' and isnull(팀,'') like @n팀코드 + '%'
		) AA
		order by 순서3, 순서4
	end
END
