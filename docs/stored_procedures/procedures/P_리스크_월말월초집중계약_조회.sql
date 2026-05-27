
-- =============================================
-- Author:		박지영
-- Create date: 2020.04.02
-- Description:	월말월초집중계약_조회

-- SELECT * FROM 리스크_월말월초집중계약 WHERE 업적년월 = '202003'

-- P_리스크_월말월초집중계약_조회 '0000000000','202002'
-- =============================================
CREATE procedure [dbo].[P_리스크_월말월초집중계약_조회]
(
  @점포코드	varchar(10) = ''
 , @기준년월	varchar(8) = ''
 , @사원코드	varchar(8) = ''
 , @인사유의자	varchar(10) = ''
 , @보종		varchar(10) = ''
 , @보험사코드		varchar(80) = ''
)
as
begin

	set nocount on;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	declare 
      @전월    varchar(6) = convert(varchar(6),dateadd(m,-1,@기준년월+'01'),112),
	  @전전월  varchar(6) = convert(varchar(6),dateadd(m,-2,@기준년월+'01'),112)


	 if @보험사코드 = 'ISR100' -- 생보전체
	    set @보험사코드 = 'ISR1'
	 if @보험사코드 = 'ISR200' -- 손보전체
	    set @보험사코드 = 'ISR2'

	 -- drop table #tmp_임시결과
	select  A.업적년월
			, B.사업단명
			, B.본부명
			, B.지점명
			, isnull(B.센터명,'') 센터명
			, isnull(B.팀명,'') 팀명 
			, A.사원코드
			, B.사원명
			, B.직상점포코드
			, convert(numeric(6,1),0) 전전월건수비율
			, convert(numeric(6,1),0) 전전월보험료비율
			, convert(numeric(6,1),0) 전월건수비율 
			, convert(numeric(6,1),0) 전월보험료비율 
			, convert(numeric(6,1),0) 건수비율
			, convert(numeric(6,1),0) 보험료비율
			, convert(int,0) 신계약건수
			, convert(numeric(18,0),0) 신계약보험료
			, sum(A.생보건수  )  생보건수
			, sum(A.생보보험료)  생보보험료
			, sum(A.손보건수  )  손보건수
			, sum(A.손보보험료)  손보보험료
			, sum(A.총건수	  )  총건수
			, sum(A.총보험료  )  총보험료
			, g.순서3
			, 0 as CHK
	 into #tmp_임시결과
     from 리스크_월말월초집중계약 AS A
			inner join 
					사원마스터v AS B 
			on		a.사원코드 = b.사원코드 
			inner join 
					F_ORG_TopDown(@점포코드) g 
			on		B.직상점포코드 = g.점포코드 
			left outer join SY_HRCODE hr on a.보종코드 = hr.CD_CODE and hr.CL_CODE = 'IS22' 
	where a.업적년월 =   @기준년월
	and a.보험사코드 like @보험사코드+'%'
	and hr.STR_RELATION8 like @보종+'%'
	and a.사원코드 like '%'+@사원코드+'%'
	group by A.업적년월, B.사업단명, B.본부명, B.지점명, isnull(B.센터명,''), isnull(B.팀명,''), A.사원코드,B.사원명, B.직상점포코드 
			, g.순서3

	 -- 신계약 및 비율 셋팅
	  update a set 신계약건수 = b.신계약건수 , 신계약보험료 = b.신계약보험료 
	        , 건수비율   = case when b.신계약건수 > 0 then ((a.총건수)*1.0 / b.신계약건수*1.0)*100.0 else 0 end
            , 보험료비율 = case when b.신계약보험료 > 0 then ((a.총보험료) / b.신계약보험료)*100.0 else 0 end
	   from #tmp_임시결과 a
	   inner join 리스크_월말월초집중계약 b(nolock) on a.사원코드 = b.사원코드 and b.업적년월 = @기준년월 and b.구분 ='신계약'
	   
	-- 전전월 비율 처리
	 update a set 전전월건수비율   = b.건수비율
	             ,전전월보험료비율 = b.보험료비율 
		 from #tmp_임시결과 a
	  inner join 리스크_월말월초집중계약 b(nolock) on a.사원코드 = b.사원코드 and b.업적년월 = @전전월

	  -- 전전월 비율 처리
	 update a set 전월건수비율   = b.건수비율
	             ,전월보험료비율 = b.보험료비율 
		 from #tmp_임시결과 a
	  inner join 리스크_월말월초집중계약 b(nolock) on a.사원코드 = b.사원코드 and b.업적년월 = @전월

	  select * from #tmp_임시결과
	  order by 순서3
	
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

end
/*
  select b.STR_RELATION2,a.* from 리스크_월말월초집중계약 a 
    left outer join SY_HRCODE b on a.보종코드 = b.CD_CODE and b.CL_CODE = 'IS22' 
   where 업적년월 ='202011'
     and 구분 = '집중'
	 and b.STR_RELATION2 like '보장%'
	 */