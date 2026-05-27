-- =============================================
-- Author:		오종민
-- Create date: 2017.07.28
-- Description:	지사별 수수료 집계 집계처리
-- EXEC P_수수료지급_지사집계_집계 '201801', '0000000007', 'ADMIN'
-- 2017.12.18 점포별 마감
-- 2018.03.20 전략파트는 제외(추후 작업 예정)
--
-- #################################################################
-- 중요 : 로직 변경시 'P_수수료지급_지사집계_조회' 에도 같이 반영
-- #################################################################
-- =============================================
CREATE PROCEDURE [dbo].[P_수수료지급_지사집계_집계](
	@업적년월		varchar(8)	= ''
	, @점포코드		varchar(10)	= ''
	, @등록자		varchar(10)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
		@n마감일자	varchar(10),
		@n적립금	numeric(18,0) = 0

	select @n마감일자 = convert(varchar(8), dateAdd(dd, -1, dateAdd(mm, 1, left(@업적년월, 6) + '01')), 112)

	CREATE TABLE #지사집계(
		업적년월			varchar(10)		not null
		, 사원코드			varchar(15)		not null
		, 구분				varchar(10)		not null

		, 원장수수료		numeric(18, 0)	null
		, 지급수수료		numeric(18, 0)	null
		, 분담금			numeric(18, 0)	null
		, 미수환입			numeric(18, 0)	null
		, 세전누적미수금	numeric(18, 0)	null
		, 세전경비			numeric(18, 0)	null
		, 기타지급공제		numeric(18, 0)	null
		, 지사수당합계		numeric(18, 0)	null
		, 지사장유사수당_세금공제	numeric(18, 0)	null
		, 지사장유사수당_세금미공제	numeric(18, 0)	null
		, 지사장유사수당_세금공제_지급		numeric(18, 0)	null
		, 지사장유사수당_세금미공제_지급	numeric(18, 0)	null
		, 지사장현금시책_세금공제	numeric(18, 0)	null
		, 지사장현금시책_세금미공제	numeric(18, 0)	null
		, 과표				numeric(18, 0)	null
		, 소득세			numeric(18, 0)	null
		, 주민세			numeric(18, 0)	null
		, 세후경비			numeric(18, 0)	null
		, 기지급액			numeric(18, 0)	null
		, 세후지급액		numeric(18, 0)	null
		, 사원공제			numeric(18, 0)	null
		, 세후전월정산		numeric(18, 0)	null
		, 선지급액			numeric(18, 0)	null
		, 적립금액			numeric(18, 0)	null
		, 입금액			numeric(18, 0)	null
		, 실지급액			numeric(18, 0)	null

		, 재직구분			varchar(10)		not null
		, 본부코드			varchar(10)		null
		, 지사코드			varchar(10)		null
		, 본사마감			varchar(1)		null
		, 비고				varchar(200)	null
		, 등록자			varchar(15)		null
		--, primary key(업적년월, 사원코드, 구분)
	)

	CREATE CLUSTERED INDEX 임시지사집계_IDX ON #지사집계(업적년월, 사원코드, 구분,본부코드,지사코드)

	--################		예 외 처 리 [수 입]		################
	select	*
	into	#예외처리
	from	Pay_예외처리_수입V (NOLOCK)
	where	업적년월 = @업적년월
	and		본부코드 <> '00000007'		-- 전략파트 제외

	--################		예 외 처 리 [집 게]		################
	select	a.*
	into	#예외처리_지급
	from	Pay_예외처리_지급V a (NOLOCK)
			inner join 사원마스터_시점별V b (nolock) on a.사원코드 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
			inner join F_ORG_TopDown(@점포코드) c on b.직상점포코드 = c.점포코드
	where	업적년월 = @업적년월

	-- 지사장(C00) 사원만 집계
	insert into #지사집계(업적년월,본부코드,지사코드,사원코드,구분
		,원장수수료,지급수수료,분담금,미수환입,세전누적미수금,세전경비,기타지급공제,지사수당합계,지사장유사수당_세금공제,지사장유사수당_세금미공제
		,지사장유사수당_세금공제_지급,지사장유사수당_세금미공제_지급
		,지사장현금시책_세금공제,지사장현금시책_세금미공제,소득세,주민세,세후경비,기지급액,세후지급액,사원공제,세후전월정산,선지급액,적립금액,실지급액
		,재직구분,본사마감,비고)
	select	@업적년월, b.본부, b.지사, a.사원코드, '수수료'
			, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
			, 0, 0
			--, 0, 0, 0, 0, 0, 0, 0, 0, 0, ISNULL(c.차입원금,0) * -1, 0, 0
			, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
			, a.재직구분, 'N',''
	from	사원마스터V a (nolock)
			inner join 사원마스터_시점별V b (nolock) on a.사원코드 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
			--left outer join 지사공제_선지급등록 c (nolock) on b.지사 = c.점포코드	--지사
			--inner join F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) as c
			inner join F_ORG_TopDown(@점포코드) as c
					on b.직상점포코드 = c.점포코드
			inner join 점포_수수료지사장이력 d (nolock) 
						on b.지사 = d.점포코드 
						and @업적년월 between d.시작년월 and d.종료년월
						and b.사원코드 = d.사원코드
	where	a.본부 <> '0000000007'  -- 전략파트 제외
	-- and a.직책코드 = 'C00'
			


	-- 선지급액
	-- 선지급액
	/* 20180824 김선영과장 요청 수수료반영 안함
	declare @선지급월 varchar(10) = ''
	,	@sql varchar(200) = ''

	IF ( RIGHT(@업적년월,2) = '01' )
		SET @선지급월 = '선지급1월'
	ELSE IF ( RIGHT(@업적년월,2) = '02' )
		SET @선지급월 = '선지급2월'
	ELSE IF ( RIGHT(@업적년월,2) = '03' )
		SET @선지급월 = '선지급3월'
	ELSE IF ( RIGHT(@업적년월,2) = '04' )
		SET @선지급월 = '선지급4월'
	ELSE IF ( RIGHT(@업적년월,2) = '05' )
		SET @선지급월 = '선지급5월'
	ELSE IF ( RIGHT(@업적년월,2) = '06' )
		SET @선지급월 = '선지급6월'
	ELSE IF ( RIGHT(@업적년월,2) = '07' )
		SET @선지급월 = '선지급7월'
	ELSE IF ( RIGHT(@업적년월,2) = '08' )
		SET @선지급월 = '선지급8월'
	ELSE IF ( RIGHT(@업적년월,2) = '09' )
		SET @선지급월 = '선지급9월'
	ELSE IF ( RIGHT(@업적년월,2) = '10' )
		SET @선지급월 = '선지급10월'
	ELSE IF ( RIGHT(@업적년월,2) = '11' )
		SET @선지급월 = '선지급11월'
	ELSE IF ( RIGHT(@업적년월,2) = '12' )
		SET @선지급월 = '선지급12월'

	SET @SQL = ' update a '
			 + ' set 선지급액 = -1 * isnull(( '
			 + ' select ' + @선지급월
			 + ' from Pay_지사공제선지급 d (nolock) '
			 + ' where a.사원코드 = d.사원코드 '
			 + ' and 작업년도 = ''' + LEFT(@업적년월,4) + ''' '
			 + ' ), 0) '
			 + ' from #지사집계 a '
	
	EXEC(@SQL)
	*/

	-- 적립금액
	update a
	set 적립금액 = isnull((select sum(ISNULL(d.금액,0)) from Pay_수수료적립 d (nolock) where a.사원코드 = d.사원코드 and d.적립일자 < @n마감일자 and left(d.적립일자,6) = @업적년월 ),0)		--and 적립구분 = '적립'
	from #지사집계 a
		

	-- 지사전체
	select	b.본부 as 본부코드, b.지사 as 지사코드
			, isnull(sum(원장수수료), 0) as 원장수수료, sum(isnull(업적수수료_자동, 0)) + sum(isnull(업적수수료_수동, 0)) + sum(isnull(세전기타_자동, 0)) + sum(isnull(세전기타_수동, 0)) as 업적수수료
			, sum(유사수당_세금공제) as 유사수당_세금공제, sum(유사수당_세금미공제) as 유사수당_세금미공제
			, sum(현금시책_세금공제) as 현금시책_세금공제, sum(현금시책_세금미공제) as 현금시책_세금미공제
			, sum(isnull(세전기타_자동, 0)) + sum(isnull(세전기타_수동, 0)) + sum(isnull(c.금액, 0)) as 세전기타		--
			, sum(isnull(세후기타_자동, 0)) + sum(isnull(세후기타_수동, 0)) + sum(isnull(d.금액, 0)) as 세후기타		--
	into	#원장수수료
	from	수수료지급_지사상세 as a (nolock)
			inner join 사원마스터V as b (nolock) on a.사원코드 = b.사원코드
			left outer join (select 사원코드, sum(금액) 금액 from Pay_예외처리_지급V c (nolock) where 항목구분 = 'B' and 업적년월 = @업적년월 and 수당항목명 <> '지급수수료' group by 사원코드) c on b.사원코드 = c.사원코드
			left outer join (select 사원코드, sum(금액) 금액 from Pay_예외처리_지급V d (nolock) where 항목구분 = 'C' and 업적년월 = @업적년월 
							and 수당항목명 <> '세후경비(경리)' group by 사원코드) d on b.사원코드 = d.사원코드
			inner join 사원마스터_시점별V e (nolock) on a.사원코드 = e.사원코드 and @업적년월 between e.시작년월 and e.종료년월
			inner join F_ORG_TopDown(@점포코드) f on e.직상점포코드 = f.점포코드
	where	a.업적년월 = @업적년월
	group by b.본부, b.지사

	-- 지사장 제외  수당합계는 환수제외
	select	b.본부 as 본부코드, b.지사 as 지사코드
			, isnull(sum(a.원장수수료), 0) as 원장수수료
			, sum(case when (isnull(업적수수료_자동, 0) 
			               + isnull(업적수수료_수동, 0) 
						   + isnull(세전기타_자동, 0) 
						   + isnull(세전기타_수동, 0)
						   + isnull(전월미환수잔액,0) ) < 0 
					   then 0 
					   else (isnull(업적수수료_자동, 0) 
					       + isnull(업적수수료_수동, 0) 
						   + isnull(세전기타_자동, 0) 
						   + isnull(세전기타_수동, 0)
						   + isnull(전월미환수잔액,0)) end) as 업적수수료
			, sum(유사수당_세금공제) as 유사수당_세금공제, sum(유사수당_세금미공제) as 유사수당_세금미공제
			, sum(현금시책_세금공제) as 현금시책_세금공제, sum(현금시책_세금미공제) as 현금시책_세금미공제
			, sum(isnull(세전기타_자동, 0)) + sum(isnull(세전기타_수동, 0))  as 세전기타		--+ sum(isnull(c.금액, 0))
			, sum(isnull(세후기타_자동, 0)) + sum(isnull(세후기타_수동, 0))  as 세후기타		--+ sum(isnull(d.금액, 0))
			, sum(isnull(세후경비_경리,0)) as 세후경비
	into	#원장수수료_지사장제외
	from	수수료지급_지사상세 as a (nolock)
			inner join 사원마스터V as b (nolock) on a.사원코드 = b.사원코드
			left outer join #지사집계 c on a.사원코드 = c.사원코드
			inner join 사원마스터_시점별V d (nolock) on a.사원코드 = d.사원코드 and @업적년월 between d.시작년월 and d.종료년월
			inner join F_ORG_TopDown(@점포코드) e on d.직상점포코드 = e.점포코드
	where	a.업적년월 = @업적년월
	and		c.사원코드 is null
	--and (b.직책코드 <> 'C00' or (b.직책코드='C00' and isnull(b.수수료지사장여부,'F') IN ('F','') ) )
	group by b.본부, b.지사

	-- 지사장
	select	b.본부 as 본부코드, b.지사 as 지사코드
			, isnull(sum(a.원장수수료), 0) as 원장수수료, sum(isnull(업적수수료_자동, 0)) + sum(isnull(업적수수료_수동, 0))  + sum(isnull(세전기타_자동, 0)) + sum(isnull(세전기타_수동, 0)) as 업적수수료
			, sum(유사수당_세금공제) as 유사수당_세금공제, sum(유사수당_세금미공제) as 유사수당_세금미공제
			, sum(현금시책_세금공제) as 현금시책_세금공제, sum(현금시책_세금미공제) as 현금시책_세금미공제
			, sum(isnull(세전기타_자동, 0)) + sum(isnull(세전기타_수동, 0))   as 세전기타		--		+ sum(isnull(c.금액, 0))
			, sum(isnull(세후기타_자동, 0)) + sum(isnull(세후기타_수동, 0))   as 세후기타		--	 + sum(isnull(d.금액, 0))
			, sum(isnull(세후경비_경리,0)) as 세후경비
	into	#원장수수료_지사장
	from	수수료지급_지사상세 as a (nolock)
			inner join 사원마스터V as b (nolock) on a.사원코드 = b.사원코드
			inner join #지사집계 c on a.사원코드 = c.사원코드
			inner join 사원마스터_시점별V d (nolock) on a.사원코드 = d.사원코드 and @업적년월 between d.시작년월 and d.종료년월
			inner join F_ORG_TopDown(@점포코드) e on d.직상점포코드 = e.점포코드
	where	a.업적년월 = @업적년월
	--and		b.직책코드 = 'C00' and isnull(b.수수료지사장여부,'F') = 'T'
	group by b.본부, b.지사


	-- drop table #예외금액
	select	a.본부코드, a.지사코드, sum(a.지급액) as 예외지급, sum(a.공제액) as 예외공제
	into	#예외금액
	from	Pay_예외처리_수입V as a  (NOLOCK)
			inner join 사원마스터_시점별V b (nolock) on a.수금사원 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
			inner join F_ORG_TopDown(@점포코드) c on b.직상점포코드 = c.점포코드
	where	a.업적년월 = @업적년월
	and		a.분담금반영여부 = 'Y'
	and		a.과표여부 = 'Y'
	and		isnull(a.지급액, 0) - isnull(a.공제액, 0) <> 0
	and		isnull(a.지급_공제항목, '') <> '분담금'
	and		a.본부코드 <> '0000000007'		-- 전략파트 제외
	group by a.본부코드, a.지사코드

	--################		원 장 수 수 료		################
	update	a
	set		a.원장수수료 = isnull(a.원장수수료,0) + isnull(b.예외지급,0) - isnull(b.예외공제,0)
	from	#원장수수료 as a
			inner join #예외금액 as b
			on a.지사코드 = b.지사코드

	-- 전체건 등록 후 지사장 본인건 삭제 (지급수수료)-----------------------------------	
	update	a
	set		a.원장수수료 = b.원장수수료
	from	#지사집계 as a
			inner join #원장수수료 as b
			on a.본부코드 = b.본부코드
			and a.지사코드 = b.지사코드

	--################		지 급 수 수 료		################
	update	a
	set		a.지급수수료 = b.업적수수료 * -1
	from	#지사집계 as a
			inner join #원장수수료_지사장제외 as b
			on a.본부코드 = b.본부코드
			and a.지사코드 = b.지사코드
	
	--################		사 원 공 제		################
	update	a
	set		a.사원공제 = (b.세후기타 + b.세후경비) * -1
	from	#지사집계 as a
			inner join #원장수수료_지사장제외 as b
			on a.본부코드 = b.본부코드
			and a.지사코드 = b.지사코드

	----------------------------------------------------------------------------------

	--################		분 담 금		################
	select	a.사원코드, a.지급액 as 분담금
	into	#분담금
	from	수수료상세_사원 a (NOLOCK)
			inner join 사원마스터_시점별V b (nolock) on a.사원코드 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
			inner join F_ORG_TopDown(@점포코드) c on b.직상점포코드 = c.점포코드
	where	a.수수료명 = '분담금'
	and		a.업적년월 = @업적년월
	
	update	a
	set		a.분담금 = b.분담금
	from	#지사집계 as a
			inner join #분담금 as b
			on a.사원코드 = b.사원코드

	--################		미 수 환 입		################
	select	수금사원 as 사원코드, sum(지급액) as 미수환입		--sum(공제액)
	into	#미수환입
	from	#예외처리
	where	replace(지급_공제항목, ' ', '') = '미수환입'
	group by 수금사원
	
	update	a
	set		a.미수환입 = b.미수환입
	from	#지사집계 as a
			inner join #미수환입 as b
			on a.사원코드 = b.사원코드

	--################		세 전 누 적 미 수 금		################
	--업적월 말일자 미환수금액

	select a.업적년월, b.본부, b.지사, a.사원코드, b.사원명, a.실지급액
	into   #지사미환수금액
	from	수수료지급_지사집계 as a (nolock)
			inner join 사원마스터_시점별V b (nolock) on a.사원코드 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
			inner join F_ORG_TopDown(@점포코드) c on b.직상점포코드 = c.점포코드
	where	a.업적년월 < @업적년월
	and		a.실지급액 < 0
	and		a.업적년월 = (select max(업적년월) 
	 					  from 수수료지급_지사집계 aa  (nolock)
							inner join 사원마스터_시점별V bb (nolock) on aa.사원코드 = bb.사원코드 and aa.업적년월 between bb.시작년월 and bb.종료년월
							inner join F_ORG_TopDown(@점포코드) cc on bb.직상점포코드 = cc.점포코드
	 					  where b.본부 = bb.본부
	 					  and b.지사 = bb.지사
	 					  and aa.업적년월 < @업적년월)

	update	a
	set		세전누적미수금 = isnull((select 실지급액 from #지사미환수금액 as b (nolock) 
													 where b.본부 = a.본부코드 
													 and b.지사 = a.지사코드 ), 0)
	from	#지사집계 as a

	--################		세 전 경 비		################
	select	사원코드, sum(금액) as 세전경비
	into	#세전경비
	from	#예외처리_지급
	where	수당항목명 <> '지급수수료'			--= '세전경비(경리)'
	and		항목구분 = 'B'
	group by 사원코드
	
	update	a
	set		a.세전경비 = b.세전경비
	from	#지사집계 as a
			inner join #세전경비 as b 
			on a.사원코드 = b.사원코드

	--################		기 타 지 급 공 제		################
	update	a
	set		기타지급공제 = isnull((select sum(세전기타) from #원장수수료_지사장 as b where b.지사코드 = a.지사코드), 0) - a.세전경비
	from	#지사집계 as a

	--################		지 사 수 당 합 계		################
	update	a
	set		지사수당합계 =    isnull(원장수수료, 0) 
							+ isnull(지급수수료, 0) 
							+ isnull(분담금, 0) 
							+ isnull(미수환입, 0) 
							+ isnull(세전누적미수금, 0) 
							+ isnull(세전경비, 0) 
							+ isnull(기타지급공제, 0)
							+ isnull(선지급액,0)		--선지급액 추가 201712
	from	#지사집계 as a

	--################		적 립 금		################
	update a
	set 적립금액 = 적립금액 + CASE WHEN 지사수당합계 > 0 THEN ISNULL(FLOOR( 지사수당합계 * (select max(적립율) from 지급_유지규정_표준_사원 where a.사원코드 = 사원코드 group by 사원코드) / 100 ),0) ELSE 0 END
	from #지사집계 a
		
	--################		유 사 수 당 <[수 입]> ( 세 금 공 제 / 미 공 제 )		################
	update	a
	set		지사장유사수당_세금공제 = isnull((select sum(지급액 + 공제액) 
											  from #예외처리 as b 
											  where b.수금사원 = a.사원코드 
											  and 지급_공제항목 = '물품시책(세금공제)'), 0)
	,		지사장유사수당_세금미공제 = isnull((select sum(지급액 + 공제액) 
												from #예외처리 as b 
												where b.수금사원 = a.사원코드 
												and 지급_공제항목 = '물품시책(세금미공제)'), 0)
	from	#지사집계 as a

	--################		현 금 시 책 <[수 입]> ( 세 금 공 제 / 미 공 제 )		################
	update	a
	set		지사장현금시책_세금공제 = isnull((select sum(지급액 + 공제액) 
											  from #예외처리 as b 
											  where b.수금사원 = a.사원코드 
											  and 지급_공제항목 = '현금시책(세금공제)'), 0)
	,		지사장현금시책_세금미공제 = isnull((select sum(지급액 + 공제액) 
												from #예외처리 as b 
												where b.수금사원 = a.사원코드 
												and 지급_공제항목 = '현금시책(세금미공제)'), 0)
	from	#지사집계 as a

	--################		유 사 수 당 <[지 급]> ( 세 금 공 제 / 미 공 제 )		################
	update	a
	set		지사장유사수당_세금공제_지급 = isnull((select sum(금액) 
												   from #예외처리_지급 as b 
												   where b.사원코드 = a.사원코드 
												   and 항목구분 = 'A'), 0)		--and 수당항목명 IN ('물품시책(세금공제)','유사수당')
												   
	--,		지사장유사수당_세금미공제_지급 = isnull((select sum(금액) 
	--												 from #예외처리_지급 as b 
	--												 where b.사원코드 = a.사원코드 
	--												 and 항목구분 = 'A'), 0)		--and 수당항목명 = '물품시책(세금미공제)'
	from	#지사집계 as a

	--################		현 금 시 책 <[지 급]> ( 세 금 공 제 / 미 공 제 )		################
	update	a
	set		지사장현금시책_세금공제 = a.지사장현금시책_세금공제 
									+ isnull((select sum(금액) 
											  from #예외처리_지급 as b 
											  where b.사원코드 = a.사원코드 
											  and 수당항목명 = '현금시책(세금공제)'), 0)
	,		지사장현금시책_세금미공제 = a.지사장현금시책_세금미공제 
									  + isnull((select sum(금액) 
												from #예외처리_지급 as b 
												where b.사원코드 = a.사원코드 
												and 수당항목명 = '현금시책(세금미공제)'), 0)
	from	#지사집계 as a



	--################		과 표		################
	-- 지사수당합계 음수인경우에는 과표에서 제외		case when isnull(지사수당합계, 0) < 0 then 0 else isnull(지사수당합계, 0) end
	update	a
	set		과표 =  case when isnull(지사수당합계, 0) < 0 
						 then 0 
						 else isnull(지사수당합계, 0)					-- 지사수당합계 음수 지사수당합계 0 처리
						 end 
				  + isnull(지사장유사수당_세금공제, 0)  
				  + isnull(지사장유사수당_세금미공제, 0) 
				  + isnull(지사장현금시책_세금공제, 0) 
				  + isnull(지사장현금시책_세금미공제, 0) 
				  + case when isnull(지사수당합계, 0) < 0 
						 then 0 
						 else isnull(지사장유사수당_세금공제_지급, 0)	-- 지사수당합계 음수 지사장유사수당_세금공제_지급 0 처리 
						 end 
				  + case when isnull(지사수당합계, 0) < 0 
						 then 0 
						 else isnull(지사장유사수당_세금미공제_지급, 0) -- 지사수당합계 음수 지사장유사수당_세금미공제_지급 0 처리 
						 end 
	from	#지사집계 as a
	where	isnull(지사수당합계, 0) + isnull(지사장현금시책_세금공제, 0)  <= 0

	-- 20171226
	-- 지사수당합계 + 지사장현금시책_세금공제 > 0 인 경우에는 지사수당합계+현금시책+유사수당을 과표로 잡음
	update	a
	set		과표 =  isnull(지사수당합계, 0)					-- 지사수당합계 음수 지사수당합계 0 처리 
				  + isnull(지사장유사수당_세금공제, 0)  
				  + isnull(지사장유사수당_세금미공제, 0) 
				  + isnull(지사장현금시책_세금공제, 0) 
				  + isnull(지사장현금시책_세금미공제, 0) 
				  + isnull(지사장유사수당_세금공제_지급, 0)	-- 지사수당합계 음수 지사장유사수당_세금공제_지급 0 처리 
				  + isnull(지사장유사수당_세금미공제_지급, 0) -- 지사수당합계 음수 지사장유사수당_세금미공제_지급 0 처리 

	from	#지사집계 as a
	where	isnull(지사수당합계, 0) + isnull(지사장현금시책_세금공제, 0) + isnull(지사장현금시책_세금미공제, 0)  > 0	--2018.02.02 미공제도 포함

	--################		소 득 세 / 주 민 세		################
	update	  a
	set		  소득세 = (FLOOR(과표 * 1.0 * 3 / 1000) * 10)		--* -1
			, 주민세 = (FLOOR(과표 * 1.0 * 3 / 10000) * 10)		--* -1
	from	#지사집계 as a (nolock)
	where	업적년월 = @업적년월
	and		FLOOR(과표 * 1.0 * 3 / 1000) * 10 >= 1000

	--################		세 후 경 비		################
	update	a
	set		세후경비 = isnull((select sum(금액) 
							   from #예외처리_지급 as b 
							   where b.사원코드 = a.사원코드 
							   and b.항목구분 = 'C'
							   and b.수당항목명 <> '기타세후수수료'), 0)		--IN ('세후경비(경리)')), 0)
	from	#지사집계 as a

	--################		기 지 급 액		################
	-- 지사장현금시책_세금미공제 * -1 추가
	-- 기지급액 제외 20171121

	IF ( @업적년월 < '201710' )
	BEGIN
		update	a
		set		기지급액 = 지사장현금시책_세금미공제																	--지사장유사수당_세금미공제 + 지사장유사수당_세금미공제_지급 +
						   + (( 지사장현금시책_세금공제																	--지사장유사수당_세금공제 + 지사장유사수당_세금공제_지급 +
							  - ( FLOOR(( 지사장유사수당_세금공제 + 지사장현금시책_세금공제) * 1.0 * 3 / 1000) * 10			--지사장유사수당_세금공제 + 지사장유사수당_세금공제_지급 +
								+ FLOOR(( 지사장유사수당_세금공제 + 지사장현금시책_세금공제) * 1.0 * 3 / 10000) * 10)))		--지사장유사수당_세금공제 + 지사장유사수당_세금공제_지급 +
		from	#지사집계 as a
	END
	

	--################		세 후 지 급 액		################
	-- 세후지급액에는 유사수당 제외, 지사수당합계가 음수인경우 세후경비 제외
	-- 현금시책 세금공제는 안올림, 미공제로 계산 1802 업적부터 20180326
	update	a
	set		세후지급액 = isnull(과표,0) 
						 + case when isnull(지사수당합계, 0) < 0 
								then 0 
								else isnull(세후경비,0) 
								end  
						 - isnull(소득세,0) 
						 - isnull(주민세,0) 
						 - isnull(기지급액,0)
						 
						 - isnull(지사장유사수당_세금공제, 0) 
						 - isnull(지사장유사수당_세금미공제, 0) 
						 - case when isnull(지사수당합계, 0) < 0 
								then 0 
								else isnull(지사장유사수당_세금공제_지급, 0) 
								end 
						 - case when isnull(지사수당합계, 0) < 0 
								then 0 
								else isnull(지사장유사수당_세금미공제_지급, 0) 
								end
	from	#지사집계 as a
	where	isnull(지사수당합계, 0) + isnull(지사장현금시책_세금미공제, 0)  <= 0

	update	a
	set		세후지급액 = isnull(과표,0) 
						 + isnull(세후경비,0)  
						 - isnull(소득세,0) 
						 - isnull(주민세,0) 
						 - isnull(기지급액,0)
						 
						 - isnull(지사장유사수당_세금공제, 0) 
						 - isnull(지사장유사수당_세금미공제, 0) 
						 - isnull(지사장유사수당_세금공제_지급, 0) 
						 - isnull(지사장유사수당_세금미공제_지급, 0) 
	from	#지사집계 as a
	where	isnull(지사수당합계, 0) + isnull(지사장현금시책_세금미공제, 0)  > 0

	--################		세 후 전 월 정 산		################
	update	a
	set		세후전월정산 = isnull((select sum(지급액-공제액) 
								   from #예외처리 b 
								   where b.수금사원 = a.사원코드 
								   and 지급_공제항목 = '세후전월정산'),0)
	from	#지사집계 as a

	--################		입 금 액		################
	--지사에서 실지급액(-) 를 입금한 경우 반영
	update	a
	set		입금액 = isnull((select sum(금액) 
							   from #예외처리_지급 as b 
							   where b.사원코드 = a.사원코드 
							   and b.항목구분 = 'D'), 0)		--입금액
	from	#지사집계 as a

	--################		실 지 급 액		################
	-- 지사수당합계가 음수인경우 뺐던 지사수당합계와 세후경비는 실지급액에 반영
	update	a
	set		실지급액 =	  세후지급액 
						+ 사원공제 
						+ 세후전월정산 
						+ case when isnull(지사수당합계, 0) < 0 
							   then isnull(지사수당합계, 0) 
							   else 0 
							   end 
						+ case when isnull(지사수당합계, 0) < 0 
							   then isnull(세후경비,0) 
							   else 0 
							   end 
	from	#지사집계 as a
	where	isnull(지사수당합계, 0) + isnull(지사장현금시책_세금미공제, 0)  <= 0

	update	a
	set		실지급액 =	  세후지급액 
						+ 사원공제 
						+ 세후전월정산 
						--+ isnull(지사수당합계, 0) 
						--+ isnull(세후경비,0) 
	from	#지사집계 as a
	where	isnull(지사수당합계, 0) + isnull(지사장현금시책_세금미공제, 0)  > 0

	--################		실 지 급 액		################
	--@@  선 지 급 액 반 영
	--선지급액 계산 추가 20171016, 20171214 세전으로 이동
	--update	a
	--set		실지급액 = 실지급액 + isnull(선지급액,0)
	--from	#지사집계 as a

	--@@  적 립 급 액 반 영
	--적립금 추가 20171023
	update	a
	set		실지급액 = 실지급액 - isnull(적립금액,0)
	from	#지사집계 as a

	--@@  입 금 액 반 영
	--입금액 계산 추가 20171206
	update	a
	set		실지급액 = 실지급액 + isnull(입금액,0)
	from	#지사집계 as a
	--################		최 종 결 과 저 장		################
	delete	a
	from	수수료지급_지사집계 as a
			inner join 사원마스터_시점별V b (nolock) on a.사원코드 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
			inner join F_ORG_TopDown(@점포코드) as c
					on b.직상점포코드 = c.점포코드
	where	left(업적년월,6) = @업적년월
	
	insert into 수수료지급_지사집계(업적년월,사원코드,구분
			, 원장수수료,지급수수료,분담금,미수환입
			, 세전누적미수금,세전경비,기타지급공제,지사수당합계,지사장유사수당
			, 지사장현금시책,과표,소득세,주민세,세후경비,기지급액,세후지급액,사원공제,세후전월정산,선지급액,적립금액,입금액,실지급액, 본사마감, 비고,등록사원코드,수정사원코드)
	select	a.업적년월, a.사원코드,a.구분
			,a.원장수수료,a.지급수수료,a.분담금,a.미수환입
			,a.세전누적미수금,a.세전경비,a.기타지급공제,a.지사수당합계
			,a.지사장유사수당_세금공제 + a.지사장유사수당_세금미공제 + a.지사장유사수당_세금공제_지급 as 지사장유사수당	-- + a.지사장유사수당_세금미공제_지급
			,a.지사장현금시책_세금공제 + a.지사장현금시책_세금미공제 as 지사장현금시책
			,a.과표
			,a.소득세,a.주민세,a.세후경비,a.기지급액,a.세후지급액,a.사원공제,a.세후전월정산,a.선지급액,a.적립금액,a.입금액, a.실지급액,'Y','',@등록자,@등록자
	from	#지사집계 a
	where   a.업적년월 = @업적년월


	--################		적 립 금 저 장		################
	--적립금 마스터 업데이트
	-- 총 적립금에서 해당업적월에 다른날짜에 입력한 값 차감	
	update	a
	set		금액			= isnull(b.적립금액,0) - isnull((select sum(ISNULL(d.금액,0)) 
															 from Pay_수수료적립 d (nolock) 
															 where a.사원코드 = d.사원코드 
															 and d.적립일자 < @n마감일자 
															 and left(d.적립일자,6) = @업적년월 ),0)
	,		비고			= '지사장자동계산적립금'
	,		수정사원코드	= @등록자
	,		수정일자		= getdate()
	from	Pay_수수료적립 as a
			inner join #지사집계 b on a.사원코드 = b.사원코드
	where	적립일자		= @n마감일자
	and		적립구분		= '적립'
	and     isnull(b.적립금액,0) > 0
	and		isnull(b.적립금액,0) - isnull((select sum(ISNULL(d.금액,0)) 
										   from Pay_수수료적립 d (nolock) 
										   where a.사원코드 = d.사원코드 
										   and d.적립일자 < @n마감일자 
										   and left(d.적립일자,6) = @업적년월 ),0)  <> 0


	select a.사원코드
	into   #적립용사원코드
	from   Pay_수수료적립  a (nolock)
			inner join 사원마스터_시점별V b (nolock) on a.사원코드 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
			inner join F_ORG_TopDown(@점포코드) c on b.직상점포코드 = c.점포코드
	where  a.적립일자 = @n마감일자
	and    a.적립구분 = '적립'
	and	   b.본부 <> '0000000007'		-- 전략파트 제외
	--and	   비고 = '지사장자동계산적립금'


	insert Pay_수수료적립(적립일자, 사원코드, 적립구분, 금액, 재지급일, 비고, 등록사원코드)
	select @n마감일자, a.사원코드, '적립', isnull(a.적립금액,0) - isnull((select sum(ISNULL(d.금액,0)) 
																		  from Pay_수수료적립 d (nolock) 
																		  where a.사원코드 = d.사원코드 
																		  and d.적립일자 < @n마감일자 
																		  and left(d.적립일자,6) = @업적년월 ),0)  , '','지사장자동계산적립금','system'
	from   #지사집계 a
			--left outer join Pay_수수료적립 b (nolock) on a.사원코드 = b.사원코드
	where  a.사원코드 NOT IN (select 사원코드 from #적립용사원코드)
			

END

