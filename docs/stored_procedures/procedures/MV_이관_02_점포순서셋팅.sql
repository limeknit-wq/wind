
-- MV_이관_02_점포순서셋팅

CREATE proc [dbo].[MV_이관_02_점포순서셋팅]
as
   set nocount on;
    -- 회사
    update a set 순서4='10000000000000' from 점포마스터 a where 점포코드 ='0000000001'

 -- 0. 본부 순서 기본 셋팅..	 
   -- select * from  점포마스터 where 점포분류 = '02'

	 -- 본사     0000000180   
	  update a set 순서4='10020000000000' from 점포마스터 a where 점포코드 ='0000000180'
      -- 서울본부      0000000765    
     update a set 순서4='10030000000000' from 점포마스터 a where 점포코드 ='0000000765'
	 -- 서부본부      0000000766    
     update a set 순서4='10040000000000' from 점포마스터 a where 점포코드 ='0000000766'
	 -- 영남본부      0000000767    
     update a set 순서4='10050000000000' from 점포마스터 a where 점포코드 ='0000000767' 
	 -- 한울본부  0000000566    
	 update a set 순서4='10060000000000' from 점포마스터 a where 점포코드 ='0000000566'
      -- 영업본부  0000000339    
	 update a set 순서4='10070000000000' from 점포마스터 a where 점포코드 ='0000000339'
     -- 기타  0000000239    
	  update a set 순서4='10080000000000' from 점포마스터 a where 점포코드 ='0000000239'
	 
--	select * from 점포마스터 where 점포분류 ='02'	 

/*
  drop table #지사_순서4
  drop table #지점_순서4
  drop table #팀_순서4
*/
   -- 점포 순서 재 셋팅
   -- 커서로 본부코드를 가지고 패치 돌린다.  
  declare @점포코드  varchar(10)
  create table #지사_순서4(점포코드 varchar(10),순서4 numeric(18,0))
  create table #지점_순서4(점포코드 varchar(10),순서4 numeric(18,0))
  create table #팀_순서4  (점포코드 varchar(10),순서4 numeric(18,0))

  -- 기존순서 임시로 백업  
  update 점포마스터 set 순서3_임시 = 순서3 
  
  --select * from 점포마스터 where 점포코드 in ('0000002263','0000002264','0000002265')
  
  -- 순서4 초기화.
   update 점포마스터 set 순서4 = isnull(순서3,0) where 순서4 is null
  
  DECLARE AA CURSOR FOR 


     -- 본부레벨 가져오기.(맨상단)
     select 점포코드 from 점포마스터 where 점포레벨 = 2 and 사용여부 ='T' --and 점포코드 in ('0000000766')


		OPEN AA;
	     		  
		FETCH AA INTO  @점포코드;
	     
		WHILE @@fetch_status <> -1
		BEGIN
		  -- 1.지사 순서4 셋팅  ////////////////////////////////////////////////////
		   truncate table #지사_순서4 
		   insert into #지사_순서4

		   select 점포코드 ,(ROW_NUMBER() over(order by isnull(순서3,900000000000000)) * 1000000)
		                   +(select max(순서4) from 점포마스터 where 점포코드 = a.본부) as 순서4 
		     from F_ORG_TopDown(@점포코드) a where 레벨 = 5 
		    order by 과거조직코드 
	  
		    update b set 순서4 = a.순서4
		      from #지사_순서4 a, 점포마스터 b where a.점포코드 = b.점포코드 	  
			  
       -- 2.지점순서 재 셋팅 //////////////////////////////////////////////////// 
		   truncate table #지점_순서4 
		   insert into #지점_순서4 

		   select 점포코드, 
				  (ROW_NUMBER() over(partition by 지점 order by  isnull(순서3,900000000000000)) * 10000)
				   + isnull((select max(순서4) from 점포마스터 where 점포코드 = a.지점),(select 순서4 from #지사_순서4 where 점포코드 = a.지점)) as 순서4 
			 from F_ORG_TopDown(@점포코드) a where 레벨 = 6 order by 과거조직코드 
		 
			 update b set 순서4 = a.순서4
		 	   from #지점_순서4 a, 점포마스터 b where a.점포코드 = b.점포코드 	  
	  

       -- 3.팀순서 재셋팀 ////////////////////////////////////////////////////
	   /*
		   truncate table #팀_순서4  
		   insert into #팀_순서4
		   select  점포코드, 
				  (ROW_NUMBER() over(partition by 지사,지점 order by  isnull(순서3,900000000000000)) * 100)
				  + isnull((select max(순서4) from 점포마스터 where 점포코드 = a.지점),(select 순서4 from #지점_순서4 where 점포코드 = a.지점)) as 순서4 
			 from F_ORG_TopDown(@점포코드) a where 레벨 = 6 order by 과거조직코드 
		 
			 update b set 순서4 = a.순서4
			   from #팀_순서4 a, 점포마스터 b where a.점포코드 = b.점포코드 
	   */

 	  FETCH AA INTO  @점포코드;
	     
   END
	    
   CLOSE AA;
   DEALLOCATE AA;  	   
    
   -- 검증
   -- select * from 점포마스터 where 순서3 <> 순서4 

   --4. 최종순서 반영 
   update 점포마스터 set 순서3 = 순서4
    
	select * from 점포마스터v 

	 -- select * from  F_ORG_TopDown('0000000766') 
