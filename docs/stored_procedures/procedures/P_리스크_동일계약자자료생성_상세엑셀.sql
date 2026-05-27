
-- =============================================
-- Author:		박지영
-- Create date: 2020.03.19
-- Description:	동일계약자분산계약

-- select * from 계약마스터_통계V
-- EXEC [dbo].[P_리스크_동일계약자자료생성_상세조회] 'A', '202002', '0000000098', 'M215073'
-- EXEC [dbo].[P_리스크_동일계약자자료생성_상세조회] 'B', '202002', '0000000848',  '문인옥'

-- select * from 리스크_동일계약자_통계 where 기준년월 ='202002' and 수금사원코드 ='M430522'
-- select * from 리스크_동일계약자_기본자료  where 기준년월 ='202002' and 수금사원코드 ='M430522'

 -- P_리스크_동일계약자자료생성_상세엑셀  '202101','0000002729' 
-- =============================================
CREATE procedure [dbo].[P_리스크_동일계약자자료생성_상세엑셀]
(  
   @기준년월	varchar(8) = ''
 , @수금지점	varchar(10) = '' 
)
as
begin

	set nocount on;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	declare 
		@집계시작일 varchar(8) = convert(varchar(8),dateadd(m,-24, @기준년월	+'01'),112)  -- 20190801
		,@집계종료일 varchar(8) = @기준년월+'31'

	--if	@구분 = 'A'
	--begin 
        
	 
    -- 공통처리...
	select a.기준년월, a.수금지점코드,b.모집사원코드 as 수금사원코드, a.계약자명, count(*) 건수
	  into #tmp_모집자건수   -- drop table #tmp_모집자건수
	  from 리스크_동일계약자_기본자료(nolock) a
	  inner join 리스크_동일계약자_통계(nolock) a2 on a.수금지점코드 = a2.수금지점코드 and a.계약자명 = a2.계약자명  and a2.기준년월 = a.기준년월 and a2.구분 = 'B'
	  inner join 계약마스터_통계V b(nolock) on
	                                 b.계약일자 between @집계시작일 and @집계종료일
									 and  b.계약상태 not in ('C04','C02' )  -- 반송, 청약철회 제외, 해지 제외.
	                                 and  b.모집_지점     = a.수금지점코드   
	                                 and  b.모집사원코드  = a.수금사원코드  
	                                 and  b.계약자명      = a.계약자명 
	                                 
	 where a.기준년월 =  @기준년월   
	   and a.수금지점코드 = @수금지점
	  -- and a.수금사원코드 = @사원
	  group by a.기준년월, a.수금지점코드,b.모집사원코드, a.계약자명 
	  

		select  a.모집_사업단명 as 사업단
		        , a.모집_본부명 as 본부
				, a.모집_지점명 as 지점
				, isnull(a.모집_센터명,'') as 센터 
				, isnull(a.모집_팀명,'')   as 팀
				, a.모집사원코드 as 사원코드
				, a.모집_사원명 as 사원명
				, b.입사일자 as 입사일
				, isnull(b.퇴직일자,'') as 퇴사일				
				, a.보험사코드 as 보험사
				, a.증권번호
				, a.보종코드 as 보종
				, a.실보험료 as 보험료
				, a.최종납입회차 as 회차
				, a.계약자명 as 계약자
				, isnull(a.계약자주민번호,'') as 계약자생년월일
				, isnull(a.주피보험자명,'') as 피보험자
				, a.최종납입월도 as 최종납입월
				, a.계약상태명 as 계약상태
				, a.수납상태 as 수금상태
				, a.계약일자 as 계약일
				, isnull(a.소멸일자,'') as 소멸일
				, a.납입주기
				, c.상품명
				, a.모집사원코드 as 모집인코드
				, a.모집_사원명 as 모집인
				, a.수금사원코드 as 수금인코드
				, a.수금_사원명 as 수금인

		from 계약마스터_통계V as a
		  inner join #tmp_모집자건수 a2 on a.모집사원코드 = a2.수금사원코드 and a.계약자명 = a2.계약자명 
		  inner join 사원마스터V as b   on		a.모집사원코드 = b.사원코드
		  inner join 계약마스터V as c	on		a.증권번호 = c.증권번호 
		where a.계약일자 between @집계시작일 and @집계종료일
		and a.모집_지점 = @수금지점
		--and a.모집사원코드 = @사원
		and a.계약상태 not in ('C04','C02' )  -- 반송, 청약철회,해지 제외
		-- order by a.모집사원코드
	-- end
	/*

	else if @구분 = 'B'
	begin
		select a.모집_사업단명 as 사업단
				, a.모집_본부명 as 본부
				, a.모집_지점명 as 지점
				, isnull(a.모집_센터명,'') as 센터 
				, isnull(a.모집_팀명,'')   as 팀
				, a.모집사원코드 as 사원코드
				, a.모집_사원명 as 사원명
				, b.입사일자 as 입사일
				, b.퇴직일자 as 퇴사일				
				, a.보험사코드 as 보험사
				, a.증권번호
				, a.보종코드 as 보종
				, a.실보험료 as 보험료
				, a.최종납입회차 as 회차
				, a.계약자명 as 계약자
				, a.계약자주민번호 as 계약자생년월일
				, a.주피보험자명 as 피보험자
				, a.최종납입월도 as 최종납입월
				, a.계약상태명 as 계약상태
				, a.수납상태 as 수금상태
				, a.계약일자 as 계약일
				, a.소멸일자 as 소멸일
				, a.납입주기
				, c.상품명
				, a.모집사원코드 as 모집인코드
				, a.모집_사원명 as 모집인
				, a.수금사원코드 as 수금인코드
				, a.수금_사원명 as 수금인

		from 계약마스터_통계V as a
		inner join 
				사원마스터V as b
		on		a.모집사원코드 = b.사원코드
		inner join 
				계약마스터V as c
		on		a.증권번호 = c.증권번호
		inner join 리스크_동일계약자_통계 a2 on a2.기준년월 = @기준년월 and a2.구분 = 'B' and a.모집_지점 = a2.수금지점코드 and a.계약자명 = a2.계약자명 
		--inner join ( select distinct 수금지점코드, 수금사원코드, 계약자명 from 리스크_동일계약자_기본자료(nolock) where 기준년월 = @기준년월 and 수금지점코드 = @수금지점) as d 
		---       on d.수금지점코드 = c.모집_지점 and d.수금사원코드 = c.모집사원코드 and d.계약자명 = c.계약자명 
		where a.계약일자 between  @집계시작일  and @집계종료일 
		and a.모집_지점 = @수금지점
		--and a.계약자명 = @사원
		and a.계약상태 not in ('C04','C02' )  -- 반송, 청약철회 제외
	end


	-- select * from 리스크_동일계약자_통계 where 기준년월 ='202101' and 구분='B'
	*/

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

end