/*
작업내용 : 점포변경이력 셋팅하기 
 작성자 : ic,KIM
 작성일 : 2016.06.07
*/ 
-- DROP PROC P_DB이관_04_점포변경이력셋팅
CREATE PROC [dbo].[P_DB이관_04_점포변경이력셋팅]
AS
-- 2.조직이력 만들기

 --///////////////////////////  조직 시점별 /////////////////////////////////////////////////
 -- 시점별 조직 , 지점이상만 가지고 있음...
 truncate table OG_DEPTCLASS
 insert into OG_DEPTCLASS
 select * from OG_DEPTCLASS 
 --select * from OG_DEPTCLASS
 -- (45529개 행이 영향을 받음)
 -- 46,477

 -- 시점별 사원 
 truncate table OG_DEPTCLASSEMP
 insert into OG_DEPTCLASSEMP
 select * from OG_DEPTCLASSEMP 
 -- 4:30일 (507089개 행이 영향을 받음)
 -- 5.36 : (523358개 행이 영향을 받음)
 -- 6.16 : (539752개 행이 영향을 받음)
 --select * from OG_DEPTCLASSEMP

  -- 조직마감...(X)
  /*insert into OG_DEPTCLASSINFO
  select * from [real_ktams].[k-tams].[dbo].[OG_DEPTCLASSINFO]
  select * from OG_DEPTCLASSINFO
  */
  -- 시점별 사업장 (참고용)
  --truncate TABLE IS_ACCCOMPANYCLASS
  --INSERT INTO IS_ACCCOMPANYCLASS
  --select * from [IS_ACCCOMPANYCLASS]
 -- select * from IS_ACCCOMPANYCLASS
  -- 사업장변경이력(참고용)
  -- DROP TABLE OG_COMPANY_HISTORY
  --INSERT INTO OG_COMPANY_HISTORY
  --select * from [OG_COMPANY_HISTORY] 
--////////////////////////////////////////////////////////////////////////////////////////////////////
  
    
 --select * from OG_점포마스터 a,OG_DEPTCLASS b where a.과거조직코드 = b.CD_DEPT and a.점포레벨 < 6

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
 
 -- 신규점포만 처리하고 있음.../////////////////////////////////
 insert into  #tmp_점포(점포코드,과거조직코드)
 select 점포코드,과거조직코드 from og_점포마스터  

 -- select distinct cd_dept,CD_DIVISION into #tmp from OG_DEPTCLASS where cd_dept ='A814000'
 -- select cd_dept,count(*) from #tmp group by cd_dept having count(*) > 1

 --select * from #tmp_점포 -- 13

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

		 select 과거조직코드 from #tmp_점포 		   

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


		-- select * from #tmp_점포_RST
		 
		 -- 조직변경이력이 있는것만 찾기...
		 select CD_DEPT,COUNT(*) cnt
		   into #tmp_AA
		   from #tmp_점포_RST GROUP BY CD_DEPT HAVING COUNT(*) > 1
        
		 update a set GBN = 'Y' 
		   from #tmp_점포_RST a, #tmp_AA b 
		  where a.CD_DEPT = b.CD_DEPT

        -- select * from #tmp_점포_RST where GBN = 'Y'
		 -- 예외처리		 
		  insert into #tmp_점포_RST(과거조직코드,DT_REORG,DT_ENDORG,CD_DEPT,CD_DIVISION,NM_REMARK,GBN)
		  select 과거조직코드,DT_REORG,'999912',CD_DEPT,CD_DIVISION,NM_REMARK,NULL
		    from #tmp_점포_RST a where 과거조직코드 in ('A000002','A000003','A000004') 
		    and DT_REORG = ( select min(dt_reorg) from #tmp_점포_RST where 과거조직코드 = a.과거조직코드 ) 
          
		  DELETE from #tmp_점포_RST where 과거조직코드 in ('A000002','A000003','A000004') AND GBN = 'Y'		   

         -- 변경이력이 없는건은 종료년월에 '999912' 를 넣어준다
		 update a 
		    set DT_ENDORG ='999912'
		   from #tmp_점포_RST a
		  where GBN is null

		  -- 폐쇄점포는 폐쇄일자를 넣어야함.(신규만...)
		  update a
		    set DT_ENDORG = left(b.폐쇄일자,6)
		   from #tmp_점포_RST a, OG_점포마스터 b 
		   where a.과거조직코드 = b.과거조직코드 
		     and b.폐쇄일자 <> '99991231'
           -- 전체일경우....
            update a
		    set DT_ENDORG = left(b.폐쇄일자,6) 
		   from #tmp_점포_RST a, 점포마스터 b 
		   where a.과거조직코드 = b.과거조직코드 
		     and b.폐쇄일자 <> '99991231'

			  

         -- 변경이력이 있는건 시작,종료년월 셋팅         
		-- select *
		--  from #tmp_점포_RST a where GBN = 'Y'
		--   and DT_REORG = ( select min(dt_reorg) from #tmp_점포_RST where 과거조직코드 = a.과거조직코드 ) 
          
         -- max 일자 셋팅
		 update a set DT_ENDORG = '999912'
		   from #tmp_점포_RST a where GBN = 'Y'
		    and DT_REORG = ( select max(dt_reorg) from #tmp_점포_RST where 과거조직코드 = a.과거조직코드 ) 
          
		 -- 기존변경한 일자,  
		  update a 
		     set DT_ENDORG = convert(varchar(6),dateadd(m,-1,b.DT_REORG+'01' ),112)
		    from #tmp_점포_RST a
		    left outer join #tmp_점포_RST b on b.과거조직코드 = a.과거조직코드 and b.DT_ENDORG ='999912' 
		    where a.DT_ENDORG is null 
			
		  -- 점포코드 업데이트
		  	update a 
			  set CD_DEPT = b.점포코드
			  from #tmp_점포_RST a,점포마스터 b 
			  where a.과거조직코드 = b.과거조직코드
			
			update a 
			  set CD_DIVISION = b.점포코드
			  from #tmp_점포_RST a,점포마스터 b 
			  where a.CD_DIVISION = b.과거조직코드
             --- 신규추가한, 점포코드 업데이트...
           	update a 
			  set CD_DEPT = b.점포코드
			  from #tmp_점포_RST a,OG_점포마스터 b 
			  where a.과거조직코드 = b.과거조직코드
			
			update a 
			  set CD_DIVISION = b.점포코드
			  from #tmp_점포_RST a,OG_점포마스터 b 
			  where a.CD_DIVISION = b.과거조직코드

			   
		  -- 최종결과
		 --select * from #tmp_점포_RST
		  
		           
 
 truncate table OG_점포변경이력   
 insert into OG_점포변경이력(  -- 점포변경이력은 년월 단위로 끊는다...
점포코드    
,회사코드    
,채널        
,본부        
,사업단      
,지사        
,지점        
,팀          
,점포코드01  
,점포코드02  
,점포코드03  
,점포코드04   
,시작년월,종료년월  
--,점포구분
--,점포레벨 
,개편일자
,개편구분
,개편사유  
,등록사원코드
--,등록일자    
,수정사원코드
--,수정일자    
) 

   select a.점포코드, 회사코드, 채널,  
          case when a.점포레벨 ='4' then b.CD_DIVISION else 본부 end as 본부 , 사업단, 
		  case when left(a.점포레벨,1) ='5' then b.CD_DIVISION else 지사 end as  지사,
		  지점,
		  팀, 
		  점포코드01, 점포코드02, 점포코드03, 점포코드04,
          isnull(b.DT_REORG,left(a.개설일자,6)) as 시작년월,isnull(b.DT_ENDORG,left(a.폐쇄일자,6)) as 종료년월,
		   a.최종개편일 ,
		  '일괄등록',     --개편구분
		  a.최종개편사유,
		  'ADMIN','ADMIN'
   -- select *  
   FROM OG_점포마스터 a 
        left outer join #tmp_점포_RST b on a.점포코드 = b.CD_DEPT 
  where isnull(a.회사코드,'') <> ''  --조직이 없는 자료 제외 
  --  and CD_DEPT in  ('0000002017','0000002018','0000002019','0000002020')

  ---------------------------------------------------------------------------------------------------------

   -- select 점포코드,count(*) from OG_점포변경이력 group by 점포코드 having count(*) > 1 
   if exists(select 'x' from OG_점포변경이력 a, 점포변경이력 b where a.점포코드 = b.점포코드 and a.종료년월 = b.종료년월 and a.지점 <> b.지점)
      print 'error occer'
	   

   --#### 최종결과
 IF EXISTS(select 'X' from og_점포마스터 a where not exists( select 'x' from 점포마스터 where 과거조직코드 = a.과거조직코드 ) )
 BEGIN

    insert into 점포마스터 (
  점포코드
, 점포명
, 점포명_단축
, 점포명_풀네임
, 홈피게시명
, 점포분류
, 점포레벨
, 트리레벨
, 직상점포코드
, 지역코드
, 레벨위치
, 개설일자
, 폐쇄일자
, 최종개편일
, 최종개편사유
, 해외여부
, 그룹지점코드
, 섹션코드
, 계정구분
, 사용여부
, 화면표시여부
, 회사코드
, 채널
, 본부
, 사업단
, 지사
, 지점
, 팀
, 점포코드01
, 점포코드02
, 점포코드03
, 점포코드04
, 점포구분
, 폐점여부
, 입보확약서
, 주소
, 우편번호
, 휴대폰
, 전화번호
, 팩스번호
, 설립승인일
, 협회신고일
, 협회폐쇄일
, 협회지점번호
, 협회등록지점장코드
, 협회등록지점장명
, 사용인감번호
, 협회신고명
, 직할점포코드
, 직할여부
, 지점합산여부
, 본지사계약
, 수수료대상유무
, 소득정산대상유무
, 점포영업유무
, 심사대상유무
, 실적포함여부
, 지사등급
, 평가공제율
, 도입점포코드
, ov개시년월
, 점포유형
, 배출이전계약적용
, 배출이전등급
, 과거조직코드
, 과거점포코드
, 과거직할점포코드
, 순서1
, 순서2
, 순서3
, 등록사원코드
, 등록일자
, 수정사원코드
, 수정일자)
    select * from og_점포마스터 a
	   where not exists ( select 'x' from 점포마스터 where 과거조직코드 = a.과거조직코드 )
	     and a.본부 <> '0000000010'
	    

    insert into 점포변경이력 (점포코드,회사코드,채널,본부,사업단,지사,지점,팀,시작년월,종료년월,개편구분,개편사유)
	select 점포코드,회사코드,채널,본부,사업단,지사,지점,팀,시작년월,종료년월,개편구분,개편사유 from og_점포변경이력 a
	   where not exists(select 'x' from 점포변경이력 where 점포코드 = a.점포코드 )
	      and a.본부 <> '0000000010'

 -- ##########  점포변경이력... END ########################################
   -- 본부명 변경
  -- select * from 점포마스터 where 점포분류='02' and 점포명 like '%지역%'
   update a
     set  점포명  =  replace(점포명,'지역','')
    from 점포마스터 a where 점포분류='02' and 점포명 like '%지역%'
  
-- #######################  조직순서관련 #####################################

/*
	 -- select a.점포명,a.순서1,b.순서1,b.점포명,   convert(bigint,convert(varchar(9),b.순서1)+'06')
	  update a set 순서1 = convert(bigint,convert(varchar(9),b.순서1)+'06')
	  from 점포마스터 a, 점포마스터 b
	 where a.점포분류 ='06'
	   and a.직상점포코드 = b.점포코드 
	   and (a.순서3 is null or a.순서3 = 0)
  
	 -- select a.점포명,a.순서1,a.순서3,--b.순서1,b.순서3,b.점포명,  
	  --       convert(int,convert(varchar(9),a.순서1)+'00')
	  update a set 순서1 = convert(int,convert(varchar(9),a.순서1)+'00')
	  from 점포마스터 a 
	 where a.점포분류 < '06' 
	   and (a.순서3 is null or a.순서3 = 0)
     

	 -- select 순서1 as aa,순서2 as bb,순서3 as cc,점포명   --,  convert(numeric(18,0),convert(varchar(9),순서1)+'00')
	 update A set 순서3 = 순서1 
	   from 점포마스터 A
	  where --점포레벨 = 6 
	   --and 
	  (순서3 is null or 순서3 = 0)
	  */
 END

 /*

   select 점포코드,점포명,점포레벨, 본부명, 지사명,지점명,팀명, 지점명+' '+팀명 , 순서1,순서2,순서3 from  점포마스터v where 본부 ='0000000012'
   order by 순서3

   */
 --  order by  convert(numeric(18,0),convert(varchar(9),순서1)+'00')  --순서1
    /*
 select  *
	from 점포마스터  
 -- where 점포레벨 < 6 
  order by 순서3 asc

  select a.순서3 aa,a.순서1 bb,a.직상점포코드 dd, b.순서3 ff
    from 점포마스터 a, 점포마스터 b 
   where len(a.순서3) < 7
     and a.직상점포코드 = b.점포코드 

	 select * from 점포마스터v order by 순서3
	 */
-- ##############################################################################

  
  /*
  -- A228000 (강서지사) ,A712000 (특화지사) ,A814000 (판교지사)
  select * from #tmp_점포_RST where 과거조직코드 in ('A228000','A712000','A814000') order by 과거조직코드,DT_REORG
  
  select * from OG_DEPTCLASS  where cd_dept ='A002111' order by DT_REORG


  -- 변경이력이 여러건인 케이스
  select cd_dept,CD_DIVISION , count(*) from OG_DEPTCLASS group by cd_dept,CD_DIVISION  having count(*) > 1
    
*/

  
 ---/////////////////////////////////////////////////////////////////  점포마스터 끝  ///////////////////
 
