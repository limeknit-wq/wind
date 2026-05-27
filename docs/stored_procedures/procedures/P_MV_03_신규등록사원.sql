
 --select * from 사원마스터 where 사원코드 in ('ADMIN','130002')
/* 
 select b.주민번호,b.* from 사원마스터$$_일일이관 a
   inner join 사원마스터 b on a.사원코드 = b.사원코드
*/

CREATE PROC [dbo].[P_MV_03_신규등록사원]
AS
SET NOCOUNT ON;
 --///////////////  사원정보 //////////////////////////////////////////////////////
 
 --select top 15 * from 사원마스터
 --select top 5 * from mega..사원마스터
 

  --select * from 사원마스터$$ where 사원코드 ='admin'


-- truncate table  사원마스터$$  -- where 사원코드 not in ('ADMIN','130002')
 -- delete 사원마스터$$ where 사원코드 not in ('admin')
  -- 2187

  delete 사원마스터$$_일일이관
  
 -- select *  from  사원마스터$$_일일이관 
 -- 21275

OPEN SYMMETRIC KEY metlife_DBFieldSymmetricKey                -- 대칭 Key
DECRYPTION BY CERTIFICATE metlife_DBFieldCertificate          -- 인증 Key 명칭
 WITH PASSWORD = 'metlifefs_0501_Cert';

 insert into  사원마스터$$_일일이관(
  사원코드				--,사원코드 		
,주민번호$$ 				--,주민번호	
,사원명 				--,사원명 
,사원명_영문 			--,영문명	
,성별 					--,substring(주민번호,7,1)	 
,사진 					--,사진파일명	
 				
,입사일자				--,입사일자	
,퇴직일자				--,퇴직일자
,위촉일자
,해촉일자    
       				
,이메일				    --, 이메일
,주민등록지주소1		--,자택상세주소	
,주민등록지주소2		--,자택세부주소	
,주민등록지우편번호	    --,자택우편번호
,현주소1				--,자택상세주소	
,현주소2				--,자택세부주소		
,현주소우편번호         --,자택우편번호
,사원구분
,재직구분 

,직상점포               --,'' 직상점포
,점포코드				--,'' 점포코드_지사	 
--,직위코드		        --,'' 직위코드 			
,직책코드				--,직책코드	
,직무코드				--,'' 직무코드	
,직군코드				--,'' 직군코드	
 
,퇴직여부				--,case when isnull(퇴직일자,'')='' then 'F' else 'T' end		

,전화번호
,휴대폰   
, 휴대폰1$$
, 휴대폰2$$
, 휴대폰3$$  
 --,최종조직변경일			
,도입자사원코드		    --,유치사원코드	 
,비고 
,등록사원코드			--,isnull(등록자,수정자) 등록자	
,등록일자					
,수정사원코드			--,수정자	
,수정일자 
,정산대상, 분급대상여부,활동여부
 ,수수료등급,자동차등급,일반등급,적립등급,유지등급,손보등급,손보유지등급
 ,내근여부
)
  

SELECT 
	    사원코드 
	  , EncryptByKey(Key_GUID('metlife_DBFieldSymmetricKey'),  convert(varchar(30),replace(a.주민번호,'-',''))) 주민번호암호화
	  , 사원명
	  , 영문명 
	  ,'' 성별
	  , 사진파일명 
	  , 입사일자
	  , 퇴사일자
	  ,  위촉일자
	  ,  해촉일자
	   
	 , 이메일
	  , 자택상세주소 as 집주소1
	  , 자택세부주소 as 집주소2
	  --, replace(replace(b.집주소2,'&#40;','('),'&#41;',')')  집주소2 
	  , 자택우편번호
	  , 자택상세주소 as  현주소1
	  , 자택세부주소 as  현주소2
	  , 자택우편번호 as 현주소우편번호 
	  
      ,(case when 사원구분 ='임직원' then '002' else '001' end) 사원구분
      ,(case 재직구분 when '위촉' then '001'
                when '해촉' then '002'
				when '퇴직' then '101'
			else '100' end) as 재직구분 
     -- , 생일 
	  ,  '000'+직상점포코드
	  , '' 점포코드
	  ,  직책코드
	  ,''  직무코드
	  ,''  직군코드  
	  , case when 재직구분='재직' then 'F' else 'T' end  퇴직여부 
	  , 집전화 as 전화번호
	  , 핸드폰  
	  , EncryptByKey(Key_GUID('metlife_DBFieldSymmetricKey'),  convert(varchar(30),left(핸드폰, 3))) 
	  , EncryptByKey(Key_GUID('metlife_DBFieldSymmetricKey'),  convert(varchar(30),(case when len(핸드폰) = 11 then substring(핸드폰,4,4) else substring(핸드폰,4,3) end) )) 
	  , EncryptByKey(Key_GUID('metlife_DBFieldSymmetricKey'),  convert(varchar(30),right(핸드폰,4)))   
 	  , 유치자코드 as 도입사원코드  
	  , 비고   
	  , isnull(convert(varchar,수정자),'admin') 등록사원코드
	  , isnull(시스템일자,getdate()) 등록일자
	  , isnull(convert(varchar,수정자),'admin') 수정자
	  , isnull(수정일자,getdate())  수정일자 
	  ,'' , '',''
	  , 수수료등급,자동차등급,일반등급,적립등급,유지등급,손보등급,손보유지등급
	  ,내근여부
 -- select *
 FROM MEGA.mega.dbo.사원마스터v  a 
 -- (22563개 행이 영향을 받음)
  

 --where usercode ='001691' 
  -- where not exists(select 'x' from metlife..사원마스터 where a.UserCode = 사원코드 ) 것...
   
   select 직상점포,* from 사원마스터$$_일일이관 a 
     left outer join 점포마스터 b on a.직상점포 = b.점포코드 
   where b.점포코드 is null

   /*  직상점포코드 없는 사람 검증....

   select 직상점포코드,*
 FROM MEGA.mega.dbo.사원마스터v  a 
  where 사원코드 ='M420050'
   

  없는 팀코드 : 0000219 지점,  0000054 지사..
   
  select * from MEGA.mega.dbo.조직변경이력 where 지사코드 ='0000054'  
  select * from MEGA.mega.dbo.지사 where 지사코드 ='0000054'
  select * from MEGA.mega.dbo.조직마스터 where 지사코드 ='0000054' 
  
  update a set 지사코드 ='', 지점코드='' from MEGA.mega.dbo.조직변경이력 a where 지사코드 ='0000054' 

  select * from MEGA.mega.dbo.조직변경이력 where 팀코드 ='0000566'  
  select * from MEGA.mega.dbo.팀 where 팀코드 ='0000566'
  select * from MEGA.mega.dbo.조직마스터 where 본부코드 ='0000219' 
  
  update a set 팀코드 ='' from MEGA.mega.dbo.조직변경이력 a where 팀코드 ='0000566' 
   */
   
  -------------------------------------------------------------------------------
 
  delete from 사원마스터$$ where 사원코드 <> 'admin'

 insert into  사원마스터$$(
  사원코드				--,사원코드 		
 ,주민번호$$ 				--,주민번호	
,사원명 				--,사원명 
,사원명_영문 			--,영문명	
,성별 					--,substring(주민번호,7,1)	 
,사진 					--,사진파일명	
 				
,입사일자				--,입사일자	
,위촉일자
,해촉일자    
       				
,이메일				    --, 이메일
,주민등록지주소1		--,자택상세주소	
,주민등록지주소2		--,자택세부주소	
,주민등록지우편번호	    --,자택우편번호
,현주소1				--,자택상세주소	
,현주소2				--,자택세부주소		
,현주소우편번호         --,자택우편번호

,사원구분
,재직구분 

,직상점포               --,'' 직상점포
,점포코드				--,'' 점포코드_지사	 
--,직위코드		        --,'' 직위코드 			
,직책코드				--,직책코드	
,직무코드				--,'' 직무코드	
,직군코드				--,'' 직군코드	
 

,퇴직여부				--,case when isnull(퇴직일자,'')='' then 'F' else 'T' end		
,퇴직일자				--,퇴직일자
,전화번호
 ,휴대폰   
, 휴대폰1$$
, 휴대폰2$$
, 휴대폰3$$  
 ,최종조직변경일			
,도입자사원코드		    --,유치사원코드	
,사원아이디
,비고
--,위촉일자 
,등록사원코드			--,isnull(등록자,수정자) 등록자	
,등록일자					
,수정사원코드			--,수정자	
,수정일자

,정산대상
,분급대상여부
,활동여부
, 수수료등급,자동차등급,일반등급,적립등급,유지등급,손보등급,손보유지등급
)

select 
 사원코드				--,사원코드 		
 , 주민번호$$ 				--,주민번호	
,사원명 				--,사원명 
,사원명_영문 			--,영문명	
,성별 					--,substring(주민번호,7,1)	 
,사진 					--,사진파일명	
 				
,입사일자				--,입사일자	
,위촉일자
,해촉일자    
       				
,이메일				    --, 이메일
,주민등록지주소1		--,자택상세주소	
,주민등록지주소2		--,자택세부주소	
,주민등록지우편번호	    --,자택우편번호
,현주소1				--,자택상세주소	
,현주소2				--,자택세부주소		
,현주소우편번호         --,자택우편번호

,사원구분
,재직구분 
,직상점포               --,'' 직상점포
,점포코드				--,'' 점포코드_지사	 
--,직위코드		        --,'' 직위코드 			
,직책코드				--,직책코드	
,직무코드				--,'' 직무코드	
,직군코드				--,'' 직군코드	
 

,'F' 퇴직여부				--,case when isnull(퇴직일자,'')='' then 'F' else 'T' end		
,퇴직일자				--,퇴직일자
,전화번호
 ,휴대폰   
, 휴대폰1$$
, 휴대폰2$$
, 휴대폰3$$  
 ,최종조직변경일			
,도입자사원코드		    --,유치사원코드	
,사원아이디
,비고 
,등록사원코드			--,isnull(등록자,수정자) 등록자	
,등록일자					
,수정사원코드			--,수정자	
,수정일자

,정산대상
,분급대상여부
,활동여부
, 수수료등급,자동차등급,일반등급,적립등급,유지등급,손보등급,손보유지등급
-- select *
from 사원마스터$$_일일이관 a
 where not exists( select 'x' from 사원마스터 where 사원코드 = a.사원코드 )
   and 사원코드 <> 'adm1n'

   -- (22319개 행이 영향을 받음)
------------------------------------------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------------------------	
  
	-- truncate table 사원_계좌정보$$
	/*update BB set	 --  select b.사원코드, 
	        은행코드 =  c.CD_CODE ,
	        계좌번호$$ = EncryptByKey(Key_GUID('metlife_DBFieldSymmetricKey'), convert(nvarchar(30), a.계좌번호))  ,
			예금주   = a.예금주 
     from 사원_계좌정보$$ BB
       inner join  Met_JEO..VW_ACC_User a on BB.사원코드 = a.사원코드 
	   inner join 사원마스터 b on a.사원코드 = b.사원코드 
	    inner join 사원마스터$$_일일이관 c2 on a.사원코드 = c2.사원코드 
	   inner join sy_hrcode c on a.은행코드 = c.STR_RELATION2 and c.CL_CODE = 'SY24' 
	   where c.CD_CODE is not null
	    and isnull(a.은행코드,'') <> ''
		--  and a.사원코드   ='002279'
		*/
      -- select * from 사원_계좌정보 
	    
		 delete  from sy_hrcode where cl_code = 'sy24' and cd_code <> '*'

	    insert into sy_hrcode(CL_CODE,CD_CODE, NM_CODE, NM_REMARK, YN_USE,NUM_RELATION1,NUM_RELATION2,NO_SORT,NO_REGIST,DT_REGIST,NO_MODIST,DT_MODIFY)
		select 'SY24',은행코드,은행명, '', case when 사용구분='Y' then 'T' else 'F' end, 0,0,
		       Row_number() over(  order by 은행코드 asc)   , 'admin',시스템일자, 'admin' , 시스템일자
		from  MEGA.mega.dbo.은행코드 a where   은행코드 <> ''
		 order by a.은행코드 

		select * from sy_hrcode where cl_code = 'sy24'  

    -- delete 사원_계좌정보$$
    insert into 사원_계좌정보$$ (사원코드, 계좌구분, 시작일자, 종료일자, 은행코드, 계좌번호$$, 예금주,   등록사원코드,등록일자, 수정사원코드,수정일자)

     select a.사원코드,'01',isnull(isnull(a.입사일자,a.위촉일자),'20010101'), '99991231',  c.CD_CODE as 은행코드,
	         EncryptByKey(Key_GUID('metlife_DBFieldSymmetricKey'), convert(nvarchar(30), a.계좌번호))  , a.사원명
		  	  , isnull(convert(varchar,수정자),'admin') 등록사원코드
			  , isnull(a.시스템일자,getdate()) 등록일자
			  , isnull(convert(varchar,수정자),'admin') 수정자
			  , isnull(a.수정일자,getdate())  수정일자  
     from  MEGA.mega.dbo.사원마스터v  a  
	   inner join 사원마스터$$_일일이관 c2 on a.사원코드 = c2.사원코드 
	   inner join sy_hrcode c on a.은행코드 = c.CD_CODE and c.CL_CODE = 'SY24' 
	   where c.CD_CODE is not null
	    and isnull(a.은행코드,'') <> ''  
	    and not exists(select 'x' from 사원_계좌정보$$ where 사원코드 = a.사원코드 )

		--select 사원코드,입사일자, 은행코드, 은행명, 계좌번호 ,사원명
		--from  MEGA.mega.dbo.사원마스터v  a 
      select 사원코드 , 계좌구분, count(*) from 사원_계좌정보$$ group by 사원코드 , 계좌구분 having count(*) > 1

	  select * from 사원_계좌정보 

/*
	select *  delete from 사원_계좌정보  where 사원코드 ='002232' and 일련번호 =1260

	delete from tmp_사원암호화_일일이관
    select * from tmp_사원암호화_일일이관 where 사원코드 ='002279'
	*/  
   --------------------------------------------------------------------------------------------------------------------------------------------------
  -- select 퇴직일자, 퇴직여부,재직구분,재직여부,사원구분,* from 사원마스터v where 사원코드 ='000475'
   
   -- 입사일자, 위촉일자 구분
   --select * from 사원마스터 where 사원코드 ='000678' -- 6065
   --select * FROM MET_JEO..DP_ACC_User a  where usercode ='000678'
   --select startDate,endDate from MET_JEO..DP_ACC_UserBasic where userid = 6065
   /*
    update a set 주민등록지우편번호=b.HomeZipCode,현주소우편번호=b.HomeZipCode
	 from 사원마스터$$ a
	  inner join MET_JEO..DP_ACC_User b on a.사원코드 = b.employeenumber

    update a set 입사자_우편번호=b.HomeZipCode 
	 from 사원_입사신청서 a
	  inner join MET_JEO..DP_ACC_User b on a.입사자_사원코드 = b.employeenumber

	select * from 사원_입사신청서
	*/
   -- 날짜처리
    update a
	set  -- select 
	  입사일자 = case when a.입사일자='' then NULL else a.입사일자 end ,
	  위촉일자 = case when a.위촉일자='' then NULL else a.위촉일자 end ,
	  퇴직일자 = case when a.퇴직일자='' then NULL else a.퇴직일자 end ,
	  해촉일자 = case when a.해촉일자='' then NULL else a.해촉일자 end  
    from 사원마스터$$ a
	  inner join 사원마스터$$_일일이관 b on a.사원코드 = b.사원코드 
	      

-- 사원구분, 재직구분 처리... 
--  hu201 => 사원구분 : 001 : 설계사,  002:	임직원  ----------------------------------------------
--  hu202 => 재직구분 : 001:위촉,002:해촉,  100:재직, 101:퇴직
--  hu212 => 재직상세 

   select 사원코드, 사원구분, 재직구분 , 직상점포, 직책코드  
     from 사원마스터$$ a 
  
   --select b.*,
     update a set  -- select a.사원코드, a.직책코드,  
	             직책코드 = b.CD_CODE  --, 
				 --직위코드 = b.STR_RELATION3   -- 권한
            from 사원마스터$$ a 
			 inner join 사원마스터$$_일일이관 b2 on a.사원코드 = b2.사원코드 
             inner join SY_HRCODE b on a.직책코드 = b.STR_RELATION2 and b.CL_CODE = 'IS10' 
 
      
	-- 협회고유번호   
  update a set  협회고유번호 =b.고유번호
   from 사원마스터 a 
     inner join  mega.mega.dbo.사원마스터  b on a.사원코드  = b.사원코드 

	  
  --1.2  ... 점포변경이력 --------------------------------------------------------------------------------------------------------------
  
   --select * from #tmp_현시점점포변경이력 where 사원코드 = '000363' --'000157' --'000200'
   --select * from 사원점포변경이력 where 사원코드 ='000165'
   --select * from #tmp where 사원코드 ='000363'
  	  
    --select a.사원코드, a.직상점포 from 사원마스터$$ a
	--    inner join 사원마스터$$_일일이관 b on a.사원코드 = b.사원코드  
	 
 --  jeo 사원 조직정보 (현시점) 

      select * from MEGA.mega.dbo.조직변경이력 
	  select * from 사원점포변경이력
	  
	  -- truncate table 사원점포변경이력
	  insert into 사원점포변경이력(사원코드, 시작년월, 종료년월, 변경일자, 변경구분, 변경사유 ,회사코드, 채널, 본부, 지사, 지점, 팀
	                                , 직상점포코드, 등록사원코드,등록일자,수정사원코드,수정일자)
      select 사원코드, 시작일자, 종료일자, 변경일자, 변경구분,비고,'0000000000', '000'+본부코드 채널
	         , case when 지사코드 = '' then '' else '000'+지사코드 end 본부
			 , case when 지점코드 = '' then '' else '000'+지점코드 end 지점
			 --, '' 센터
			 , case when 팀코드   = '' then '' else '000'+팀코드   end 센터
			 , '' 팀
	         , case when 팀코드 = '' then 
			      case when 지점코드 = '' then 
				       case when 지사코드= '' then '000'+본부코드 
					   else '000'+지사코드 end
				  else '000'+지점코드 end
		  	   else '000'+팀코드 end 직상점포코드  
	         ,case when isnull(등록자,'') = '' then 'admin' else 등록자 end			 
			 , 시스템일자, case when isnull(등록자,'') = '' then 'admin' else 등록자 end
			 , 시스템일자
	   from MEGA.mega.dbo.조직변경이력 
	   where 사원코드 <> ''
	   
	  update a set 사원코드 = 'admin' from 사원점포변경이력 a where 사원코드 = 'adm1n' 

	  select * from 사원마스터v 
 /*
	  select *   into 사원점포변경이력_0203 from 사원점포변경이력 

	  update a set 팀 = 지점 from 사원점포변경이력 a
	  
	  update a set 지점 = '' from 사원점포변경이력 a
	*/
 -- 2. 직급변경이력
    select * from 사원_직급변경이력
	
	truncate table 사원_직급변경이력
	insert into 사원_직급변경이력(사원코드, 시작일자, 종료일자, 재직구분, 변경구분, 직급코드, 권한코드, 비고, 등록사원코드, 등록일자, 수정사원코드, 수정일자)
    select 사원코드, 시작일자, 종료일자, b2.CD_CODE 재직구분, 변경구분, b.CD_CODE as 직급코드, b.STR_RELATION3 as 권한코드, 비고
	      , 등록자, isnull(시스템일자,getdate()), 등록자, isnull(시스템일자,getdate()) 
	 from MEGA.mega.dbo.직급변경이력 a 
	  left outer join SY_HRCODE b on a.직급코드 = b.STR_RELATION2 and b.CL_CODE = 'IS10' 
	  left outer join SY_HRCODE b2 on a.재직구분 = b2.NM_CODE and b2.CL_CODE = 'HU202' 
	-- (45730개 행이 영향을 받음)
----------------------------------------------------------------------------------
    
    
--//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
 
	--     재직상세 	   
  --   select * from sy_hrcode where cl_code='IS10'
   
   select  CD_ORG_AUTHORITY, count(*) from SY_SYSUSER$$
   group by  CD_ORG_AUTHORITY


   -- 전체 권한자 체크할것,
   -- 본사 이하는 그대로 권한 넘길것..


 -- syuser 에 없는 사용자 등록...처리... --------------------------------------------------------------------
  -- DROP TABLE #TMP_SYSUSER
   select  a.사원코드  ID_USER
          ,a.사원코드   NO_EMP
		  ,a.비밀번호   NO_PASSWORD
		  , convert(varchar(8),getdate(),112) dt_password, '180' no_passperiod  -- 기본 6개월
          ,a2.직위코드 as CD_AUTHORITY --,a.개별권한  
		   ,b.STR_RELATION4 as CD_ORG_AUTHORITY

		  , 'F' YN_ADMIN , (CASE WHEN a2.재직구분 in ('001','100')  THEN 'T' ELSE 'F' END) YN_USE --, a2.재직구분
		  , 'T' AS YN_ONE
		  , 'admin' NO_REGIST, getdate() as  DT_REGIST, 'ADMIN'  AS NO_MODIST,getdate() as DT_MODIST
		  ,a.비밀번호  imsi_pwd
	   INTO #TMP_SYSUSER      --          drop table #TMP_SYSUSER
	 from MEGA.mega.dbo.사원마스터  a 
	 inner join 사원마스터$$ a2 on a.사원코드 = a2.사원코드 
	 --inner join 사원마스터$$_일일이관 c on c.사원코드  = a.사원코드 
	 left outer join sy_hrcode b on a2.직책코드 = b.CD_CODE and cl_code='IS10'
	-- where 사원코드 in ('001762','001810','000546')
	   

	   -- 팀레벨을 센터레벨로 강제로 올린다.  00060 (팀장) => 00050 (센터장)
	    update a 
	       set --CD_AUTHORITY ='00050' ,
		         CD_ORG_AUTHORITY = '05'  -- 센터권한으로 올릴것.
	      from #TMP_SYSUSER a
	     where CD_ORG_AUTHORITY = '06'
	   
	  /*  update a set CD_AUTHORITY ='00050',CD_ORG_AUTHORITY = '05'
		--select *
		 from SY_SYSUSER$$ a
	    where CD_ORG_AUTHORITY = '06'
	   -- select * from #TMP_SYSUSER  where CD_ORG_AUTHORITY = '05'
	   */
	 -- delete from SY_SYSUSER$$ where id_user <> 'admin'

	   insert into SY_SYSUSER$$(id_user,no_emp,NO_PASSWORD,dt_password,no_passperiod
	                         ,CD_AUTHORITY,CD_ORG_AUTHORITY
							 ,yn_admin,yn_use,yn_one
							 ,imsi_pwd 
							 ,no_regist,dt_regist,NO_MODIST,DT_MODIFY)

	   select ID_USER,NO_EMP,HASHBYTES('SHA2_512',convert(varchar,NO_PASSWORD)),dt_password,no_passperiod
	           ,CD_AUTHORITY,CD_ORG_AUTHORITY, YN_ADMIN,YN_USE,YN_ONE
			   ,NO_PASSWORD
			   ,NO_REGIST,DT_REGIST,NO_MODIST,DT_MODIST 
	   from #TMP_SYSUSER a  -- where id_user = 'adm1n'
	    where not exists(select 'x' from SY_SYSUSER$$ where a.ID_USER = ID_USER )					  
      -- (21275개 행이 영향을 받음)

	  -- 비번맞추기...
	  update a set NO_PASSWORD = HASHBYTES('SHA2_512',convert(varchar,b.NO_PASSWORD)) , 
	               IMSI_PWD = b.NO_PASSWORD
     --	  select a.NO_PASSWORD, b.imsi_pwd ,b.NO_PASSWORD ,a.IMSI_PWD
	   from SY_SYSUSER$$ a
	       inner join #TMP_SYSUSER b on a.id_user = b.id_user 
		where a.id_user <> 'admin'
	     
      select * 
	    -- update a set id_user='admin', no_emp='admin',CD_AUTHORITY='00005' 
	  from SY_SYSUSER$$ a where id_user = 'adm1n'
	  select *  --  update a set 사원코드 ='admin'
	    from 사원마스터$$ a where 사원코드 ='adm1n'
	  select * -- update a set 사원코드 ='admin'
	   from 사원점포변경이력 a where 사원코드 ='adm1n'
	  select * -- update a set 사원코드 ='admin'
	   from 사원_직급변경이력 a where 사원코드 ='adm1n'

	   
      select *  
	  from SY_SYSUSER$$ a where id_user = 'admin'
	   -- 중복체크 
	 /*   select no_emp, count(*) from sy_sysuser$$
		group by no_emp
		having count(*) > 1
	   */ 

    -- 채번...
	 truncate table 채번마스터
	 insert into 채번마스터
	 select * from	MEGA.mega.dbo.채번마스터
	   
	 select * from 채번마스터


  -- 4.사용인코드 셋팅 /////////////////////////////////////////////////////////////////////////////////////////////
  
  --  보험사코드 매칭 : DGB생명 <= 우리아비바생명(X) 
  
   -- 없는 보험사 체크
   select a.보험사명,b.NM_CODE, b.str_relation9,* 
   -- update b set NM_REMARK = a.업무처리방식
     from MEGA.mega.dbo.보험사코드 a
      LEFT OUTER JOIN SY_HRCODE b on a.보험사코드 = b.STR_RELATION9 and b.CL_CODE ='IS01'
   where   a.비고 ='1' 
     
  -- truncate table 사원_사용인코드

   insert into 사원_사용인코드(보험사코드,사용인코드,사원코드
                               ,정산점포코드
							   ,위촉일자,해촉일자,대표코드여부,재적산출제외대상여부,비고,등록사원코드,등록일자,수정사원코드,수정일자)

   select isnull(b.cd_code,'') 보험사코드, 등록코드 as 사용인코드, 사원코드,
          '0000000000' 정산점포코드,left(replace(시작일자,'-',''),8), left(replace(종료일자,'-',''),8), 'F','F', 비고 
          ,case when 등록자='system' then 'ADMIN' else 등록자 end, 시스템일자
		  ,case when 등록자='system' then 'ADMIN' else 등록자 end, 시스템일자
     from MEGA.mega.dbo.사원사용인정보 a
	  LEFT OUTER JOIN SY_HRCODE b on a.보험사코드 = b.STR_RELATION9 and b.CL_CODE ='IS01' and YN_USE ='T'
	   where not exists(select 1 from 사원_사용인코드 where a.사원코드 = 사원코드 and a.등록코드 = 사용인코드)
	-- (401887개 행이 영향을 받음)   
	 
	 -- select * from 사원_사용인코드 where  보험사코드 ='ISR123'
	 -- PCA 사용안함으로 변경한거 한번 풀고 처리할것..
	 -- select * from 사원_사용인코드 where  보험사코드 ='ISR115'

	 -- update a set 정산점포코드 ='0000000001' from 사원_사용인코드 a


	 --- 중복제거
	    select 보험사코드, 사원코드, 사용인코드 , count(*) from 사원_사용인코드 
		 group by 보험사코드,사원코드, 사용인코드 
		 having count(*) > 1

		select * from 사원_사용인코드  where 사용인코드 ='1708242'

		
		 -- 상태까지 중복건 처리  ( 쉐어건일경우..) 
		  delete tbl -- select *  
		     from (
			SELECT 보험사코드, 사원코드, 사용인코드 , 해촉일자,
			  ROW_NUMBER() OVER (PARTITION BY  보험사코드, 사원코드, 사용인코드 
			  ORDER BY 해촉일자  ) AS ROWNUM 
				from 사원_사용인코드  
		   ) as TBL where tbl.ROWNUM > 1




	-- select * into 사원_사용인코드_0915 from 사원_사용인코드
	 -- (143323개 행이 영향을 받음)
  /*
	 select b.직상점포코드,* from 사원_사용인코드 a
	  inner join 사원마스터v b on a.사원코드 = b.사원코드
	  where b.본부 ='0000000008'

	  select * from 사원마스터v 
	  */
	   
	   -------------------------------------------------------------------------------------------------------------

	   
-- 6. 보증보험 관련 자료 이관

 -- select top 5 * from MEGA.mega.dbo.사원보증보험이력
 -- select top 5 * from 사원_FP입보관리

 select *  from MEGA.mega.dbo.사원보증보험이력

 select * from 사원_재정보증 
  select top 10 * from MEGA.mega.dbo.사원보증보험이력 a
  /*
  truncate table 사원_FP입보관리

  insert into 사원_FP입보관리(신청일자, 사원코드, 사원명, 소속지점코드, 주민번호, 전화번호, 가입방식, 신용조회동의여부, 신청가입금액,사서함번호,증권번호,적립금한도,
                              보험시작일, 보험종료일, 갱신일자,연대보증인1, 심사상태, 가입금액, 보험상태, 비고1, 등록자ID,등록일자,수정자ID,수정일자  )
  */

  truncate table 사원_재정보증

  insert into 사원_재정보증(신청일자, 사원코드, 가입방식, 심사상태, 가입금액,가입구분, 청약일, 한도금액,증권번호, 보험시작일, 보험종료일, 계약시작일, 계약종료일
                            ,보험계약상태, 갱신일자, 연대보증인1,연대보증인2,연대보증인3, 적립율, 비고, 등록사원코드, 등록일자, 수정사원코드, 수정일자)
  						    
  select  case when isnull(시작일자,'') ='' then convert(varchar(8), getdate(), 112) else a.시작일자 end as 신청일자, 
          a.사원코드, 
		  case 보증보험구분 
		   when '00001' then 'A'
		   when '00002' then 'B'
		   when '00003' then 'C'
		   when '00004' then 'D'
		   when '00005' then 'E'
		   when '00006' then 'F' 
		   else ''
         end as 가입방식, 'S05' 심사상태, 가입금액, case when isnull(갱신일자,'') = '' then 'S01' else 'S02' end 가입구분 -- 신규, 갱신만...처리
		 ,a.시작일자 , 적립금한도, a.증권번호, a.시작일자, a.종료일자, a.시작일자, a.종료일자 
		 ,'01' 계약상태, a.갱신일자, 연대보증인, '' 연대보증인2 , '' 연대보증인3, 적립율 
		 , a.비고 
		 ,case when isnull(등록자,'') = '' then 'ADMIN' else 등록자 end as 등록자ID,
		 isnull(a.시스템일자,getdate()) as 등록일자,case when isnull(a.등록자,'') = '' then 'ADMIN' else 등록자 end as 수정자ID
		 , isnull(시스템일자,getdate()) as 수정일자
   --   select *
    from MEGA.mega.dbo.사원보증보험이력 a 
	where 사원코드 <> ''
	 -- and 보증보험구분 <> '' 
/*
00001	보증보험     A
00003	질권(부동산) C
00004	질권(보험)   D
00005	질권(예금)   E 
00006	인보증       F
00007	수수료적립   G
*/
  select * from MEGA.mega.dbo.공용코드 where 대표코드 ='00290'  -- 보증보험구분	 

  -- 보험계약상태...업데이트...
       UPDATE A
		SET A.보험계약상태 =  (
					  CASE WHEN ISNULL(A.계약종료일,'')<>'' AND CONVERT(VARCHAR(8),getdate(),112) > ISNULL(A.계약종료일,'') THEN '02'
					  WHEN ISNULL(A.계약종료일,'')<>'' AND CONVERT(VARCHAR(8),getdate(),112) <= ISNULL(A.계약종료일,'') THEN '01'
					  WHEN ISNULL(A.계약종료일,'')='' THEN null
					  END
					)
		FROM 사원_재정보증 A




  ---- 상원_상세2 ,,, 생손보협회자료, 변액자료, 
  select a.*, b.CD_CODE 보험사코드,b.NM_CODE 보험사명
     into #tmp_사원상세  -- drop table #tmp_사원상세
    from mega.mega.dbo.사원_상세 a
     left outer join SY_HRCODE b on a.협회등록보험사코드 = b.STR_RELATION9 and b.CL_CODE='IS01' and b.YN_use = 'T'
   


   select *,
			case 협회등록유무 when '01' then 'Y'  -- 등록
							  when '02' then 'N' end as 협회등록유무,
			case 자격구분 when '01' then '유자격'
						  when '02' then '사용인'
						  when '03' then '총무'
						  when '04' then '지점장'
						   end as 자격구분, 
			case 경력구분 when '01' then '신인' 
						  when '02' then '경력' end 경력구분,
			case when 보험사코드 like 'ISR2%' then '손보협회' else '생보협회' end,
			case when 보험사코드 like 'ISR1%' then 협회등록일자 else '' end 생보협회등록일,
			case when 보험사코드 like 'ISR2%' then 협회등록일자 else '' end 손보협회등록일,
			보험사코드 as 협회등록보험사 
     from #tmp_사원상세  


	 -- 협회등록 관련 처리 

	 truncate table 사원_상세2

	 insert into 사원_상세2( 사원코드, 입사신청일자, 협회등록여부, 생보협회등록일자, 손보협회등록일자, 생보협회경력여부, 손보협회경력여부, 
	 생보자격구분,
	  손보자격구분,
	  생보협회보험사,
	  손보협회보험사, 등록자ID,등록일자,수정자ID,수정일자)

	 select a.사원코드, c.입사일자,
	        협회등록여부 = case 협회등록유무 when '01' then 'Y'  -- 등록
							  when '02' then 'N' end ,

	        생보협회등록일자 = case when 보험사코드 like 'ISR1%' then 협회등록일자 else '' end , 
			손보협회등록일자 = case when 보험사코드 like 'ISR2%' then 협회등록일자 else '' end, 
	        생보협회경력여부 = case when 경력구분= '01' then
			                                      case when 보험사코드 like 'ISR1%' then '01' else '' end	
								else
											       case when 보험사코드 like 'ISR1%' then '02' else '' end
								end ,
			손보협회경력여부 = case when 경력구분= '01' then
			                                      case when 보험사코드 like 'ISR2%' then '01' else '' end	
								else
											       case when 보험사코드 like 'ISR2%' then '02' else '' end
								end ,
            case when 보험사코드 like 'ISR1%' then 자격구분 else '' end 생보자격구분, 
			case when 보험사코드 like 'ISR2%' then 자격구분 else '' end 손보자격구분, 
            case when 보험사코드 like 'ISR1%' then  보험사코드 else '' end 생보협회보험사 ,
			case when 보험사코드 like 'ISR2%' then  보험사코드 else '' end 생보협회보험사,
	        a.등록사원코드, a.등록일자, a.수정사원코드,a.수정일자
	 from #tmp_사원상세 a
	 inner join 사원마스터 c on a.사원코드 = c.사원코드 
	  

	 -- 변액자격 반영.....
	 update a set  
	    변액자격 = case when b.변액유무 ='01' then 'Y' else 'N' end, 
		변액번호 = b.변액자격번호,
		변액일자 = b.변액취득일자,
		변액자격증종류 = case when b.변액자격증종류 = '' then '' else b.변액자격증종류 end  
	  from 사원마스터 a
	    inner join #tmp_사원상세 b on a.사원코드 = b.사원코드 

		 

  select top 5 * from 사원_상세2
  
  select top 5 * from 사원_상세1

 -- select   * from 사원_생손보협회등록말소이력 
 --  select top 10 * from koinsf..사원마스터v 
  
 -- truncate table 사원_생손보협회등록말소이력
 /*
 
   insert into 사원_생손보협회등록말소이력(사원코드, 협회구분, 협회등록일자,협회말소일자,협회말소구분)
  select ltrim(사원코드), 'H01' 협회구분
        --, case when isnull(생보사등록일,'') = '' then '' else 생보사등록일 end as 협회등록일자
		, case when isnull(b.위촉일자,'') ='' then replace(isnull(b.입사일자,''),'.','') else replace(isnull(b.위촉일자,''),'.','') end as 협회등록일자 
		, case when isnull(b.해촉일자,'') ='' then replace(isnull(b.퇴직일자,''),'.','') else replace(isnull(b.해촉일자,''),'.','') end as 협회말소일자
		,'C'
   from  사원마스터v  b


  insert into 사원_생손보협회등록말소이력(사원코드, 협회구분, 협회등록일자,협회말소일자,협회말소구분)
     select ltrim(사원코드), 'H02' 협회구분
        --, case when isnull(생보사등록일,'') = '' then '' else 생보사등록일 end as 협회등록일자
		, case when isnull(b.위촉일자,'') ='' then replace(isnull(b.입사일자,''),'.','') else replace(isnull(b.위촉일자,''),'.','') end as 협회등록일자 
		, case when isnull(b.해촉일자,'') ='' then replace(isnull(b.퇴직일자,''),'.','') else replace(isnull(b.해촉일자,''),'.','') end as 협회말소일자
		,'C'
   from  사원마스터v  b
   
  --  select 사원코드, 입사일자,위촉일자,퇴사일자,해촉일자,생보사,손보사,생보사등록일,생보사말소일,손보사등록일,손보사말소일
  -- from koinsf..사원마스터v 
   */

  -- select 고유번호 from mega.mega.dbo.사원마스터 

-- 5. 사원상세 1 등록  ////////////////////////////////////////////////
 
 -- select top 5 * from 사원_상세1
   
  --
  truncate table 사원_상세1
  insert into 사원_상세1(사원코드, 생보유자격여부, 손보유자격여부,특별위촉여부, 모경동여부, 사대보험가입여부, 내근여부)
  select a.사원코드,  'F' ,
           'F' ,
		 'F' 특별위촉여부, 'F' 모경동여부, 'F' 사대보험가입여부 , (case when b.내근여부 in ('Y','T') then 'T' else NULL end ) 
    from 사원마스터v a
	inner join 사원마스터$$_일일이관 b on a.사원코드 = b.사원코드 
   -- where not exists(select 'x' from 사원_상세1 where a.사원코드 = 사원코드 )					  
 
 -- 기타항목추가...
 select 사원코드,  영업게시일, 지급방법, 적립비율 
    into #tmp_상세1
 from mega.mega.dbo.사원마스터  

 update a 
    set 영업게시일 = isnull(b.영업게시일,''), 지급방법= isnull(b.지급방법,''), 적립비율= isnull(b.적립비율,0)
   from 사원_상세1 a
   inner join #tmp_상세1 b on a.사원코드 = b.사원코드 


	-- select * from 사원_상세1
-- 임시 처리....내근여부  
  select 사원코드, 내근여부
	    into #tmp_내근
 FROM MEGA.mega.dbo.사원마스터v  a 
  where 내근여부 ='T'
	  
	  update a set 내근여부 = b.내근여부 from 사원_상세1 a 
	     inner join #tmp_내근 b on a.사원코드 = b.사원코드 
	
	 


	 ---- 검증

	 select a.직상점포코드,* from 사원마스터v a
	    inner join F_ORG_TopDown('0000000000') b on a.직상점포코드 =  b.점포코드 

/*
CodeType	CodeName	   건수
E00007	    Mentor위촉월	24
EduYN		입과여부	    445
E00005		신인정착구분	692
E00008		독립FP위촉월	43
E00009		직책변경일	    304
E00006		MP위촉월	    30
SeedYN		Seed구분	    80
*/
-- drop table 사원_기타관리요소 
  -- 기타관리요소 이관....

	   
	     


-- 개인정보 동의 자료



 -- 가족정보
 /*
  delete from 사원_가족관계

  insert into 사원_가족관계
  select a.사원코드,b.CD_CODE as 관계,  가족_이름, --가족_주민번호,
         case when left(가족_주민번호,1) = '0' then '20'+left(가족_주민번호,6) else '19'+left(가족_주민번호,6) end 생년월일,
		 case when substring(가족_주민번호,8,1) in ('1','3') then  '1' else '2' end 성별,
         case when 동거여부='동거' then '1' else '2' end 동거여부, 
         b2.CD_CODE as 학력,   직업 , 'admin',getdate(),'admin',getdate()
      from tmp_가족이관 a
    left outer join SY_HRCODE b on a.관계 = b.STR_RELATION3 and b.CL_CODE ='HU24' and b.YN_USE='T'
	left outer join SY_HRCODE b2 on a.학력 = b2.STR_RELATION2 and b2.CL_CODE ='HU16' and b2.YN_USE='T'
	 

 select * from Met_Jeo..DP_ACC_UserFamily

 select * from tmp_가족이관 where 사원코드 ='000480'


 create table tmp_가족이관(
  사원코드          varchar(10) not null, 
  관계              varchar(30) null,
  나이체크          varchar(30) null,
  직업              varchar(30) null,
  학력              varchar(30) null,
  동거여부          varchar(30) null, 
  가족_이름         varchar(30) null,
  가족_주민번호     varchar(30) null
  )
  */

  -- 임시처리...-----------------------------------------------------------------

   select a.YN_USE, b.퇴직여부,b.권한명,a.*
 -- update a set yn_use = 'F'
     from SY_SYSUSER$$ a
     inner join 사원마스터v b on a.id_user = b.사원코드 
	 where b.권한명 ='FC' and b.퇴직여부 ='F' 
	  and a.YN_USE = 'T'
	   
 -- 권한 체크

    select  직책명_new, 조직권한코드, 조직권한명, 권한코드, 권한명 from 사원마스터v 
	
    select  직책, 직책명_new,   조직권한명, 권한코드,  권한명, count(*) from 사원마스터v 
	group by 직책,직책명_new,   조직권한명,  권한코드, 권한명
	order by 조직권한명

	select * from   사원마스터v where 직책 = 'FC' and 조직권한명 <> 'FC'
	 
	/*select * from   사원마스터v where  권한명 is null
	00090 , 99
	select *  
	 update a set CD_AUTHORITY = '00090'
	 from SY_SYSUSER$$ a
	 where id_user in ( select 사원코드 from   사원마스터v where  권한명 is null)

	 select * from 사원마스터v where 사원코드 ='M831759'
	 */

  -- 임시오픈 관련,,, 권한체크... 사업단 레벨만 오픈한다.

   select *
    -- update a set yn_use ='F'
    from   SY_SYSUSER a  where no_emp not in (
    select 사원코드 from 사원마스터v where 권한명 in ('본사','관리자')  --,'사업단','사업단스템')  
	    and 지점 ='0000000184' -- 메가본사
		)
   -- 관리자는 푼다..
	update a set yn_use ='T'
    from   SY_SYSUSER a where id_user ='admin'	

    select * from 사원마스터v where 권한명 in ('사업단','사업단스템') and  조직권한레벨 = '01'
	-- 51
    select * from SY_SYSUSER where CD_org_AUTHORITY = '01' and CD_AUTHORITY in ('00010','00011')
	-- 

	-- select *
	  update a set  CD_org_AUTHORITY = '01',  -- 조직권한 : 사업단.
	                CD_AUTHORITY  = (case when CD_AUTHORITY = '00010' then '00010' else '00011' end),
					YN_USE = 'T'
	  from SY_SYSUSER a
	 where id_user in  
( 
 'M000114'
,'M630578'
,'M630003'
,'M630002'
,'M620002'
,'M431253'
,'M210004'
,'M210005'
,'M212707'
,'M020004'
,'M020413'
,'M050001'
,'M640114'
,'M410001'
,'M410002'
,'M810003'
,'M811123'
,'M610388'
,'M611864'
,'M440131'
,'M420004'
,'M230527'
,'M820001'
,'M820273'
,'M830004'
)


	select 권한명, 조직권한레벨,조직권한명, 조직권한코드,권한코드,* from 사원마스터v where 사원코드 in
( 
 'M000114'
,'M630578'
,'M630003'
,'M630002'
,'M620002'
,'M431253'
,'M210004'
,'M210005'
,'M212707'
,'M020004'
,'M020413'
,'M050001'
,'M640114'
,'M410001'
,'M410002'
,'M810003'
,'M811123'
,'M610388'
,'M611864'
,'M440131'
,'M420004'
,'M230527'
,'M820001'
,'M820273'
,'M830004' 
)
