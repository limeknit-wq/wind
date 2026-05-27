  
/*
작업내용 : 사원점포변경이력,직책변경이력, 사용인코드, 사원상세1,2 , 계좌정보 셋팅하기 
 작성자 : ic,KIM
 작성일 : 2016.06.07
*/ 
-- DROP PROC P_DB이관_05_사원정보관련셋팅
CREATE PROC [dbo].[P_DB이관_05_사원정보관련셋팅]
AS
  --###### 1. 사원점포변경이력 셋팅.. ####################################################/////////////////////////////////////////

 PRINT ' START  ';
 PRINT GETDATE();

 IF Exists( select 'x' from HU_PERSON a where not exists (select 'x' from 사원마스터 where 사원코드 = a.NO_EMP) ) 
 BEGIN

  -- 28
-- 2. 사원마스터의 조직코드 변경된거랑 매칭처리, 점포코드 임... = 지점.. 
  
update a set CD_DEPT00 = b.cd_dept from HU_PERSON a, og_dept_mst b where a.cd_dept00 = b.old_cd_dept
update a set CD_DEPT02 = b.cd_dept from HU_PERSON a, og_dept_mst b where a.cd_dept02 = b.old_cd_dept
update a set CD_DEPT04 = b.cd_dept from HU_PERSON a, og_dept_mst b where a.cd_dept04 = b.old_cd_dept
update a set CD_DEPT05 = b.cd_dept from HU_PERSON a, og_dept_mst b where a.cd_dept05 = b.old_cd_dept
update a set CD_DEPT06 = b.cd_dept from HU_PERSON a, og_dept_mst b where a.cd_dept06 = b.old_cd_dept
 
 -- 점포코드 = 지점코드
 update a set cd_dept = cd_dept05 from HU_PERSON a 

 -- 회사에 바로 붙어 있는 사원...??
 --select * from HU_PERSON where cd_dept ='A000101'

 -- 점포가 없는 사원
 --select * from HU_PERSON where cd_dept is null 

 --select * from OG_DEPTCLASSEMP where no_emp='203117' order by DT_REORG  

  -- ##### 사원점포이력 생성  looping 돌면서 찾기.. //////////////////////////////////////////
  -- 사원점포변경이력...임시
  create table #tmp_사원점포이력(
    사원코드    nvarchar(10) null, 
	점포코드    nvarchar(10) null, 
	갯수        int,
	시작일자    nvarchar(8) null, 
	종료일자    nvarchar(8) null, 
	구분        nvarchar(1) null
  )
  create table #tmp_사원점포이력_다건(
    사원코드    nvarchar(10) null, 
	점포코드    nvarchar(10) null, 
	갯수        int,
	시작일자    nvarchar(8) null, 
	종료일자    nvarchar(8) null, 
	구분        nvarchar(1) null
  )
  
  -- drop table #tmp_사원
  select distinct cd_dept,no_emp into #tmp_사원  from OG_DEPTCLASSEMP

  insert into #tmp_사원점포이력(사원코드,갯수) 
  select no_emp,count(*) cnt from #tmp_사원 group by no_emp  
  
  -- 점포갯수가 1개인건, 점포변경이력이 1개 점포만 변경된걸로 봄.
  update a
     set 점포코드 = b.CD_DEPT,구분='Y'
   from #tmp_사원점포이력 a
     inner join  #tmp_사원 b on a.사원코드 = b.NO_EMP
  where a.갯수 = 1

    -- 1개인건, 시작일자 셋팅...
    update a
	 set 시작일자 = b.DT_REORG + '01', 종료일자 ='99991231'
	 from #tmp_사원점포이력 a
    inner join OG_DEPTCLASSEMP b on a.사원코드 = b.NO_EMP
	           and a.점포코드 = b.CD_DEPT
			   and b.DT_REORG = (select min(dt_reorg) from OG_DEPTCLASSEMP where no_emp = b.NO_EMP and CD_DEPT = b.CD_DEPT)
   where 구분 ='Y'

  -- select * from #tmp_사원점포이력 a where 구분 is null

   delete from #tmp_사원점포이력_다건
 -- fetch 로 돌면서 처리... 
   
		 declare  @사원코드 nvarchar(10),
		          @DT_REORG nvarchar(6),
				  @CD_DEPT  nvarchar(10),
				  @PRE_CD_DEPT nvarchar(10) = '',
				  @PRE_CD_DIVISION nvarchar(10)=''

		 DECLARE BB CURSOR FOR

		 select 사원코드 from #tmp_사원점포이력 a where 구분 is null	   

		 OPEN BB;
       	 	  
		   FETCH BB INTO  @사원코드
       	     
			   while @@fetch_status <> -1
			   begin          
					   -- 점포별로 다시 루핑돌리기
					   select  @PRE_CD_DEPT = ''
					   DECLARE GG CURSOR FOR
					     
						 select DT_REORG,CD_DEPT  from OG_DEPTCLASSEMP WHERE no_emp = @사원코드 ORDER BY DT_REORG		   

						 OPEN GG;
       	 	  
						   FETCH GG INTO  @DT_REORG,@CD_DEPT
       	     
							   while @@fetch_status <> -1
							   begin          
					                if(@PRE_CD_DEPT <> @CD_DEPT) BEGIN  -- 이전거랑 틀릴때만 반영..
								      insert into #tmp_사원점포이력_다건(사원코드,점포코드,시작일자)
					                  select @사원코드,@CD_DEPT,@DT_REORG+'01'
									END
									set @PRE_CD_DEPT = @CD_DEPT

								  FETCH GG INTO  @DT_REORG,@CD_DEPT 
							   end
       	     
						 CLOSE GG;
						 DEALLOCATE GG;  	
					 -- 점포별 과거찾기..END

				  FETCH BB INTO  @사원코드
			   end
       	     
		 CLOSE BB;
		 DEALLOCATE BB;  	

  --SELECT * FROM #tmp_사원점포이력_다건

  -- max(시작일자)건 ,   '99991231' 로 셋팅.
  -- SELECT a.시작일자,b.DT_RETIRE ,* 
   update a set 종료일자 ='99991231'
   FROM #tmp_사원점포이력_다건 a 
     inner join HU_PERSON b on a.사원코드 = b.NO_EMP 
    where a.시작일자 = (select max(시작일자) from #tmp_사원점포이력_다건 where 사원코드 = a.사원코드)
	
	-- 사원별 , 점포변경일자 순으로...
	select *, ROW_NUMBER() OVER (PARTITION BY 사원코드 ORDER BY 시작일자 DESC) RANK
	  INTO #tmp_RANK
      from #tmp_사원점포이력_다건 order by 사원코드  
    
	 update a set 구분 = b.RANK
	   from #tmp_사원점포이력_다건 a, #tmp_RANK b
	  where a.사원코드 = b.사원코드
	    and a.시작일자 = b.시작일자

    -- select * from #tmp_사원점포이력_다건 order by 사원코드 , 구분

	 -- 갯수만큼 Looping 돌기...
	 declare @max_cnt int = 0, @max_cnt2 int
	 select @max_cnt = max(구분) from #tmp_사원점포이력_다건 
	 select @max_cnt2 = 1

	 while (@max_cnt2 < @max_cnt + 1) begin
		-- select b.구분,b.사원코드,b.점포코드,a.시작일자,a.종료일자, b.시작일자,convert(varchar(8),dateadd(d,-1,a.시작일자),112) as 종료
		   update b
		     set 종료일자 = convert(varchar(8),dateadd(d,-1,a.시작일자),112)
			 from #tmp_사원점포이력_다건 a, #tmp_사원점포이력_다건 b 
			where a.사원코드 = b.사원코드
			  and a.구분 = @max_cnt2 
			  and b.구분 = @max_cnt2 + 1
			 -- and a.사원코드 ='208850'
			  set @max_cnt2 = @max_cnt2 + 1
     end
	 -- Looping 종료....

	 -- 단건과 다건처리한거 합치기...
	 insert into #tmp_사원점포이력_다건
	 select * from #tmp_사원점포이력 where 갯수 = 1

	 -- 최종결과
	-- select * from #tmp_사원점포이력_다건 --where 사원코드 ='202246' 
	  
-- 퇴사자도 조직변경이력에는 max 일자에 99991231 로 넣어줘야함...
--   select DT_RETIRE,* from HU_PERSON where no_emp='100079'
--   select * from OG_DEPTCLASSEMP where no_emp='100079' order by DT_REORG

 -- 최종결과 등록하기...

 truncate table og_사원점포변경이력
 insert into og_사원점포변경이력(사원코드,시작년월,종료년월,변경일자,변경사유,회사코드,지점,등록사원코드,수정사원코드)
 select 사원코드,시작일자,isnull(종료일자,'99991231'),convert(varchar(8),getdate(),112),'신시스템이관','0000000001',점포코드,'ADMIN','ADMIN' 
 from #tmp_사원점포이력_다건
 --where 사원코드 ='101008'
  ORDER BY 사원코드,시작일자
 -- (23727개 행이 영향을 받음)

 -- 과거점포코드 => 현 점포코드로 변경 
   -- 모두,처리  
	  update a set 지점 = b.점포코드  from og_사원점포변경이력 a ,점포마스터 b where a.지점 = b.과거조직코드  
     -- (23710개 행이 영향을 받음)
  -- 기본 팀 정보 셋팅
      update a set 팀 = b.cd_dept06
	    from og_사원점포변경이력 a, HU_PERSON b 
	   where a.사원코드 = b.no_emp  
   -- 조직 라인 셋팅	     
       update a set 회사코드 = b.회사코드, 채널 = b.채널, 본부 = b.본부,  
	                사업단   = b.사업단,   지사 = b.지사 
		from og_사원점포변경이력 a   -- 23,474
        left outer join 점포변경이력 b on a.지점= b.점포코드  

   -- 특이점포 처리
    update a
	  set 본부 ='0000000017'
	 from OG_사원점포변경이력 a where 지사 ='0000000079'  and 종료년월 <> '99991231' -- 0000000017, 201309 - 201512
   -- select * from OG_점포변경이력 where 점포코드 = '0000000079'
      -- 0000000016
      -- 0000000017 

	
/*	
	select * from OG_사원점포변경이력 where 지사 in 
 ('0000000031','0000000079','0000000184') 
   
   select * from og_dept where cd_dept ='A002400'

 select 점포코드, count(*) cnt from OG_점포변경이력 group by 점포코드 having count(*) > 1

 select * from OG_점포변경이력 where 점포코드 in 
 ('0000000031','0000000079','0000000184')
 select * from 점포마스터  where 점포코드 in 
 ('0000000031','0000000079','0000000184')
  */
 -- 비매칭 
 /*
 select * from og_dept where cd_dept in (
'A005000' 
,'A002400' 
,'A001400' 
,'A002200' 
,'A002130')
*/ 
 -- ###########  사원점포변경이력셋팅 종료 ###############################################################/////////////////////////////////////////////////////////////
  

  --3.사원정보 등록..백업용...
  truncate table  OG_사원마스터
  insert into OG_사원마스터(
  사원코드 		
--,주민번호 					
,사원명 				
,사원명_한자 				
,사원명_영문 				
,성별 						
,사진 						
,출신회사					
,입사일자					
,입사구분					
,이메일				
,주민등록지주소1			
,주민등록지주소2			
,주민등록지우편번호	
,현주소1					
,현주소2					
,현주소우편번호
,직상점포
,점포코드					
--,지점별_팀코드			
,직위코드					
,직책코드					
,직무코드					
,직군코드					
,계좌번호					
,은행						
,예금주					
,퇴직여부					
,퇴직일자					
,계약시작일자				
,계약종료일자				
,외국인여부				
,국적						
,정산대상				
,분급대상여부				
,활동여부				
--,FP여부					
,협회등록상태				
--,조직이동대상	
--,지사정산_소속조직코드
--,FP정산_소속조직코드
--,지사정산사업장코드
--,FP정산사업장코드
--'' -- 증명서발급권한여부
,교육이수여부				
,생보모집정지대상			
,손보모집정지대상			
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
--,최종조직변경일			
,도입자사원코드			
,도입자수수료지급여부	
,수수료대상여부			
,고유번호					
,논리삭제여부				
,삭제사유					
,등록사원코드				
,등록일자					
,수정사원코드				
,수정일자)
  select 
  사원코드 		
--,주민번호 					
,사원명 				
,사원명_한자 				
,사원명_영문 				
,성별 						
,사진 						
,출신회사					
,입사일자					
,입사구분					
,이메일				
,주민등록지주소1			
,주민등록지주소2			
,주민등록지우편번호	
,현주소1					
,현주소2					
,현주소우편번호
,직상점포
,점포코드					
--,지점별_팀코드			
,직위코드					
,직책코드					
,직무코드					
,직군코드					
,계좌번호					
,은행						
,예금주					
,퇴직여부					
,퇴직일자					
,계약시작일자				
,계약종료일자				
,외국인여부				
,국적						
,정산대상				
,분급대상여부				
,활동여부				
--,FP여부					
,협회등록상태				
--,조직이동대상	
--,지사정산_소속조직코드
--,FP정산_소속조직코드
--,지사정산사업장코드
--,FP정산사업장코드
--'' -- 증명서발급권한여부
,교육이수여부				
,생보모집정지대상			
,손보모집정지대상			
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
--,최종조직변경일			
,도입자사원코드			
,도입자수수료지급여부	
,수수료대상여부			
,고유번호					
,논리삭제여부				
,삭제사유					
,등록사원코드				
,등록일자					
,수정사원코드				
,수정일자
    from 사원마스터 

--select * from 사원마스터 16421 

truncate table 사원마스터$$  
insert into 사원마스터$$(
사원코드 		
--,주민번호 					
,사원명 				
,사원명_한자 				
,사원명_영문 				
,성별 						
,사진 						
,출신회사					
,입사일자					
,입사구분					
,이메일				
,주민등록지주소1			
,주민등록지주소2			
,주민등록지우편번호	
,현주소1					
,현주소2					
,현주소우편번호
,직상점포
,점포코드					
--,지점별_팀코드			
,직위코드					
,직책코드					
,직무코드					
,직군코드					
,계좌번호					
,은행						
,예금주					
,퇴직여부					
,퇴직일자					
,계약시작일자				
,계약종료일자				
,외국인여부				
,국적						
,정산대상				
,분급대상여부				
,활동여부				
--,FP여부					
,협회등록상태				
--,조직이동대상	
--,지사정산_소속조직코드
--,FP정산_소속조직코드
--,지사정산사업장코드
--,FP정산사업장코드
--'' -- 증명서발급권한여부
,교육이수여부				
,생보모집정지대상			
,손보모집정지대상			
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
--,최종조직변경일			
,도입자사원코드			
,도입자수수료지급여부	
,수수료대상여부			
,고유번호					
,논리삭제여부				
,삭제사유					
,등록사원코드				
,등록일자					
,수정사원코드				
,수정일자
)

select 
NO_EMP, 
--ENCRYPT_RES,
NM_KORNAME,    
NM_CHINAME,    
NM_ENGNAME,    
CD_SEX,        
IM_PHOTO,      
CD_PRECOMPANY, 
DT_COENT,     
CD_EMPLOYEE,   
NM_EMAIL,      
NM_RESADDR1,   
NM_RESADDR2,   
NO_RESZIP,     
NM_CURRADDR1,  
NM_CURRADDR2,  
NO_CURRZIP,
CD_DEPT06,   -- 직상점포   
CD_DEPT,     -- 점포코드(사업장)
--CD_TEAM,       
--BR_TEAMCODE,   
CD_JOBPOS,     
CD_JOBRES,		
CD_JOBROLE,	  
CD_JOBGROUP,	
ACCOUNTNUM,	  
BANKNM,		  
DEPOSITOR,		
YN_RETIRE,		
DT_RETIRE,		
DT_SCONTRACT,	
DT_ECONTRACT,	
YN_FOREIGN,	  
CD_NATION,		
ACCTARGETYN,	
DIVTARGETYN,	
STANDARDYN,	  
--FP_YN,			
WORKAREA,		
--YN_MOVETARKET, 
--BA_DEPTCD,		
--FA_DEPTCD,      
--CD_COMPANY,
--CD_BRANCH,		
YN_EDU,		  
LIFE_SUSPEND_YN,
FIRE_SUSPEND_YN,
CD_DEPT00,     
CD_DEPT01,     
CD_DEPT02,     
CD_DEPT03,     
CD_DEPT04,     
CD_DEPT05,     
CD_DEPT06,     
CD_DEPT07,     
CD_DEPT08,     
CD_DEPT09,     
CD_DEPT10,     
--DT_CHANGE,
'','','','','','',
NO_REGIST,
DT_REGIST,
NO_MODIFY,
DT_MODIFY 
from HU_PERSON a  
 -- 16037
 -- 6/13 : 16,209 
 --select * from  사원마스터 

  --4.사원점포변경이력 등록
  truncate table 사원점포변경이력 
  insert into 사원점포변경이력(사원코드,시작년월,종료년월,변경일자,변경구분,변경사유,회사코드,채널,본부,사업단,지사,지점,팀,직상점포코드) 
  select 사원코드,시작년월,종료년월,변경일자,변경구분,변경사유,회사코드,채널,본부,사업단,지사,지점,팀,팀 from OG_사원점포변경이력
  -- (23727개 행이 영향을 받음)
  -- select * from 사원점포변경이력

  -- $$$ 검증
  /*
  -- 1.사원
    select * from 사원마스터 a
	  left outer join 사원점포변경이력 b on a.사원코드 = b.사원코드 and b.종료년월 ='99991231'
	where a.점포코드 <> b.지점 
-- 207221
-- 207987

  -- 2. 점포
    select * from 점포마스터 where 순서3 is null
	
    select  * from 점포변경이력 where 점포코드 ='0000002017'
	*/
/*
-- 직상점포코드 가 과거코드인거....
	select * from 점포마스터 
	where 점포코드 in (	
 '0000001326'
,'0000001327'
,'0000001395'
,'0000001396'
,'0000001488'
,'0000001489'
,'0000001490'
,'0000002015')

-- 원본 서버에도 자료가 없음...
 select * from [ktams].[k-tams].[dbo].og_dept where cd_dept in (
'A322006'
,'A322007'
,'A403007'
,'A403008'
,'A413023'
,'A413024'
,'A413025'
,'A90503'
)
*/

 PRINT '사원정보 및 사원점포변경이력...완료 ';
 PRINT GETDATE();

 END

