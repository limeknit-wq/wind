 /*
 - 보종코드 엑셀 업로드시 엑셀 양식 셋팅
 - IC,Kim
 - 2017.07.05
 */

create proc P_InsureanceNM_상품보종관리_엑셀양식
as
 set nocount on;

-- 원수사명
select nm_code 원수사명,'' 보종명,'' 보종상세, row_number() over (order by no_sort) as 순서 
  into #tmp1
  from SY_HRCODE where CL_CODE ='IS01' and yn_use ='T' and cd_code not in ('*') order by no_sort  

-- 보종명
select '' 원수사명,nm_code 보종명,'' 보종상세, row_number() over (order by no_sort) as 순서  
  into #tmp2  -- drop table #tmp2
  from SY_HRCODE where CL_CODE ='IS22' and yn_use ='T' and cd_code not in ('*') order by no_sort  

-- 보종상세
select '' 원수사명,'' 보종명,nm_code 보종상세,row_number() over (order by no_sort) as 순서 
   into #tmp3  -- drop table #tmp3
  from SY_HRCODE where CL_CODE ='IS106' and yn_use ='T' and cd_code not in ('*') order by no_sort 

-- 전체조회
  select a.원수사명,isnull(b.보종명,'') 보종명, isnull(c.보종상세,'') 보종상세  from #tmp1 a
    left outer join #tmp2 b on a.순서 = b.순서
	left outer join #tmp3 c on a.순서 = c.순서 


