-- =============================================
-- Author:		오종민
-- Create date: 2017.07.26
-- Description:	지사별 수수료 상세 집계
-- 2018.03.20 전략파트 제외(추후 작업)
/*
	Pay_수수료적립
	exec P_수수료지급_지사상세_집계 '201801','0000000007','ADMIN'
*/
-- =============================================
CREATE PROCEDURE [dbo].[P_수수료지급_지사상세_집계](
	@업적년월		varchar(8)	= ''
	, @점포코드		varchar(10) = ''
	, @등록사원코드	varchar(10)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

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
			, CONVERT(BIGINT,0) as 원장수수료, CONVERT(BIGINT,0) as 전월미환수잔액, CONVERT(BIGINT,0) as 업적수수료_자동, CONVERT(BIGINT,0) as 업적수수료_수동, CONVERT(BIGINT,0) as 유사수당_세금미공제, CONVERT(BIGINT,0) as 유사수당_세금공제, CONVERT(BIGINT,0) as 현금시책_세금미공제, CONVERT(BIGINT,0) as 현금시책_세금공제, CONVERT(BIGINT,0) as 세전기타_자동, CONVERT(BIGINT,0) as 세전기타_수동, CONVERT(BIGINT,0) as 수당계, CONVERT(BIGINT,0) as 소득세, CONVERT(BIGINT,0) as 주민세
			, CONVERT(BIGINT,0) as 차인지급액, CONVERT(BIGINT,0) as 세후기타_자동, CONVERT(BIGINT,0) as 세후기타_수동, CONVERT(BIGINT,0) as 세후경비_경리, CONVERT(BIGINT,0) as 적립금, CONVERT(BIGINT,0) as 수기적립금, CONVERT(BIGINT,0) as 수수료총액, CONVERT(BIGINT,0) as 기지급액, CONVERT(BIGINT,0) as 실지급액
	into	#사원
	from	사원마스터V a (nolock)
		inner join 사원마스터_시점별V b (nolock) on a.사원코드 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
		inner join F_ORG_TopDown(@점포코드) c on b.직상점포코드 = c.점포코드
	--where a.본부 <> '0000000007'	-- 전략파트 제외

	/*
	환산방식 - CS라이프, 직영지점 데이터 제거
	*/
	delete a
	from #사원 a
	where a.본부코드 = '0000000008'

	delete a
	from #사원 a
	where a.본부코드 = '0000000006' and a.지사코드 = '0000000017'

		
	--where	본부 in ('0000000002', '0000000005', '0000000006', '0000000007')

	-- drop table #수입
	-- 1. 검토해야 할 사항 > OK
	select	FP코드 as 사원코드, sum(isnull(수수료합계,0)) as 원장수수료 --sum(isnull(초회수수료, 0) + isnull(유지수수료, 0)) as 원장수수료
	into	#수입
	from	Pay_증권번호별수수료 A (nolock)
			inner join 사원마스터_시점별V b (nolock) on a.FP코드 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
			inner join F_ORG_TopDown(@점포코드) c on b.직상점포코드 = c.점포코드
	where	A.업적년월 = @업적년월
	--and		b.본부 <> '0000000007'		-- 전략파트 제외
	--and		상세구분 = '수입수수료'
	group by FP코드

	update	a
	set		a.원장수수료 = b.원장수수료 
	from	#사원 as a
			inner join #수입 as b
			on a.사원코드 = b.사원코드

	-- drop table #업적
	select	a.사원코드, SUM(ISNULL(지급액,0)) AS 업적수수료
	into	#업적
	from	수수료상세_사원 a (nolock)
			inner join 사원마스터_시점별V b (nolock) on a.사원코드 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
			inner join F_ORG_TopDown(@점포코드) c on b.직상점포코드 = c.점포코드
	where	a.업적년월 = @업적년월
	and		a.지급구분 = '지급'
	--and		b.본부 <> '0000000007'		-- 전략파트 제외
	group by a.사원코드

	update	a
	set		a.업적수수료_자동 = b.업적수수료 
	from	#사원 as a
			inner join #업적 as b
			on a.사원코드 = b.사원코드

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

	--select * into #임시보관 from 수수료지급_지사상세 (nolock) where 업적년월 = @업적년월

	--#######################################################################
	-- 마감된 지사 데이터 처리 (시작)
	select 점포코드
	into #마감지사
	from 수수료마감
	where 업적월 = @업적년월
	and 지사마감 = 'Y'

	--select A.사원코드
	--into #마감사원
	--from 수수료지급_지사상세 A (NOLOCK)
	--	left outer join 사원점포변경이력_시점별V B ON A.사원코드 = B.사원코드 and '201709' between B.시작년월 and B.종료년월
	--	inner join #마감지사 C ON B.지사 = C.점포코드
	--where A.업적년월 = '201709'

	select A.* 
	into #임시보관 
	from 수수료지급_지사상세 A (nolock) 
		left outer join 사원마스터_시점별V B ON A.사원코드 = B.사원코드 and @업적년월 between B.시작년월 and B.종료년월
		inner join #마감지사 C ON B.지사 = C.점포코드
	where A.업적년월 = @업적년월

	--###################
	-- 업적월 데이터 삭제
	
	delete a
	from 수수료지급_지사상세 a
			inner join 사원마스터_시점별V b (nolock) on a.사원코드 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
			inner join F_ORG_TopDown(@점포코드) c on b.직상점포코드 = c.점포코드
	where a.업적년월 = @업적년월

	
	insert into 수수료지급_지사상세(업적년월,사원코드,원장수수료,전월미환수잔액,업적수수료_자동,업적수수료_수동,유사수당_세금미공제,유사수당_세금공제,현금시책_세금미공제,현금시책_세금공제,세전기타_자동,세전기타_수동,수수료계,소득세,주민세
			,차인지급액,세후기타_자동,세후기타_수동,세후경비_경리,적립금,수기적립금,기지급액,실지급액,지사마감,본사마감,비고,등록자,수정자)
	select	@업적년월,사원코드,원장수수료,전월미환수잔액,업적수수료_자동,업적수수료_수동,유사수당_세금미공제,유사수당_세금공제,현금시책_세금미공제,현금시책_세금공제,세전기타_자동,세전기타_수동,수당계,소득세,주민세
			,차인지급액,세후기타_자동,세후기타_수동,세후경비_경리,적립금,수기적립금,기지급액,실지급액,'N','N','',@등록사원코드,@등록사원코드
	from	#사원

	/*
	-- 수기등록 보관데이터 업데이트 -------------------------------------------------------------------------------------------------------------------------
	update	a 
	set		--a.업적수수료_수동	= isnull(b.업적수수료_수동, 0),
			a.유사수당_세금공제			= CASE WHEN isnull(b.유사수당_세금공제, 0) = 0		THEN a.유사수당_세금공제		 ELSE b.유사수당_세금공제 END  
			,a.유사수당_세금미공제		= CASE WHEN isnull(b.유사수당_세금미공제, 0) = 0	THEN a.유사수당_세금미공제		 ELSE b.유사수당_세금미공제 END  
			,a.현금시책_세금공제		= CASE WHEN isnull(b.현금시책_세금공제, 0) = 0		THEN a.현금시책_세금공제		 ELSE b.현금시책_세금공제 END  
			,a.현금시책_세금미공제		= CASE WHEN isnull(b.현금시책_세금미공제, 0) = 0	THEN a.현금시책_세금미공제		 ELSE b.현금시책_세금미공제 END
			,a.세전기타_수동	= CASE WHEN isnull(b.세전기타_수동, 0) = 0	THEN a.세전기타_수동 ELSE b.세전기타_수동 END
			, a.세후기타_수동	= CASE WHEN isnull(b.세후기타_수동, 0) = 0	THEN a.세후기타_수동 ELSE b.세후기타_수동 END
			, a.세후경비_경리	= CASE WHEN isnull(b.세후경비_경리, 0) = 0	THEN a.세후경비_경리 ELSE b.세후경비_경리 END
			, a.비고			= b.비고
	from	수수료지급_지사상세 as a (nolock)
			inner join #임시보관 as b
			on a.사원코드	= b.사원코드
	where	a.업적년월		= @업적년월
	

	insert into 수수료지급_지사상세(업적년월,사원코드,원장수수료,업적수수료_자동,업적수수료_수동,유사수당_세금공제,유사수당_세금미공제,현금시책_세금공제,현금시책_세금미공제,세전기타_자동, 세전기타_수동,수수료계,소득세,주민세
			,차인지급액,세후기타_자동,세후기타_수동,세후경비_경리,적립금,기지급액,실지급액,지사마감,본사마감,비고,등록자,수정자)
	select	업적년월,사원코드,원장수수료,업적수수료_자동,업적수수료_수동,유사수당_세금공제,유사수당_세금미공제,현금시책_세금공제,현금시책_세금미공제,세전기타_자동, 세전기타_수동,수수료계,소득세,주민세
			,차인지급액,세후기타_자동,세후기타_수동,세후경비_경리,적립금,기지급액,실지급액,지사마감,본사마감,비고,등록자,수정자
	from	#임시보관 a
	where	not exists (select 'x' from 수수료지급_지사상세 as b (nolock) where b.사원코드 = a.사원코드 and b.업적년월 = @업적년월)
	*/
	-- 마감된 지사 데이터 처리 (종료)
	--#######################################################################
	

	 -- 지사장은 삭제 -----------------------------------------------------------------------------------------------------------------------------------------
	--delete a from 수수료지급_지사상세 a, 사원마스터V b
	-- where a.업적년월 = @업적년월
	--   and a.사원코드 = b.사원코드
	--   and b.직책코드 = 'C00'	
	----------------------------------------------------------------------------------------------------------------------------------------------------------	
select a.수금사원, a.지급_공제항목, 
	   case when a.과표여부='Y' then '과표' else '비과표' end 구분,
	   isnull(a.지급액,0)-isnull(a.공제액,0) as 예외금액
  into #예외지급공제
  from Pay_예외처리_수입v a
			inner join 사원마스터_시점별V b (nolock) on a.수금사원 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
			inner join F_ORG_TopDown(@점포코드) c on b.직상점포코드 = c.점포코드
 where a.업적년월 = @업적년월
   and a.지급_공제항목 not in ('물품시책(세금공제)','현금시책(세금공제)','물품시책(세금미공제)','현금시책(세금미공제)')
   --and a.본부코드 <> '0000000007'		-- 전략파트 제외

update a 
   set a.세전기타_자동 = isnull((select sum(b.예외금액) from #예외지급공제 b where b.수금사원 = a.사원코드 and b.구분 = '과표') ,0)
  from 수수료지급_지사상세 a
		inner join 사원마스터_시점별V b (nolock) on a.사원코드 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
		inner join F_ORG_TopDown(@점포코드) c on b.직상점포코드 = c.점포코드
 where a.업적년월 = @업적년월

update a 
   set a.세후기타_자동 = isnull((select sum(b.예외금액) from #예외지급공제 b where b.수금사원 = a.사원코드 and b.구분 = '비과표') ,0)
  from 수수료지급_지사상세 a
		inner join 사원마스터_시점별V b (nolock) on a.사원코드 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
		inner join F_ORG_TopDown(@점포코드) c on b.직상점포코드 = c.점포코드
 where a.업적년월 = @업적년월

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
	   --and a.본부코드 <> '0000000007'		-- 전략파트 제외
	 group by a.수금사원

	update a 
	   set a.유사수당_세금미공제 = isnull(CONVERT(BIGINT, b.유사수당_세금미공제),0)
	   ,   a.유사수당_세금공제	 = isnull(CONVERT(BIGINT, b.유사수당_세금공제),0)
	  from 수수료지급_지사상세 a(nolock), #유사수당 b
	 where a.사원코드 = b.사원코드
	   and a.업적년월 = @업적년월

	-- 유사수당_세금공제/미공제,현금시책 세금공제/미공제, 세후경비(경리) (지급)
	select a.사원코드
	, sum(case when a.수당항목명 IN ('유사수당','물품시책(세금미공제)') then a.금액 else 0 end) as 유사수당_세금미공제
	--, sum(case when 수당항목명 = '물품시책(세금공제)' then 금액 else 0 end) as 유사수당_세금공제
	--, sum(case when 수당항목명 = '현금시책(세금미공제)' then 금액 else 0 end) as 현금시책_세금미공제
	--, sum(case when 수당항목명 = '현금시책(세금공제)' then 금액 else 0 end) as 현금시책_세금공제
	--, sum(case when 수당항목명 = '지급수수료' then 금액 else 0 end) as 업적수수료_수동
	 into #예외처리_지급
	 from Pay_예외처리_지급V a (nolock)
			inner join 사원마스터_시점별V b (nolock) on a.사원코드 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
			inner join F_ORG_TopDown(@점포코드) c on b.직상점포코드 = c.점포코드
	 where a.업적년월 = @업적년월
	 and a.항목구분 IN ('A','B')
	 and a.수당항목명 in ('유사수당','물품시책(세금미공제)')		--,'물품시책(세금공제)','지급수수료'	)
	 group by a.사원코드

	 --경리
	-- select 사원코드
	--	, sum( 금액 ) as 세후경비_경리
	-- into #예외처리_지급_경리_세후
	-- from Pay_예외처리_지급V
	-- where 업적년월 = @업적년월
	-- and 항목구분 = 'C'
	-- and 수당항목명 in (SELECT a.수당항목명 FROM Pay_예외처리_지급V a WHERE a.업적년월 = 업적년월 AND 항목구분 = 'C' AND 수당항목명 NOT IN ('기타세후수수료') )
	-- group by 사원코드

	  update a 
	   set a.유사수당_세금미공제 = a.유사수당_세금미공제 + isnull(CONVERT(BIGINT, b.유사수당_세금미공제),0)
	   --,   a.유사수당_세금공제	 = a.유사수당_세금공제 + isnull(CONVERT(BIGINT, b.유사수당_세금공제),0)
	   --,   a.업적수수료_수동	 = isnull(CONVERT(BIGINT, b.업적수수료_수동),0)
	  from 수수료지급_지사상세 a(nolock), #예외처리_지급 b
	 where a.사원코드 = b.사원코드
	   and a.업적년월 = @업적년월

	-- update a 
	--   set a.세후경비_경리		 = isnull(CONVERT(BIGINT, b.세후경비_경리),0)
	--  from 수수료지급_지사상세 a(nolock), #예외처리_지급_경리_세후 b
	-- where a.사원코드 = b.사원코드
	--   and a.업적년월 = @업적년월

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
	  from 수수료지급_지사상세 a(nolock), #예외처리_지급1 b
	 where a.사원코드 = b.사원코드
	   and a.업적년월 = @업적년월

/*
END
ELSE
BEGIN
	-- 유사수당_세금공제/미공제,현금시책 세금공제/미공제, 세후경비(경리) (지급)
	select 사원코드
	, sum(case when 수당항목명 = '지급수수료' then 금액 else 0 end) as 업적수수료_수동
	, sum(case when 수당항목명 = '세후경비(경리)' then 금액 else 0 end) as 세후경비_경리
	 into #예외처리_지급1
	 from Pay_예외처리_지급V
	 where 업적년월 = @업적년월
	 --and 항목구분 IN ('A','B')
	 and 수당항목명 in ('지급수수료','세후경비(경리)')
	 group by 사원코드

	  update a 
	   set a.업적수수료_수동	 = isnull(CONVERT(BIGINT, b.업적수수료_수동),0)
	   ,   a.세후경비_경리		 = isnull(CONVERT(BIGINT, b.세후경비_경리),0)
	  from 수수료지급_지사상세 a(nolock), #예외처리_지급1 b
	 where a.사원코드 = b.사원코드
	   and a.업적년월 = @업적년월
END
*/

-- 유사수당_세금공제/미공제, 지급수수료, 세후경비 (끝)
--#############################################################################################################


--######################################################################################################
--	현금 시책 처리 (시작)

--	현금 시책 (수입)
IF ( @업적년월 < '201710' )
BEGIN
	select a.수금사원 as 사원코드 
	, sum(case when a.지급_공제항목 = '현금시책(세금미공제)' then a.지급액 else 0 end) as 현금시책_세금미공제 
	, sum(case when a.지급_공제항목 = '현금시책(세금공제)' then a.지급액 else 0 end) as 현금시책_세금공제 
	  into #현금시책
	  from Pay_예외처리_수입v a (nolock)
			inner join 사원마스터_시점별V b (nolock) on a.수금사원 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
			inner join F_ORG_TopDown(@점포코드) c on b.직상점포코드 = c.점포코드
	 where a.업적년월 = @업적년월
	   and a.지급_공제항목 in ('현금시책(세금미공제)','현금시책(세금공제)')
	 group by a.수금사원

	update a 
	   set a.현금시책_세금미공제 = isnull(CONVERT(BIGINT, b.현금시책_세금미공제),0)
	   ,   a.현금시책_세금공제 = isnull(CONVERT(BIGINT, b.현금시책_세금공제),0)
	  from 수수료지급_지사상세 a(nolock), #현금시책 b
	 where a.사원코드 = b.사원코드
	   and a.업적년월 = @업적년월

	-- 현금시책 (지급)
	/*
	update a 
	   set a.현금시책_세금미공제 = a.현금시책_세금미공제 + isnull(CONVERT(BIGINT, b.현금시책_세금미공제),0)
	   ,   a.현금시책_세금공제	 = a.현금시책_세금공제 + isnull(CONVERT(BIGINT, b.현금시책_세금공제),0)
	  from 수수료지급_지사상세 a(nolock), #예외처리_지급 b
	 where a.사원코드 = b.사원코드
	   and a.업적년월 = @업적년월
	  */
END
--	현금 시책 처리 (끝)
--######################################################################################################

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
  from 수수료지급_지사상세 a(nolock), #예외처리_지급2_세전 b
 where a.사원코드 = b.사원코드
   and a.업적년월 = @업적년월

   update a 
   set a.세후기타_수동 = isnull(CONVERT(BIGINT, b.세후기타_수동),0)
  from 수수료지급_지사상세 a(nolock), #예외처리_지급2_세후 b
 where a.사원코드 = b.사원코드
   and a.업적년월 = @업적년월
	
--	세전기타_수동,세후기타_수동 (끝)
--######################################################################################################

	--##############################################################################################################################

	update	a 
	set		a.수수료계 
			= isnull(업적수수료_자동, 0) 
			+ isnull(업적수수료_수동, 0) 
			--+ isnull(유사수당_세금공제, 0)		-- =0 10월업적부터 수수료계산에서 제외됨
			--+ isnull(유사수당_세금미공제, 0) 	    -- =0 10월업적부터 수수료계산에서 제외됨
			+ isnull(현금시책_세금공제, 0) 			-- =0 10월업적부터 수수료계산에서 제외됨
			+ isnull(현금시책_세금미공제, 0) 	    -- =0 10월업적부터 수수료계산에서 제외됨
			+ isnull(세전기타_수동, 0) 
			+ isnull(세전기타_자동, 0)
			+ isnull(전월미환수잔액, 0)
	from	수수료지급_지사상세 as a (nolock)
			inner join 사원마스터_시점별V b (nolock) on a.사원코드 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
			inner join F_ORG_TopDown(@점포코드) c on b.직상점포코드 = c.점포코드
	where	a.업적년월 = @업적년월

	-- 201710 유사수당 세금미공제 추가 현진영 과장
	update	a
	set		소득세 = FLOOR((수수료계 + 유사수당_세금미공제) * 1.0 * 3 / 1000) * 10		--+ 유사수당_세금미공제 + 현금시책_세금미공제
			, 주민세 = FLOOR((수수료계 + 유사수당_세금미공제) * 1.0 * 3 / 10000) * 10	--+ 유사수당_세금미공제 + 현금시책_세금미공제
	from	수수료지급_지사상세 as a (nolock)
			inner join 사원마스터_시점별V b (nolock) on a.사원코드 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
			inner join F_ORG_TopDown(@점포코드) c on b.직상점포코드 = c.점포코드
	where	a.업적년월 = @업적년월
	and		FLOOR((a.수수료계 + 유사수당_세금미공제) * 1.0 * 3 / 1000) * 10 >= 1000		--+ 유사수당_세금미공제 + 현금시책_세금미공제

	update	a
	set		소득세 = 0
			, 주민세 = 0
	from	수수료지급_지사상세 as a (nolock)
			inner join 사원마스터_시점별V b (nolock) on a.사원코드 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
			inner join F_ORG_TopDown(@점포코드) c on b.직상점포코드 = c.점포코드
	where	소득세 < 0
	and		a.업적년월 = @업적년월

	update	a
	set		차인지급액 = 수수료계 - 소득세 - 주민세			--		- 유사수당_세금공제 - 유사수당_세금미공제
	from	수수료지급_지사상세 as a (nolock)
			inner join 사원마스터_시점별V b (nolock) on a.사원코드 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
			inner join F_ORG_TopDown(@점포코드) c on b.직상점포코드 = c.점포코드
	where	a.업적년월 = @업적년월

	/* ##########################################
	 적립금
	########################################## */

	update	a 
	set		a.적립금 = case when isnull(c.적립율,0) = 0 
							then 0 
							else
							case when 수수료계 > 0		-- 수당합계가 양수인 경우만 적립금 발생
								 then (isnull(업적수수료_자동, 0) + isnull(업적수수료_수동, 0) 
									   + isnull(세전기타_수동, 0)  ) * isnull(c.적립율/100.,0)		-- 세전 기타 포함 20180226, + isnull(세전기타_자동, 0) 는 제외 20180625
								 else 0
								 end
							end		--+ isnull(세전기타_수동, 0) + isnull(세전기타_자동, 0)
	from	수수료지급_지사상세 as a (nolock)
			left outer join (select 사원코드, max(적립율) 적립율 from 지급_유지규정_표준_사원 (nolock) where @업적년월 between left(시작일자,6) and left(종료일자,6) group by 사원코드) c 
					on a.사원코드 = c.사원코드
			inner join 사원마스터_시점별V b (nolock) on a.사원코드 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
			inner join F_ORG_TopDown(@점포코드) d on b.직상점포코드 = d.점포코드
	where	a.업적년월 = @업적년월

	-- 말일자로 업데이트
	update a
	set 금액 = isnull(b.적립금,0)
	from Pay_수수료적립 a (nolock)
		inner join 수수료지급_지사상세 b (nolock) on a.사원코드 = b.사원코드 and b.업적년월 = @업적년월 and isnull(b.적립금,0) <> 0
		inner join 사원마스터_시점별V c (nolock) on b.사원코드 = c.사원코드 and @업적년월 between c.시작년월 and c.종료년월
		inner join F_ORG_TopDown(@점포코드) d on c.직상점포코드 = d.점포코드
	where a.적립일자 = @n지급일말일


	--적립금 0 이면 삭제
	delete a
	from Pay_수수료적립 a (nolock)
		inner join 수수료지급_지사상세 b (nolock) on a.사원코드 = b.사원코드 and b.업적년월 = @업적년월 and isnull(b.적립금,0) = 0
		inner join 사원마스터_시점별V c (nolock) on b.사원코드 = c.사원코드 and @업적년월 between c.시작년월 and c.종료년월
		inner join F_ORG_TopDown(@점포코드) d on c.직상점포코드 = d.점포코드
	where a.적립일자 = @n지급일말일

	-- 지급율 0 등으로 지급액이 0 인경우 수수료적립 에 데이터가 없음, 지사에서 추가로 세전기타수수료 입력시 적립금 발생
	insert Pay_수수료적립
       (적립일자, 사원코드, 적립구분, 세전지급총액, 적립대상금액, 금액, 재지급일, 비고, 등록사원코드,등록일자,수정사원코드,수정일자)
	select @n지급일말일, a.사원코드, '적립', null, null, a.적립금, '', '', @등록사원코드, getdate(), @등록사원코드, getdate()
	  from 수수료지급_지사상세 a (nolock)
		left outer join Pay_수수료적립 b (nolock) on a.사원코드 = b.사원코드 and b.적립일자 = @n지급일말일 and b.적립구분 = '적립'
		inner join 사원마스터_시점별V c (nolock) on a.사원코드 = c.사원코드 and @업적년월 between c.시작년월 and c.종료년월
		inner join F_ORG_TopDown(@점포코드) d on c.직상점포코드 = d.점포코드
	 where a.업적년월 = @업적년월
	   and isnull(a.적립금,0) > 0
	   and b.사원코드 is null


	--수기입력한 적립금 합해서 반영
	-- 적립구분 = 적립 만 끌고오게 20171227
	update	a 
	set		a.적립금 = (select sum(isnull(금액,0)) from Pay_수수료적립v (nolock) where LEFT(적립일자,6) = @업적년월 and 사원코드 = a.사원코드 and 적립구분 = '적립')		--	and 적립구분 = '적립'
	from	수수료지급_지사상세 as a (nolock)
			inner join 사원마스터_시점별V b (nolock) on a.사원코드 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
			inner join F_ORG_TopDown(@점포코드) d on b.직상점포코드 = d.점포코드
	where	a.업적년월 = @업적년월

	-- 20171227 추가
	update	a 
	set		a.수기적립금 = ( select sum(isnull(금액,0)) from Pay_수수료적립v (nolock) 
												        where LEFT(적립일자,6) = @업적년월 
												        and 사원코드 = a.사원코드 
												        and 적립구분 = '적립'
												        and 적립일자 <> @n지급일말일 )
	from	수수료지급_지사상세 as a (nolock)
			inner join 사원마스터_시점별V b (nolock) on a.사원코드 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
			inner join F_ORG_TopDown(@점포코드) d on b.직상점포코드 = d.점포코드
	where	a.업적년월 = @업적년월

	IF ( @업적년월 < '201710' )
	BEGIN
		update a set 기지급액 = 현금시책_세금공제 
								- (FLOOR((현금시책_세금공제) * 1.0 * 3 / 1000) * 10 + FLOOR((현금시책_세금공제) * 1.0 * 3 / 10000) * 10) 
								+ 현금시책_세금미공제 							
								-- - (FLOOR((유사수당_세금공제) * 1.0 * 3 / 1000) * 10 + FLOOR((유사수당_세금공제) * 1.0 * 3 / 10000) * 10) 

								--+ 유사수당_세금미공제 
								--+ 유사수당_세금공제 
		from 수수료지급_지사상세 as a
			inner join 사원마스터_시점별V b (nolock) on a.사원코드 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
			inner join F_ORG_TopDown(@점포코드) d on b.직상점포코드 = d.점포코드
		where	a.업적년월 = @업적년월
	END	
	
	/*
	update a 
	set			적립금 = 적립금				--* -1
	,			기지급액 = 기지급액			--* -1 
	from		수수료지급_지사상세 as a
			inner join 사원마스터_시점별V b (nolock) on a.사원코드 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
			inner join F_ORG_TopDown(@점포코드) d on b.직상점포코드 = d.점포코드
	where		a.업적년월 = @업적년월
	*/

	update a 
	set			수수료총액 = 차인지급액 + 세후기타_자동 + 세후기타_수동 - isnull(적립금,0) + 세후경비_경리
	from		수수료지급_지사상세 as a
			inner join 사원마스터_시점별V b (nolock) on a.사원코드 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
			inner join F_ORG_TopDown(@점포코드) d on b.직상점포코드 = d.점포코드
	where		a.업적년월 = @업적년월

	update a 
	set			실지급액 = 수수료총액 - 기지급액 
	from		수수료지급_지사상세 as a
			inner join 사원마스터_시점별V b (nolock) on a.사원코드 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
			inner join F_ORG_TopDown(@점포코드) d on b.직상점포코드 = d.점포코드
	where		a.업적년월 = @업적년월

	update a 
	set			실지급액 = case when 실지급액 <= 0 then 0 else 실지급액 end 
	from		수수료지급_지사상세 as a
			inner join 사원마스터_시점별V b (nolock) on a.사원코드 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
			inner join F_ORG_TopDown(@점포코드) d on b.직상점포코드 = d.점포코드
	where		a.업적년월 = @업적년월



	IF ( @업적년월 = '201710' )
	BEGIN
		update 수수료지급_지사상세
		set 적립금 = 1417448
		, 실지급액	   = 0
		, 비고		   = '본사경리부요청으로 지급보류,적립전환'
		, 수정자	   = 'ADMIN'
		, 수정일자	   = getdate()
		where 업적년월 = @업적년월
		and 사원코드   = '161225'
	END

	IF ( @업적년월 = '201803' )
	BEGIN
		update 수수료지급_지사상세
		set 전월미환수잔액 = -1230007
		, 수수료계 = -1230007
		, 비고		   = '전월미환수값가져오기'
		, 수정자	   = 'ADMIN'
		where 업적년월 = @업적년월
		and 사원코드 = '1710012'
	END
	
END
