
-- P_MV_02_점포순서셋팅

CREATE proc [dbo].[P_MV_02_점포순서셋팅]
as
   set nocount on;

   -- 초기화
   update a set 순서3=null, 순서4=null 
   from   점포마스터  a
    -- select 순서3,순서1,순서2,순서4,* from 점포마스터 

	-- select * from F_ORG_TopDown('0000000000') order by 순서3

    -- 회사
    update a set 순서3='1',순서4='1' from 점포마스터 a where 점포코드 ='0000000000'
                       

   -- 사업단레벨
    -- drop table #tmp1
    select 점포코드, (  case when (ROW_NUMBER() over ( partition by  점포분류 order by 점포코드)) < 10 
	                    then (ROW_NUMBER() over ( partition by  점포분류 order by 점포코드))*10 
						else (ROW_NUMBER() over ( partition by  점포분류 order by 점포코드)) + 1 end )
						 * 1000000000000 순서4
	 into #tmp1
	  from 점포마스터 a
	  where 점포분류='01' 
    
	-- select * from #tmp1 

	update a set 순서3 = b.순서4
	  from 점포마스터 a
	  inner join #tmp1 b on a.점포코드 = b.점포코드 
	  
	--  select 순서4,순서3,점포분류, * from 점포마스터v where 사업단 ='0000000003'
	   
	 -- select 순서3, 순서4,*  from 점포마스터v a	  where 점포분류='01' 
/*
  drop table  #본부_순서4
  drop table #지사_순서4
  drop table #지점_순서4
  drop table #팀_순서4
*/
   -- 점포 순서 재 셋팅
   -- 커서로 본부코드를 가지고 패치 돌린다.  
  declare @점포코드  varchar(10)
  create table #본부_순서4(점포코드 varchar(10),순서4 numeric(18,0))
  create table #지사_순서4(점포코드 varchar(10),순서4 numeric(18,0))
  create table #지점_순서4(점포코드 varchar(10),순서4 numeric(18,0))
  create table #팀_순서4  (점포코드 varchar(10),순서4 numeric(18,0))

  -- 기존순서 임시로 백업  
 -- update 점포마스터 set 순서3_임시 = 순서3 
  
  --select * from 점포마스터 where 점포코드 in ('0000002263','0000002264','0000002265')
  
  -- 순서4 초기화. 
    update 점포마스터 set 순서4 =0, 순서3=0 where 점포레벨 >='2' 
  
  DECLARE AA CURSOR FOR 


     -- 본부레벨 가져오기.(맨상단)
     select 점포코드 from 점포마스터 where 점포레벨 = 1 --and 사용여부 ='T' --and 점포코드 not in ('0000000008')


		OPEN AA;
	     		  
		FETCH AA INTO  @점포코드;
	     
		WHILE @@fetch_status <> -1
		BEGIN


		  -- 2.본부 순서4 셋팅  ////////////////////////////////////////////////////
		   truncate table #본부_순서4 
		   insert into #본부_순서4

		   select 점포코드 ,(ROW_NUMBER() over(order by isnull(순서3,900000000000000)) * 10000000000)
		                   +(select isnull(max(순서3),0) from 점포마스터 where 점포코드 = a.사업단) as 순서4 
                          --  ,직상점포코드, 레벨, 순서3, a.사업단 ,(select isnull(max(순서4),0) from 점포마스터v where 점포코드 = a.사업단) ㅁㅁ
		     from F_ORG_TopDown(@점포코드) a where 레벨 = 2
		    order by 과거조직코드 
			 

		    update b set 순서4 = a.순서4
		      from #본부_순서4 a, 점포마스터 b where a.점포코드 = b.점포코드 	  
 
       -- 4.지점순서 재 셋팅 //////////////////////////////////////////////////// 
		   truncate table #지사_순서4 
		   insert into #지사_순서4 

		   select 점포코드, 
				  (ROW_NUMBER() over(partition by 본부 order by  isnull(순서3,900000000000000)) * 100000000)
				   + isnull((select max(순서4) from 점포마스터 where 점포코드 = a.본부),(select 순서4 from #본부_순서4 where 점포코드 = a.본부)) as 순서4 
				  -- ,*
			 from F_ORG_TopDown(@점포코드) a where 레벨 = 4 order by 과거조직코드 
		 
			 update b set 순서4 = a.순서4
		 	   from #지사_순서4 a, 점포마스터 b where a.점포코드 = b.점포코드 	 

       -- 6.팀순서 재셋팀 ////////////////////////////////////////////////////
	   --select * from #지사_순서4 order by 점포코드 
	 
		   truncate table #팀_순서4  
		   insert into #팀_순서4
		   select  점포코드, 
				  (ROW_NUMBER() over(partition by 지점  order by  isnull(순서3,900000000000000)) * 1000000) 
				  + isnull((select max(순서4) from 점포마스터 where 점포코드 = a.지점),(select 순서4 from #지사_순서4 where 점포코드 = a.지점)) as 순서4 
			--select *
			 from F_ORG_TopDown(@점포코드) a where 레벨 = 5
			 order by 과거조직코드 
		 
			 update b set 순서4 = a.순서4
			   from #팀_순서4 a, 점포마스터 b where a.점포코드 = b.점포코드 
	 

 	  FETCH AA INTO  @점포코드;
	     
   END
	    
   CLOSE AA;
   DEALLOCATE AA;  	   
    

   --4. 최종순서 반영 
   update 점포마스터 set 순서3 = 순서4  
    where 점포레벨 > 1
    
	-- 점포변경이력에 순서 = 순서3 셋팅
   --select  a.점포코드,a.순서,b.순서3
    update a set 순서 = b.순서3
      from 점포변경이력 a
     inner join 점포마스터 b on a.점포코드 = b.점포코드 
     
   -- 검증
   -- select 순서4, * from 점포마스터v where 순서3 <> 순서4 

   -- select * from  F_ORG_TopDown('0000000000') order by 순서3

    --  select 점포코드, 점포명, 점포레벨, 직상점포코드, 사용여부, 폐쇄일자 from 점포마스터 where 순서3 = 0
	     


		 
-- 협회정보중,,, 팩스번호 셋팅   ---------------------------------------
/*
select * from tmp_협회팩스번호 a
 
 select distinct 사업단명, 지점, 지점명
   into #tmp_점포
  from 점포마스터v where 지점 <> ''

  update a set 점포코드 = b.지점 
  -- select * 
  from tmp_협회팩스번호 a
    left outer join #tmp_점포 b on a.사업단 = b.사업단명 and a.지점명 = b.지점명 

	
select 점포코드, count(*) from tmp_협회팩스번호 a
group by 점포코드 
having count(*) > 1
*/
  -- 협회팩스번호,,  최종 반영...
  update a set 팩스번호 = b.팩스번호
    from 점포마스터 a 
    inner join tmp_협회팩스번호 b on a.점포코드 = b.점포코드 


--	select 팩스번호,* from 점포마스터 where 점포코드 ='0000000712'


---------  협회폐점일자 등록,, ------------------------------------------------------------------

--delete tmp_협회폐점일자
-- 262
/*
 select *
  -- update a set 점포코드 = b.점포코드 
  from tmp_협회폐점일자 a
   inner join (  
        select distinct 사업단,사업단명,점포명 ,점포분류, 점포코드
		  from 점포마스터v where isnull(지점,'') <> '' ) b on a.사업단 = b.사업단명 and a.지점 = b.점포명 and b.점포분류='04'
 */ 
  update b set 협회폐쇄일 =a.폐점일,  
               협회등록유무 ='F' 
    from tmp_협회폐점일자 a
    inner join 점포마스터 b on a.점포코드 = b.점포코드 
