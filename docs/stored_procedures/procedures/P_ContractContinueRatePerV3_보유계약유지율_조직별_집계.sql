-- =============================================
-- Author:		오종민
-- Create date: 2016.07.15
-- Description:	보유계약 유지율 조직별 생성

/*
 exec P_ContractContinueRatePerV3_보유계약유지율_조직별_집계 'A1','201801', 'admin'
 exec P_ContractContinueRatePerV3_보유계약유지율_조직별_집계 'A2','201801', 'admin' 
 exec P_ContractContinueRatePerV3_보유계약유지율_조직별_집계 'A3','201801', 'admin'
 exec P_ContractContinueRatePerV3_보유계약유지율_조직별_집계 'A4','201801', 'admin'

 select * from 계약마스터_일자별유지내역 where 기준년월 ='201801'
 
 truncate table 계약마스터_일자별유지내역
*/
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractContinueRatePerV3_보유계약유지율_조직별_집계](
    @작업구분       varchar(2)='',
	@기준년월		varchar(6)	= ''
	, @등록사원코드	varchar(10)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
		@n계약기준시작월1	varchar(6)
		, @n계약기준종료월1	varchar(6)
		, @n계약기준시작월2	varchar(6)
		, @n계약기준종료월2	varchar(6)

		, @n최종전월도		varchar(6)

	select @n계약기준시작월1	= substring(convert(varchar, dateadd(mm, -84, convert(datetime, @기준년월 + '01')), 112), 1, 6)
	select @n계약기준종료월1	= substring(convert(varchar, dateadd(mm, -1, convert(datetime, @기준년월 + '01')), 112), 1, 6)

	select @n계약기준시작월2	= substring(convert(varchar, dateadd(mm, -85, convert(datetime, @기준년월 + '01')), 112), 1, 6)
	select @n계약기준종료월2	= substring(convert(varchar, dateadd(mm, -1, convert(datetime, @기준년월 + '01')), 112), 1, 6)

	select @n최종전월도			= substring(convert(varchar, dateadd(mm, -1, convert(datetime, @기준년월 + '01')), 112), 1, 6)


	-- 기존 집계 데이터 삭제
	/*if exists (select 1 from 계약마스터_일자별유지내역 where 기준년월 = @기준년월)
	begin
		delete	a
		from	계약마스터_일자별유지내역 a
		where	기준년월 = @기준년월
	end
	  */
	   
     create table #tmp_수금(  ---------------------------------------
	   보험사코드  varchar(10),
	   증권번호    varchar(50)
	 )

     insert into #tmp_수금
	 select	distinct 보험사코드, 증권번호	  
	   from	계약_수금마스터(nolock)
	  where	업적년월 =   @기준년월
		and	최종월도 >=  @기준년월
		
	 CREATE NONCLUSTERED INDEX [tmp_idx_#idx_수급01] ON #tmp_수금 ( 보험사코드, 증권번호 )

	 -----------------------------------------------------------------
	  create table #tmp_수금2(
	   보험사코드  varchar(10),
	   증권번호    varchar(50)
	 )

     insert into #tmp_수금2
	 select	distinct 보험사코드, 증권번호	  
	   from	계약_수금마스터(nolock)
	  where	업적년월 =   @기준년월
		and	최종월도 >=  @n최종전월도
		
	 CREATE NONCLUSTERED INDEX [tmp_idx_#idx_수급02] ON #tmp_수금2 ( 보험사코드, 증권번호 )

	/* 당월기준 집계 시작 */

	if @작업구분 = 'A1' begin
	-- 당월, 월납P 기준 등록
	
	delete	a
		from	계약마스터_일자별유지내역 a
		where	기준년월 = @기준년월
		  and   당월연체구분 = 'A'
		  and   보험료금액구분 = 'A'
				
	select		@기준년월 기준년월, 'A' 당월연체구분, 'A' 보험료금액구분, ORG.본부, ORG.지사, ORG.지점, ORG.팀, UD.사원코드 ,  UD.보험사코드, UD.최종납입회차
			, ORG.본부명, ORG.지사명, ORG.지점명, ORG.팀명,  EMP.사원명 
			, sum(isnull(UD.성립료전체, 0)) as 성립료전체
			, sum(isnull(UD.유지료전체, 0)) as 유지료전체
			, @등록사원코드 등록사원, @등록사원코드 수정사원
	 into #tmp_AA
	from	(
				select	A.사원코드, A.보험사코드, A.최종납입회차
						, isnull(sum(A.성립료전체), 0) as 성립료전체
						, isnull(sum(A.유지료전체), 0) as 유지료전체
				from	(
							select	CON.증권번호, CON.최종납입회차, CON.보험사코드, CON.사원코드, CON.성립료전체
									, case when PAY.증권번호 is null
									       then case when CON.최종납입월도 >= @기준년월 then CON.성립료전체 else 0 end
									  else CON.성립료전체
									  end as 유지료전체
							from	(
										select	보험사코드, 증권번호, 최종납입월도
												, datediff(month, convert(datetime, 계약일자, 120), convert(datetime, @기준년월 + '01')) + 1 as 최종납입회차
												, 관리사원코드 as 사원코드 
												  , 월납P as 성립료전체
										from	계약마스터 (nolock)
										where	left(계약일자, 6) between @n계약기준시작월1 and @n계약기준종료월1
										and		납입주기 = '월납'
										and		보종코드 <> '일반'
										--and		접수상태 = 'S'
										and		계약상태 in ('C01', 'C07', 'C08','')
										and isdate(계약일자) = 1 
									) as CON
									left outer join #tmp_수금 PAY on CON.보험사코드 = PAY.보험사코드 and CON.증권번호 = PAY.증권번호
						) as A
				group by A.사원코드, A.보험사코드, A.최종납입회차
			) as UD
			left outer join 사원마스터V as EMP on UD.사원코드 = EMP.사원코드 
			--and @기준년월 between left(EMP.시작년월, 6) and left(EMP.종료년월, 6)
			left outer join   F_ORG_TopDown('0000000001') as ORG on ORG.점포코드 = EMP.직상점포코드
	-- where ORG.본부 is not null --ORG.점포코드 is not null
	    group by ORG.본부, ORG.지사, ORG.지점, ORG.팀, ORG.본부명, ORG.지사명, ORG.지점명, ORG.팀명, UD.사원코드, EMP.사원명, UD.보험사코드, UD.최종납입회차


        insert into 계약마스터_일자별유지내역(기준년월, 당월연체구분, 보험료금액구분, 본부코드, 지사코드, 지점코드, 팀코드, 사원코드, 보험사코드, 유지회차
				, 본부명, 지사명, 지점명, 팀명, 사원명
				, 성립료전체, 유지료전체
				, 등록사원코드, 수정사원코드)
		select * from #tmp_AA where 본부 is not null

   end

   if @작업구분 = 'A2' begin

      delete	a
		from	계약마스터_일자별유지내역 a
		where	기준년월 = @기준년월
		  and   당월연체구분 = 'A'
		  and   보험료금액구분 = 'B'

	-- 당월, 환산P 기준 등록
	
	select	@기준년월 기준년월, 'A' AA, 'B' BB, ORG.본부, ORG.지사, ORG.지점, ORG.팀, UD.사원코드, UD.보험사코드, UD.최종납입회차
			, ORG.본부명, ORG.지사명, ORG.지점명, ORG.팀명, EMP.사원명
			, sum(isnull(UD.성립료전체, 0)) as 성립료전체
			, sum(isnull(UD.유지료전체, 0)) as 유지료전체
			, @등록사원코드 등록사원, @등록사원코드 수정사원
	 into #tmp_AB
	from	(
				select	A.사원코드, A.보험사코드, A.최종납입회차
						, isnull(sum(A.성립료전체), 0) as 성립료전체
						, isnull(sum(A.유지료전체), 0) as 유지료전체
				from	(
							select	CON.증권번호, CON.최종납입회차, CON.보험사코드, CON.사원코드, CON.성립료전체
									, case when PAY.증권번호 is null
									       then case when CON.최종납입월도 >= @기준년월 then CON.성립료전체 else 0 end
									  else CON.성립료전체
									  end as 유지료전체
							from	(
										select	보험사코드, 증권번호, 최종납입월도
												, datediff(month, convert(datetime, 계약일자, 120), convert(datetime, @기준년월 + '01')) + 1 as 최종납입회차
												, 관리사원코드 as 사원코드
												, 총환산P as 성립료전체
										from	계약마스터 (nolock)
										where	left(계약일자, 6) between @n계약기준시작월1 and @n계약기준종료월1
										and		납입주기 = '월납'
										and		보종코드 <> '일반'
										--and		접수상태 = 'S'
										and isdate(계약일자) = 1
										and		계약상태 in ('C01', 'C07', 'C08','') 
									) as CON
									left outer join #tmp_수금 PAY on CON.보험사코드 = PAY.보험사코드 and CON.증권번호 = PAY.증권번호
						) as A
				group by A.사원코드, A.보험사코드, A.최종납입회차
			) as UD
			left outer join 사원마스터V as EMP	on UD.사원코드 = EMP.사원코드
			--and @기준년월 between left(EMP.시작년월, 6) and left(EMP.종료년월, 6)
			left outer join F_ORG_TopDown('0000000001') as ORG	on ORG.점포코드 = EMP.직상점포코드
	-- where	ORG.점포코드 is not null
	group by ORG.본부, ORG.지사, ORG.지점, ORG.팀, ORG.본부명, ORG.지사명, ORG.지점명, ORG.팀명, UD.사원코드, EMP.사원명, UD.보험사코드, UD.최종납입회차

	insert into 계약마스터_일자별유지내역(기준년월, 당월연체구분, 보험료금액구분, 본부코드, 지사코드, 지점코드, 팀코드, 사원코드, 보험사코드, 유지회차
				, 본부명, 지사명, 지점명, 팀명, 사원명
				, 성립료전체, 유지료전체
				, 등록사원코드, 수정사원코드)
    select * from #tmp_AB where 본부 is not null

	/* 당월기준 집계 끝 */
  end

  if @작업구분 = 'A3' begin

	/* 연체기준 집계 시작 */
	-- 연체, 월납P 기준 등록
	  delete	a
		from	계약마스터_일자별유지내역 a
		where	기준년월 = @기준년월
		  and   당월연체구분 = 'B'
		  and   보험료금액구분 = 'A'

	select	@기준년월 기준년월, 'B' BB, 'A' AA, ORG.본부, ORG.지사, ORG.지점, ORG.팀, UD.사원코드, UD.보험사코드, UD.최종납입회차
			, ORG.본부명, ORG.지사명, ORG.지점명, ORG.팀명, EMP.사원명
			, sum(isnull(UD.성립료전체, 0)) as 성립료전체
			, sum(isnull(UD.유지료전체, 0)) as 유지료전체
			, @등록사원코드 등록사원, @등록사원코드 수정사원
	 into #tmp_BA
	from	(
				select	A.사원코드, A.보험사코드, A.최종납입회차
						, isnull(sum(A.성립료전체), 0) as 성립료전체
						, isnull(sum(A.유지료전체), 0) as 유지료전체
				from	(
							select	CON.증권번호, CON.최종납입회차, CON.보험사코드, CON.사원코드, CON.성립료전체
									, case when PAY.증권번호 is null
									       then case when CON.최종납입월도 >= @기준년월 then CON.성립료전체 else 0 end
									  else CON.성립료전체
									  end as 유지료전체
							from	(
										select	보험사코드, 증권번호, 최종납입월도
												, datediff(month, convert(datetime, 계약일자, 120), convert(datetime, @기준년월 + '01')) as 최종납입회차
												, 관리사원코드 as 사원코드 
												, 월납P as 성립료전체
										from	계약마스터 (nolock)
										where	left(계약일자, 6) between @n계약기준시작월2 and @n계약기준종료월2
										and		납입주기 = '월납'
										and		보종코드 <> '일반'
										--and		접수상태 = 'S'
										and isdate(계약일자) = 1
										and		계약상태 in ('C01', 'C07', 'C08','') 
									) as CON
									left outer join #tmp_수금2 PAY on CON.보험사코드 = PAY.보험사코드 and CON.증권번호 = PAY.증권번호
						) as A
				group by A.사원코드, A.보험사코드, A.최종납입회차
			) as UD
			left outer join 사원마스터V as EMP on UD.사원코드 = EMP.사원코드
			-- and @기준년월 between left(EMP.시작년월, 6) and left(EMP.종료년월, 6)
			left outer join F_ORG_TopDown('0000000001') as ORG	on ORG.점포코드 = EMP.직상점포코드
	--where	ORG.점포코드 is not null
	group by ORG.본부, ORG.지사, ORG.지점, ORG.팀, ORG.본부명, ORG.지사명, ORG.지점명, ORG.팀명, UD.사원코드, EMP.사원명, UD.보험사코드, UD.최종납입회차


		insert into 계약마스터_일자별유지내역(기준년월, 당월연체구분, 보험료금액구분, 본부코드, 지사코드, 지점코드, 팀코드, 사원코드, 보험사코드, 유지회차
				, 본부명, 지사명, 지점명, 팀명, 사원명
				, 성립료전체, 유지료전체
				, 등록사원코드, 수정사원코드)
		select * from #tmp_BA where 본부 is not null

  end


  if @작업구분 = 'A4' begin
	-- 연체, 환산P 기준 등록

		  delete	a
		from	계약마스터_일자별유지내역 a
		where	기준년월 = @기준년월
		  and   당월연체구분 = 'B'
		  and   보험료금액구분 = 'B'


	select	@기준년월 기준년월, 'B' AA, 'B' BB, ORG.본부, ORG.지사, ORG.지점, ORG.팀, UD.사원코드, UD.보험사코드, UD.최종납입회차
			, ORG.본부명, ORG.지사명, ORG.지점명, ORG.팀명, EMP.사원명
			, sum(isnull(UD.성립료전체, 0)) as 성립료전체
			, sum(isnull(UD.유지료전체, 0)) as 유지료전체
			, @등록사원코드 등록사원, @등록사원코드 수정사원
	into #tmp_BB
	from	(
				select	A.사원코드, A.보험사코드, A.최종납입회차
						, isnull(sum(A.성립료전체), 0) as 성립료전체
						, isnull(sum(A.유지료전체), 0) as 유지료전체
				from	(
							select	CON.증권번호, CON.최종납입회차, CON.보험사코드, CON.사원코드, CON.성립료전체
									, case when PAY.증권번호 is null
									       then case when CON.최종납입월도 >= @기준년월 then CON.성립료전체 else 0 end
									  else CON.성립료전체
									  end as 유지료전체
							from	(
										select	보험사코드, 증권번호, 최종납입월도
												, datediff(month, convert(datetime, 계약일자, 120), convert(datetime, @기준년월 + '01')) as 최종납입회차
												, 관리사원코드 as 사원코드
												, 총환산P as 성립료전체
										from	계약마스터 (nolock)
										where	left(계약일자, 6) between @n계약기준시작월2 and @n계약기준종료월2
										and		납입주기 = '월납'
										and		보종코드 <> '일반' 
										and isdate(계약일자) = 1
										and		계약상태 in ('C01', 'C07', 'C08','') 
									) as CON
									left outer join #tmp_수금2 PAY on CON.보험사코드 = PAY.보험사코드 and CON.증권번호 = PAY.증권번호
						) as A
				group by A.사원코드, A.보험사코드, A.최종납입회차
			) as UD
			left outer join 사원마스터V as EMP	on UD.사원코드 = EMP.사원코드
			 -- and @기준년월 between left(EMP.시작년월, 6) and left(EMP.종료년월, 6)
			left outer join F_ORG_TopDown('0000000001') as ORG	on ORG.점포코드 = EMP.직상점포코드
	--where	ORG.점포코드 is not null
	group by ORG.본부, ORG.지사, ORG.지점, ORG.팀, ORG.본부명, ORG.지사명, ORG.지점명, ORG.팀명, UD.사원코드, EMP.사원명, UD.보험사코드, UD.최종납입회차

	
	insert into 계약마스터_일자별유지내역(기준년월, 당월연체구분, 보험료금액구분, 본부코드, 지사코드, 지점코드, 팀코드, 사원코드, 보험사코드, 유지회차
				, 본부명, 지사명, 지점명, 팀명, 사원명
				, 성립료전체, 유지료전체
				, 등록사원코드, 수정사원코드)
	select * from #tmp_BB where 본부 is not null

	/* 연체기준 집계 끝 */
 end


END

