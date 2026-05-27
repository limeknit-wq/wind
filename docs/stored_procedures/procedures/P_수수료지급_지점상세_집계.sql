-- =============================================
-- Author:		오종민
-- Create date: 2017.07.26
-- Description:	지사별 수수료 상세 집계
-- 2018.03.20 전략파트 제외(추후 작업)
/*
	Pay_수수료적립
	exec P_수수료지급_지점상세_집계 '201801','0000000017','ADMIN'
*/
-- =============================================
CREATE PROCEDURE [dbo].[P_수수료지급_지점상세_집계](
	@업적년월		varchar(8)	= ''
	, @점포코드		varchar(10) = ''
	, @등록사원코드	varchar(10)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	-------------------------------------- ERROR CHECK (START) ---------------------------------
   if @점포코드 NOT IN ('0000000008','0000000017','0000000023','0000001465')
   begin
		Raiserror('해당 점포는 사용할 수 없습니다...',16, 1, '', '', '')
		return
   end

   
   --	09061007	150410002
   -- 임머시기 XXX
   if @등록사원코드 <> 'ADMIN'
   begin
		declare @n본부			varchar(10) = ''
		,		@n지사			varchar(10) = ''
		,		@n본부_등록사원 varchar(10) = ''
		,		@n지사_등록사원 varchar(10) = ''
		
		select @n본부 = 본부
		, @n지사 = isnull(지사,'')
		from 점포마스터V (nolock)
		where 점포코드 = @점포코드
		

		select @n본부_등록사원 = 본부, @n지사_등록사원 = isnull(지사,'')
		from 사원마스터_시점별V (nolock)
		where @업적년월 between 시작년월 and 종료년월
		and 사원코드 = @등록사원코드

		if @n본부 <> @n본부_등록사원
		begin
			Raiserror('오류가 발생했습니다.',16, 1, '', '', '')
			return
		end
   end
   -------------------------------------- ERROR CHECK (END) ---------------------------------

	declare
		@오늘		varchar(8)

	SET @오늘 = CONVERT(NVARCHAR, getdate(), 112);
	
	/*
	if exists (
				select '1'
				from 마감마스터
				where 업적년월 = @업적년월		--@업적년월
				and @오늘 >= 급여개인오픈일
        )
		begin
			Raiserror('해당월은 마감되었습니다.',16, 1, '', '', '')
			return
		end
	*/

	declare
		@n지급일말일		varchar(8)

	SET @n지급일말일 = CONVERT(NVARCHAR, DATEADD(MM,   1, CONVERT(DATETIME, @업적년월 + '01')), 112);
	SET @n지급일말일 = CONVERT(NVARCHAR, DATEADD(DD,   -1, @n지급일말일), 112);

	--select @업적년월 = convert(varchar(8), dateAdd(dd, -1, dateAdd(mm, 1, left(@업적년월, 6) + '01')), 112)

	-- drop table #사원
	select	a.사원코드, a.사원명, 재직구분, a.직책코드, a.입사일자, 위촉일자, b.본부 as 본부코드, b.지사 as 지사코드, b.지점 as 지점코드, b.팀 as 팀코드
			, CONVERT(BIGINT,0) as 원장수수료, CONVERT(BIGINT,0) as 전월미환수잔액, CONVERT(BIGINT,0) as 생보정산성적, CONVERT(BIGINT,0) as 손보정산성적
			, CONVERT(BIGINT,0) as 업적수수료_자동, CONVERT(BIGINT,0) as 업적수수료_수동
			, CONVERT(BIGINT,0) as 유사수당_세금미공제, CONVERT(BIGINT,0) as 유사수당_세금공제
			, CONVERT(BIGINT,0) as 현금시책_세금미공제, CONVERT(BIGINT,0) as 현금시책_세금공제
			, CONVERT(BIGINT,0) as 세전기타_자동, CONVERT(BIGINT,0) as 세전기타_수동
			, CONVERT(BIGINT,0) as 수당계, CONVERT(BIGINT,0) as 과표계, CONVERT(BIGINT,0) as 소득세, CONVERT(BIGINT,0) as 주민세
			, CONVERT(BIGINT,0) as 차인지급액, CONVERT(BIGINT,0) as 세후기타_자동, CONVERT(BIGINT,0) as 세후기타_수동
			, CONVERT(BIGINT,0) as 세후경비_경리, CONVERT(BIGINT,0) as 적립금, CONVERT(BIGINT,0) as 수기적립금
			, CONVERT(BIGINT,0) as 수수료총액, CONVERT(BIGINT,0) as 기지급액, CONVERT(BIGINT,0) as 실지급액
	into	#사원
	from	사원마스터V a (nolock)
		inner join 사원마스터_시점별V b (nolock) on a.사원코드 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
		inner join F_ORG_TopDown(@점포코드) c on b.직상점포코드 = c.점포코드
		
	--where	본부 in ('0000000002', '0000000005', '0000000006', '0000000007')

	-- drop table #수입
	-- 1. 검토해야 할 사항 > OK
	select	A.사원코드, A.증권번호, isnull(수입수수료계,0) as 원장수수료 --sum(isnull(초회수수료, 0) + isnull(유지수수료, 0)) as 원장수수료
			, case when left(보험사코드,4) = 'ISR1' then isnull(정산성적,0) else 0 end 생보정산성적
			, case when left(보험사코드,4) = 'ISR2' then isnull(정산성적,0) else 0 end 손보정산성적
	into	#수입기초
	from	Pay_증권번호별_환산기초 A (nolock)
			inner join 사원마스터_시점별V b (nolock) on a.사원코드 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
			inner join F_ORG_TopDown(@점포코드) c on b.직상점포코드 = c.점포코드
	where	A.업적년월 = @업적년월
	AND		A.정산대상여부 = 'Y'

	SELECT 사원코드, SUM(원장수수료) 원장수수료, SUM(생보정산성적) 생보정산성적, SUM(손보정산성적) 손보정산성적
	INTO #수입
	FROM #수입기초
	GROUP BY 사원코드


	update	a
	set		a.원장수수료 = b.원장수수료 
	,		a.생보정산성적 = b.생보정산성적
	,		a.손보정산성적 = b.손보정산성적
	from	#사원 as a
			inner join #수입 as b
			on a.사원코드 = b.사원코드

	DROP TABLE #수입

	-- drop table #업적
	select	a.사원코드, SUM(ISNULL(지급액,0)) AS 업적수수료
	into	#업적
	from	수수료상세_사원 a (nolock)
			inner join 사원마스터_시점별V b (nolock) on a.사원코드 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
			inner join F_ORG_TopDown(@점포코드) c on b.직상점포코드 = c.점포코드
	where	a.업적년월 = @업적년월
	and		a.지급구분 = '지급'
	group by a.사원코드

	update	a
	set		a.업적수수료_자동 = b.업적수수료 
	from	#사원 as a
			inner join #업적 as b
			on a.사원코드 = b.사원코드

	DROP TABLE #업적

	--당월미환수잔액
	IF ( @업적년월 > '201709' )
	BEGIN
		select 사원코드, 전일금액
		into #미환수금액
		from Pay_미환수마스터V (nolock)
		where 미환수일자 = @n지급일말일

		update	a
		set		a.전월미환수잔액 = b.전일금액
		from	#사원 as a
				inner join #미환수금액 as b
				on a.사원코드 = b.사원코드
	END

	--select * into #임시보관 from 수수료지급_지점상세 (nolock) where 업적년월 = @업적년월

	--#######################################################################
	-- 마감된 지사 데이터 처리 (시작)
	/*
	select 점포코드
	into #마감지사
	from 수수료마감
	where 업적월 = @업적년월
	and 지사마감 = 'Y'

	select A.* 
	into #임시보관 
	from 수수료지급_지점상세 A (nolock) 
		left outer join 사원마스터_시점별V B ON A.사원코드 = B.사원코드 and @업적년월 between B.시작년월 and B.종료년월
		inner join #마감지사 C ON B.지사 = C.점포코드
	where A.업적년월 = @업적년월
	*/


	

select a.수금사원, a.지급_공제항목, 
	   case when a.과표여부='Y' then '과표' else '비과표' end 구분,
	   isnull(a.지급액,0)-isnull(a.공제액,0) as 예외금액
  into #예외지급공제
  from Pay_예외처리_수입v a
			inner join 사원마스터_시점별V b (nolock) on a.수금사원 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
			inner join F_ORG_TopDown(@점포코드) c on b.직상점포코드 = c.점포코드
 where a.업적년월 = @업적년월
   and a.지급_공제항목 not in ('물품시책(세금공제)','현금시책(세금공제)','물품시책(세금미공제)','현금시책(세금미공제)')

update a 
   set a.세전기타_자동 = isnull((select sum(b.예외금액) from #예외지급공제 b where b.수금사원 = a.사원코드 and b.구분 = '과표') ,0)
  from #사원 a


update a 
   set a.세후기타_자동 = isnull((select sum(b.예외금액) from #예외지급공제 b where b.수금사원 = a.사원코드 and b.구분 = '비과표') ,0)
  from #사원 a


--#############################################################################################################
-- 유사수당_세금공제/미공제, 지급수수료, 세후경비 (시작)
-- 1710 업적부터 시책은 수수료에서 분리
-- 20171226 수입유사수당 처리 가능하도록 변경, 예외처리[시책] 이미 나간거, 예외처리[수입] 은 수수료지급시 반영
/*
IF ( @업적년월 < '201711' )
BEGIN
*/
	-- 유사수당_세금공제/미공제 (수입)
	select a.수금사원 as 사원코드 
	, sum(case when a.지급_공제항목 = '물품시책(세금미공제)' then a.지급액 else 0 end) as 유사수당_세금미공제 
	, sum(case when a.지급_공제항목 = '물품시책(세금공제)' then a.지급액 else 0 end) as 유사수당_세금공제 
	  into #유사수당
	  from Pay_예외처리_수입v a (nolock)
			inner join 사원마스터_시점별V b (nolock) on a.수금사원 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
			inner join F_ORG_TopDown(@점포코드) c on b.직상점포코드 = c.점포코드
	 where a.업적년월 = @업적년월
	   and a.지급_공제항목 in ('물품시책(세금미공제)','물품시책(세금공제)')		--		,'현금시책(세금미공제)')
	   and a.본부코드 <> '0000000007'		-- 전략파트 제외
	 group by a.수금사원

	update a 
	   set a.유사수당_세금미공제 = isnull(CONVERT(BIGINT, b.유사수당_세금미공제),0)
	   ,   a.유사수당_세금공제	 = isnull(CONVERT(BIGINT, b.유사수당_세금공제),0)
	  from #사원 a, #유사수당 b
	 where a.사원코드 = b.사원코드


	-- 유사수당_세금공제/미공제,현금시책 세금공제/미공제, 세후경비(경리) (지급)
	select a.사원코드
	, sum(case when a.수당항목명 IN ('유사수당','물품시책(세금미공제)') then a.금액 else 0 end) as 유사수당_세금미공제
	 into #예외처리_지급
	 from Pay_예외처리_지급V a (nolock)
			inner join 사원마스터_시점별V b (nolock) on a.사원코드 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
			inner join F_ORG_TopDown(@점포코드) c on b.직상점포코드 = c.점포코드
	 where a.업적년월 = @업적년월
	 and a.항목구분 IN ('A','B')
	 and a.수당항목명 in ('유사수당','물품시책(세금미공제)')		--,'물품시책(세금공제)','지급수수료'	)
	 group by a.사원코드



	  update a 
	   set a.유사수당_세금미공제 = a.유사수당_세금미공제 + isnull(CONVERT(BIGINT, b.유사수당_세금미공제),0)
	  from #사원 a, #예외처리_지급 b
	 where a.사원코드 = b.사원코드



	-- 유사수당_세금공제/미공제,현금시책 세금공제/미공제, 세후경비(경리) (지급)
	select a.사원코드
	, sum(case when a.수당항목명 = '지급수수료' then a.금액 else 0 end) as 업적수수료_수동
	, sum(case when a.수당항목명 = '세후경비(경리)' then a.금액 else 0 end) as 세후경비_경리
	 into #예외처리_지급1
	 from Pay_예외처리_지급V a (nolock)
			inner join 사원마스터_시점별V b (nolock) on a.사원코드 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
			inner join F_ORG_TopDown(@점포코드) c on b.직상점포코드 = c.점포코드
	 where a.업적년월 = @업적년월
	 --and 항목구분 IN ('A','B')
	 and a.수당항목명 in ('지급수수료','세후경비(경리)')
	 group by a.사원코드

	  update a 
	   set a.업적수수료_수동	 = isnull(CONVERT(BIGINT, b.업적수수료_수동),0)
	   ,   a.세후경비_경리		 = isnull(CONVERT(BIGINT, b.세후경비_경리),0)
	  from #사원 a, #예외처리_지급1 b
	 where a.사원코드 = b.사원코드


-- 유사수당_세금공제/미공제, 지급수수료, 세후경비 (끝)
--#############################################################################################################



--######################################################################################################
--	세전기타_수동,세후기타_수동 (시작)
select a.사원코드
, sum(a.금액) as 세전기타_수동
 into #예외처리_지급2_세전
from Pay_예외처리_지급v a (nolock)
		inner join 사원마스터_시점별V b (nolock) on a.사원코드 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
		inner join F_ORG_TopDown(@점포코드) c on b.직상점포코드 = c.점포코드
where a.업적년월 = @업적년월
and a.항목구분 = 'B'
and a.수당항목명<> '지급수수료'
group by a.사원코드

select a.사원코드
, sum(a.금액) as 세후기타_수동
 into #예외처리_지급2_세후
from Pay_예외처리_지급v a (nolock)
		inner join 사원마스터_시점별V b (nolock) on a.사원코드 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
		inner join F_ORG_TopDown(@점포코드) c on b.직상점포코드 = c.점포코드
where a.업적년월 = @업적년월
and a.항목구분 = 'C'
and a.수당항목명 = '기타세후수수료'
group by a.사원코드

update a 
   set a.세전기타_수동 = isnull(CONVERT(BIGINT, b.세전기타_수동),0)
  from #사원 a, #예외처리_지급2_세전 b
 where a.사원코드 = b.사원코드

   update a 
   set a.세후기타_수동 = isnull(CONVERT(BIGINT, b.세후기타_수동),0)
  from #사원 a, #예외처리_지급2_세후 b
 where a.사원코드 = b.사원코드
	
--	세전기타_수동,세후기타_수동 (끝)
--######################################################################################################

	--##############################################################################################################################

	update	a 
	set		a.수당계 
			= isnull(업적수수료_자동, 0) 
			+ isnull(업적수수료_수동, 0) 
			+ isnull(현금시책_세금공제, 0) 			-- =0 10월업적부터 수수료계산에서 제외됨
			+ isnull(현금시책_세금미공제, 0) 	    -- =0 10월업적부터 수수료계산에서 제외됨
			+ isnull(세전기타_수동, 0) 
			+ isnull(세전기타_자동, 0)
			+ isnull(전월미환수잔액, 0)
	from	#사원 as a

	update	a 
	set		a.과표계 
			= a.수당계 + isnull(a.유사수당_세금미공제,0)
	from	#사원 as a


	-- 201710 유사수당 세금미공제 추가 현진영 과장
	update	a
	set		소득세 = FLOOR((과표계) * 1.0 * 3 / 1000) * 10		--+ 유사수당_세금미공제 + 현금시책_세금미공제
			, 주민세 = FLOOR((과표계) * 1.0 * 3 / 10000) * 10	--+ 유사수당_세금미공제 + 현금시책_세금미공제
	from	#사원 as a
	where	FLOOR((a.과표계) * 1.0 * 3 / 1000) * 10 >= 1000		--+ 유사수당_세금미공제 + 현금시책_세금미공제

	update	a
	set		소득세 = 0
			, 주민세 = 0
	from	#사원 as a
	where	소득세 < 0

	update	a
	set		차인지급액 = 수당계 - 소득세 - 주민세			--		- 유사수당_세금공제 - 유사수당_세금미공제
	from	#사원 as a

	/* ##########################################
	 적립금
	########################################## */
	/*
	update	a 
	set		a.적립금 = case when isnull(c.적립율,0) = 0 
							then 0 
							else
							case when 수당계 > 0		-- 수당합계가 양수인 경우만 적립금 발생
								 then (isnull(업적수수료_자동, 0) + isnull(업적수수료_수동, 0) 
									   + isnull(세전기타_수동, 0) + isnull(세전기타_자동, 0) ) * isnull(c.적립율/100.,0)		-- 세전 기타 포함 20180226
								 else 0
								 end
							end		--+ isnull(세전기타_수동, 0) + isnull(세전기타_자동, 0)
	from	#사원 as a
			left outer join (select 사원코드, max(적립율) 적립율 from 지급_유지규정_표준_사원 (nolock) group by 사원코드) c 
					on a.사원코드 = c.사원코드
	

	-- 말일자로 업데이트
	update a
	set 금액 = b.적립금
	from Pay_수수료적립 a (nolock)
		inner join #사원 b on a.사원코드 = b.사원코드
	where a.적립일자 = @n지급일말일


	-- 지급율 0 등으로 지급액이 0 인경우 수수료적립 에 데이터가 없음, 지사에서 추가로 세전기타수수료 입력시 적립금 발생
	insert Pay_수수료적립
       (적립일자, 사원코드, 적립구분, 세전지급총액, 적립대상금액, 금액, 재지급일, 비고, 등록사원코드,등록일자,수정사원코드,수정일자)
	select @n지급일말일, a.사원코드, '적립', null, null, a.적립금, '', '', @등록사원코드, getdate(), @등록사원코드, getdate()
	  from #사원 a
		left outer join Pay_수수료적립 b (nolock) on a.사원코드 = b.사원코드 and b.적립일자 = @n지급일말일 and 적립구분 = '적립'
	 where a.적립금 > 0
	   and b.사원코드 is null

	--수기입력한 적립금 합해서 반영
	-- 적립구분 = 적립 만 끌고오게 20171227
	update	a 
	set		a.적립금 = (select sum(isnull(금액,0)) from Pay_수수료적립v (nolock) where LEFT(적립일자,6) = @업적년월 and 사원코드 = a.사원코드 )		--	and 적립구분 = '적립'
	from	#사원 as a


	-- 20171227 추가
	update	a 
	set		a.수기적립금 = ( select sum(isnull(금액,0)) from Pay_수수료적립v (nolock) 
												        where LEFT(적립일자,6) = @업적년월 
												        and 사원코드 = a.사원코드 
												        --and 적립구분 = '적립'
												        and 적립일자 <> @n지급일말일 )
	from	#사원 as a

	*/

	/*
	update a 
	set			적립금 = 적립금				--* -1
	,			기지급액 = 기지급액			--* -1 
	from		#사원 as a
	*/

	update a 
	set			수수료총액 = 차인지급액 + 세후기타_자동 + 세후기타_수동 - isnull(적립금,0) + 세후경비_경리
	from		#사원 as a


	update a 
	set			실지급액 = 수수료총액 - 기지급액 
	from		#사원 as a


	update a 
	set			실지급액 = case when 실지급액 <= 0 then 0 else 실지급액 end 
	from		#사원 as a

	--###################
	-- 업적월 데이터 삭제
	
	delete a
	from 수수료지급_지점상세 a
			inner join 사원마스터_시점별V b (nolock) on a.사원코드 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
			inner join F_ORG_TopDown(@점포코드) c on b.직상점포코드 = c.점포코드
	where a.업적년월 = @업적년월

	
	insert into 수수료지급_지점상세(업적년월,사원코드,원장수수료,전월미환수잔액,생보정산성적,손보정산성적,업적수수료_자동,업적수수료_수동
			,유사수당_세금미공제,유사수당_세금공제,현금시책_세금미공제,현금시책_세금공제,세전기타_자동,세전기타_수동,수수료계,과표계,소득세,주민세
			,차인지급액,세후기타_자동,세후기타_수동,세후경비_경리,적립금,수기적립금,기지급액,실지급액,본사마감,비고,등록자,수정자)
	select	@업적년월,사원코드,원장수수료,전월미환수잔액,생보정산성적,손보정산성적,업적수수료_자동,업적수수료_수동
			,유사수당_세금미공제,유사수당_세금공제,현금시책_세금미공제,현금시책_세금공제,세전기타_자동,세전기타_수동,수당계,과표계,소득세,주민세
			,차인지급액,세후기타_자동,세후기타_수동,세후경비_경리,적립금,수기적립금,기지급액,실지급액,'N','',@등록사원코드,@등록사원코드
	from	#사원

	-- 마감된 지사 데이터 처리 (종료)
	--#######################################################################
	
END
