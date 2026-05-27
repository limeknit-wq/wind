-- =============================================
-- Author:		오종민
-- Create date: 2016.10.27
-- Description:	업로드(자동차) - 자동차 보험사별 신계약(해지) 업로드 데이터 -> 자동차 신계약 업로드 데이터에 반영

-- exec P_CarContractUpload_자동차신계약해지업로드_보험사별_반영 '201608', 'ISR210', 'ADMIN'
-- =============================================
CREATE PROCEDURE [dbo].[P_CarContractUpload_자동차신계약해지업로드_보험사별_반영](
	@업적년월		varchar(6)	= ''
	, @보험사코드	varchar(10)	= ''
	, @등록사원코드	varchar(10)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	create table #계약_자동차신계약업로드(
		업적년월			varchar(6)
		, 보험사코드		varchar(10)
		, 증권번호			varchar(20)
		, 영수일자			varchar(8)
		, 일련번호			numeric(18, 0)
		, 처리일자			varchar(8)
		, 보험개시일자		varchar(8)
		, 보험종기일자		varchar(8)
		, 상품코드			varchar(20)
		, 상품명			varchar(100)
		, 나눔특약			varchar(20)
		, 물건구분			varchar(30)
		, 피보험자			varchar(80)
		, 피보험자주민번호	varchar(15)
		, 계약자			varchar(80)
		, 계약자주민번호	varchar(15)
		, 차량번호			varchar(30)
		, 차량종류			varchar(20)
		, 보험료			numeric(18, 0)	default 0
		, 책임보험료		numeric(18, 0)	default 0
		, 임의보험료		numeric(18, 0)	default 0
		, 비례수수료		numeric(18, 0)	default 0
		, 성과수수료		numeric(18, 0)	default 0
		, 수수료합계		numeric(18, 0)	default 0
		, 마일리지			varchar(100)
		, 배서구분코드		varchar(100)
		, 배서구분			varchar(30)
		, 계약구분			varchar(50)
		, 세부구분			varchar(100)
		, 인수구분			varchar(30)
		, 수수료차등		varchar(20)
		, 결제방법			varchar(30)
		, 납입방법			varchar(30)
		, 영수구분			varchar(30)
		, 납입회차			int				default 0
		, 전보험사명		varchar(50)
		, 할인할증			numeric(18, 3)	default 0.0
		, 모집사용인코드	varchar(20)
		, 모집사원코드		varchar(10)
		, 처리구분			varchar(10)		default '정상'
		, 처리사유			varchar(500)
	)

	create table #계약_자동차신계약업로드_GRP(
		업적년월			varchar(6)
		, 보험사코드		varchar(10)
		, 증권번호			varchar(20)
		, 영수일자			varchar(8)
		, 일련번호			numeric(18, 0)
		, 처리일자			varchar(8)
		, 보험개시일자		varchar(8)
		, 보험종기일자		varchar(8)
		, 상품코드			varchar(20)
		, 상품명			varchar(100)
		, 나눔특약			varchar(20)
		, 물건구분			varchar(30)
		, 피보험자			varchar(80)
		, 피보험자주민번호	varchar(15)
		, 계약자			varchar(80)
		, 계약자주민번호	varchar(15)
		, 차량번호			varchar(30)
		, 차량종류			varchar(20)
		, 보험료			numeric(18, 0)	default 0
		, 책임보험료		numeric(18, 0)	default 0
		, 임의보험료		numeric(18, 0)	default 0
		, 비례수수료		numeric(18, 0)	default 0
		, 성과수수료		numeric(18, 0)	default 0
		, 수수료합계		numeric(18, 0)	default 0
		, 마일리지			varchar(100)
		, 배서구분코드		varchar(100)
		, 배서구분			varchar(30)
		, 계약구분			varchar(50)
		, 세부구분			varchar(100)
		, 인수구분			varchar(30)
		, 수수료차등		varchar(20)
		, 결제방법			varchar(30)
		, 납입방법			varchar(30)
		, 영수구분			varchar(30)
		, 납입회차			int				default 0
		, 전보험사명		varchar(50)
		, 할인할증			numeric(18, 3)	default 0.0
		, 모집사용인코드	varchar(20)
		, 모집사원코드		varchar(10)
		, 처리구분			varchar(10)		default '정상'
		, 처리사유			varchar(500)
	)


	-- 계약 업로드 테이블 모두 삭제(에러 제외)
	delete	a
	from	계약_자동차신계약업로드 as a
	where	업적년월	= @업적년월
	and		보험사코드	= @보험사코드
	and		처리구분	= '정상'
	and		구분		= '해지'


	-- KB손보
	/*
	if @보험사코드 = 'ISR201'
	begin
	end -- end of if @보험사코드 : 'ISR201'
	*/

	-- 동부화재
	/*
	if @보험사코드 = 'ISR202'
	begin
	end -- end of if @보험사코드 : 'ISR202'
	*/

	-- 메리츠화재
	if @보험사코드 = 'ISR205'
	begin
		-- 대상 계약 기본 집계
		insert into #계약_자동차신계약업로드(업적년월, 보험사코드, 증권번호, 영수일자, 일련번호
				, 계약자, 차량번호, 보험료
				, 모집사용인코드, 모집사원코드)
		select	업적년월, a.보험사코드, 증권번호, 영수일자, 일련번호
				, 계약자명, 차량번호, 해약금액 * -1 as 보험료
				, a.사용인코드 as 모집사용인코드, isnull(jc2.사원코드, '203739') as 모집사원코드
		from	계약_자동차신계약해지_메리츠화재 as a (nolock)
				left outer join 사원_사용인코드 as jc2 (nolock)
				on a.보험사코드 = jc2.보험사코드
				and a.사용인코드 = jc2.사용인코드
		where	업적년월		= @업적년월
		and		a.보험사코드	= @보험사코드
		and		a.등록사원코드	= @등록사원코드
		order by 일련번호


		-- 그룹 집계(특별히 합산하는 게 없으므로, 그냥 Insert)
		insert into #계약_자동차신계약업로드_GRP(업적년월, 보험사코드, 증권번호, 영수일자, 일련번호
				, 계약자, 차량번호, 보험료
				, 모집사용인코드, 모집사원코드, 처리구분, 처리사유)
		select	업적년월, 보험사코드, 증권번호, 영수일자, 일련번호
				, 계약자, 차량번호, 보험료
				, 모집사용인코드, 모집사원코드, 처리구분, 처리사유
		from	#계약_자동차신계약업로드
	end -- end of if @보험사코드 : 'ISR205'

	-- 한화손보
	/*
	if @보험사코드 = 'ISR206'
	begin
	end
	*/

	-- 현대해상
	/*
	if @보험사코드 = 'ISR207'
	begin
	end -- end of if @보험사코드 : 'ISR207'
	*/

	-- 흥국화재
	/*
	if @보험사코드 = 'ISR208'
	begin
	end -- end of if @보험사코드 : 'ISR208'
	*/

	-- 롯데손보
	/*
	if @보험사코드 = 'ISR209'
	begin
	end -- end of if @보험사코드 : 'ISR209'
	*/

	-- 삼성화재
	/*
	if @보험사코드 = 'ISR210'
	begin
	end -- end of if @보험사코드 : 'ISR210'
	*/


	-- 계약 업로드 테이블에 Insert
	insert into 계약_자동차신계약업로드(업적년월, 보험사코드, 증권번호, 영수일자, 일련번호
			, 처리일자, 보험개시일자, 보험종기일자, 상품코드, 상품명, 나눔특약, 물건구분
			, 피보험자, 피보험자주민번호, 계약자, 계약자주민번호, 차량번호, 차량종류
			, 보험료, 책임보험료, 임의보험료, 비례수수료, 성과수수료, 수수료합계
			, 마일리지, 배서구분코드, 배서구분, 계약구분, 세부구분, 인수구분, 수수료차등, 결제방법, 납입방법, 영수구분
			, 납입회차, 전보험사명, 할인할증, 모집사용인코드, 모집사원코드
			, 처리구분, 처리사유, 구분, 등록사원코드, 수정사원코드)
	select	업적년월, 보험사코드, 증권번호, 영수일자, 일련번호
			, 처리일자, 보험개시일자, 보험종기일자, 상품코드, 상품명, 나눔특약, 물건구분
			, 피보험자, 피보험자주민번호, 계약자, 계약자주민번호, 차량번호, 차량종류
			, 보험료, 책임보험료, 임의보험료, 비례수수료, 성과수수료, 수수료합계
			, 마일리지, 배서구분코드, 배서구분, 계약구분, 세부구분, 인수구분, 수수료차등, 결제방법, 납입방법, 영수구분
			, 납입회차, 전보험사명, 할인할증, 모집사용인코드, 모집사원코드
			, 처리구분, 처리사유, '해지', @등록사원코드, @등록사원코드
	from	#계약_자동차신계약업로드_GRP
	order by 일련번호
END

