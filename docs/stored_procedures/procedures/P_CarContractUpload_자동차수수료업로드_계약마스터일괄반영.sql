-- =============================================
-- Author:		오종민
-- Create date: 2016.10.28
-- Description:	업로드(자동차) - 자동차 수수료 업로드 -> 계약 데이터에 반영
-- ============================================= 
CREATE PROCEDURE [dbo].[P_CarContractUpload_자동차수수료업로드_계약마스터일괄반영] 
   @등록사원코드  varchar(10) = ''
AS
BEGIN
	SET NOCOUNT ON;
	
	--drop table #자동차수수료업로드

	create table #자동차수수료업로드(
		업적년월			varchar(6)
		, 보험사코드		varchar(10)
		, 증권번호			varchar(30)
		, 영수일자			varchar(8)
		, 일련번호			numeric(18, 0)
		, 모집사용인코드	varchar(20)
		, 모집사원코드		varchar(10)
		, 상품코드			varchar(30)
		, 보종				varchar(100)
		, 상품구분			varchar(80)
		, 물건구분			varchar(50)
		, 피보험자			varchar(80)
		, 계약자			varchar(80)
		, 보험료			numeric(18, 0)	default 0
		, 책임보험료		numeric(18, 0)	default 0
		, 임의보험료		numeric(18, 0)	default 0
		, 보험개시일자		varchar(8)
		, 보험종기일자		varchar(8)
		, 납입회차			int
		, 영수구분			varchar(100)
		, 등지구분			varchar(30)
		, 차량종류			varchar(50)
		, 차량번호			varchar(50)
		, 차량용도			varchar(50)
		, 할인할증율		numeric(18, 3)	default 0.000
		, 집중관리계약		varchar(10)
		, 결제방법			varchar(30)
		, 납입방법			varchar(30)
		, 나눔특약			varchar(30)
		, 성과우대			varchar(50)
		, 성과지급여부		varchar(50)
		, 업무구분			varchar(50)
		, 수수료등급		varchar(10)
		, 비례수수료		numeric(18, 0)	default 0
		, 성과수수료		numeric(18, 0)	default 0
		, 수수료합계		numeric(18, 0)	default 0
		, 책임수수료		numeric(18, 0)	default 0
		, 임의수수료		numeric(18, 0)	default 0
		, 배서구분			varchar(300)
	)


	--drop table #자동차수수료업로드_GRP
	create table #자동차수수료업로드_GRP(
		업적년월			varchar(6)
		, 보험사코드		varchar(10)
		, 증권번호			varchar(20)
		, 영수일자			varchar(8)
		, 일련번호			numeric(18, 0)
		, 모집사용인코드	varchar(20)
		, 모집사원코드		varchar(10)
		, 상품코드			varchar(20)
		, 보종				varchar(100)
		, 상품구분			varchar(50)
		, 물건구분			varchar(30)
		, 피보험자			varchar(80)
		, 계약자			varchar(80)
		, 보험료			numeric(18, 0)	default 0
		, 책임보험료		numeric(18, 0)	default 0
		, 임의보험료		numeric(18, 0)	default 0
		, 보험개시일자		varchar(8)
		, 보험종기일자		varchar(8)
		, 납입회차			int
		, 영수구분			varchar(100)
		, 등지구분			varchar(30)
		, 차량종류			varchar(20)
		, 차량번호			varchar(30)
		, 차량용도			varchar(50)
		, 할인할증율		numeric(18, 3)	default 0.000
		, 집중관리계약		varchar(10)
		, 결제방법			varchar(30)
		, 납입방법			varchar(30)
		, 나눔특약			varchar(20)
		, 성과우대			varchar(50)
		, 성과지급여부		varchar(50)
		, 업무구분			varchar(50)
		, 수수료등급		varchar(10)
		, 비례수수료		numeric(18, 0)	default 0
		, 성과수수료		numeric(18, 0)	default 0
		, 수수료합계		numeric(18, 0)	default 0
		, 책임수수료		numeric(18, 0)	default 0
		, 임의수수료		numeric(18, 0)	default 0
		, 배서구분			varchar(300)
	)


	-- 자동차 수수료 업로드 데이터 집계
	insert into #자동차수수료업로드(업적년월, 보험사코드, 증권번호, 영수일자, 일련번호
			, 모집사용인코드, 모집사원코드, 상품코드, 보종, 상품구분
			, 물건구분, 피보험자, 계약자
			, 보험료, 책임보험료, 임의보험료, 보험개시일자, 보험종기일자, 납입회차
			, 영수구분, 등지구분, 차량종류, 차량번호, 차량용도, 할인할증율
			, 집중관리계약, 결제방법, 납입방법, 나눔특약
			, 성과우대, 성과지급여부, 업무구분, 수수료등급
			, 비례수수료, 성과수수료, 수수료합계
			, 배서구분)
	select	업적년월, 보험사코드, 증권번호, 영수일자, 일련번호
			, 모집사용인코드, 모집사원코드, 상품코드, 보종, 상품구분
			, 물건구분, 피보험자, 계약자
			, 보험료, 책임보험료, 임의보험료, 보험개시일자, 보험종기일자, 납입회차
			, 영수구분, 등지구분, 차량종류, 차량번호, 차량용도, 할인할증율
			, 집중관리계약, 결제방법, 납입방법, 나눔특약
			, 성과우대, 성과지급여부, 업무구분, 수수료등급
			, 비례수수료, 성과수수료, 수수료합계
			, 배서구분
	from	계약_자동차수수료업로드 (nolock)
	where	--업적년월		= @업적년월
--	and		보험사코드		= @보험사코드
	--and		등록사원코드	= @등록사원코드
	--and
			처리구분		= '정상'

	-- 자동차 신계약 업로드 데이터 그룹 집계
	insert into #자동차수수료업로드_GRP(업적년월, 보험사코드, 증권번호, 영수일자, 일련번호
			, 모집사용인코드, 모집사원코드, 상품코드, 보종, 상품구분
			, 물건구분, 피보험자, 계약자
			, 보험료, 책임보험료, 임의보험료
			, 보험개시일자, 보험종기일자, 납입회차
			, 영수구분, 등지구분, 차량종류, 차량번호, 차량용도
			, 집중관리계약, 결제방법, 납입방법, 나눔특약
			, 성과우대, 성과지급여부, 업무구분, 수수료등급
			, 비례수수료, 성과수수료, 수수료합계
			, 배서구분)
	select	업적년월, 보험사코드, 증권번호, min(영수일자) as 영수일자, 0 as 일련번호
			, '' as 모집사용인코드, '' as 모집사원코드, '' as 상품코드, '' as 보종, '' as 상품구분
			, '' as 물건구분, '' as 피보험자, '' as 계약자
			, sum(보험료) as 보험료, sum(책임보험료) as 책임보험료, sum(임의보험료) as 임의보험료
			, '' as 보험개시일자, '' as 보험종기일자, 0 as 납입회차
			, '' as 영수구분, '' as 등지구분, '' as 차량종류, '' as 차량번호, '' as 차량용도
			, '' as 집중관리계약, '' as 결제방법, '' as 납입방법, '' as 나눔특약
			, '' as 성과우대, '' as 성과지급여부, '' as 업무구분, '' as 수수료등급
			, sum(비례수수료) as 비례수수료, sum(성과수수료) as 성과수수료, sum(수수료합계) as 수수료합계
			, '' as 배서구분
	from	#자동차수수료업로드
	group by 업적년월, 보험사코드, 증권번호
	order by 증권번호, 영수일자 desc

	-- 자동차 신계약 업로드 그룹 데이터 Update
	update	a
	set		일련번호			= b.일련번호
			, 모집사용인코드	= b.모집사용인코드
			, 모집사원코드		= b.모집사원코드
			, 상품코드			= b.상품코드
			, 보종				= b.보종
			, 상품구분			= b.상품구분
			, 물건구분			= b.물건구분
			, 피보험자			= b.피보험자
			, 계약자			= b.계약자
			, 보험개시일자		= b.보험개시일자
			, 보험종기일자		= b.보험종기일자
			, 납입회차			= b.납입회차
			, 영수구분			= b.영수구분
			, 등지구분			= b.등지구분
			, 차량종류			= b.차량종류
			, 차량번호			= b.차량번호
			, 차량용도			= b.차량용도
			, 집중관리계약		= b.집중관리계약
			, 결제방법			= b.결제방법
			, 납입방법			= b.납입방법
			, 나눔특약			= b.나눔특약
			, 성과우대			= b.성과우대
			, 성과지급여부		= b.성과지급여부
			, 업무구분			= b.업무구분
			, 수수료등급		= b.수수료등급
			, 배서구분			= b.배서구분
	from	#자동차수수료업로드_GRP as a
			inner join (
				select	a.업적년월, a.보험사코드, a.증권번호, a.영수일자, a.일련번호
						, a.모집사용인코드, a.모집사원코드, a.상품코드, a.보종, a.상품구분
						, a.물건구분, a.피보험자, a.계약자
						, a.보험개시일자, a.보험종기일자, a.납입회차, a.영수구분, a.등지구분
						, a.차량종류, a.차량번호, a.차량용도, a.집중관리계약
						, a.결제방법, a.납입방법, a.나눔특약, a.성과우대, a.성과지급여부, a.업무구분
						, a.수수료등급, a.배서구분
				from	#자동차수수료업로드 as a
						inner join (
							select	업적년월, 보험사코드, 증권번호, min(영수일자) as 영수일자, min(일련번호) as 일련번호
							from	#자동차수수료업로드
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
	set		피보험자					= case	when isnull(a.피보험자, '') = '' then b.피보험자
												else
													case	when isnull(b.피보험자, '') <> '' and charindex('*', b.피보험자) = 0 then b.피보험자
															else
																a.피보험자
															end
												end
			, 계약자					= case	when isnull(a.계약자, '') = '' then b.계약자
												else
													case	when isnull(b.계약자, '') <> '' and charindex('*', b.계약자) = 0 then b.계약자
															else
																a.계약자
															end
												end
			, 보종코드					= case	when isnull(s1.CD_CODE, '') <> '' then s1.CD_CODE
												else
													a.보종코드
												end
			, 차량번호					= case	when isnull(a.차량번호, '') = '' then b.차량번호
												else
													case	when isnull(b.차량번호, '') <> '' and charindex('*', b.차량번호) = 0 then b.차량번호
															else
																a.차량번호
															end
												end
			, 보험개시일자				= case	when isnull(b.보험개시일자, '') <> '' then b.보험개시일자
												else
													a.보험개시일자
												end
			, 보험종기일자				= case	when isnull(b.보험종기일자, '') <> '' then b.보험종기일자
												else
													a.보험종기일자
												end
			, 납입회차					= case	when isnull(b.납입회차, '') <> '' then b.납입회차
												else
													a.납입회차
												end
			, 납입방법					= case	when isnull(b.납입방법, '') <> '' then b.납입방법
												else
													a.납입방법
												end
			, 기초수급대상자할인특약	= case	when isnull(b.나눔특약, '') <> '' then b.나눔특약
												else
													a.기초수급대상자할인특약
												end
			, 상품코드					= case	when isnull(b.상품코드, '') <> '' then b.상품코드
												else
													a.상품코드
												end
			, 영수유형					= case	when isnull(b.영수구분, '') <> '' then b.영수구분
												else
													a.영수유형
												end
			, 수수료등급				= case	when isnull(b.수수료등급, '') <> '' then b.수수료등급
												else
													a.수수료등급
												end
			, 결제방법					= case	when isnull(b.결제방법, '') <> '' then b.결제방법
												else
													a.결제방법
												end
			, 마일리지특약				= case	when b.보험사코드 = 'ISR201' then
												case	when isnull(b.성과우대, '') = 'Y' then '가입'
														else
															'미가입'
														end
												when b.보험사코드 = 'ISR210' then
												case	when isnull(b.차량종류, '') = '마일리지우대' then '가입'
														else
															'미가입'
														end
												else
													a.마일리지특약
												end
			, 성과지급여부				= case	when b.나눔특약 = '가입' or b.집중관리계약 = 'Y' then '부지급' else '' end
			, 비례수수료				= case	when isnull(b.비례수수료, 0) = 0 then a.비례수수료
												else
													b.비례수수료
												end
			, 성과수수료				= case	when isnull(b.성과수수료, 0) = 0 then a.성과수수료
												else
													b.성과수수료
												end
			, 책임수수료				= case	when 상품구분 = '책임' and isnull(b.비례수수료, 0) <> 0 then b.비례수수료
												else
													a.책임수수료
												end
			, 임의수수료				= case	when 상품구분 = '임의' and isnull(b.비례수수료, 0) <> 0 then b.비례수수료
												else
													a.임의수수료
												end
			, 모집사용인코드			= case	when isnull(b.모집사용인코드, '') <> '' then b.모집사용인코드
												else
													a.모집사용인코드
												end
			, 모집사원코드				= case	when isnull(b.모집사원코드, '') <> '' then b.모집사원코드
												else
													a.모집사원코드
												end
			, 수정사원코드				= @등록사원코드
			, 수정일자					= getdate()
	from	계약마스터_자동차 as a
			inner join #자동차수수료업로드_GRP as b
			on a.보험사코드 = b.보험사코드
			and a.증권번호 = b.증권번호

			left outer join SY_HRCODE as s1
			on s1.CL_CODE = 'CA001'
			and s1.NM_CODE = b.보종

	-- 보유계약과 매칭되는 계약 건은 집계 테이블에서 삭제
	delete	a
	from	#자동차수수료업로드_GRP as a
			inner join 계약마스터_자동차 as b
			on a.보험사코드 = b.보험사코드
			and a.증권번호 = b.증권번호

	-- 나머지 건들은 보유계약에 Insert
	/*insert into 계약마스터_자동차(보험사코드, 증권번호
			, 피보험자, 계약자, 계약일자, 보종코드, 차량번호, 보험개시일자, 보험종기일자
			, 납입회차, 납입방법, 기초수급대상자할인특약, 상품코드
			, 영수유형, 수수료등급, 결제방법, 마일리지특약, 성과지급여부
			, 비례수수료, 성과수수료, 책임수수료, 임의수수료
			, 물건구분, 계약구분 
			, 모집사용인코드, 모집사원코드,수금사용인코드,수금사원코드,관리사용인코드,관리사원코드
			, 등록사원코드, 수정사원코드)
    */
	select	보험사코드, 증권번호
			, 피보험자, 계약자, 영수일자, isnull(s1.CD_CODE, '') as 보종코드, 차량번호, 보험개시일자, 보험종기일자
			, 납입회차, 납입방법
			, case	when 보험사코드 = 'ISR205' then
					case	when isnull(나눔특약, '') = 'Y' then '가입'
							else
								'미가입'
							end
					else
						''
					end as 기초수급대상자할인특약
			, 상품코드
			, 영수구분, 수수료등급, 결제방법
			, case	when 보험사코드 = 'ISR201' then
					case	when isnull(성과우대, '') = 'Y' then '가입'
							else '미가입' end
					when 보험사코드 = 'ISR210' then
					case	when isnull(차량종류, '') = '마일리지우대' then '가입'
							else
								'미가입'
							end
					else
						''
					end as 마일리지특약
			, case	when 나눔특약 = '가입' or 집중관리계약 = 'Y' then '부지급' else '' end as 성과지급여부
			, 비례수수료, 성과수수료
			, case	when 상품구분 = '책임' and isnull(비례수수료, 0) <> 0 then 비례수수료
					else 0 end as 책임수수료
			, case	when 상품구분 = '임의' and isnull(비례수수료, 0) <> 0 then 비례수수료
					else 0 end as 임의수수료
			, 물건구분, '' 계약구분 
			, 모집사용인코드, 모집사원코드,모집사용인코드 BB, 모집사원코드 DD,모집사용인코드 CC, 모집사원코드 EE
			,  @등록사원코드 등록사원코드, @등록사원코드 수정사원코드
			INTO #AA
	from	#자동차수수료업로드_GRP as a
			left outer join SY_HRCODE as s1
			on s1.CL_CODE = 'CA001'
			and s1.NM_CODE = a.보종
  where not exists ( select 'x' from 계약마스터_자동차 where 보험사코드 = a.보험사코드 and 증권번호 = a.증권번호)

END

 --  SELECT 보험사코드, 증권번호 , COUNT(*) FROM #AA GROUP BY 보험사코드, 증권번호 HAVING COUNT(*) > 1
 --   select * from #AA where 증권번호 ='11553612030000'

   -- 중복데이터 삭제... 
   delete tbl   
    from (
    SELECT 
      ROW_NUMBER() OVER (PARTITION BY 보험사코드,증권번호 
      ORDER BY 증권번호,영수일자) AS ROWNUM 
        from #AA  
   ) as TBL where tbl.ROWNUM > 1

   -- 납입방법 데이터 오류 : ISR210  숫자로 들어옴...
    update b set 납입방법 = null from #AA b where 납입방법 like '20%'

   truncate table 계약마스터_자동차
   insert into 계약마스터_자동차(보험사코드, 증권번호
			, 피보험자, 계약자, 계약일자, 보종코드, 차량번호, 보험개시일자, 보험종기일자
			, 납입회차, 납입방법, 기초수급대상자할인특약, 상품코드
			, 영수유형, 수수료등급, 결제방법, 마일리지특약, 성과지급여부
			, 비례수수료, 성과수수료, 책임수수료, 임의수수료
			, 물건구분, 계약구분 
			, 모집사용인코드, 모집사원코드,수금사용인코드,수금사원코드,관리사용인코드,관리사원코드
			, 등록사원코드, 수정사원코드)
   select * from #AA a
   where not exists ( select 'x' from 계약마스터_자동차 where 보험사코드 = a.보험사코드 and 증권번호 = a.증권번호)
