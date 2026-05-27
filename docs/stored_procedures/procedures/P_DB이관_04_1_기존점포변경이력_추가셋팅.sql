/*
작업내용 : 점포변경이력 셋팅하기 
 작성자 : ic,KIM
 작성일 : 2016.06.07
*/ 
-- DROP PROC P_DB이관_04_점포변경이력셋팅
CREATE PROC [dbo].[P_DB이관_04_1_기존점포변경이력_추가셋팅]
AS
-- 2.조직이력 만들기
  

 -- drop table #tmp_점포
 create table #tmp_점포 (
   점포코드         nvarchar(10) null, 
   과거조직코드     nvarchar(10) null,
   DT_REORG         nvarchar(6)  null,
   CD_DEPT          nvarchar(10) null,
   CD_DIVISION      nvarchar(10) null,
   NM_REMARK        nvarchar(100) null
 )
 -- drop table #tmp_점포_RST
 create table #tmp_점포_RST ( 
   과거조직코드     nvarchar(10) null,
   DT_REORG         nvarchar(6)  null,
   DT_ENDORG        nvarchar(6)  null,
   CD_DEPT          nvarchar(10) null,
   CD_DIVISION      nvarchar(10) null,
   NM_REMARK        nvarchar(100) null,
   GBN              nvarchar(1) null    -- 구분... NULL: 999912 로 셋팅.. 조직이동없음.. Y:시작년월, 종료년월 체크할것... 
 )

 --insert into  #tmp_점포(점포코드,과거조직코드)
 --select 점포코드,과거조직코드 from 점포마스터 where 점포코드 in ('0000000031','0000000899')
  
  --///////// 기존에 변경됀것 처리 

 -- 1.  ktams 에서 최종 직상점포코드 가져오기
	 select CD_DEPT,CD_DIVISION ,'0000000000' 점포코드, '0000000000' 직상점포
	    into #tmp_og_class  -- drop table #tmp_og_class
	  from OG_DEPTCLASS a where DT_REORG = (select max(dt_reorg) from OG_DEPTCLASS where cd_dept = a.cd_dept)
	 and CD_DEPT <> 'A000001'
	  
	 update a set 점포코드 =b.점포코드  from #tmp_og_class a inner join 점포마스터 b on a.CD_DEPT = b.과거조직코드 
	 update a set 직상점포 =b.점포코드  from #tmp_og_class a inner join 점포마스터 b on a.CD_DIVISION = b.과거조직코드 
	  delete from #tmp_og_class where 점포코드 ='0000000000'
	  -- 본사조직변된것 제외...기반영됨.
	  delete from #tmp_og_class where cd_dept in ('A001110','A001200','A002120','A002130')

	 -- 2. 신시스템에서 점포변경이력에서 최종 직상점포코드가져오기
	 insert into  #tmp_점포(점포코드,과거조직코드)
	  select b.CD_DEPT,b.CD_DIVISION from 점포마스터 a
	     left outer join #tmp_og_class b on a.점포코드 = b.점포코드
	   where a.점포코드 <> '0000000001'
	     and a.직상점포코드 <> b.직상점포

		  

 -- 조직 변경이력건......////////////////////////////////////////////////////////////////

 delete from #tmp_점포_RST
  
   
 -- fetch 로 돌면서 처리... 

		 declare  @과거조직코드 nvarchar(10),
		          @DT_REORG nvarchar(6),
				  @CD_DEPT  nvarchar(10),
				  @CD_DIVISION nvarchar(10),
				  @NM_REMARK nvarchar(100),

				  @PRE_CD_DEPT nvarchar(10) = '',
				  @PRE_CD_DIVISION nvarchar(10)=''

		 DECLARE BB CURSOR FOR

		 -- 직상점포코드로 아래를 찾는다...
		 select 점포코드 from #tmp_점포  

		 OPEN BB;
       	 	  
		   FETCH BB INTO  @과거조직코드
       	     
			   while @@fetch_status <> -1
			   begin          
					   -- 점포별로 다시 루핑돌리기
					   select  @PRE_CD_DIVISION = ''
					   DECLARE GG CURSOR FOR
					     
						 select DT_REORG,CD_DEPT,CD_DIVISION,NM_REMARK from OG_DEPTCLASS WHERE CD_DEPT = @과거조직코드 ORDER BY DT_REORG		   

						 OPEN GG;
       	 	  
						   FETCH GG INTO  @DT_REORG,@CD_DEPT,@CD_DIVISION,@NM_REMARK 
       	     
							   while @@fetch_status <> -1
							   begin          
					                if(@PRE_CD_DIVISION <> @CD_DIVISION) BEGIN  -- 이전거랑 틀릴때만 반영..
								      insert into #tmp_점포_RST(과거조직코드,DT_REORG,CD_DEPT,CD_DIVISION,NM_REMARK)
					                  select @과거조직코드,@DT_REORG,@CD_DEPT,@CD_DIVISION,@NM_REMARK 
									END
									set @PRE_CD_DIVISION = @CD_DIVISION
									
								  FETCH GG INTO  @DT_REORG,@CD_DEPT,@CD_DIVISION,@NM_REMARK 
							   end
       	     
						 CLOSE GG;
						 DEALLOCATE GG;  	
					 -- 점포별 과거찾기..END

				  FETCH BB INTO  @과거조직코드
			   end
       	     
		 CLOSE BB;
		 DEALLOCATE BB;  	
		   

 -- 조직이력 가져오기 

  update a 
    set cd_dept = b.점포코드 
   from #tmp_점포_RST a
     inner join 점포마스터 b on a.cd_dept = b.과거조직코드 

  update a 
    set CD_DIVISION = b.점포코드 
   from #tmp_점포_RST a
     inner join 점포마스터 b on a.CD_DIVISION = b.과거조직코드 
   

	-- 최종결과인데...
	select a.CD_DEPT 점포코드,b.회사코드,b.본부,b.지사,a.CD_DEPT 지점 ,a.DT_REORG 시작년월,a.DT_ENDORG 종료년월 ,0 구분
	 into #tmp_이력  -- drop table #tmp_이력
	 from #tmp_점포_RST a, 점포마스터 b 
	where --a.cd_dept = '0000000537' 
	 -- and 
	 a.CD_DIVISION = b.점포코드 
	 -- max(종료일자)셋팅
	update a set 종료년월 ='999912' from #tmp_이력 a where a.시작년월 = (select max(시작년월) from #tmp_이력 where 점포코드 = a.점포코드)
	  

	-- 사원별 , 점포변경일자 순으로...
	select *, ROW_NUMBER() OVER (PARTITION BY 점포코드 ORDER BY 시작년월 DESC) RANK
	  INTO #tmp_RANK
      from #tmp_이력 order by 점포코드  
     

	 update a set 구분 = b.RANK 
	   from #tmp_이력 a, #tmp_RANK b
	  where a.점포코드 = b.점포코드
	    and a.시작년월 = b.시작년월
		    

    -- select * from #tmp_사원점포이력_다건 order by 사원코드 , 구분

	 -- 갯수만큼 Looping 돌기...
	 declare @max_cnt int = 0, @max_cnt2 int
	 select @max_cnt = max(구분) from #tmp_이력 
	 select @max_cnt2 = 1

	 while (@max_cnt2 < @max_cnt + 1) begin
		-- select b.구분,b.사원코드,b.점포코드,a.시작일자,a.종료일자, b.시작일자,convert(varchar(8),dateadd(d,-1,a.시작일자),112) as 종료
		   update b
		     set 종료년월 = convert(varchar(6),dateadd(d,-1,a.시작년월+'01'),112)
			 from #tmp_이력 a, #tmp_이력 b 
			where a.점포코드 = b.점포코드
			  and a.구분 = @max_cnt2 
			  and b.구분 = @max_cnt2 + 1
			 -- and a.사원코드 ='208850'
			  set @max_cnt2 = @max_cnt2 + 1
     end
	 -- Looping 종료....
	 	 
 
  -- 점포마스터 변경
   update a
      set 회사코드=b.회사코드 ,본부 = b.본부, 지사 = b.지사, 지점 = b.지점, 직상점포코드 = b.지사  
     from 점포마스터 a, #tmp_이력 b 
    where a.점포코드 = b.점포코드 
	  and b.종료년월 ='999912'

  -- 점포이력변경	     
  delete b from #tmp_이력 a, 점포변경이력 b where a.점포코드 = b.점포코드  
  insert into 점포변경이력 (점포코드,회사코드,채널,본부,사업단,지사,지점,팀,시작년월,종료년월,개편구분,개편사유,등록사원코드,수정사원코드)
  select 점포코드,회사코드,'',본부,'',지사,지점,'',시작년월,종료년월,'','신시스템이관','ADMIN','ADMIN' from #tmp_이력
 
 -- 하위팀도 처리해야함....

 /*
  

 -- 변경된것...조직이력 찾고 있는거...
select 점포명,점포코드,과거조직코드,직상점포코드,직상점포명 from 점포마스터v where 과거조직코드 in (
'A328006'
,'A421002'
,'A316001'
)
 
 */


  


   

    
  
  
 ---/////////////////////////////////////////////////////////////////  점포마스터 끝  ///////////////////
 

