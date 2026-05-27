-- drop table tmp_점포변환작업
/*
create table tmp_점포변환작업(
 사원코드               varchar(10) not null,
 기존_지사정산사업장    varchar(10) null,
 기존_FP정산사업장      varchar(10) null,
 기존_부서코드          varchar(10) null, 
 기존_지점별팀코드      varchar(10) null,

 신규_지사정산          varchar(10) null,
 신규_FP정산            varchar(10) null,
 신규_부서코드          varchar(10) null, 
 신규_지점별팀          varchar(10) null,

 본부코드               varchar(10) null,
 지사코드               varchar(10) null,
 지점코드               varchar(10) null,
 팀코드                 varchar(10) null,
 구분                   varchar(10) null,
 비고                   varchar(10) null,
 작업일                 datetime default getdate(),
 primary key ( 사원코드 )
)
*/
CREATE proc [dbo].[P_DB이관_08_점포변경최종반영_현시점기준]
as
set nocount on;

truncate table tmp_점포변환작업
insert into tmp_점포변환작업(사원코드,기존_지사정산사업장,기존_FP정산사업장,기존_부서코드, 기존_지점별팀코드)
select no_emp,cd_company,cd_branch,cd_dept, br_teamcode  from [hu_person]
-- (17931개 행이 영향을 받음)

 -- 기존_지사정산
 update a set 신규_지사정산= b.점포코드 from tmp_점포변환작업 a
    inner join 점포마스터 b on a.기존_지사정산사업장 = b.과거점포코드 
-- 기존_FP정산
 update a set 신규_FP정산= b.점포코드 from tmp_점포변환작업 a
    inner join 점포마스터 b on a.기존_FP정산사업장 = b.과거조직코드 
-- 기존_부서코드
 update a set 신규_부서코드= b.점포코드 from tmp_점포변환작업 a
    inner join 점포마스터 b on a.기존_부서코드 = b.과거조직코드  
-- 기존_지점별팀코드
 update a set 신규_지점별팀= b.점포코드 from tmp_점포변환작업 a
    inner join 점포마스터 b on a.기존_지점별팀코드 = b.과거조직코드 

 /*
 -- 지사정산점포 와 fp정산점포랑 다른거.. => 무시
 select b.점포명,c.점포명,a.* from tmp_점포변환작업 a 
    left outer join 점포마스터 b on b.점포코드 = a.신규_지사정산
	left outer join 점포마스터 c on c.점포코드 = a.신규_FP정산
  where 신규_지사정산 <> 신규_FP정산
*/


 -- 1. 사원정보 :  지점, 팀  => 현재소속임 =====================================================
 /*
  select b.점포명 지점,c.점포명 팀,a.* from tmp_점포변환작업 a 
    left outer join 점포마스터 b on b.점포코드 = a.신규_지사정산
	left outer join 점포마스터 c on c.점포코드 = a.신규_지점별팀  
	*/
 -- 2. 부서마스터 가져오기...지점 - 지사 - 본부 정보 ===========================================
    -- drop table #tmp_부서마스터
	select cd_dept,nm_dept,cd_division,cd_company,dt_from,dt_to,nm_remark,yn_use,yn_view,no_level 
	       , convert(varchar(10),'') 점포코드
		   , convert(varchar(80),'') 점포명
		   , convert(varchar(10),'') 직상점포
		   , convert(varchar(80),'') 직상점포명
		   , convert(varchar(10),'') 본부 , no_regist, dt_regist,no_modify,dt_modify
	 into #tmp_부서마스터  from [OG_DEPT]

	 update a set 점포코드 = b.점포코드, 점포명 = a.nm_dept  from #tmp_부서마스터 a
	   left outer join 점포마스터 b on b.과거조직코드 = a.cd_dept 
	   where b.점포코드 is not null
 
     update a set 직상점포 = b.점포코드, 직상점포명 = b.점포명  from #tmp_부서마스터 a
	   left outer join 점포마스터 b on b.과거조직코드 = a.cd_division 
	   where b.점포코드 is not null
 
      update a set 본부 = B.본부
	   from #tmp_부서마스터 a
	   INNER join 점포마스터 b on b.점포코드 = a.직상점포 
	   where b.점포코드 is not null

/*
     select * from #tmp_부서마스터 WHERE 점포코드 NOT IN ('0000000010','0000000001')
	      AND NOT ( 직상점포 IN ('0000000001')  OR 본부 IN ('0000000010','0000000001'))
*/	    

 -- 3. 팀정보 가져오기  지점 - 팀
  -- 2. 소속 지점별 팀그룹 테이블(OG_BRANCH_TEAMGROUP) -> 부서마스터 (OG_DEPT)에 팀자료를 그대로 저장함. 
select BR_TEAMCODE as CD_DEPT, BR_TEAMNAME as NM_DEPT, BR_TEAMNAME as NM_DEPT_S,  
       CD_BRANCH as CD_DIVISION,   substring(convert(char(8),DT_REGIST,112),1,8) as DT_FROM,  
	   'T' as YN_USE, 'T' as YN_VIEW  ,NO_REGIST, DT_REGIST, NO_MODIFY, DT_MODIFY
	   ,convert(varchar(10),'') as 팀코드
	   ,convert(varchar(10),'') as 지점코드
	   ,convert(varchar(10),'') as 지사코드
	   ,convert(varchar(10),'') as 본부코드
  into #tmp_팀정보   -- drop table  #tmp_팀정보
  from OG_BRANCH_TEAMGROUP

 -- select *
    update a set 팀코드 = b.점포코드
	  from #tmp_팀정보 a
     left outer join 점포마스터 b on a.cd_dept = b.과거조직코드 
	 where 점포코드 is not null  -- 빠진 팀 체크할것.
	 -- 지점코드 
	 update a set 지점코드 = b.점포코드
	  from #tmp_팀정보 a
     left outer join 점포마스터 b on a.CD_DIVISION = b.과거조직코드 
	 where 점포코드 is not null  -- 빠진 팀 체크할것.
 -- 1142
 
   -- 지사코드 셋팅
   -- select b.점포코드,b.점포명, b.직상점포, b.직상점포명,a.* 
	 update a set 지사코드 = b.직상점포  
	   from #tmp_팀정보 a
	  inner join #tmp_부서마스터 b on a.지점코드 = b.점포코드 
	  where b.점포코드 <> ''
	    and b.점포코드 not in ('0000000010','0000000218')
		 
    -- 본부코드셋팅
	--select b.점포코드,b.점포명, b.직상점포, b.직상점포명,a.* 
	  update a set 본부코드 = b.직상점포  
	   from #tmp_팀정보 a
	  inner join #tmp_부서마스터 b on a.지사코드 = b.점포코드 
	  where b.점포코드 <> ''

    -- 본사제외
   --  select * from #tmp_팀정보 where 본부코드 <> '' and 본부코드 not in ('0000000010') and 팀코드 <> ''

	-- 본부코드 없는건(=본사)  별도 처리할것. ===========================
	/*
	select a.사원코드,a.신규_지점별팀, b.* into #tmp_no본부코드 from tmp_점포변환작업 a
	   left outer join #tmp_팀정보 b on a.신규_지점별팀 = b.팀코드 and b.본부코드 <> '' and b.본부코드 not in ('0000000010') and b.팀코드 <> ''
    where b.본부코드 is null
	  -- 모두 본사사원들임    
	     select * from 사원마스터v a 
	        inner join #tmp_no본부코드 b on a.사원코드 = b.사원코드 
			*/
    --=======================================================================


	--/// 1.사원별 현재 소속 => 사원마스터 반영
	--select a.사원코드,a.신규_지점별팀, b.*	
		update c set 본부 = b.본부코드, 
					 지사 = b.지사코드,
					 지점 = b.지점코드,
					 팀   = b.팀코드,
					 직상점포 = b.팀코드 
		   from tmp_점포변환작업 a
		   left outer join #tmp_팀정보 b on a.신규_지점별팀 = b.팀코드 and b.본부코드 <> '' and b.본부코드 not in ('0000000010') and b.팀코드 <> ''
		   inner join 사원마스터$$ c on a.사원코드 = c.사원코드
		where b.본부코드 is not null
	
	

	--/// 1-1.사원별 현재 소속 => 사원점포변경이력 반영
/*	select a.사원코드,a.신규_지점별팀, b.* , isnull(c.입사일자,'20100101') 입사일자 
	  from tmp_점포변환작업 a
	   left outer join #tmp_팀정보 b on a.신규_지점별팀 = b.팀코드 and b.본부코드 <> '' and b.본부코드 not in ('0000000010') and b.팀코드 <> ''
	   left outer join 사원마스터 c on a.사원코드 = c.사원코드 
	where b.본부코드 is not null
*/	  
       -- DROP TABLE #tmp_사원점포변경이력
	   select * into #tmp_사원점포변경이력 from 사원점포변경이력
	   --truncate table #tmp_사원점포변경이력
	  
	   truncate table 사원점포변경이력
       insert 사원점포변경이력
          (사원코드, 시작년월,종료년월,변경일자,변경구분,변경사유,
		   회사코드,채널,본부,사업단,지사,지점,
		   팀,직상점포코드,등록사원코드,등록일자, 수정사원코드, 수정일자  )

       select a.사원코드,case when isnull(c.입사일자,'') = '' then '201001' else left(c.입사일자,6) end AS 입사년월 --C.퇴직일자
	          ,'999912' 종료년월, '20170101' 변경일자, '일괄' 변경구분,'신시스템이관' 변경사유
	          ,'0000000001' 회사코드,'' 채널, b.본부코드,'' 사업단,b.지사코드,b.지점코드,b.팀코드, b.팀코드 as 직상점포코드
			  , 'ADMIN',getdate(),'ADMIN' ,getdate()
        from tmp_점포변환작업 a
		      left outer join #tmp_팀정보 b on a.신규_지점별팀 = b.팀코드 and b.본부코드 <> '' and b.본부코드 not in ('0000000010') and b.팀코드 <> ''
		      left outer join 사원마스터 c on a.사원코드 = c.사원코드 
		where b.본부코드 is not null

    --/// 2.본사직원 처리
	 insert 사원점포변경이력
          (사원코드, 시작년월,종료년월,변경일자,변경구분,변경사유,
		   회사코드,채널,본부,사업단,지사,지점,
		   팀,직상점포코드,등록사원코드,등록일자, 수정사원코드, 수정일자  )
     select 사원코드, case when isnull(입사일자,'') = '' then '201001' else left(입사일자,6) end AS 입사년월 
	        ,'999912' 종료년월, '20170101' 변경일자, '일괄' 변경구분,'신시스템이관' 변경사유
	        ,'0000000001' 회사코드,'' 채널,본부,'' 사업단, 지사, 지점, 팀
			, case when isnull(팀,'') ='' then 
			         case when isnull(지점,'')='' then 본부 else 지점 end 
				   else 팀 end as 직상점포코드 
			, 'ADMIN',getdate(),'ADMIN' ,getdate()
	 from 사원마스터 where 본부 ='0000000010'


	
	 -- 결과조회   
	-- select * from 사원마스터 
	-- select * from 사원점포변경이력
--///////////// 사원조직 작업완료 //////////////////////////////////

--/// 4.조직변경정보 작업


  -- 4-0 본부이력은 살려놓고, 나머지만 다시 생성
   -- select * 
	  delete
	from 점포변경이력 where NOT ( (본부 <> '' and 지사 = '' ) or 본부 in ('0000000010') or 점포코드 ='0000000001')
	 
	
  -- 4-1. 지사이력 생성..
    insert into 점포변경이력(점포코드, 시작년월,종료년월,개편일자,개편구분,개편사유,
							 회사코드 ,채널 ,본부 ,사업단 ,지사	,지점 ,팀 ,직상점포코드 
							,등록사원코드,등록일자,수정사원코드,수정일자 ) 	   
     select 점포코드,   left(dt_from,6) 시작년월, left(dt_to,6) 종료년월, '' 개편일자, '일괄' 개편구분, nm_remark 개편사유
	        ,'0000000001' AS 회사코드, '' 채널, 본부, '' 사업단, 점포코드 as 지사,'' 지점, '' 팀, 직상점포 as 직상점포코드
			, no_regist, dt_regist,no_modify,dt_modify
	  from #tmp_부서마스터 a 
	   WHERE 점포코드 NOT IN ('0000000010','0000000001')
	      AND NOT ( 직상점포 IN ('0000000001')  OR 본부 IN ('0000000010','0000000001'))  
		  and cd_dept not in ('A000111','A000112')
		  and no_level =3
		    
  
  -- 4-2. 지점이력 생성..	
   insert into 점포변경이력(점포코드, 시작년월,종료년월,개편일자,개편구분,개편사유,
							 회사코드 ,채널 ,본부 ,사업단 ,지사	,지점 ,팀 ,직상점포코드 
							,등록사원코드,등록일자,수정사원코드,수정일자 ) 	      
     select 점포코드, left(dt_from,6) 시작년월, left(dt_to,6) 종료년월, '' 개편일자, '일괄' 개편구분, nm_remark 개편사유
	        ,'0000000001' AS 회사코드, '' 채널, 본부, '' 사업단, 직상점포 as 지사,점포코드 as 지점, '' 팀, 직상점포 as 직상점포코드
			, no_regist, dt_regist,no_modify,dt_modify
	  from #tmp_부서마스터 a 
	   WHERE 점포코드 NOT IN ('0000000010','0000000001')
	      AND NOT ( 직상점포 IN ('0000000001')  OR 본부 IN ('0000000010','0000000001'))  
		  and cd_dept not in ('A000111','A000112')
		  and no_level =4


 -- 4-3.팀정보 등록.
 /* select * from #tmp_팀정보 A
    -- INNER JOIN 점포마스터V B ON A.CD_DEPT = B.과거조직코드
   WHERE 본부코드 NOT IN ('0000000010','0000000001','') 
*/

		-- 신규이력 등록... SELECT * FROM 조직변경이력
		   insert into 점포변경이력(점포코드, 시작년월,종료년월,개편일자,개편구분,개편사유,
							 회사코드           
							,채널        
							,본부        
							,사업단      
							,지사        
							,지점        
							,팀     
							,직상점포코드 
							,등록사원코드,등록일자,수정사원코드,수정일자 ) 
			select 팀코드, LEFT(DT_FROM,6) 시작년월, '999912' 종료년월, '' 개편일자,'일괄' 개편구분, '신시스템이관' 개편사유
				   , '0000000001' AS 회사코드, '' 채널, 본부코드, '' 사업단, 지사코드, 지점코드, 팀코드, 지점코드 AS 직상점포코드
				   , no_regist, dt_regist,no_modify,dt_modify
			 from #tmp_팀정보 A
			-- INNER JOIN 점포마스터V B ON A.CD_DEPT = B.과거조직코드
		   WHERE 본부코드 NOT IN ('0000000010','0000000001','') 


--/////////// 예외처리 ////////////////////////////////////////////////////////////////////////////////////////////

		  -- 직상점포코드, 안맞는거 셋팅 
		  -- 순서오류 10030021010000
		  -- 유니크지사 충무지점 직할팀 => 0000001326 
		   update a set 직상점포코드 = b.점포코드 
		     from 점포마스터 a
	         inner join 점포마스터 b on a.직상점포코드 = b.과거조직코드 
			  
			 update a 
			   set 회사코드='0000000001', 본부 = b.본부, 지사 = b.지사, 지점 = b.지점, 팀 = b.팀, 순서3=10030023010100			 
			  from 점포마스터 a
			   inner join 점포변경이력 b on a.점포코드 = b.점포코드 and b.종료년월='999912'
			  WHERE a.점포코드  ='0000001326'
			  
 
         -- 일산지사 , 폐쇄일자가 있는 지사건처리
       -- select *
		  update a set 종료년월 ='999912'
		  from 점포변경이력 a
		  where 점포코드 in ( select 점포코드 from 점포마스터v where isnull(폐쇄일자,'') <> '99991231' and 본부 <> '0000000010' and 점포레벨 =4 and 사용여부 ='T')
		    and 종료년월 <> '999912'

         -- A&A지사 동신지점 , 폐쇄일자가 있는 지점건처리
       -- select *
		 update a set 종료년월 ='999912'
		 from 점포변경이력 a
		  where 점포코드 in ( select 점포코드 from 점포마스터v where isnull(폐쇄일자,'') <> '99991231' and 본부 <> '0000000010' and 점포레벨 =5 and 사용여부 ='T')
            and 종료년월 <> '999912'

       -- 팀레벨 없음
       /*  select * from 점포변경이력 a
		  where 점포코드 in ( select 점포코드 from 점포마스터v where isnull(폐쇄일자,'') <> '99991231' and 본부 <> '0000000010' and 점포레벨 =6 and 사용여부 ='T')
            and 종료년월 <> '999912'
        */

		-- 새싹지사 처리
        update a set 시작년월='201612' from 점포변경이력 a where 점포코드 in ('0000002770','0000002774','0000002792')


-- 사원마스터 항목별 수정사항 반영 = 탐스걸로 반영
 /* update a set
   사원명    = b.NM_KORNAME,
         사진      = b.IM_PHOTO, 
		 입사일자  = b.DT_COENT, 
		 입사구분  = b.CD_EMPLOYEE,  
		 이메일    = b.NM_EMAIL,    --전화번호, 휴대폰,
         직위코드  = b.CD_JOBPOS ,
		 직책코드  = b.CD_JOBRES ,
		 직무코드  = b.CD_JOBROLE ,
		 계좌번호  = b.ACCOUNTNUM , 
		 은행      = b.BANKNM,
		 예금주    = b.DEPOSITOR ,
		 퇴직여부  = b.YN_RETIRE,
		 퇴직일자  = b.DT_RETIRE,
		 외국인여부= b.YN_FOREIGN ,
		 정산대상  = b.ACCTARGETYN,
		 분급대상여부=b.DIVTARGETYN,
		 활동여부 = STANDARDYN,
		 협회등록상태 = b.WORKAREA,
		 교육이수여부 = b.YN_EDU,
		 생보모집정지대상 = b.LIFE_SUSPEND_YN, 
		 손보모집정지대상 = b.FIRE_SUSPEND_YN,
		 과거조직코드     = b.CD_BRANCH,
		 과거점포코드     = b.CD_COMPANY,
		 수정사원코드     = b.NO_MODIFY,
		 수정일자         = b.DT_MODIFY		 
    from 사원마스터$$ a
	inner join HU_PERSON b on a.사원코드 = b.NO_EMP
	*/ 

/*
  select   NM_KORNAME,IM_PHOTO,DT_COENT,CD_EMPLOYEE, NM_EMAIL,CD_JOBPOS,CD_JOBRES,CD_JOBROLE
         ,ACCOUNTNUM,BANKNM,DEPOSITOR,YN_RETIRE,DT_RETIRE,YN_FOREIGN,ACCTARGETYN,DIVTARGETYN,STANDARDYN,WORKAREA
		 ,YN_EDU,LIFE_SUSPEND_YN,FIRE_SUSPEND_YN,NO_MODIFY,DT_MODIFY
    from HU_PERSON
*/
 --- 빠진 사원 추가 ////////////////////////////////////////////////////////////
 
 /*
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

 '0000002828', --CD_DEPT06,   -- 직상점포   
 '0000000267',  --CD_DEPT,     -- 점포코드(사업장)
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
'0000000001', --CD_DEPT00,     
'', --CD_DEPT01,     
'0000000010', --CD_DEPT02,     
'', --CD_DEPT03,     
'0000002138', --CD_DEPT04,     
'0000000267', -- CD_DEPT05,     
'0000002828', --CD_DEPT06,     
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
 where no_emp in (
 '120001'
,'120002'
,'120005'
,'120009'
,'203836'
,'207123'
,'207156'
,'207888'
,'208346')
 and not exists (select * from 사원마스터 where a.no_emp =  사원코드)

 */
 -- 16037
 -- 6/13 : 16,209 
 --select * from  사원마스터 

  --4.사원점포변경이력 등록
   
  insert into 사원점포변경이력(사원코드,시작년월,종료년월,변경일자,변경구분,변경사유,회사코드,채널,본부,사업단,지사,지점,팀,직상점포코드) 
  select 사원코드,시작년월,종료년월,변경일자,변경구분,변경사유,'0000000001' 회사코드,채널,'0000000010' 본부,사업단, '0000002138' 지사,'0000000267' 지점,'0000002828' 팀, '0000002828' 팀 from OG_사원점포변경이력
   where 사원코드 in (
 '120001'
,'120002'
,'120005'
,'120009'
,'203836'
,'207123'
,'207156'
,'207888'
,'208346')
 
 --//////////////////////////////////////////////////////////////////////
 -- 정산점포 맛추기..
  update a set 점포코드 = a.지점 
  from 사원마스터 a where 점포코드 <> 지점

 -- 팀에 직할팀여부 추가...하고, 업데이트....////////////////////////////
 select BR_TEAMCODE,BR_TEAMNAME,CD_BRANCH,YN_DIRECT,NO_SORT
   into #tmp_팀정보변경
   from OG_BRANCH_TEAMGROUP
 
  update a set cd_branch=b.점포코드  from #tmp_팀정보변경 a
    inner join 점포마스터 b on a.cd_branch = b.과거조직코드 
  
  update a set 점포명 = b.BR_TEAMNAME, 직할팀여부= b.YN_DIRECT, 순서1 = b.NO_SORT
    from 점포마스터 a
    left outer join  #tmp_팀정보변경 b on a.과거조직코드=b.br_teamcode
  where b.cd_branch not like 'A%'
    and a.본부 not in ('0000000010')
 	  
-- b.NM_COMPANY_EN 홈피게시명, 
-- select b.cd_company,b.nm_company_en,a.홈피게시명 
 update a set 홈피게시명 = b.nm_company_en, 소재지지역코드=b.CD_AREAZONE
  from 점포마스터 a
   inner join IS_ACCCOMPANY b on a.과거점포코드 = b.cd_company and isnull(b.nm_company_en,'') <> ''
 
  

 -- 사원_fp입보  매일 이관.. 
  TRUNCATE TABLE 사원_FP입보관리
  set identity_insert 사원_FP입보관리 on

  insert into 사원_FP입보관리 (
  신청일자	        
  ,사원코드	        
  ,일련번호	        
  ,사원명	            
  ,소속지점코드        
  ,주민번호	        
  ,전화번호	        
  ,가입방식	        
  ,신용조회동의여부	
  ,위임장여부	        
  ,신청가입금액	    
  ,사서함번호	        
  ,증권번호	        
  ,증서번호	        
  ,보험시작일	        
  ,보험종료일	        
  ,계약시작일	        
  ,계약종료일	        
  ,입금여부	        
  ,입금일자	        
  ,입금자명	        
  ,보험료	            
  ,공제금액	        
  ,공제년월	        
  ,증액일자	        
  ,증액금액	        
  ,가입가능여부	    
  ,KCB신용등급	        
  ,불능사유	        
  ,타사가입내역	    
  ,가입가능금액	    
  ,가능조건	        
  ,가입금액	        
  ,심사상태	        
  ,보험상태	        
  ,비고1	            
  ,비고2	            
  ,등록자ID	        
  ,등록일자	        
  ,수정자ID	        
  ,수정일자	        
  )
  select 
  DT_ENTRY        
  ,NO_EMP         
  ,SEQNO          
  ,NM_KORNAME     
  ,CD_BRANCH      
  ,JUMIN_NUM      
  ,TEL_NUM         
  ,ENTRY_METHOD   
  ,YN_AGREE 	  
  ,YN_DELEGATE    
  ,APPLICAT_AMT   
  ,NO_POBOX        
  ,NO_CERTIFICATE 
  ,NO_NOTARIZE     
  ,INSUR_START     
  ,INSUR_END      
  ,CONTRACT_START 
  ,CONTRACT_END   
  ,YN_DEPOSIT     
  ,DT_DEPOSIT     
  ,NM_DEPOSIT     
  ,INSURANCE_FEE  
  ,DEDUCT_AMT     
  ,DEDUCT_YM      
  ,INCREASE_DT    
  ,INCREASE_AMT   
  ,YN_POSSIBLE    
  ,KCB_GRADE      
  ,DENY_REASON    
  ,OTHER_CONRACT  
  ,ABLE_AMOUNT    
  ,ABLE_CONDITION 
  ,ADMISSION_FEE  
  ,EVAL_STATUS    
  ,INSU_STATUS    
  ,BIGO1          
  ,BIGO2          
  ,NO_REGIST      
  ,DT_REGIST      
  ,NO_MODIFY      
  ,DT_MODIFY      
  from FP_SURETYINS_EVAL_SUBSCRIP a
  where not exists(
    select 'x' from 사원_FP입보관리 where 신청일자 = a.DT_ENTRY and 사원코드 = a.NO_EMP-- and 일련번호=a.SEQNO 
  )

  -- select * 
  
   update a set 소속지점코드 = b.점포코드 
     from 사원_FP입보관리 a, 점포마스터 b 
    where a.소속지점코드 = b.과거조직코드
