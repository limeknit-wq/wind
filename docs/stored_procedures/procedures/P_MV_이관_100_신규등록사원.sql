
 --select * from 사원마스터 where 사원코드 in ('ADMIN','130002')
/*
 -- 제오에서, 매일, 두시간 간격으로 자료 받아오기...

 P_MV_이관_100_신규등록사원
 
 select b.주민번호,b.* from 사원마스터$$_일일이관 a
   inner join 사원마스터 b on a.사원코드 = b.사원코드
*/

CREATE PROC [dbo].[P_MV_이관_100_신규등록사원]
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
  
 -- select *  from metlife..사원마스터$$_일일이관 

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
,위촉일자
,해촉일자    
       				
,이메일				    --, 이메일
,주민등록지주소1		--,자택상세주소	
,주민등록지주소2		--,자택세부주소	
,주민등록지우편번호	    --,자택우편번호
,현주소1				--,자택상세주소	
,현주소2				--,자택세부주소		
,현주소우편번호         --,자택우편번호

,직상점포               --,'' 직상점포
,점포코드				--,'' 점포코드_지사	 
--,직위코드		        --,'' 직위코드 			
,직책코드				--,직책코드	
,직무코드				--,'' 직무코드	
,직군코드				--,'' 직군코드	

--,계좌번호				--,계좌번호	
--,은행					--,은행	
--,예금주					--,사원명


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
)
 

SELECT -- userid   사원id 
       --usercode 사원코드
	   employeenumber 사번
	  , EncryptByKey(Key_GUID('metlife_DBFieldSymmetricKey'),  convert(varchar(30),replace(b.주민번호,'-','')))  
	  ,namebase 사원명
	  ,nameen   영문명 
	  ,sex            성별
	  ,photoImage     사진
	  , replace(joindate,'-','')  입사일자
	  , replace(aa.startDate,'-','') 위촉일자
	  , replace(aa.endDate,'-','')   해촉일자

	 -- , mailid +'@'+ MailDomain     이메일
	 , case when isnull(aa.PrivateMail,'') = '' then '' else aa.PrivateMail +'@'+aa.PrivateDomain end 이메일
	  , replace(replace(b.집주소1,'&#40;','('),'&#41;',')') 집주소1
	  , replace(replace(b.집주소2,'&#40;','('),'&#41;',')')  집주소2 
	  ,a.HomeZipCode 주민우편번호
	  , replace(replace(b.집주소1,'&#40;','('),'&#41;',')')  현주소1
	  , replace(replace(b.집주소2,'&#40;','('),'&#41;',')')  현주소2
	  ,a.HomeZipCode 현주소우편번호

	  , '' 직상점포
	  , '' 점포코드
	  ,''  직책코드
	  ,''  직무코드
	  ,''  직군코드
	  --, c.계좌번호
	  --, c.은행코드
	  --, c.예금주
 

	  , case when activeuser=1 then 'F' else 'T' end  퇴직여부
	  , replace(RetireDate,'-','') 퇴직일자
	  , replace(b.전화번호,'-','') 전화번호
	  , b.핸드폰 
	  , EncryptByKey(Key_GUID('metlife_DBFieldSymmetricKey'),  convert(varchar(30),dbo.[FN_SPLIT_VAL](b.핸드폰, '-', 0))) 
	  , EncryptByKey(Key_GUID('metlife_DBFieldSymmetricKey'),  convert(varchar(30),dbo.[FN_SPLIT_VAL](b.핸드폰, '-', 1))) 
	  , EncryptByKey(Key_GUID('metlife_DBFieldSymmetricKey'),  convert(varchar(30),dbo.[FN_SPLIT_VAL](b.핸드폰, '-', 2)))  
	  -- , dbo.[FN_SPLIT_VAL](b.핸드폰, '-', 0) AS 전화번호1
      --, dbo.[FN_SPLIT_VAL](b.핸드폰, '-', 1) AS 전화번호2
      --, dbo.[FN_SPLIT_VAL](b.핸드폰, '-', 2) AS 전화번호3

	  , '' 최종조직변경일
	  , '' 도입자코드
	  , a.UserID 사원아이디
	  , replace(replace(replace([Description],'&#41;',')'),'&gt;','>') ,'&#40;','(')  비고    
	  
	   
	  , a.writeuserid
	  , a.writedate
	  , isnull(convert(varchar,a.ModifyUserID),'admin')
	  , isnull(a.ModifyDate,getdate()) 
	  , ''
	  ,''
	  ,'' 활동여부
 -- select joindate, convert(varchar(20),a.WriteDate,112),a.WriteDate , getdate() 
 FROM MET_JEO..DP_ACC_User a --where usercode ='001691'
     left outer join MET_JEO..DP_ACC_UserBasic aa on a.userid = aa.UserID
     left outer join Met_JEO..VW_ACC_User b on a.userid = b.사원id 
     --left outer join Met_JEO..DP_사원계좌정보 c on a.userid = c.사원id 
  where not exists(select 'x' from metlife..사원마스터 where a.UserCode = 사원코드 )
    and convert(varchar(8),a.WriteDate,112) >='20190605' and a.WriteDate < dateadd(hh,-2 , getdate())  -- 현재시간보다, 2시간이전것...
   


  --//// 등록된 조직이, 제오와 신시스템과 맞는지 체크..//////////////////////////  
  -- drop table #tmp_직상점포_CHK
  select 
	  직상점포 = right('0000000000'+(convert(varchar(10), b.deptid)),10), c.nameBase as 점포명, c.pathid, c.PathNameBase
			 into #tmp_직상점포_CHK
            from  사원마스터$$_일일이관 b2  
           inner join Met_JEO..DP_ACC_UserDept b on b2.사원아이디 = b.userid 
		   inner join Met_JEO..DP_ACC_Dept c on b.DeptID = c.DeptID
   
			 /*
   select * from #tmp_직상점포_CHK

             select a.점포명, b.점포명,a.직상점포, b.직상점포, *
               from #tmp_직상점포_CHK a
	             inner join ( select 점포코드, 점포명, case when  isnull(제오점포코드,'') ='' then  점포코드
				                                       else '0000000'+ 제오점포코드 end   as 직상점포 from 점포마스터v ) b 
					  on a.직상점포 = b.직상점포  
	         where a.점포명 <> b.점포명

			 select  '0000000'+과거점포코드 , * from 점포마스터  where  점포코드 ='0000000846'
			  
			 select 과거점포코드 , * from 점포마스터  where  점포코드 ='0000000837'

			 -- select 제오점포코드,과거점포코드 , *
			  -- update a set  제오점포코드 ='0000000843'
			   from 점포마스터 a  where  점포코드 ='0000000834'

			   select 과거점포코드 , *
			  -- update a set 과거점포코드 =849
			   from 점포마스터 a  where  점포코드 ='0000000844'

   */
  /*
 select * from #tmp_직상점포_CHK a
	                    inner join 점포마스터v b on a.직상점포 = case when isnull(b.제오점포코드,'') ='' then b.점포코드 else b.제오점포코드 end -- b.점포코드 -- case when b.과거점포코드 ='' then b.점포코드 else '0000000'+b.과거점포코드 end 
	         where a.점포명 <> b.점포명
*/



  if exists(select 'x'  -- a.점포명, b.점포명,* 
               from #tmp_직상점포_CHK a
	             inner join ( select 점포코드, 점포명, case when  isnull(제오점포코드,'') ='' then  점포코드 else 제오점포코드 end   as 직상점포 from 점포마스터v ) b 
					  on a.직상점포 = b.직상점포  
	         where a.점포명 <> b.점포명
			 )
  begin
					RAISERROR(' 조직정보가 맞지 않습니다. !!',16,-1);             
					RETURN 

  end
  /*
   declare @점포명안맞는건수 int  = 0,
           @점포명맞는건수 int = 0

  if exists( select 'x' from #tmp_직상점포_CHK a
	                    inner join 점포마스터v b on a.직상점포 = case when isnull(b.제오점포코드,'') ='' then b.점포코드 else b.제오점포코드 end -- b.점포코드 -- case when b.과거점포코드 ='' then b.점포코드 else '0000000'+b.과거점포코드 end 
	         where a.점포명 <> b.점포명) 
	 begin
	       -- 오류발생.. 
		    
		 --1. 안맞는건수
			select @점포명안맞는건수 =  count(*)  from #tmp_직상점포_CHK a
							inner join 점포마스터v b on a.직상점포 = b.점포코드  
				 where a.점포명 <> b.점포명
			  
		 -- 2.맞는건수
		 select  @점포명맞는건수 =  count(*) -- a.직상점포 --, b.과거점포코드 
				  from #tmp_직상점포_CHK a
							inner join 점포마스터v b on a.직상점포 = b.제오점포코드 --  case when b.과거점포코드 ='' then b.점포코드 else '0000000'+b.과거점포코드 end 
				-- where a.점포명 <> b.점포명 )
			 

         if (@점포명안맞는건수 <> @점포명맞는건수) begin

					RAISERROR(' 조직정보가 맞지 않습니다. !!',16,-1);             
					RETURN 
		 end
       --  select * from 점포마스터v where 
	   --      점포코드 in ('0000000809','0000000557','0000000478','0000000806','0000000550','0000000754')
     end
	 */
  --////////////////////////////////////////////////////////////////////////////////

  -- 839, 848 
  /*
   -- 맞춰주기
  select 제오점포코드, * from 점포마스터 where 점포코드 in ('0000000850','0000000848')

   
   update a set 제오점포코드='0000000839'
     from 점포마스터 a
    where 점포코드 = '0000000848' 

	update a set 제오점포코드='0000000848'
     from 점포마스터 a
    where 점포코드 = '0000000850' 


	
       select a.*, b.본부명,b.지점명,b.팀명, b.팀 from #tmp_직상점포_CHK a
							inner join 점포마스터v b on a.직상점포 = b.제오점포코드 
				 where a.점포명 <> b.점포명



   select 제오점포코드,* from 점포마스터 where 제오점포코드 <> ''

    select b.제오점포코드,* from #tmp_직상점포_CHK a
	                    inner join 점포마스터v b on a.직상점포 = case when isnull(b.제오점포코드,'') ='' then b.점포코드 else b.제오점포코드 end 
						-- b.점포코드 -- case when b.과거점포코드 ='' then b.점포코드 else '0000000'+b.과거점포코드 end 
	         where --b.제오점포코드 = '0000000848' and
			  a.직상점포 ='0000000839'
			 
			  a.점포명 <> b.점포명
 */











   -- select 등록일자,* from 사원마스터 where convert(varchar(8),등록일자,112) >='20190615'
   /* 

	  select * from 사원마스터$$_일일이관 a
	  inner join 사원마스터 b on a.사원코드 = b.사원코드 
	   
	 select b.* from 사원마스터$$_일일이관 a
	  inner join  Met_JEO..VW_ACC_User b on a.사원아이디 = b.사원id 
	  
	 */ 
  -------------------------------------------------------------------------------


 insert into  사원마스터$$(
  사원코드				--,사원코드 		
--,주민번호$$ 				--,주민번호	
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

,직상점포               --,'' 직상점포
,점포코드				--,'' 점포코드_지사	 
--,직위코드		        --,'' 직위코드 			
,직책코드				--,직책코드	
,직무코드				--,'' 직무코드	
,직군코드				--,'' 직군코드	

,계좌번호				--,계좌번호	
,은행					--,은행	
,예금주					--,사원명


,퇴직여부				--,case when isnull(퇴직일자,'')='' then 'F' else 'T' end		
,퇴직일자				--,퇴직일자
,전화번호
/*,휴대폰   
, 휴대폰1$$
, 휴대폰2$$
, 휴대폰3$$  
*/,최종조직변경일			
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
)

select 
 사원코드				--,사원코드 		
--, '' 주민번호$$ 				--,주민번호	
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

,직상점포               --,'' 직상점포
,점포코드				--,'' 점포코드_지사	 
--,직위코드		        --,'' 직위코드 			
,직책코드				--,직책코드	
,직무코드				--,'' 직무코드	
,직군코드				--,'' 직군코드	

,'' 계좌번호				--,계좌번호	
,'' 은행					--,은행	
,'' 예금주					--,사원명


,'F' 퇴직여부				--,case when isnull(퇴직일자,'')='' then 'F' else 'T' end		
,퇴직일자				--,퇴직일자
,전화번호
/*, '' 휴대폰   
, '' 휴대폰1$$
, '' 휴대폰2$$
, '' 휴대폰3$$  
*/,최종조직변경일			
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
,활동여부  -- select *
from 사원마스터$$_일일이관 a
 where not exists( select 'x' from 사원마스터 where 사원코드 = a.사원코드 )


   ---//// 암호화 처리. ----------------------------------------------------------------------------------------------

   update a 
     set  --	 select
	 	 휴대폰1$$			  = EncryptByKey(Key_GUID('metlife_DBFieldSymmetricKey'), dbo.[FN_SPLIT_VAL](핸드폰, '-', 0)) 
				,휴대폰2$$            = EncryptByKey(Key_GUID('metlife_DBFieldSymmetricKey'), right(dbo.[FN_SPLIT_VAL](핸드폰, '-', 1),4)) 
				,휴대폰3$$            = EncryptByKey(Key_GUID('metlife_DBFieldSymmetricKey'),  right(dbo.[FN_SPLIT_VAL](핸드폰, '-', 2),4))  
    from 사원마스터$$ a
     inner join  Met_JEO..VW_ACC_User b on a.사원아이디 = b.사원id -- = a.사원아이디
     inner join 사원마스터$$_일일이관 c on a.사원코드 = c.사원코드 

	update a set  -- select
	  주민번호$$			  = EncryptByKey(Key_GUID('metlife_DBFieldSymmetricKey'), convert(varchar(30),replace(b.주민번호,'-','')))   
      from 사원마스터$$ a
      inner join  Met_JEO..VW_ACC_User b on a.사원코드 = b.사원코드 
	  inner join 사원마스터$$_일일이관 c on a.사원코드 = c.사원코드 
	   
	   
      update a set -- select
             주민등록지주소1 = replace(replace(b.집주소1,'&#40;','('),'&#41;',')')  
	       , 주민등록지주소2 = replace(replace(b.집주소2,'&#40;','('),'&#41;',')')   
		   ,  현주소1 = replace(replace(b.집주소1,'&#40;','('),'&#41;',')')  
	       , 현주소2 = replace(replace(b.집주소2,'&#40;','('),'&#41;',')')   
		--	,EncryptByKey(Key_GUID('metlife_DBFieldSymmetricKey'), b.계좌번호) 
	from 사원마스터$$ a
      inner join  Met_JEO..VW_ACC_User b on a.사원코드 = b.사원코드 
	 inner join 사원마스터$$_일일이관 c on a.사원코드 = c.사원코드 
	  
/*
	  select * from tmp_사원암호화_일일이관 where 사원코드 ='002279'

	  SELECT
		 일련번호
        ,사원코드
		,계좌구분
		,시작일자
		,종료일자
		,은행코드
		,계좌번호
		,예금주
		,비고
		,등록사원코드
FROM
		사원_계좌정보
WHERE
		사원코드 = '002279'
order by 시작일자 desc
*/
------------------------------------------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------------------------	
  
	-- truncate table 사원_계좌정보$$
	update BB set	 --  select b.사원코드, 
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

      -- select * from 사원_계좌정보 

    insert into 사원_계좌정보$$ (사원코드, 계좌구분, 시작일자, 종료일자, 은행코드, 계좌번호$$, 예금주,   등록사원코드, 수정사원코드)

     select b.사원코드,'01',isnull(isnull(b.입사일자,b.위촉일자),'20010101'), '99991231',  c.CD_CODE as 은행코드,
	         EncryptByKey(Key_GUID('metlife_DBFieldSymmetricKey'), convert(nvarchar(30), a.계좌번호))  , a.예금주, 'admin','admin'
     from Met_JEO..VW_ACC_User a
	   inner join 사원마스터 b on a.사원코드 = b.사원코드 
	   inner join 사원마스터$$_일일이관 c2 on a.사원코드 = c2.사원코드 
	   inner join sy_hrcode c on a.은행코드 = c.STR_RELATION2 and c.CL_CODE = 'SY24' 
	   where c.CD_CODE is not null
	    and isnull(a.은행코드,'') <> '' 
	    and not exists(select 'x' from 사원_계좌정보$$ where 사원코드 = a.사원코드 )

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
 
   update a 
       set  -- select
	    사원구분  = case when b.Staff='1' then '002' else '001' end  ,
           재직구분  = isnull(c.STR_RELATION3,'003') ,
		   재직상세  = isnull(c.cd_code , '108'),
		   위촉일자 =  replace(b.StartDate,'-',''),  
		   해촉일자  = replace(b.enddate,'-',''), 
		   재위촉일자 = replace(b.ReJoinDate,'-',''),
		   도입자사원코드   = d.사원코드  , 
		    등록사원코드     = isnull(gg.사원코드,'admin'),
		    수정사원코드     = isnull(hh.사원코드,'admin')
     from 사원마스터$$ a
	  inner join 사원마스터$$_일일이관 b2 on a.사원코드 = b2.사원코드 
     inner join Met_JEO..DP_ACC_UserBasic b on a.사원아이디 = b.UserID
	 left outer join sy_hrcode c on c.cl_code ='hu212' and c.STR_RELATION5 = b.Condition
	 left outer join 사원마스터$$ d on b.ReferUserID = d.사원아이디 
	 left outer join 사원마스터 gg on a.등록사원코드 = convert(varchar(10),gg.사원아이디) 
	 left outer join 사원마스터 hh on a.수정사원코드 = convert(varchar(10),hh.사원아이디) 
	-- where c.STR_RELATION4 is null
 
   ---------------------------------------------------------------------------------------------
  
  -- 직상점포 셋팅 
  -- drop table #tmp_직상점포
  select a.사원코드,
	  직상점포 = right('0000000000'+(convert(varchar(10), b.deptid)),10), c.nameBase as 점포명, c.pathid, c.PathNameBase
			 into #tmp_직상점포
            from 사원마스터$$ a 
			 inner join 사원마스터$$_일일이관 b2 on a.사원코드 = b2.사원코드 
           inner join Met_JEO..DP_ACC_UserDept b on a.사원아이디 = b.userid 
		   inner join Met_JEO..DP_ACC_Dept c on b.DeptID = c.DeptID

    --select * from  #tmp_직상점포

    -- drop table #tmp_사원점포코드
	 select 사원코드, case when isnull(b.제오점포코드,'') =''  then b.점포코드 else b.제오점포코드 end 점포코드
	  into #tmp_사원점포코드
	  from #tmp_직상점포 a
	      inner join 점포마스터v b on a.직상점포 = b.점포코드 --isnull(b.제오점포코드, b.점포코드)
		   

  -- select * from #tmp_사원점포코드
    
  if exists(select 'x'  -- a.점포명, b.점포명,* 
               from #tmp_직상점포 a
	             inner join ( select 점포코드, 점포명, case when  isnull(제오점포코드,'') ='' then  점포코드 else 제오점포코드 end   as 직상점포 from 점포마스터v ) b 
					  on a.직상점포 = b.직상점포  
	         where a.점포명 <> b.점포명
			 )
  begin
					RAISERROR(' 조직정보가 맞지 않습니다22. !!',16,-1);             
					RETURN 

  end
   

  else begin
   --select b.*,
     update a set  -- select a.사원코드, 
	  직상점포 =  b3.점포코드 ,
	              직위코드 = b.codedutyid,
	             직책코드 = b.codetitleid 
			--	  into #tmp_직상점포
            from 사원마스터$$ a 
			 inner join 사원마스터$$_일일이관 b2 on a.사원코드 = b2.사원코드 
             inner join Met_JEO..DP_ACC_UserDept b on a.사원아이디 = b.userid 
			 inner join #tmp_사원점포코드 b3 on b3.사원코드 = a.사원코드 
			 --inner join 점포마스터v b4 on a.직상점포 = isnull(b4.제오점포코드, b4.점포코드)
			 --inner join 점포마스터 c on c.점포코드 = right('0000000000'+(convert(varchar(10), b.deptid)),10)
			 
			 --on case when isnull(c.제오점포코드,'') ='' then c.점포코드 else c.제오점포코드 end = '0000000837' -- right('0000000000'+(convert(varchar(10), b.deptid)),10)
 
        --  select * from  사원마스터$$_일일이관
		 -- select * from #tmp_직상점포_CHK
  end
     



	  
  --1.2  ... 점포변경이력 --------------------------------------------------------------------------------------------------------------
  
   --select * from #tmp_현시점점포변경이력 where 사원코드 = '000363' --'000157' --'000200'
   --select * from 사원점포변경이력 where 사원코드 ='000165'
   --select * from #tmp where 사원코드 ='000363'
  	  
    --select a.사원코드, a.직상점포 from 사원마스터$$ a
	--    inner join 사원마스터$$_일일이관 b on a.사원코드 = b.사원코드  
	 
 --  jeo 사원 조직정보 (현시점)
 select  userid       사원아이디  , c.점포코드
        , a.DeptID,  b.ParentDeptID      상위코드 
		, b.NameBase, pathnamebase , b.pathid
		,codetitleid  직급코드
		,codedutyid   직책코드 

	 into #tmp_조직정보  -- drop table #tmp_조직정보
    from Met_JEO..DP_ACC_UserDept a
	  inner join Met_JEO..DP_ACC_Dept b on a.DeptID = b.DeptID
	  inner join 사원마스터$$_일일이관 g on a.UserID = g.사원아이디 
	  inner join #tmp_사원점포코드 c on g.사원코드 = c.사원코드 
   -- where userid in (select 사원아이디 from 사원마스터$$_일일이관 )
	/*
	select * from #tmp_조직정보
	 


	 */
	 
	 update c set -- select 
			 직책코드 = c2.CD_CODE   --, c2.NM_CODE 직급명
	        ,직위코드 = case a.직책코드 when '94'  then '00001' 
		                when '96'  then '00005'
						when '98'  then '00008'
						when '112' then '00009'
						when '35'  then '00021'
						when '110' then '00022'
						when '88'  then '00030'
						when '89'  then '00024'
						when '33'  then '00023'
						when '85'  then '00025'
						when '86'  then '00032'
						when '87'  then '00027'
		else 
		   '00025'
		end     
	  from   #tmp_조직정보 a
	  --inner join 점포마스터v b on a.점포코드 = case when b.과거점포코드 ='' then b.점포코드 else b.과거점포코드 end
	  inner join 사원마스터 c on a.사원아이디 = c.사원아이디 	  
      left outer join sy_hrcode c2 on a.직급코드 = c2.str_relation2 and cl_code = 'IS10' and cd_code <> '*'  


    insert into 사원점포변경이력(사원코드, 시작년월, 종료년월, 변경일자,변경구분, 변경사유,
                                회사코드, 채널, 본부,사업단, 지사,지점,팀,직상점포코드,직급코드,직책코드,직책위임월,
								등록사원코드,수정사원코드,등록일자,수정일자)
								 
	select c.사원코드, convert(varchar(6), c.등록일자, 112) 시작년월, '999912' 종료년월, convert(varchar(8), c.등록일자, 112) as 변경일자,'','신규등록',
	      '0000000001' 회사코드, '' 채널, b2.본부, '' 사업단, '' 지사, b2.지점, b2.팀
		   
		   -- ,case when b.과거점포코드 ='' then b.점포코드 else b.과거점포코드 end as 직상점포코드   
		   ,a.점포코드 as 직상점포코드
			,c2.CD_CODE 직급코드 --, c2.NM_CODE 직급명
	        ,case a.직책코드 when '94'  then '00001' 
		                when '96'  then '00005'
						when '98'  then '00008'
						when '112' then '00009'
						when '35'  then '00021'
						when '110' then '00022'
						when '88'  then '00030'
						when '89'  then '00024'
						when '33'  then '00023'
						when '85'  then '00025'
						when '86'  then '00032'
						when '87'  then '00027'
		else 
		   '00025'
		end 직책코드  
		,convert(varchar(6), c.등록일자, 112) 직책위임월, 'admin','admin',getdate(),getdate()
	  from   #tmp_조직정보 a 
	  inner join 점포마스터v b2 on a.점포코드 = b2.점포코드
	  inner join 사원마스터 c on a.사원아이디 = c.사원아이디 	  
      left outer join sy_hrcode c2 on a.직급코드 = c2.str_relation2 and cl_code = 'IS10' and cd_code <> '*'  
	   
	    

----------------------------------------------------------------------------------
  

/*
-- 3.   도입자정보
	  select  *  from Met_JEO..DP_ACC_UserRecruit  where UserID = 5812   -- 도입자,지점분할,본부분할
	  --  Person : 도입자, BM : 지점분할, HM : 본부분할
      select  RecruitType, count(*)  from Met_JEO..DP_ACC_UserRecruit
	  where Empno <> ''
	  group by RecruitType
	 -- BM	    186
     -- Person	1330

	 select * from 사원마스터 where 사원코드 ='000431'
	 
	 select 멘토사원코드,* from 사원점포변경이력 where 사원코드 ='000431'
 
     -- 지점분할 넣어주기
	   update c
	     set 분할모지점MP코드 = a.EmpNo,
		     지점분할적용년월 = left(replace(a.StartDate,'-',''),6)
	    from Met_JEO..DP_ACC_UserRecruit a
	   inner join 사원마스터 b on a.userid = b.사원아이디 
	   left outer join 사원_상세1 c on b.사원코드 = c.사원코드 
	   where a.RecruitType = 'BM' 
	     and a.EmpNo <> ''

      select * from 사원_상세1 where 분할모지점MP코드 <> ''
	*/	  
    
--//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
 
	--     재직상세 	   
  --   select * from sy_hrcode where cl_code='IS10'



/*
1	임원	94
5	팀장	96
8	팀원	98
9	RM	112
21	MP	35
22	AMP	110
30	CM	88
24	OM	89
23	Mentor	33
25	Mentee	85
32	독립	86
27	일반	87
*/
     
	   
   

  /*	 
   select CodeID, CodeName, * from Met_JEO..FP_COM_SYScode a
      left outer join sy_hrcode b on a.CodeID = b.STR_RELATION2 and b.cl_code = 'SY24'
    where a.ParentCodeID = 'Bank'
 */
   
 -- 5. 신인(1), 경력(2) 구분   
    -- select career , * from Met_JEO..DP_ACC_UserBasic where userId = (select 사원아이디 from 사원마스터 where 사원코드 ='000959') 
	/* 
	update a
	   set  -- select 
	    입사구분 = b.career 
	  from 사원마스터$$ a
	   inner join  Met_JEO..DP_ACC_UserBasic b on a.사원아이디 = b.userId 
*/

  --///  SYSUSER 에 사원정보 등록.../////////////////////////////////////////////////////////
 
	-- 맨처음 한번만..
	--insert into SY_권한관리
	--select * from koinsnet..SY_권한관리
	 
	
	/*
	 select no_emp, cd_authority from SY_SYSUSER$$ a
	  inner join 사원마스터$$_일일이관 c on a.no_emp = c.사원코드 
	  left outer join sy_hrcode b on c.직책코드 = b.CD_CODE and cl_code='IS10'
	 */ 
  /*
	select * from SY_SYSUSER$$  where NO_PASSWORD is null  -- ID_USER ='002336' 
	select * from SY_SYSUSER$$  where ID_USER ='002336'  and NO_PASSWORD =  HASHBYTES('SHA2_512','Met!1449617')  

	select 'x' from SY_SYSUSER 
						where ID_USER = @ID_USER 
						  and NO_PASSWORD =  HASHBYTES('SHA2_512',@NO_PASSWORD)   
  
	update a
	  set  -- select 
	         NO_PASSWORD = HASHBYTES('SHA2_512',convert(varchar,'Met!'+right(b.주민번호,7) )) 
	       , IMSI_PWD    = 'Met!'+right(b.주민번호,7) 
		   , DT_PASSWORD = case when isnull(b.위촉일자,'') = '' then convert(varchar(8),getdate(),112) else  b.위촉일자 end 
		   , NO_PASSPERIOD = 180
	  from SY_SYSUSER$$ a
	    inner join 사원마스터v b on b.사원코드 = a.ID_USER
	   where  NO_PASSWORD is null  -- a.ID_USER ='002336'
 */

 -- syuser 에 없는 사용자 등록...처리... --------------------------------------------------------------------
  -- DROP TABLE #TMP_SYSUSER
   select  a.사원코드  ID_USER
          ,a.사원코드   NO_EMP
		  ,'Met!'+right(a.주민번호,7)  NO_PASSWORD, convert(varchar(8),getdate(),112) dt_password, '180' no_passperiod  -- 기본 6개월
          ,a.직위코드 as CD_AUTHORITY --,a.개별권한  
		   ,b.STR_RELATION4 as CD_ORG_AUTHORITY

		  , 'F' YN_ADMIN --(CASE WHEN a.퇴직여부='F' THEN 'T' ELSE 'F' END) 
		  , 'F' AS YN_USE, 'T' AS YN_ONE
		  , 'admin' NO_REGIST, getdate() as  DT_REGIST, 'ADMIN'  AS NO_MODIST,getdate() as DT_MODIST
		  ,'Met!'+right(a.주민번호,7)  imsi_pwd
	   INTO #TMP_SYSUSER      --          drop table #TMP_SYSUSER
	 from 사원마스터v a 
	 inner join 사원마스터$$_일일이관 c on c.사원코드  = a.사원코드 
	 left outer join sy_hrcode b on a.직책코드 = b.CD_CODE and cl_code='IS10'
	-- where 사원코드 in ('001762','001810','000546')
	  
	  -- admin 과 신규후보자 테스트건 제외하고 다시넣기... 
	  -- delete from SY_SYSUSER$$ where (no_emp not in ('admin') )
	  -- select * from SY_SYSUSER$$
	  /*
	   delete a from SY_SYSUSER$$ a
	      inner join #TMP_SYSUSER b on a.ID_USER = b.ID_USER
		  */
	   insert into SY_SYSUSER$$(id_user,no_emp,NO_PASSWORD,dt_password,no_passperiod
	                         ,CD_AUTHORITY,CD_ORG_AUTHORITY
							 ,yn_admin,yn_use,yn_one
							 ,imsi_pwd 
							 ,no_regist,dt_regist,NO_MODIST,DT_MODIFY)

	   select ID_USER,NO_EMP,HASHBYTES('SHA2_512',convert(varchar,NO_PASSWORD)),dt_password,no_passperiod
	           ,CD_AUTHORITY,CD_ORG_AUTHORITY, YN_ADMIN,YN_USE,YN_ONE
			   ,NO_PASSWORD
			   ,NO_REGIST,DT_REGIST,NO_MODIST,DT_MODIST 
	   from #TMP_SYSUSER a
	    where not exists(select 'x' from SY_SYSUSER$$ where a.ID_USER = ID_USER )					  
 

	   -- 중복체크 
	 /*   select no_emp, count(*) from sy_sysuser$$
		group by no_emp
		having count(*) > 1
	   */ 

		
  -- ###  기존 [ 위촉대기자 ] => 후보자에 넣어주기...----------------------------------------------------------------------------------------------------------------------------------
   

   -- delete from 사원_입사신청서 where 일련번호 > 17
    
	-- select a.입사자_주민번호앞, b.주민번호,* from 사원_입사신청서 a
	--   inner join 사원마스터 b on a.입사자_사원코드  = b.사원코드 

	-- truncate table 사원_입사신청서

  -- select *  from 사원_입사신청서 where 입사자_사원코드 like '002%'

   -- 위촉대기자...
   insert into 사원_입사신청서(신청일자, 입사구분, 신청자사원코드, 입사자_직상점포코드,입사자_성명,입사자_사원코드,
                                 입사자_주민번호앞,입사자_주민번호뒤,입사자_경력여부,입사자_직급, 입사자_직책,
								 입사자_우편번호,입사자_주소,입사자_주소상세, 입사자_휴대폰1,입사자_휴대폰2,입사자_휴대폰3,
								 입사자_이메일,   입사자_국적, 입사자_외국인여부,입사자_장애인여부,입사자_결혼여부,
								 소개자_사원코드,  승인상태, 위촉예정일, 
								 등록사원코드,등록일자, 수정사원코드, 수정일자)

   select convert(varchar(8),a.등록일자,112) 신청일자, '0' 입사구분,  
          a.등록사원코드, a.직상점포코드,a.사원명,a.사원코드, isnull(left(a.주민번호,6),''), isnull(right(a.주민번호,7),''), a.입사구분 as 입사자_경력여부, a.직급코드_new,직책코드_new,
		  a.현주소우편번호,a.현주소1,a.현주소2,a.휴대폰1,a.휴대폰2,a.휴대폰3,
		  a.이메일, a.국적, a.외국인여부, a.장애인여부,결혼여부,a.도입자사원코드,'01' 승인상태, a.위촉일자,a.등록사원코드,a.등록일자,a.수정사원코드,a.수정일자
    from 사원마스터v_상세 a
	  inner join 사원마스터$$_일일이관 b on a.사원코드 = b.사원코드 
	 where  not exists(select 'x' from 사원_입사신청서 where 입사자_사원코드 = a.사원코드 )
	 /* 
	 --  update a set
	 --  select c.주민번호,
	    update a set
	      입사자_주민번호앞 = left(c.주민번호,6),
		  입사자_주민번호뒤 = right(c.주민번호,7), 
		  입사자_우편번호 =  c.현주소우편번호,
		  입사자_주소 = c.현주소1,
		  입사자_주소상세 = c.현주소2
	  from 사원_입사신청서 a
	   inner join 사원마스터$$_일일이관 b on a.입사자_사원코드 = b.사원코드 
	   inner join 사원마스터v c on a.입사자_사원코드 = c.사원코드 
	   where 입사자_주민번호뒤 =''
	   */

	--  select 재직구분, * from  사원마스터 where 사원코드 ='002323'

	-- where 사원구분='001' and 재직구분 = '003' and 재직상세 in ('108','109') -- 후보자, 보류 
	-- and 사원코드 not like '002%' -- 
	 

	 ---------------------------------------------------------------------------------------------------------------------------------
/*
       select *  -- delete
	     from sy_sysuser$$ a
		  inner join 사원마스터 b on a.NO_EMP = b.사원코드
		  where no_emp like '002%' and no_bfpassword is null  
	  select *  -- delete
	     from sy_sysuser$$ where no_emp = 'admin' and no_bfpassword is null  

*/
	-- select * from SY_권한관리
	 
	    
 --==================================================================================================================

  

 -- select top 5 * from 사원_생손보협회등록말소이력 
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


-- 5. 사원상세 1 등록  ////////////////////////////////////////////////
 
 -- select top 5 * from 사원_상세1
   
  -- truncate table 사원_상세1
  insert into 사원_상세1(사원코드, 생보유자격여부, 손보유자격여부,특별위촉여부, 모경동여부, 사대보험가입여부)
  select a.사원코드,  'F' ,
           'F' ,
		 'F' 특별위촉여부, 'F' 모경동여부, 'F' 사대보험가입여부  
    from 사원마스터v a
	inner join 사원마스터$$_일일이관 b on a.사원코드 = b.사원코드 
   where not exists(select 'x' from 사원_상세1 where a.사원코드 = 사원코드 )					  
 
	--select * from 사원_상세1
	 
	  
	  /*
CodeType	            CodeName	            cnt
StopQualifications	    자격정지	            69
LastYearIncome	        전년도소득	            79
FPSupportAmount	        FP정착지원지급액	    23
MentorAAAmount	        MentorAA지급액	        44
SeedYN	Seed구분	                            1
SpecialSubsidyAmount	SpecialSubsidy지급액	244
SSPlusPromotion	        SS Plus Promotion	    172
*/ 
 
  -- 632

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