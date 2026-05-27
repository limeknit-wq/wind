/*
  조직이동 승인된거, 취소 원복처리...

*/
create proc P_OrgMove_사원점포이동_승인취소
   @조직변경일자  varchar(8) ,
   @직상점포코드  varchar(10)
as

  set nocount on;

--  set @조직변경일자 ='20200608'
--  set @직상점포코드 ='0000003638'
   
 -- drop table #tmp1
 -- 1. 대상자 추출
select 사원코드, 시작년월, 일련번호
  into #tmp1
 from 사원점포변경이력 a
 where 변경일자 = @조직변경일자
   and 직상점포코드 = @직상점포코드

  -- 2.기 처리된 조직이동 삭제.
  --select *
   delete a
    from 사원점포변경이력 a 
    inner join #tmp1 b on a.일련번호 = b.일련번호 
	where a.종료년월  ='99991231'

 -- 3.이전조직으로 돌리기....종료일자 받아오기...
 -- drop table #tmp2
 select a.사원코드, max(b.종료년월) as 변경대상_종료년월
   into #tmp2
  from #tmp1 a
   inner join 사원점포변경이력 b on a.사원코드 = b.사원코드 and b.종료년월 <> '99991231'
   group by a.사원코드 
    
 -- 4. 종료일자 변경
   update b set 종료년월 ='99991231'
   from #tmp2 a
    inner join 사원점포변경이력 b on a.사원코드 = b.사원코드 and b.종료년월 = a.변경대상_종료년월


/*
 -- 직상점포 코드 체크
  select 직상점포, * from 사원마스터 a 
     inner join #tmp1 b on a.사원코드 = b.사원코드 
	  
   select * from 사원점포변경이력 where 사원코드 ='M820197'

  
  select * from 사원점포변경이력 a
    inner join #tmp1 b on a.사원코드 = b.사원코드
  order by a.사원코드 

   */

