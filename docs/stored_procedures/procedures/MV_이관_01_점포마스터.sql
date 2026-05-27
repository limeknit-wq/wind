-- drop proc MV_이관_01_점포마스터
CREATE proc [dbo].[MV_이관_01_점포마스터]
as

set nocount on;

   ----/////  점포마스터   /////-----
   
 insert into MV_점포마스터(점포코드, 점포명, 점포명_단축, 직상점포코드,개설일자,폐쇄일자,점포분류,점포레벨,트리레벨,
                        해외여부,사용여부,화면표시여부,소득정산대상유무,실적포함여부,지사버전정산대상,
						우편번호,주소,전화번호,팩스번호,최종개편사유,순서1,과거조직코드,등록일자)
 select  '0000000001' 점포코드
        ,'메트라이프 금융서비스(주)' 점포명 
		,'메트라이프 금융서비스(주)' 점포명_단축 
		, '0' 직상점포코드
		,'200001' as 개설일자 
        ,'999912' as 폐쇄일자 

		,'00'  점포분류
		,'0'   점포레벨
		,'0'   트리레벨
		,'F'   해외여부
		,'T'   사용여부
		,'T'   화면표시여부		
		,'F'   소득정산대상유무
		,'F'   실적포함여부
		,'F'   지사버전정산대상
        
		,'' 우편번호 
		,'' 상세주소 
		,'' 전화번호 
		,'' FAX 
		,'' 비고 
		,0 as 순서1 
		,'' as 과거조직코드
		,getdate()

   select * from MV_점포마스터 
   select * from 점포마스터 
   
    insert into MV_점포마스터(점포코드, 점포명, 점포명_단축, 직상점포코드,개설일자,폐쇄일자,점포분류,점포레벨,트리레벨,
                        해외여부,사용여부,화면표시여부, 
						우편번호,주소,전화번호,팩스번호,최종개편사유,순서1,과거조직코드,과거직할점포코드,모점포코드, 점포분할일자, 
						등록사원코드,등록일자,수정사원코드,수정일자)
						
	  select right('0000000000'+(convert(varchar(10), deptid)),10) AS 점포코드 
	   , namebase 점포명, namebase 점포명_단축
       , right('0000000000'+(convert(varchar(10), case when parentdeptid = 30 then 1 else parentdeptid end)),10) 직상점포코드
	   , case when opendate='' then '200001' else left(replace(opendate,'-',''),6) end 개설일자, '999912' 폐쇄일자
	   , case levels when 0 then '00' 
	                 when 1 then '02'
					 when 2 then '05'
					 when 3 then '06' end  점포분류
       ,  case levels when 0 then '0' 
	                 when 1 then '2'
					 when 2 then '5'
					 when 3 then '6' end  점포레벨
	   ,  case levels when 0 then '0' 
	                 when 1 then '2'
					 when 2 then '5'
					 when 3 then '6' end  트리레벨
	   , 'F' 해외여부, case when activedept = 1 then 'T' else 'F' end 사용유무
	   ,  case when activedept = 1 then 'T' else 'F' end 화면표시여부
	   , '' 우편번호, '' 주소, '' 전화번호, '' 팩스번호, '' 최종개편사유
	   , DeptOrder 순서1
	   , deptid 과거조직코드 
	   , parentdeptid 과거직할점포코드
	   , maindeptid 모지점부서
	   , replace(maindeptdate,'-','') 부서분할일자 
		/*
	   , deptcode 부서외부코드
	   , deptorder 정렬순서
	   , namebase 기본부서명, levels
       , activedept 사용유무, childdept 하위부서
       , maindeptid 모지점부서, maindeptdate 부서분할일자, opendate 부서생성일
	   , gubun 지점구분_0일반_1독립 */
	   , convert(varchar,writeuserid),writedate, isnull(convert(varchar,ModifyUserID),'admin'), isnull(ModifyDate,writedate)
    from Met_JEO..DP_ACC_Dept 
	where deptid <> 30
	 
    select * from MV_점포마스터 


	---/// 점포변경이력 
	 truncate table 점포변경이력 

	 -- 회사레벨 점포변경이력...
    insert into  점포변경이력 ( 점포코드, 회사코드, 채널, 본부, 사업단, 지사, 지점, 팀, 점포코드01, 점포코드02, 점포코드03, 점포코드04
	                          , 시작년월, 종료년월, 직상점포코드, 점포구분, 점포레벨, 개편일자, 개편구분, 개편사유 ) 
    -- 회사레벨, 점포변경이력
	select  '0000000001' 점포코드
	       ,'0000000001' 회사코드
		   ,'' 채널
		   ,'' 본부
		   ,'' 사업단
		   ,'' 지사
		   ,'' 지점
		   ,'' 팀
		   ,'' 점포코드01,'' 점포코드02, '' 점포코드03,'' 점포코드04
		   ,'200001' 시작년월
		   ,'999912' 종료년월
		   ,''       직상점포코드
		   ,'00'     점포구분
		   ,'0'      점포레벨
		   ,'20000101' 개편일자
		   ,'일괄등록' 개편구분
		   ,'신규등록' 개편사유


 
   
   -- 1.본부레벨, 점포변경이력
   insert into  점포변경이력 ( 점포코드, 회사코드, 채널, 본부, 사업단, 지사, 지점, 팀, 점포코드01, 점포코드02, 점포코드03, 점포코드04
	                          , 시작년월, 종료년월, 직상점포코드, 점포구분, 점포레벨, 개편일자, 개편구분, 개편사유,등록사원코드,수정사원코드 ) 
    select  점포코드
	       ,'0000000001' 회사코드
		   ,'' 채널
		   ,점포코드 본부
		   ,'' 사업단
		   ,'' 지사
		   ,'' 지점
		   ,'' 팀
		   ,'' 점포코드01,'' 점포코드02, '' 점포코드03,'' 점포코드04
		   ,left(개설일자,6) 시작년월
		   ,left(폐쇄일자,6) 종료년월
		   ,'0000000001'       직상점포코드
		   ,'02'     점포구분
		   ,'2'      점포레벨
		   ,'20000101' 개편일자
		   ,'일괄등록' 개편구분
		   , '' 개편사유
		   , case when isnull(등록사원코드,'')='' then 'ADMIN' else 등록사원코드 end 등록사원코드
		   , case when isnull(수정사원코드,'')='' then 'ADMIN' else 등록사원코드 end 수정사원코드
    --  select *
	   from MV_점포마스터 a
	   where  직상점포코드 ='0000000001' 
 
	   
  -- 2.지점레벨, 점포변경이력 
   insert into 점포변경이력 ( 점포코드, 회사코드, 채널, 본부, 사업단, 지사, 지점, 팀, 점포코드01, 점포코드02, 점포코드03, 점포코드04
	                          , 시작년월, 종료년월, 직상점포코드, 점포구분, 점포레벨, 개편일자, 개편구분, 개편사유,등록사원코드,수정사원코드 ) 
    select  점포코드
	       ,'0000000001' 회사코드
		   ,'' 채널
		   , 직상점포코드 본부
		   ,'' 사업단
		   ,'' 지사
		   ,점포코드 지점
		   ,'' 팀
		   ,'' 점포코드01,'' 점포코드02, '' 점포코드03,'' 점포코드04
		   ,left(개설일자,6) 시작년월
		   ,left(폐쇄일자,6) 종료년월
		   ,직상점포코드       직상점포코드
		   ,'05'     점포구분
		   ,'5'      점포레벨
		   ,'20000101' 개편일자
		   ,'일괄등록' 개편구분
		   , '' 개편사유
		   , case when isnull(등록사원코드,'')='' then 'ADMIN' else 등록사원코드 end 등록사원코드
		   , case when isnull(수정사원코드,'')='' then 'ADMIN' else 등록사원코드 end 수정사원코드
    --  select *
	   from MV_점포마스터 a
	   where  점포분류 ='05'
 
  
  -- 3.팀레벨, 점포변경이력 
   insert into  점포변경이력 ( 점포코드, 회사코드, 채널, 본부, 사업단, 지사, 지점, 팀, 점포코드01, 점포코드02, 점포코드03, 점포코드04
	                          , 시작년월, 종료년월, 직상점포코드, 점포구분, 점포레벨, 개편일자, 개편구분, 개편사유,등록사원코드,수정사원코드 ) 
    select  점포코드
	       ,'0000000001' 회사코드
		   ,'' 채널
		   , (SELECT 직상점포코드 FROM MV_점포마스터 WHERE 점포코드 = a.직상점포코드) 본부
		   ,'' 사업단
		   ,'' 지사
		   ,직상점포코드 지점
		   ,점포코드 팀
		   ,'' 점포코드01,'' 점포코드02, '' 점포코드03,'' 점포코드04
		   ,left(개설일자,6) 시작년월
		   ,left(폐쇄일자,6) 종료년월
		   ,직상점포코드       직상점포코드
		   ,'06'     점포구분
		   ,'6'      점포레벨
		   ,'20000101' 개편일자
		   ,'일괄등록' 개편구분
		   , '' 개편사유
		   , case when isnull(등록사원코드,'')='' then 'ADMIN' else 등록사원코드 end 등록사원코드
		   , case when isnull(수정사원코드,'')='' then 'ADMIN' else 등록사원코드 end 수정사원코드
    --  select *
	   from MV_점포마스터 a
	   where  점포분류 ='06'
  
      truncate table 점포마스터 
	  insert into 점포마스터 
	  select * from MV_점포마스터
	   

	   select 점포코드 ,count(*) from 점포변경이력 
	   group by 점포코드 
	   having count(*) > 1


