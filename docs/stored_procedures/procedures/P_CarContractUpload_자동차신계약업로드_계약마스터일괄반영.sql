-- =============================================
-- Author:		오종민
-- Create date: 2016.06.29
-- Description:	업로드(자동차) - 자동차 신계약 업로드 -> 계약 데이터에 반영

-- select * from 계약_자동차신계약업로드
-- select * from 계약마스터_자동차
-- exec P_CarContractUpload_자동차신계약업로드_반영 '201608', 'ISR210', 'ADMIN'

-- select * from 계약_자동차신계약업로드 where 업적년월 ='201611' and 보험사코드='ISR201'
-- select * from 계약마스터_자동차 where 증권번호 ='20142375230'

-- =============================================
CREATE PROCEDURE [dbo].[P_CarContractUpload_자동차신계약업로드_계약마스터일괄반영](
	 @등록사원코드	varchar(10)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	create table #자동차신계약업로드(
		업적년월			varchar(6)
		, 보험사코드		varchar(10)
		, 증권번호			varchar(20)
		, 영수일자			varchar(8)
		, 일련번호			numeric(18, 0)	default 0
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
		, 인수구분			varchar(30)
		, 수수료차등		varchar(20)
		, 결제방법			varchar(30)
		, 납입방법			varchar(30)
		, 영수구분			varchar(30)
		, 납입회차			int				default 0
		, 전보험사명		varchar(50)
		, 할인할증			numeric(18, 3)	default 0.000
		, 모집사용인코드	varchar(20)
		, 모집사원코드		varchar(10)
		, 배서여부			varchar(10)
		, 계속보험료여부	varchar(10)
	)

	create table #자동차신계약업로드_GRP(
		업적년월			varchar(6)
		, 보험사코드		varchar(10)
		, 증권번호			varchar(20)
		, 영수일자			varchar(8)
		, 일련번호			numeric(18, 0)	default 0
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
		, 인수구분			varchar(30)
		, 수수료차등		varchar(20)
		, 결제방법			varchar(30)
		, 납입방법			varchar(30)
		, 영수구분			varchar(30)
		, 납입회차			int				default 0
		, 전보험사명		varchar(50)
		, 할인할증			numeric(18, 3)	default 0.000
		, 모집사용인코드	varchar(20)
		, 모집사원코드		varchar(10)
		, 배서여부			varchar(10)
		, 계속보험료여부	varchar(10)
	)


	-- 자동차 신계약 업로드 데이터 집계
	insert into #자동차신계약업로드(업적년월, 보험사코드, 증권번호, 영수일자, 일련번호
			, 처리일자, 보험개시일자, 보험종기일자, 상품코드, 상품명, 나눔특약, 물건구분
			, 피보험자, 피보험자주민번호, 계약자, 계약자주민번호, 차량번호, 차량종류
			, 보험료, 책임보험료, 임의보험료, 비례수수료, 성과수수료, 수수료합계
			, 마일리지, 배서구분코드, 배서구분, 계약구분, 인수구분, 수수료차등
			, 결제방법, 납입방법, 영수구분, 납입회차, 전보험사명, 할인할증
			, 모집사용인코드, 모집사원코드
			, 배서여부, 계속보험료여부)
	select	업적년월, 보험사코드, 증권번호, 영수일자, 일련번호
			, 처리일자, 보험개시일자, 보험종기일자, 상품코드, 상품명, 나눔특약, 물건구분
			, 피보험자, 피보험자주민번호, 계약자, 계약자주민번호, 차량번호
			, case when 보험사코드 = 'ISR210' then replace(차량종류, '제외', '') else 차량종류 end as 차량종류
			, 보험료, 책임보험료, 임의보험료, 비례수수료, 성과수수료, 수수료합계
			, 마일리지, 배서구분코드, 배서구분, 계약구분, replace(인수구분, '등급', '') as 인수구분, 수수료차등
			, 결제방법, 납입방법, 영수구분, 납입회차, 전보험사명, 할인할증
			, 모집사용인코드, 모집사원코드
			, 배서여부, 계속보험료여부
	from	계약_자동차신계약업로드 (nolock)
	--where	업적년월		= @업적년월
	--and		보험사코드		= @보험사코드
	--and		등록사원코드	= @등록사원코드
	WHERE		처리구분		= '정상'

	-- 자동차 신계약 업로드 데이터 그룹 집계
	insert into #자동차신계약업로드_GRP(업적년월, 보험사코드, 증권번호, 영수일자, 일련번호
			, 처리일자, 보험개시일자, 보험종기일자, 상품코드, 상품명, 나눔특약, 물건구분
			, 피보험자, 피보험자주민번호, 계약자, 계약자주민번호, 차량번호, 차량종류
			, 보험료, 책임보험료, 임의보험료
			, 비례수수료, 성과수수료, 수수료합계
			, 마일리지, 배서구분코드, 배서구분, 계약구분, 인수구분, 수수료차등
			, 결제방법, 납입방법, 영수구분, 납입회차, 전보험사명, 할인할증
			, 모집사용인코드, 모집사원코드
			, 배서여부, 계속보험료여부)
	select	업적년월, 보험사코드, 증권번호, min(영수일자) as 영수일자, 0 as 일련번호
			, '' as 처리일자, '' as 보험개시일자, '' as 보험종기일자, '' as 상품코드, '' as 상품명, '' as 나눔특약, '' as 물건구분
			, '' as 피보험자, '' as 피보험자주민번호, '' as 계약자, '' as 계약자주민번호, '' as 차량번호, '' as 차량종류
			, sum(보험료) as 보험료, sum(책임보험료) as 책임보험료, sum(임의보험료) as 임의보험료
			, sum(비례수수료) as 비례수수료, sum(성과수수료) as 성과수수료, sum(수수료합계) as 수수료합계
			, '' as 마일리지, '' as 배서구분코드, '' as 배서구분, '' as 계약구분, '' as 인수구분, '' as 수수료차등
			, '' as 결제방법, '' as 납입방법, '' as 영수구분, '' as 납입회차, '' as 전보험사명, 0.000 as 할인할증
			, '' as 모집사용인코드, '' as 모집사원코드
			, '' as 배서여부, '' as 계속보험료여부
	from	#자동차신계약업로드
	group by 업적년월, 보험사코드, 증권번호
	order by 증권번호, 영수일자 desc

	-- 자동차 신계약 업로드 그룹 데이터 Update
	update	a
	set		일련번호			= b.일련번호
			, 처리일자			= b.처리일자
			, 보험개시일자		= b.보험개시일자
			, 보험종기일자		= b.보험종기일자
			, 상품코드			= b.상품코드
			, 상품명			= b.상품명
			, 나눔특약			= b.나눔특약
			, 물건구분			= b.물건구분
			, 피보험자			= b.피보험자
			, 피보험자주민번호	= b.피보험자주민번호
			, 계약자			= b.계약자
			, 계약자주민번호	= b.계약자주민번호
			, 차량번호			= b.차량번호
			, 차량종류			= b.차량종류
			, 마일리지			= b.마일리지
			, 배서구분코드		= b.배서구분코드
			, 배서구분			= b.배서구분
			, 계약구분			= b.계약구분
			, 인수구분			= b.인수구분
			, 수수료차등		= b.수수료차등
			, 결제방법			= b.결제방법
			, 납입방법			= b.납입방법
			, 영수구분			= b.영수구분
			, 납입회차			= b.납입회차
			, 전보험사명		= b.전보험사명
			, 할인할증			= b.할인할증
			, 모집사용인코드	= b.모집사용인코드
			, 모집사원코드		= b.모집사원코드
			, 배서여부			= b.배서여부
			, 계속보험료여부	= b.계속보험료여부
	from	#자동차신계약업로드_GRP as a
			inner join (
				select	a.업적년월, a.보험사코드, a.증권번호, a.영수일자, a.일련번호
						, a.처리일자, a.보험개시일자, a.보험종기일자, a.상품코드, a.상품명, a.나눔특약, a.물건구분
						, a.피보험자, a.피보험자주민번호, a.계약자, a.계약자주민번호, a.차량번호, a.차량종류
						, a.마일리지, a.배서구분코드, a.배서구분, a.계약구분, a.인수구분, a.수수료차등
						, a.결제방법, a.납입방법, a.영수구분, a.납입회차, a.전보험사명, a.할인할증
						, a.모집사용인코드, a.모집사원코드
						, a.배서여부, a.계속보험료여부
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
	update	a
	set		계약자				= case	when isnull(a.계약자, '') = ''
										then
											b.계약자
										else
											case	when isnull(b.계약자, '') <> '' and charindex('*', b.계약자) = 0	
													then
														b.계약자
													else
														a.계약자
													end
										end
			, 계약자_주민번호	= case	when isnull(a.계약자_주민번호, '') = ''	
										then
											b.계약자주민번호
										else
											case	when isnull(b.계약자주민번호, '') <> '' and charindex('*', b.계약자주민번호) = 0
													then
														b.계약자주민번호
													else
														a.계약자_주민번호
													end
										end
			, 피보험자			= case	when isnull(a.피보험자, '') = ''
										then
											b.피보험자
										else
											case	when isnull(b.피보험자, '') <> '' and charindex('*', b.피보험자) = 0
													then
														b.피보험자
													else
														a.피보험자
													end
										end
			, 피보험자_주민번호	= case	when isnull(a.피보험자_주민번호, '') = ''
										then
											b.피보험자주민번호
										else
											case	when isnull(b.피보험자주민번호, '') <> '' and charindex('*', b.피보험자주민번호) = 0
													then
														b.피보험자주민번호
													else
														a.피보험자_주민번호
													end
										end
			, 계약일자			= case	when isnull(b.영수일자, '') <> ''
										then
											b.영수일자
										else
											a.계약일자
										end
			, 보험료			= case	when isnull(b.보험료, 0) = 0
										then
											a.보험료
										else
											case	when b.보험사코드 = 'ISR202'
													then
														b.보험료
													else
														a.보험료
													end
										end
			, 보험료_책임		= case	when isnull(b.책임보험료, 0) = 0
										then
											a.보험료_책임
										else
											a.보험료_책임
										end
			, 보험료_임의		= case	when isnull(b.임의보험료, 0) = 0
										then
											a.보험료_임의
										else
											a.보험료_임의
										end
			, 차량번호			= case	when isnull(a.차량번호, '') = ''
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
			, 보험개시일자		= case	when isnull(b.보험개시일자, '') <> ''
										then
											b.보험개시일자
										else
											a.보험개시일자
										end
			, 보험종기일자		= case	when isnull(b.보험종기일자, '') <> ''
										then
											b.보험종기일자
										else
											a.보험종기일자
										end
			, 인수구분			= case	when isnull(b.인수구분, '') <> ''
										then
											b.인수구분
										else
											a.인수구분
										end
			, 납입회차			= case	when isnull(b.납입회차, '') <> ''
										then
											b.납입회차
										else
											a.납입회차
										end
			, 납입방법			= case	when isnull(b.납입방법, '') <> ''
										then
											b.납입방법
										else
											a.납입방법
										end
			, 상품명			= case	when isnull(b.상품명, '') <> ''
										then
											b.상품명
										else
											a.상품명
										end
			, 상품코드			= case	when isnull(b.상품코드, '') <> ''
										then
											b.상품코드
										else
											a.상품코드
										end
			, 영수유형			= case	when isnull(b.영수구분, '') <> ''
										then
											b.영수구분
										else
											a.영수유형
										end
			, 결제방법			= case	when isnull(b.결제방법, '') <> ''
										then
											b.결제방법
										else
											a.결제방법
										end

			-- 코드 형태로 가져오는게 필요할듯함 현재 코드랑 맞지 않음
			, 마일리지특약		= case	when isnull(b.마일리지, '') <> ''
										then
											b.마일리지
										else
											a.마일리지특약
										end

			, 차량종류			= case	when isnull(b.차량종류, '') <> ''
										then
											b.차량종류
										else
											a.차량종류
										end
			, 비례수수료		= case	when isnull(b.비례수수료, 0) = 0
										then
											a.비례수수료
										else
											b.비례수수료
										end
			, 성과수수료		= case	when isnull(b.성과수수료, 0) = 0
										then
											a.성과수수료
										else
											b.성과수수료
										end
			, 모집사용인코드	= case	when isnull(b.모집사용인코드, '') <> ''
										then
											b.모집사용인코드
										else
											a.모집사용인코드
										end
			, 모집사원코드		= case	when isnull(b.모집사원코드, '') <> ''
										then
											b.모집사원코드
										else
											a.모집사원코드
										end
		--	, 수정사원코드		= @등록사원코드
			, 수정일자			= getdate()
	from	계약마스터_자동차 as a
			inner join #자동차신계약업로드_GRP as b
			on a.보험사코드 = b.보험사코드
			and a.증권번호 = b.증권번호
	where	b.배서여부			= 'N'
	and		b.계속보험료여부	= 'N'
			

	-- 보유계약과 매칭되는 계약 건은 집계 테이블에서 삭제
	delete	a
	from	#자동차신계약업로드_GRP as a
			inner join 계약마스터_자동차 as b
			on a.보험사코드 = b.보험사코드
			and a.증권번호 = b.증권번호

	-- 나머지 건들은 보유계약에 Insert
	
	select	보험사코드, 증권번호
			, 계약자, 계약자주민번호, 피보험자, 피보험자주민번호, 영수일자
			, 보험료, 책임보험료 as 보험료_책임, 임의보험료 as 보험료_임의
			, 차량번호, 보험개시일자, 보험종기일자, 인수구분, 납입회차, 상품명, 상품코드
			, 영수구분, 마일리지, 차량종류, 비례수수료, 성과수수료
			, 물건구분, 계약구분, 납입방법,결제방법 
			, 모집사용인코드, 모집사원코드,모집사용인코드 AA, 모집사원코드 BB,모집사용인코드 CC, 모집사원코드 DD,  @등록사원코드 등록자, @등록사원코드 수정자
	INTO #AA
	from	#자동차신계약업로드_GRP a
	where	--배서여부		= 'N'
	--and		계속보험료여부	= 'N'
	not exists( select 'x' from 계약마스터_자동차 where 보험사코드=a.보험사코드 and 증권번호 = a.증권번호 )


	
   -- 중복데이터 삭제... 
   delete tbl   
    from (
    SELECT 
      ROW_NUMBER() OVER (PARTITION BY 보험사코드,증권번호 
      ORDER BY 증권번호,영수일자) AS ROWNUM 
        from #AA  
   ) as TBL where tbl.ROWNUM > 1

   insert into 계약마스터_자동차(보험사코드, 증권번호
			, 계약자, 계약자_주민번호, 피보험자, 피보험자_주민번호, 계약일자
			, 보험료, 보험료_책임, 보험료_임의, 차량번호
			, 보험개시일자, 보험종기일자, 인수구분, 납입회차, 상품명, 상품코드
			, 영수유형, 마일리지특약, 차량종류, 비례수수료, 성과수수료
			, 물건구분, 계약구분, 납입방법,결제방법 
			, 모집사용인코드, 모집사원코드,수금사용인코드,수금사원코드,관리사용인코드,관리사원코드, 등록사원코드, 수정사원코드)
	SELECT * FROM #AA

	-- select * from 계약마스터_자동차

	/*
	-- 배서내역 전체 삭제
	delete	a
	from	계약마스터_자동차_배서 as a
	where	업적년월	= @업적년월
	and		보험사코드	= @보험사코드

	-- 배서내역 Insert
	insert into 계약마스터_자동차_배서(업적년월, 보험사코드, 증권번호, 배서일자, 배서내용
			, 추징보험료, 환급보험료
			, 배서FP코드, 등록사원코드, 수정사원코드)
	select	업적년월, 보험사코드, 증권번호, 영수일자, 계약상태
			, case when 보험료 >= 0 then 보험료 else 0 end
			, case when 보험료 < 0 then 보험료 else 0 end
			, 모집사용인코드, @등록사원코드, @등록사원코드
	from	#자동차신계약업로드
	*/
END
