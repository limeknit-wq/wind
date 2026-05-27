 
-- 점포 순서 체크
/*
   select 점포코드,점포명,점포레벨, 본부명, 지사명,지점명,팀명, 지점명+' '+팀명 , 순서1,순서2,순서3 from  점포마스터v where 본부 ='0000000012'
   order by 순서3

   
   select 점포코드,점포명,점포레벨, 본부명, 지사명,지점명,팀명, 지점명+' '+팀명 , 순서1,순서2,순서3,순서4 from  점포마스터v where 본부 ='0000002081'
   order by 순서3

   
   select 점포코드,점포명,점포레벨, 본부명, 지사명,지점명,팀명, 지점명+' '+팀명 , 순서1,순서2,순서3,순서4 from  점포마스터v where 점포레벨 =2
   order by 순서3

      채널 본부 사업 지사 지점  팀
   10   20   00   00   00   00  00
     10   20   01   02   03  01 00
*/
/*
   점포순서 재 셋팅하는 로직
   1. 맨상위 본부레벨 순서 강제로 셋팅
   2. 본부에서 내려가면서 fetch돌면서, 지사,지점,팀단위까지 순서 셋팅

   IC,Kim 

*/

CREATE proc [dbo].[P_DB이관_07_점포마스터순서_셋팅]
as
 set nocount on;


 
update a set 최종개편사유='' from 점포마스터 a where 최종개편사유='OG_BRANCH_TEAMGROUP'

-- 팀은 해당 소속의 (지점)의 팀으로 변경해주자.. (과거 자료랑 맞추기 힘듬) ///////////////////////////////////////////////////////////////////


 select distinct AF_NO_EMP,left(history_date,6) hisdate, af_cd_branch,af_cd_team  ,seqno
  into #tmp_team  -- drop table #tmp_team
   from HU_EMPLOYE_HISTORY   -- where AF_NO_EMP='202294'
   order by AF_no_emp,left(history_date,6),seqno desc

  -- select distinct AF_NO_EMP, hisdate,af_cd_branch,af_cd_team 
  --  into #tmp_team2  -- drop table  #tmp_team2
   --  from #tmp_team --where AF_NO_EMP='202294'
 
  -- 월별로 최종 변경 조직이력만 남기고 삭제.
  delete tbl from(
      select  row_number() over (partition by af_no_emp,hisdate order by  af_no_emp,hisdate,seqno desc) as ROWNUM from #tmp_team ) 
	   as tbl where tbl.ROWNUM > 1
	    

 -- 사원점포 변경이력에, 셋팅 
	select 사원코드,시작년월,종료년월,지사,지점,팀,'0000000000' as 새로운팀,'0000000000' 과거지점, '0000000000' 과거팀
	 into #tmp_팀변경  -- drop table #tmp_팀변경
	 from 사원점포변경이력     

     update a set 과거지점 = b.과거조직코드  from #tmp_팀변경 a, 점포마스터  b where a.지점 = b.점포코드  and b.과거조직코드 is not null

	 update a set 과거팀 = b.AF_CD_TEAM  from #tmp_팀변경 a,#tmp_team b where a.사원코드 = b.AF_NO_EMP and a.과거지점 = b.AF_CD_BRANCH
	  

	 update a set 과거팀  = b.BF_CD_TEAM from #tmp_팀변경 a, HU_EMPLOYE_HISTORY b  where a.과거팀 ='0000000000' and a.과거지점 = b.BF_CD_BRANCH and a.사원코드 = b.BF_NO_EMP	 
	 update a set 과거팀  = b.aF_CD_TEAM  from #tmp_팀변경 a, HU_EMPLOYE_HISTORY b  where a.과거팀 ='0000000000' and a.과거지점 = b.af_CD_BRANCH and a.사원코드 = b.aF_NO_EMP
	 
	  update a set 새로운팀 = b.점포코드  from #tmp_팀변경 a, 점포마스터 b where a.과거팀 = b.과거조직코드 

	  update b set 팀= a.새로운팀 , 직상점포코드 = a.새로운팀 
	    from #tmp_팀변경 a, 사원점포변경이력 b where a.사원코드=b.사원코드 and a.시작년월 = b.시작년월 and a.종료년월 = b.종료년월 and  not (a.과거팀 ='0000000000')

    -- 검증
	  -- 지점 과 팀 안맞는거 => 사원점포변경이력에서... 

	  select 사원코드,시작년월,종료년월,지점,팀,직상점포코드,'0000000000' 팀의지점코드, '0' 체크, '0000000000' 새로운팀코드
	    into #tmp_팀찾기
	   from 사원점포변경이력 

	   update a set 팀의지점코드 = b.직상점포코드
	    from #tmp_팀찾기 a, 점포마스터 b where a.팀 = b.점포코드 
       
	   -- 직할팀 위주로 처리...
	   update A set 새로운팀코드 = ( select isnull(min(점포코드),'') from 점포마스터 where 직상점포코드 = A.지점) ,
	                체크 = '1'
	     from #tmp_팀찾기 A
	     where 지점 <> 팀의지점코드 and 지점 <> 'A002200' and 사원코드 > '101009' and 팀 is not null  -- order by 사원코드 , 종료년월 
       
       -- 사원점포변경이력에 반영...
	    update b
		   set 팀 = a.새로운팀코드 
		 from #tmp_팀찾기 a, 사원점포변경이력 b
		   where a.사원코드 = b.사원코드 
		     and a.시작년월 = b.시작년월
			 and a.종료년월 = b.종료년월
			 and a.체크='1'  
			 and  isnull(a.새로운팀코드,'') <> ''
			 



   -- 본사직속으로 붙은 사원코드 셋팅, 이사진...//////////////////////////////////////////////////////////////////
   update a set 직상점포 ='0000000010',회사코드='0000000001',본부 ='0000000010'  from 사원마스터 a where 사원코드 in ('101002','101006','101007','101008','101001','101003','101004','101005')
   update a set 직상점포코드 ='0000000010',지점='',팀=''  from 사원점포변경이력 a where 사원코드 in ('101002','101006','101007','101008','101001','101003','101004','101005')
   -- 대표이사 101001
    
	 
 
 -- 관리자 권한들 기본 'FP' 로 셋팅
 -- '02003', 본부관리자 (이경갑) 제외...
/* update a
    set CD_AUTHORITY ='99001'
   from SY_SYSUSER a 
  where CD_AUTHORITY in ('02004','02005','04004','04005','04006','05004','05005','05006')

  */
 -- 본사조직 처리.. 구시스템에는 조직변경이 없어서 여기에 반영된것만 반영/////////////////////////////////////////////////////////////////////////////////////////////////////
 /*
 update a 
    set 점포명 = b.점포명,
	    사용여부 = b.사용여부,
		순서3 = b.순서3,
		지사 = b.지사,
		지점 = b.지점,
		팀   = b.팀,
		직상점포코드 = b.직상점포코드
 from 점포마스터 a 
     inner join BK_점포마스터_1101 b on a.점포코드 = b.점포코드 and a.본부 = b.본부
  where a.본부='0000000010' 
    */ 
  delete  from  점포마스터  where 본부 in ('0000000010') --,'0000002161','0000002159','0000002187','0000002188','0000002189')
  insert into 점포마스터(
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
, 지사버전정산대상
, 승감격여부
, 승감격일자
, 과거조직코드
, 과거점포코드
, 과거직할점포코드
, 순서1
, 순서2
, 순서3
, 등록사원코드
, 등록일자
, 수정사원코드
, 수정일자
, 순서4
, 순서3_임시)
  select 
  *
   from BK_점포마스터_1101 where 본부 ='0000000010'
 
    

  /*
  select *
  -- delete
  from 점포마스터 where 점포코드 in ('0000000215','0000002160','0000000216','0000000218','0000000268','0000000269')
   select * from 점포마스터 where 과거조직코드 in ('A000101','A000104','A000102','A000103') 
  */ 

  delete from 점포변경이력 where 본부 in ('0000000010') --,'0000002161','0000002159','0000002187','0000002188','0000002189')
  insert into 점포변경이력 (점포코드,회사코드,본부,지사,지점,팀,시작년월,종료년월,개편일자,개편구분,개편사유,등록사원코드,등록일자,수정사원코드,수정일자)
  select 점포코드,회사코드,본부,지사,지점,팀,시작년월,종료년월,개편일자,개편구분,개편사유,등록사원코드,등록일자,수정사원코드,수정일자
    from BK_점포변경이력_1101 where 본부 = '0000000010'
	


  -- 사원쪽 기존셋팅으로... 
  delete  from 사원마스터 where 본부 in ('0000000010')  --,'0000002161','0000002159','0000002187','0000002188','0000002189')  -- ='0000000010'  
  delete  from 사원마스터 where 회사코드 is null
  
  --insert into 사원마스터
  --select * from BK_사원마스터_1101 where   본부 ='0000000010'  


  
 insert into 사원마스터 (
 사원코드
, 주민번호
, 사원명
, 사원명_한자
, 사원명_영문
, 성별
, 사진
, 출신회사
, 입사일자
, 입사구분
, 사대보험가입일
, 이메일
, 주민등록지주소1
, 주민등록지주소2
, 주민등록지우편번호
, 현주소1
, 현주소2
, 현주소우편번호
, 전화번호
, 휴대폰
, 직상점포
, 점포코드
, 직위코드
, 직책코드
, 직무코드
, 직군코드
, 계좌번호
, 은행
, 예금주
, 퇴직여부
, 퇴직일자
, 계약시작일자
, 계약종료일자
, 외국인여부
, 국적
, 정산대상
, 분급대상여부
, 활동여부
, 협회등록상태
, 협회고유번호
, 교육이수여부
, 생보모집정지대상
, 손보모집정지대상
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
, 최종조직변경일
, 도입자사원코드
, 도입자수수료지급여부
, 수수료대상여부
, 고유번호
, 논리삭제여부
, 삭제사유
, 과거조직코드
, 과거점포코드
--, 자동퇴사처리일
, 등록사원코드
, 등록일자
, 수정사원코드
, 수정일자)
	 select * from BK_사원마스터_1101 a where 본부 ='0000000010' 
	   and not exists( select * from 사원마스터 where 사원코드 = a.사원코드 )


  delete a
   from 사원점포변경이력 a, BK_사원점포변경이력_1101 b
   where b.본부='0000000010' and a.사원코드 = b.사원코드 
    
  -- 사원점포변경 
   delete from 사원점포변경이력 where 본부 ='0000000010'
   insert into 사원점포변경이력(사원코드,시작년월,종료년월,변경일자,변경구분,변경사유,회사코드,채널,본부,사업단,지사,지점,팀,
	                             점포코드01,점포코드02,점포코드03,점포코드04,직상점포코드,등록사원코드,등록일자,수정사원코드,수정일자)
	select 사원코드,시작년월,종료년월,변경일자,변경구분,변경사유,회사코드,채널,본부,사업단,지사,지점,팀,
	                             점포코드01,점포코드02,점포코드03,점포코드04,직상점포코드,등록사원코드,등록일자,수정사원코드,수정일자
   from BK_사원점포변경이력_1101 a where  본부 ='0000000010'




  --select * from 사원점포변경이력 where 사원코드='210797'  --본부 ='0000000010'
  --select * from BK_사원점포변경이력_1101 a where 사원코드 ='210985'  -- 본부 ='0000000010' 
  /*
  -- 1.사원점포변경이력 기존것로 맞추기... ////////////////////////////////////////////////
  select  a.* into #tmp_1 
    from BK_사원점포변경이력_1101 a
     left outer join 사원점포변경이력 b on a.사원코드 = b.사원코드 and a.일련번호 = b.일련번호 
	 where a.본부 ='0000000010' --and a.사원코드 ='213538'
	   and a.종료년월 <> b.종료년월
   
   set identity_insert 사원점포변경이력 on 
    delete a from 사원점포변경이력 a inner join #tmp_1 b on a.사원코드 = b.사원코드 and a.일련번호 = b.일련번호 
	insert into 사원점포변경이력(사원코드,시작년월,종료년월,일련번호,변경일자,변경구분,변경사유,회사코드,채널,본부,사업단,지사,지점,팀,
	                             점포코드01,점포코드02,점포코드03,점포코드04,직상점포코드,등록사원코드,등록일자,수정사원코드,수정일자)
	select * from #tmp_1 
	set identity_insert 사원점포변경이력 off
	*/
-- 기존 없는거 추가...	
/*  
  select a.* into #tmp_2 from BK_사원점포변경이력_1101 a
     left outer join 사원점포변경이력 b on a.사원코드 = b.사원코드 and a.일련번호 = b.일련번호 
	 where a.본부 ='0000000010' --and a.사원코드 ='210797'
	   and b.일련번호 is null

   insert into 사원점포변경이력(사원코드,시작년월,종료년월,변경일자,변경구분,변경사유,회사코드,채널,본부,사업단,지사,지점,팀,
	                             점포코드01,점포코드02,점포코드03,점포코드04,직상점포코드,등록사원코드,등록일자,수정사원코드,수정일자)
	select 사원코드,시작년월,종료년월,변경일자,변경구분,변경사유,회사코드,채널,본부,사업단,지사,지점,팀,
	                             점포코드01,점포코드02,점포코드03,점포코드04,직상점포코드,등록사원코드,등록일자,수정사원코드,수정일자
	 from #tmp_2

   delete from 사원점포변경이력 where 본부 ='0000000010' and 변경일자 = convert(varchar(8),getdate(),112) and 종료년월='99991231'
     
*/
	-- 서기열부장 없어서 재등록
	/*insert into 사원점포변경이력(사원코드,시작년월,종료년월,변경일자,변경사유,회사코드,본부,지사,지점,팀,직상점포코드,등록사원코드,수정사원코드)
	select '210985','201610','999912','20161104','신시스템이관','0000000001','0000000010','0000000216','0000000275','0000000940','0000000940','ADMIN','ADMIN'    
	update a set 종료년월 ='201609' from 사원점포변경이력 a where 사원코드 ='210985' and 시작년월 ='201404'
	*/	  
	-- 김영숙 지점장 없어서 재등록 216963  호남-반석지사-반석지사태양지점-직할팀,   S&A본부 - 특화지사 에서 이동함..이력이없어서, 만들어줌.
	/*insert into 사원점포변경이력(사원코드,시작년월,종료년월,변경일자,변경사유,회사코드,본부,지사,지점,팀,직상점포코드,등록사원코드,수정사원코드)
	select '216963','201608','999912','20161104','신시스템이관','0000000001','0000000017','0000002066','0000000727','0000001822','0000001822','ADMIN','ADMIN'    
	update a set 종료년월 ='201607' from 사원점포변경이력 a where 사원코드 ='216963' and 시작년월 ='201511'
 */
	-- 자릿수 맞추기.
   update a
     set 시작년월 = left(시작년월,6), 종료년월 = left(종료년월,6)
    from 사원점포변경이력 a



 PRINT ' 팀코드 재 셋팅...  :: 최종완료 '
   PRINT GETDATE();



 -- 0. 본부 순서 기본 셋팅..	 
	 -- 강북      10010000000000   
	  update a set 순서4='10010000000000',점포명 = '강북본부' from 점포마스터 a where 점포코드 ='0000000011'
	 -- 강남      10020000000000    
	  update a set 순서4='10020000000000',점포명 = '강남본부' from 점포마스터 a where 점포코드 ='0000000012'
	 -- 경인본부  10030000000000    
	  update a set 순서4='10030000000000',점포명 = '경인본부' from 점포마스터 a where 점포코드 ='0000000013'
     -- 부산본부  10040000000000    
	  update a set 순서4='10040000000000',점포명 = '부산본부' from 점포마스터 a where 점포코드 ='0000000014'
     -- 대구본부  10050000000000    
	  update a set 순서4='10050000000000',점포명 = '대구본부' from 점포마스터 a where 점포코드 ='0000000015'
     -- S&A본부   10060000000000    
	  update a set 순서4='10060000000000',점포명 = 'S&A본부' from 점포마스터 a where 점포코드 ='0000000016'
     -- 호남본부  10070000000000    
	  update a set 순서4='10070000000000',점포명 = '호남본부' from 점포마스터 a where 점포코드 ='0000000017'
     -- 중부본부  10080000000000    
	  update a set 순서4='10080000000000',점포명 = '중부본부' from 점포마스터 a where 점포코드 ='0000000018'
     -- 사업단    10100000000000    
	  update a set 순서4='10100000000000' from 점포마스터 a where 점포코드 ='0000000019'
	 -- kga에셋   10990000000000    
	  update a set 순서4='10990000000000' from 점포마스터 a where 점포코드 ='0000000010'
	    
		 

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
  
  
  -- 순서4 초기화.
   update 점포마스터 set 순서4 = isnull(순서3,0) where 순서4 is null

  DECLARE AA CURSOR FOR 


     -- 본부레벨 가져오기.(맨상단)
     select 점포코드 from 점포마스터 where 점포레벨 = 2 and 사용여부 ='T' 


		OPEN AA;
	     		  
		FETCH AA INTO  @점포코드;
	     
		WHILE @@fetch_status <> -1
		BEGIN
		  -- 1.지사 순서4 셋팅  ////////////////////////////////////////////////////
		   truncate table #지사_순서4 
		   insert into #지사_순서4
		   select 점포코드,(ROW_NUMBER() over(order by isnull(순서3,900000000000000)) * 1000000)+(select 순서4 from 점포마스터 where 점포코드 = a.본부) as 순서4 
		     from F_ORG_TopDown(@점포코드) a where 레벨 = 4 
		    order by 순서3 
	  
		    update b set 순서4 = a.순서4
		      from #지사_순서4 a, 점포마스터 b where a.점포코드 = b.점포코드 	  

       -- 2.지점순서 재 셋팅 //////////////////////////////////////////////////// 
		   truncate table #지점_순서4 
		   insert into #지점_순서4 
		   select 점포코드, 
				  (ROW_NUMBER() over(partition by 지사 order by isnull(순서3,900000000000000)) * 10000)
				   + isnull((select 순서4 from 점포마스터 where 점포코드 = a.지사),(select 순서4 from #지사_순서4 where 점포코드 = a.지사)) as 순서4 
			 from F_ORG_TopDown(@점포코드) a where 레벨 = 5 order by 순서3 
		 
			 update b set 순서4 = a.순서4
		 	   from #지점_순서4 a, 점포마스터 b where a.점포코드 = b.점포코드 	  
	
       -- 3.팀순서 재셋팀 ////////////////////////////////////////////////////

		   truncate table #팀_순서4  
		   insert into #팀_순서4
		   select  점포코드, 
				  (ROW_NUMBER() over(partition by 지사,지점 order by isnull(순서3,900000000000000)) * 100)
				  + isnull((select 순서4 from 점포마스터 where 점포코드 = a.지점),(select 순서4 from #지점_순서4 where 점포코드 = a.지점)) as 순서4 
			 from F_ORG_TopDown(@점포코드) a where 레벨 = 6 order by 순서3 
		 
			 update b set 순서4 = a.순서4
			   from #팀_순서4 a, 점포마스터 b where a.점포코드 = b.점포코드 
	  

 	  FETCH AA INTO  @점포코드;
	     
   END
	    
   CLOSE AA;
   DEALLOCATE AA;  	   
    
   -- 검증
   -- select * from 점포마스터 where 순서3 <> 순서4 

   --4. 최종순서 반영 
   update 점포마스터 set 순서3 = 순서4

   -- 본사조직개편에 따른...사항 추가반영...
    update a set 순서3 = b.순서3 from 점포마스터 a
     inner join BK_점포마스터_1101 b on a.점포코드 = b.점포코드 and a.본부 = b.본부 
   where a.본부 ='0000000010' 
    and isnull(a.순서3,0) <> isnull(b.순서3,0)


   --5. 미사용 지점의 하위 팀 사용여부 강제 셋팅,  안하면 조직트리에서 나오는 경우 발생.
   select * into #미사용지점 from 점포마스터 where 사용여부 = 'F' and 점포레벨 =5

   -- 상위 지점의 사용여부가 'F' 일경우, 직하 팀의 사용여부도 F로 해준다.
    update b set 사용여부 ='F'
      from #미사용지점 a, 점포마스터 b 
     where a.점포코드 = b.지점 
	   and b.점포레벨 = 6
	
	    
  -- // 점포변경이력에 직상점포코드 셋팅.
   update a set 직상점포코드 = 지점      from 점포변경이력 a where isnull(팀,'') <> ''  
   update a set 직상점포코드 = 지사      from 점포변경이력 a where isnull(지점,'') <> '' and isnull(팀,'') =''
   update a set 직상점포코드 = 본부      from 점포변경이력 a where isnull(지사,'') <> '' and isnull(지점,'') =''
   update a set 직상점포코드 = 회사코드  from 점포변경이력 a where isnull(본부,'') <> '' and isnull(지사,'') =''   
   update a set 직상점포코드 = '0'  from 점포변경이력 a where 점포코드 = '0000000001'


   select '이게 나오면 문제있음', * from 점포변경이력 where   isnull(직상점포코드,'') =''  
  
  -- ////  사원마스터 팀 기준으로, 팀점포변경이력 셋팅해주기//////////////////////////////////  

	select 사원코드, 직상점포,팀,지점, 'N' 구분
		   into #tmp_사원마스터
	 from 사원마스터 where 본부 <> '0000000010'

	select 사원코드,직상점포코드,팀,지점,'N' 구분
		   into #tmp_점포변경이력  -- drop table #tmp_점포변경이력
	 from 사원점포변경이력 where 본부 <>'0000000010' and 종료년월 ='999912'

	  update b set 직상점포코드 = a.직상점포, 팀=a.팀 
	  from #tmp_사원마스터 a, 사원점포변경이력 b
		where a.사원코드 = b.사원코드 	 
		  and b.종료년월='999912'
		  and b.본부 <> '0000000010'
		  and a.직상점포 <> b.직상점포코드
   --//////////////////////////////////////////////////////////////////////////////////////


 -- 점포변경이력 추가 수정... 신규점포생성일 이전일자로 이력이 들어간 케이스  
select a.사원코드,b.직상점포코드,b.팀,b.시작년월 사원_시작년월,b.종료년월 사원_종료년월,
       c.점포코드,c.시작년월 점포_시작년월,c.종료년월,c.개편일자,d.점포명, d.지점명
	   into #tmp_사원점포변경이력수정
  from 사원마스터 a 
   left outer join 사원점포변경이력 b on a.사원코드 = b.사원코드 and a.직상점포 = b.직상점포코드 and left(b.종료년월,6) ='999912'
   left outer join 점포변경이력 c on a.직상점포 = c.점포코드  and left(c.종료년월,6) ='999912'
   left outer join 점포마스터v d on a.직상점포 = d.점포코드
where b.시작년월 < c.시작년월 
  and c.시작년월 >= '201610'
   
  -- select a.*,b.직상점포코드,b.시작년월,b.종료년월  ,
  update b 
     set
         시작년월 = case when a.직상점포코드 = b.직상점포코드 then a.점포_시작년월 else b.시작년월 end,
		 종료년월 = case when a.직상점포코드 = b.직상점포코드 then a.종료년월 else convert(varchar(6),dateadd(m,-1,a.점포_시작년월+'01'),112) end
    from #tmp_사원점포변경이력수정 a
    left outer join 사원점포변경이력 b on a.사원코드 = b.사원코드 
	

 -- 수작업 이력맞추기.. 
  update a set 종료년월='201512' from 사원점포변경이력 a where 사원코드 IN ('216515')  and 시작년월 ='201510' and 종료년월='201610'
  update a set 종료년월='201512' from 사원점포변경이력 a where 사원코드 IN ('216945')  and 시작년월 ='201511' and 종료년월='201610'
  update a set 종료년월='201512' from 사원점포변경이력 a where 사원코드 IN ('217177')  and 시작년월 ='201512' and 종료년월='201610'
   
-- 중복데이터 삭제... 1
   delete tbl
    from (
    SELECT *,
      ROW_NUMBER() OVER (PARTITION BY 사원코드,시작년월,종료년월,지점,팀
      ORDER BY 일련번호) AS ROWNUM 
        from 사원점포변경이력 
   ) as TBL where tbl.ROWNUM > 1


 -- 검증2 수기처리2
	/* select 사원코드,종료년월, count(*) 
	  from 사원점포변경이력 --	where 종료년월 ='201610'  
	 group by 사원코드,종료년월 
	 having count(*) > 1
	 */
      update a set 종료년월 ='201507' from 사원점포변경이력 a where 사원코드 ='214658' and 시작년월='201504' and 종료년월='201611'
	  update a set 종료년월 ='201606' from 사원점포변경이력 a where 사원코드 ='216200' and 시작년월='201509' and 종료년월='201609'
	  -- 호남>한빛지사>한빛지점...
	   insert into 사원점포변경이력 (사원코드,시작년월,종료년월,변경일자,변경사유,회사코드,본부,지사,지점,팀,직상점포코드,등록사원코드,수정사원코드)
	  select '213021','201603','201611',	  convert(varchar(8),getdate(),112) as 변경일자,'신시스템이관','0000000001','0000000017','0000000045','0000000877','0000001863','0000001863','ADMIN','ADMIN'
	   update a set 종료년월 ='201602' from 사원점포변경이력 a where 사원코드 ='213021' and 시작년월='201508' and 종료년월='201611'
	   update a set 종료년월 ='201507' from 사원점포변경이력 a where 사원코드 ='213021' and 시작년월='201410' and 종료년월='201611'
       
	   insert into 사원점포변경이력 (사원코드,시작년월,종료년월,변경일자,변경사유,회사코드,본부,지사,지점,팀,직상점포코드,등록사원코드,수정사원코드)
	  select '213696','201603','201611',	  convert(varchar(8),getdate(),112) as 변경일자,'신시스템이관','0000000001','0000000017','0000000045','0000000877','0000001863','0000001863','ADMIN','ADMIN'
	   update a set 종료년월 ='201602' from 사원점포변경이력 a where 사원코드 ='213696' and 시작년월='201508' and 종료년월='201611'
	   update a set 종료년월 ='201507' from 사원점포변경이력 a where 사원코드 ='213696' and 시작년월='201412' and 종료년월='201611'

	   insert into 사원점포변경이력 (사원코드,시작년월,종료년월,변경일자,변경사유,회사코드,본부,지사,지점,팀,직상점포코드,등록사원코드,수정사원코드)
	  select '215181','201603','201611',	  convert(varchar(8),getdate(),112) as 변경일자,'신시스템이관','0000000001','0000000017','0000000045','0000000877','0000001863','0000001863','ADMIN','ADMIN'
	   update a set 종료년월 ='201602' from 사원점포변경이력 a where 사원코드 ='215181' and 시작년월='201508' and 종료년월='201611'
	   update a set 종료년월 ='201507' from 사원점포변경이력 a where 사원코드 ='215181' and 시작년월='201505' and 종료년월='201611'
	   	   
	   update a set 종료년월 ='201512' from 사원점포변경이력 a where 사원코드 ='213984' and 시작년월='201506' and 종료년월='201610'
	   update a set 종료년월 ='201505' from 사원점포변경이력 a where 사원코드 ='213984' and 시작년월='201501' and 종료년월='201610'
	   
	   update a set 종료년월 ='201512' from 사원점포변경이력 a where 사원코드 ='214533' and 시작년월='201506' and 종료년월='201610'
	   update a set 종료년월 ='201505' from 사원점포변경이력 a where 사원코드 ='214533' and 시작년월='201503' and 종료년월='201610'
	   

-- 지사 안맞는 점포의 마스타, 이력 셋팅...	   
   select a.점포코드, a.지사 이력_지사, a.지점 이력_지점,a.팀 이력_팀, b.지사 마스터_지사,b.지점 마스터_지점,b.팀 마스터_팀,b.점포명 ,
          (select 점포코드 from 점포마스터 where 점포코드 = a.직상점포코드) 직상지점,
		  (select 직상점포코드 from 점포마스터 where 점포코드 = a.직상점포코드) 직상지사
		  into #team
    from 점포변경이력 a
      inner join 점포마스터 b on a.점포코드 = b.점포코드 
    where a.종료년월 ='999912' and a.지점 <> ''
	  and isnull(b.팀,'') <> ''
	--  and (a.지사 <> b.지사 or a.지점 <> b.지점)

	-- select b.지사,a.*  -- 점포마스터변경
	update b set 지사 = a.직상지사 
	from #team a
	   left outer join 점포마스터 b on a.점포코드 = b.점포코드 
	 where 직상지사 <> 마스터_지사 
	 
	 -- select b.지사,a.*  -- 점포마스터변경
	  update b set 지사 = a.직상지사 
	from #team a
	   left outer join 점포변경이력 b on a.점포코드 = b.점포코드 
	 where 직상지사 <> 이력_지사 


  -- 소망지사 에이스경인지점, 조직이력 셋팅 ////////////////////////////////////////////////////////////////////////////////
  
  -- 사원,지점,팀이력
  select 
  
     af_no_emp, left(history_date,6) history_date,af_cd_branch,af_cd_team, max(dt_modify) dt_modify, 0 gbn
	 into #Baaa1  -- drop table #aaa1

   from HU_EMPLOYE_HISTORY 
  -- where af_no_emp ='215703' 
    where AF_CD_BRANCH not like 'A000%'  -- 본사제외...
   group by af_no_emp, left(history_date,6),af_cd_branch,af_cd_team
     

   select AF_NO_EMP,history_date 시작일, '000000' 종료일
          , '0000000000' 지점, '0000000000' 팀
		  , AF_CD_BRANCH,af_cd_team
		  , dt_modify
	 into #Btmp_rst  -- drop table #tmp_rst
    from #Baaa1 a  
	where
	   dt_modify = ( select max(dt_modify) from  #Baaa1
	   where  a.AF_NO_EMP= AF_NO_EMP
	  and a.history_date = history_date
	  and a.AF_CD_BRANCH = AF_CD_BRANCH)
	  --and af_no_emp='217294'
	  
    -- 조직코드 셋팅
	update a set 지점 = b.점포코드 from #Btmp_rst a
	    inner join 점포마스터 b on a.AF_CD_BRANCH = b.과거조직코드 

	update a set 팀 = b.점포코드 from #Btmp_rst a
	    inner join 점포마스터 b on a.af_cd_team = b.과거조직코드 
   
    update a set 종료일='999912'
	  from #Btmp_rst a 
	  where 시작일 = (select max(시작일) from #Btmp_rst where af_no_emp = a.AF_NO_EMP  ) 
	   

	  select * , convert(varchar(6),시작일)+'01' aa, 
	  convert(varchar(6),dateadd(m,-1,(select convert(varchar(6),시작일)+'01' from #Btmp_rst where AF_NO_EMP = a.AF_NO_EMP and 종료일='999912')),112) 종료일계산 
	  into #Beee
	   from #Btmp_rst a  
	  where 지점 = '0000000535'
	    and 종료일 ='000000'
		 
		
		 update b set 종료일 = a.종료일계산
		  from #Beee a, #Btmp_rst b where a.AF_NO_EMP = b.AF_NO_EMP 
		  and b.종료일 ='000000'
		    

		  delete from 사원점포변경이력   where 지점 = '0000000535'  
		  insert into 사원점포변경이력 (사원코드,시작년월,종료년월,변경일자,변경사유,회사코드,본부,지사,지점,팀,직상점포코드,등록사원코드,수정사원코드)
		  select  AF_NO_EMP,시작일,종료일,convert(varchar(8),getdate(),112),'신시스템이관','0000000001','0000000013','0000000141',
		          지점,팀,팀,'ADMIN','ADMIN'
		   from #Btmp_rst a   where 지점 = '0000000535' order by AF_NO_EMP , 시작일

		  

--//////////// 추가로, 12월 조직이관관련 자료 셋팅..

	
  -- 사원,지점,팀이력
  select 
  
     af_no_emp, left(history_date,6) history_date,af_cd_branch,af_cd_team, max(dt_modify) dt_modify, 0 gbn
	 into #Caaa1  -- drop table #aaa1

   from HU_EMPLOYE_HISTORY 
  -- where af_no_emp ='215703' 
    where AF_CD_BRANCH not like 'A000%'  -- 본사제외...
   group by af_no_emp, left(history_date,6),af_cd_branch,af_cd_team
     

   select AF_NO_EMP,history_date 시작일, '000000' 종료일
          , '0000000000' 지점, '0000000000' 팀
		  , AF_CD_BRANCH,af_cd_team
		  , dt_modify
		  , 0 gbn
	 into #Ctmp_rst  -- drop table #tmp_rst
    from #Caaa1 a  
	where
	   dt_modify = ( select max(dt_modify) from  #Caaa1
	   where  a.AF_NO_EMP= AF_NO_EMP
	  and a.history_date = history_date
	  and a.AF_CD_BRANCH = AF_CD_BRANCH)
	  --and af_no_emp='217294'
	  
    -- 조직코드 셋팅
	update a set 지점 = b.점포코드 from #Ctmp_rst a
	    inner join 점포마스터 b on a.AF_CD_BRANCH = b.과거조직코드 

	update a set 팀 = b.점포코드 from #Ctmp_rst a
	    inner join 점포마스터 b on a.af_cd_team = b.과거조직코드 
   
    delete #Ctmp_rst where af_no_emp = 'ADMIN'
	delete #Ctmp_rst where 지점 = '0000000000'
	delete #Ctmp_rst where 팀 = '0000000000'

    -- 시작일이 같은경우, max최종수정일것만 남긴다.
	-- drop table #tmp_시작일중복
	select AF_NO_EMP,시작일,count(*) cnt,0 gbn
	  into #tmp_시작일중복   
	 from #Ctmp_rst group by AF_NO_EMP,시작일
	having count(*) > 1 
	  
	  update a set gbn=1 
	 -- select *
	    from #Ctmp_rst a
	     inner join #tmp_시작일중복 b on a.AF_NO_EMP = b.AF_NO_EMP and a.시작일 = b.시작일
	    where --a.AF_NO_EMP ='213521'
	       a.dt_modify = 
		      (select max(dt_modify) from #Ctmp_rst 
			    where AF_NO_EMP = a.AF_NO_EMP 
				  and 시작일 = a.시작일 )
    
	
	 update a set gbn=2 from #Ctmp_rst a
	     inner join #tmp_시작일중복 b on a.AF_NO_EMP = b.AF_NO_EMP and a.시작일 = b.시작일
       where a.gbn = 0 

    -- 시작일중복건은 최종수정시간 기준으로 max 하나만 남긴다.
   	delete from #Ctmp_rst where gbn=2

	-- 검증
	/* 	select AF_NO_EMP,시작일,count(*) cnt 
	 from #Ctmp_rst group by AF_NO_EMP,시작일
	having count(*) > 1 
	*/
    update a set 종료일='999912'
	  from #Ctmp_rst a 
	  where 시작일 = (select max(시작일) from #Ctmp_rst where af_no_emp = a.AF_NO_EMP  )  

	 select * into #Arst  -- drop table #Arst
	   from #Ctmp_rst where AF_NO_EMP in (	 
	 select distinct af_no_emp  from #Ctmp_rst where 시작일='201612' and 종료일='999912' and 지점 not in ('0000000535')
	 )
	 -- 1건은 삭제
	 select af_no_emp,count(*) cnt into #Abb  -- drop table #Abb
	   from #Arst group by af_no_emp having count(*) = 1

	 delete b from #Abb a, #Arst b where a.af_no_emp = b.af_no_emp
	 
	   

	-- select *  , convert(varchar(6),dateadd(m,-1,(select 시작일 from #Arst where af_no_emp = a.af_no_emp and 종료일='999912')+'01'),112) --이후_시작일 
	  update a set 종료일 =     convert(varchar(6),dateadd(m,-1,(select 시작일 from #Arst where af_no_emp = a.af_no_emp and 종료일='999912')+'01'),112) --이후_시작일 
	  from #Arst a -- where af_no_emp ='202593'
	  where  시작일 = (	 select max(시작일)  from #Arst where af_no_emp =a.af_no_emp and 종료일 not in ('999912') )


	  while (select count(*) from #Arst where 종료일='000000') > 0 
	  begin
		  update a set 종료일 =  convert(varchar(6),dateadd(m,-1,(select min(시작일) from #Arst where af_no_emp = a.af_no_emp and 종료일 not in ('000000'))+'01'),112) --이후_시작일 
		  from #Arst a -- where af_no_emp ='202593'
		  where  시작일 = (	 select max(시작일)  from #Arst where af_no_emp =a.af_no_emp and 종료일 in ('000000') )
	  end
	  
	   delete
	  -- select *
	    from 사원점포변경이력 where 사원코드 in (select distinct AF_NO_EMP from #Arst)

	    insert into 사원점포변경이력 (사원코드,시작년월,종료년월,변경일자,변경사유,회사코드,본부,지사,지점,팀,직상점포코드,등록사원코드,수정사원코드)
	   select a.AF_NO_EMP,a.시작일,a.종료일,convert(varchar(8),getdate(),112),'신시스템이관',b.회사코드,b.본부,b.지사,a.지점,a.팀,a.팀,'ADMIN','ADMIN'  from #Arst a
	     left outer join 수수료시점조직_20161215_사원점포변경이력 b on 사원코드 = a.AF_NO_EMP and b.종료년월 ='999912'
	 
	   
	     
		-- 입사일자랑 비교체크...
		 select 사원코드,count(*) cnt into #tmp_입사일체크 
		 from 사원점포변경이력 group by 사원코드 having count(*) = 1

		-- select left(c.입사일자,6) 입사년월,a.시작년월,a.종료년월,a.*
		 update a set 시작년월 = left(c.입사일자,6)
		 from 사원점포변경이력 a
		    inner join #tmp_입사일체크 b on a.사원코드 = b.사원코드 
			left outer join 사원마스터 c on a.사원코드 = c.사원코드 -- and (isdate(c.입사일자)=1 or c.입사일자 is not null)
          where isdate(c.입사일자)=1
		  --  and left(c.입사일자,6)  < a.시작년월  
		   
    --/////////////////////////////////////////////////////////////////////////////////////////////////////

/*	
  select no_emp into #tmp from SY_SYSUSER where dbo.UFN_복호화함수(NO_PASSWORD,5897601) like '%=%'

   update a
    set  no_password$$ = DBO.UFN_암호화함수(right(주민번호,7),5897601) 
   FROM SY_SYSUSER$$ a
    inner join 사원마스터 b on a.no_emp = b.사원코드
 WHERE ID_USER in (select no_emp from #tmp )
 */



 PRINT '점포 순서 재 셋팅 완료 + 사원팀정정  '
   PRINT GETDATE();

