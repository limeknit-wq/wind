-- =============================================
-- Author:		오종민
-- Create date: 2016.06.29
-- Description:	업로드(자동차) - 자동차 신계약 업로드 -> 계약 데이터에 반영

-- select * from 계약_자동차신계약업로드
-- select * from 계약마스터_자동차
-- exec P_CarContractUpload_자동차신계약업로드_반영 '201707', 'ISR207', 'ADMIN'

-- select * from 계약_자동차신계약업로드 where 업적년월 ='201611' and 보험사코드='ISR201'
-- select * from 계약마스터_자동차 where 증권번호 ='20142375230'
-- =============================================
CREATE PROCEDURE [dbo].[P_CarContractUpload_자동차신계약업로드_반영](
	@업적년월		varchar(6)	= ''
	, @보험사코드	varchar(10)	= ''
	, @등록사원코드	varchar(10)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	create table #자동차신계약업로드(
		업적년월			varchar(6)
		, 계약번호			numeric(18, 0)	default 0
		, 보험사코드		varchar(10)
		, 증권번호			varchar(20)
		, 영수일자			varchar(8)
		, 일련번호			numeric(18, 0)	default 0
		, 보험개시일자		varchar(8)
		, 보험종기일자		varchar(8)
		, 상품명			varchar(100)
		, 물건구분			varchar(30)
		, 피보험자			varchar(80)
		, 계약자			varchar(80)
		, 차량번호			varchar(30)
		, 보험료			numeric(18, 0)	default 0
		, 인수구분			varchar(30)
		, 납입방법			varchar(30)
		, 납입회차			int				default 0
		, 모집사용인코드	varchar(20)
		, 모집사원코드		varchar(10)
	)

	create table #자동차신계약업로드_GRP(
		업적년월			varchar(6)
		, 보험사코드		varchar(10)
		, 증권번호			varchar(20)
		, 영수일자			varchar(8)
		, 일련번호			numeric(18, 0)	default 0
		, 보험개시일자		varchar(8)
		, 보험종기일자		varchar(8)
		, 상품명			varchar(100)
		, 물건구분			varchar(30)
		, 피보험자			varchar(80)
		, 계약자			varchar(80)
		, 차량번호			varchar(30)
		, 보험료			numeric(18, 0)	default 0
		, 인수구분			varchar(30)
		, 납입방법			varchar(30)
		, 납입회차			int				default 0
		, 모집사용인코드	varchar(20)
		, 모집사원코드		varchar(10)
	)


	-- 자동차 신계약 업로드 데이터 집계
	insert into #자동차신계약업로드(업적년월, 보험사코드, 증권번호, 영수일자, 일련번호
			, 보험개시일자, 보험종기일자, 상품명, 물건구분
			, 피보험자, 계약자, 차량번호, 보험료, 인수구분, 납입방법, 납입회차
			, 모집사용인코드, 모집사원코드)
	select	업적년월, 보험사코드, 증권번호, 영수일자, 일련번호
			, 보험개시일자, 보험종기일자, 상품명, 물건구분
			, 피보험자, 계약자, 차량번호, 보험료, 인수구분, 납입방법, 납입회차
			, 모집사용인코드, 모집사원코드
	from	계약_자동차신계약업로드 (nolock)
	where	업적년월	= @업적년월
	and		보험사코드	= @보험사코드

	-- 자동차 신계약 업로드 데이터 그룹 집계
	insert into #자동차신계약업로드_GRP(업적년월, 보험사코드, 증권번호, 영수일자, 일련번호
			, 보험개시일자, 보험종기일자, 상품명, 물건구분, 피보험자, 계약자
			, 차량번호, 보험료, 인수구분, 납입방법, 납입회차
			, 모집사용인코드, 모집사원코드)
	select	업적년월, 보험사코드, 증권번호, min(영수일자) as 영수일자, 0 as 일련번호
			, '' as 보험개시일자, '' as 보험종기일자, '' as 상품명, '' as 물건구분, '' as 피보험자, '' as 계약자
			, '' as 차량번호, sum(보험료) as 보험료, '' as 인수구분, '' as 납입방법, '' as 납입회차
			, '' as 모집사용인코드, '' as 모집사원코드
	from	#자동차신계약업로드
	group by 업적년월, 보험사코드, 증권번호
	order by 증권번호, 영수일자 desc

	-- 자동차 신계약 업로드 그룹 데이터 Update
	-- 가장먼저 발생한 계약 or 배서를 업데이트한다 ,,, 이런식이면 배서가 늦게 발생한쪽 데이터가 더많은경우 안좋음
	update	a
	set		일련번호			= b.일련번호
			, 보험개시일자		= b.보험개시일자
			, 보험종기일자		= b.보험종기일자
			, 상품명			= b.상품명
			, 물건구분			= b.물건구분
			, 피보험자			= b.피보험자
			, 계약자			= b.계약자
			, 차량번호			= b.차량번호
			, 인수구분			= b.인수구분
			, 납입방법			= b.납입방법
			, 납입회차			= b.납입회차
			, 모집사용인코드	= b.모집사용인코드
			, 모집사원코드		= b.모집사원코드
	from	#자동차신계약업로드_GRP as a
			inner join (
				select	a.업적년월, a.보험사코드, a.증권번호, a.영수일자, a.일련번호
						, a.보험개시일자, a.보험종기일자, a.상품명, a.물건구분, a.피보험자, a.계약자
						, a.차량번호, a.인수구분, a.납입방법, a.납입회차
						, a.모집사용인코드, a.모집사원코드
				from	#자동차신계약업로드 as a
						inner join (
							select	업적년월, 보험사코드, 증권번호, min(영수일자) as 영수일자, min(일련번호) as 일련번호
							from	#자동차신계약업로드
							group by 업적년월, 보험사코드, 증권번호
						) as b
						on a.업적년월 = b.업적년월
						and a.보험사코드 = b.보험사코드
						and a.증권번호 = b.증권번호
						and a.일련번호 = b.일련번호
			) as b
			on a.업적년월 = b.업적년월
			and a.보험사코드 = b.보험사코드
			and a.증권번호 = b.증권번호

	-- 보유계약이 있는 경우 Update
	-- 기존 계약일자가 없을경우 무조건 업데이트, 계약일자가 있으면 신계약업로드 영수일자로 배서구분 은 N
	update	a
	set		계약일자		= case	when isnull(a.계약일자, '') <> ''
									then
										a.계약일자
									else
										b.보험개시일자
									end
	,		차량번호		= case	when isnull(a.차량번호, '') = ''
									then
										b.차량번호
									else
										case	when isnull(b.차량번호, '') <> '' and charindex('*', b.차량번호) = 0
												then
													b.차량번호
												else
													a.차량번호
												end
									end
	,		보험시작일자	= case	when isnull(b.보험개시일자, '') <> ''
									then
										b.보험개시일자
									else
										a.보험시작일자
									end
	,		보험종료일자	= case	when isnull(b.보험종기일자, '') <> ''
									then
										b.보험종기일자
									else
										a.보험종료일자
									end
	,		피보험자명		= case	when isnull(a.피보험자명, '') = ''
									then
										b.피보험자
									else
										case	when isnull(b.피보험자, '') <> '' and charindex('*', b.피보험자) = 0
												then
													b.피보험자
												else
													a.피보험자명
												end
									end
	,		계약자명		= case	when isnull(a.계약자명, '') = ''
									then
										b.계약자
									else
										case	when isnull(b.계약자, '') <> '' and charindex('*', b.계약자) = 0	
												then
													b.계약자
												else
													a.계약자명
												end
									end
	,		보험료			= case	when isnull(a.보험료, 0) = 0
									then
										b.보험료
									else
										a.보험료
									end
	,		인수구분		= case	when isnull(b.인수구분, '') <> ''
									then
										b.인수구분
									else
										a.인수구분
									end
	,		납입회차		= case	when isnull(b.납입회차, 0) = 0
									then
										b.납입회차
									else
										a.납입회차
									end
	,		상품명			= case	when isnull(b.상품명, '') <> ''
									then
										b.상품명
									else
										a.상품명
									end
	,		물건구분		= case	when isnull(b.물건구분, '') <> ''
									then
										b.물건구분
									else
										a.물건구분
									end
	,		납입방법		= case	when isnull(b.납입방법, '') <> ''
									then
										b.납입방법
									else
										a.납입방법
									end
	,		수금사원코드	= case	when isnull(b.모집사용인코드, '') <> ''
									then
										b.모집사용인코드
									else
										a.수금사원코드
									end

	from	자동차_계약마스터 as a
			inner join #자동차신계약업로드_GRP as b
			on a.보험사코드 = b.보험사코드
			and a.증권번호 = b.증권번호
	
	-- 보유계약과 매칭되는 계약 건은 집계 테이블에서 삭제
	delete	a
	from	#자동차신계약업로드_GRP as a
			inner join 자동차_계약마스터 as b
			on a.보험사코드 = b.보험사코드
			and a.증권번호 = b.증권번호

	-- 나머지 건들은 보유계약에 Insert
	insert into 자동차_계약마스터(계약일자, 차량번호, 보험사코드, 증권번호
			, 보험시작일자, 보험종료일자, 피보험자명, 계약자명
			, 보험료, 인수구분, 납입회차, 상품명, 물건구분, 납입방법
			, 수금사원코드, 설계사원코드, 등록자)
	select	보험개시일자, 차량번호, 보험사코드, 증권번호
			, 보험개시일자, 보험종기일자, 피보험자, 계약자
			, 보험료, 인수구분, 납입회차, 상품명, 물건구분, 납입방법
			, 모집사원코드, 모집사원코드, @등록사원코드
	from	#자동차신계약업로드_GRP as a
	where	not exists (
				select	'x'
				from	자동차_계약마스터 (nolock)
				where	보험사코드	= a.보험사코드
				and		증권번호	= a.증권번호
			)


	-- 보험사, 증권번호로 매칭되는 항목은 배서에 넣을 데이터에 계약번호 Update
	update	a
	set		계약번호 = b.계약번호
	from	#자동차신계약업로드 as a
			inner join 자동차_계약마스터 as b
			on a.증권번호 = b.증권번호
			and a.보험사코드 =  b.보험사코드
	
	-- 배서내역 해당 계약의 영수일자 같은 것만 지움
	delete	a
	from	자동차_배서 as a
			inner join #자동차신계약업로드 as b
			on a.계약번호 = b.계약번호
			and a.보험사코드 = b.보험사코드
			and a.영수일자 = b.영수일자

	-- 배서내역 Insert
	insert into 자동차_배서(계약번호, 보험사코드, 영수일자, SEQ, 증권번호, 배서구분, 보험료, 등록자)
	select	계약번호, 보험사코드, 영수일자
			, (select isnull(max(SEQ), 0) + 1 from 자동차_배서 where 계약번호 = a.계약번호 and 보험사코드 = a.보험사코드 and 영수일자 = a.영수일자) as SEQ
			, 증권번호, (case when 보험료 >= 0 then '2' else '3' end) as 배서구분
			, 보험료, @등록사원코드
	from	#자동차신계약업로드 as a
	

	drop table #자동차신계약업로드_GRP
	drop table #자동차신계약업로드
END