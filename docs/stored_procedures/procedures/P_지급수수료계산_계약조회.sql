
-- =============================================
-- Author: 김종진
-- Create date: 2016.08.15
-- Description:	

-- exec P_지급수수료계산_계약조회 '20160630','0000016','00000'
-- select 비밀번호,* from 사원마스터 where 사원명 like '%배정환%'
-- =============================================
CREATE PROCEDURE [dbo].[P_지급수수료계산_계약조회]
(
	@마감일자	varchar(10) = ''
	,@본부코드	varchar(15) = ''
	,@보험사코드 varchar(10) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare 
		@n보험사코드 varchar(10)

	create table #tmp보험사(
		보험사코드 varchar(10)
		,상품보종 varchar(50)
		,선지급개월	int default 0
		,총지급회차 int default 0
	) 

	select @n보험사코드 = case when (@보험사코드 = '' or @보험사코드 = '전체' or @보험사코드 = '00000') then '%%' else '%'+@보험사코드+'%' end

	insert into #tmp보험사(보험사코드,선지급개월,총지급회차)
	select	보험사코드,max(선지급월) ,max(총지급회차)
	from	지급_유지규정_사원 as a (nolock)
			inner join 사원마스터V as b (nolock) on a.사원코드 = b.사원코드
	where	보험사구분 = '손보'
	and		b.본부 = @본부코드
	group by 보험사코드
	union all
	select	보험사코드,max(선지급월) ,max(총지급회차)
	from	지급_유지규정_사원 as a (nolock)
			inner join 사원마스터V as b (nolock) on a.사원코드 = b.사원코드
	where	보험사구분 = '생보'
	and		b.본부 = @본부코드
	group by 보험사코드

	/*
	마감월 구분 사원코드 사원명 보험사코드 보험사명 증권번호 계약일자 회차 보험료 환산보험료 상품보종 환수수수료 수납구분
	시스템 오픈시점일자 기준 계약상태 제외 구분 있어야 함
	*/

	select	left(@마감일자,6) as 마감월
			,case when 계약상태 = '정상'
			      then (case when left(계약일자,6) >=  left(@마감일자,6) 
							 then '신계약'
							 else '유지'
						end)
				  else 계약상태 
			 end as 구분
			,수금사원코드,수금사원명,제휴사,보험사명,증권번호,계약일자,납입회차
			,납입보험료,환산보험료,0 as 환수수수료, '' 수납구분

			,(case	when datediff(mm, 계약일자, @마감일자) = 0 
					then 1
					else datediff(mm, 계약일자, @마감일자) +1
			  end) as 경과회차

			  ,보험사구분 ,상품종류 ,계약구분 ,납입방법
	into	#tmp계약
	from	계약마스터_GA_2V (nolock)
	where	본부코드 = @본부코드
	and		제휴사 like @n보험사코드

	-- 수수료 미계산 계약건 삭제 처리
	delete	a
	from	#tmp계약 as a
	where	계약일자 < @마감일자
	and		구분 in('반송','자유','해지','해약','납입면제','철회','민원','실효','품보','무효&해지','소멸','완납','사고해지','휴면','청약철회')
	
	delete	a 
	from	#tmp계약 as a 
			inner join #tmp보험사 as b on a.제휴사 = b.보험사코드
	where	a.경과회차 > b.총지급회차

	delete	a from #tmp계약 as a where a.계약일자 > @마감일자

	-- 결과
	select	마감월,구분,수금사원코드 as 사원코드,수금사원명 as 사원명,제휴사 as 보험사코드,보험사명
			,증권번호,계약일자,경과회차 as 회차,납입보험료 as 보험료,환산보험료,상품종류 as 상품보종,환수수수료,납입방법 as 수납구분,계약구분
	from	#tmp계약
	order by 보험사구분,제휴사


END
