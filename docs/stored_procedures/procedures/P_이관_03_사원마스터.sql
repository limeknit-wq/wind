 

 --select * from 사원마스터 where 사원코드 in ('ADMIN','130002')


CREATE PROC [dbo].[P_이관_03_사원마스터]
AS
SET NOCOUNT ON;
 --///////////////  사원정보 //////////////////////////////////////////////////////
 
 --select top 15 * from 사원마스터
 --select top 5 * from koinsf..사원마스터
  
  
truncate table 사원마스터$$  -- where 사원코드 not in ('ADMIN','130002')

 insert into 사원마스터$$(
  사원코드				--,사원코드 		
,주민번호 				--,주민번호	
,사원명 				--,사원명
--,사원명_한자 		   		
,사원명_영문 			--,영문명	
,성별 					--,substring(주민번호,7,1)	 
,사진 					--,사진파일명	
--,출신회사					
,입사일자				--,입사일자	
--,입사구분				
,이메일				    --, 이메일
,주민등록지주소1		--,자택상세주소	
,주민등록지주소2		--,자택세부주소	
,주민등록지우편번호	    --,자택우편번호
,현주소1				--,자택상세주소	
,현주소2				--,자택세부주소		
,현주소우편번호         --,자택우편번호
,직상점포               --,'' 직상점포
,점포코드				--,'' 점포코드_지사	 
,직위코드		        --,'' 직위코드 			
,직책코드				--,직책코드	
,직무코드				--,'' 직무코드	
,직군코드				--,'' 직군코드	
,계좌번호				--,계좌번호	
,은행					--,은행	
,예금주					--,사원명
,퇴직여부				--,case when isnull(퇴직일자,'')='' then 'F' else 'T' end		
,퇴직일자				--,퇴직일자
,전화번호
,휴대폰 
--,계약시작일자				
--,계약종료일자				
--,외국인여부				
--,국적						
--,정산대상				
--,분급대상여부				
--,활동여부				

--,협회등록상태
--,교육이수여부				
--,생보모집정지대상			
--,손보모집정지대상			
--,회사코드				
--,채널				
--,본부
--,사업단				
--,지사
--,지점
--,팀
--,점포코드01				
--,점포코드02				
--,점포코드03				
--,점포코드04				
,최종조직변경일			
,도입자사원코드		    --,유치사원코드	
--,도입자수수료지급여부	
--,수수료대상여부			
--,고유번호					
--,논리삭제여부				
--,삭제사유					
,등록사원코드			--,isnull(등록자,수정자) 등록자	
--,등록일자					
,수정사원코드			--,수정자	
--,수정일자
,위촉일자, 해촉일자, 사원구분,재직구분,비고
,생보사,생보사자격,손보사,손보사자격
)

select 
 사원코드 		
,주민번호	
,사원명	
,영문명	
,substring(주민번호,7,1)	 
,사진파일명	
,입사일자	
, 이메일
,자택상세주소	
,자택세부주소	
,자택우편번호
,자택상세주소	
,자택세부주소		
,자택우편번호
,'' 직상점포
,'' 점포코드_지사	 
,'' 직위코드 			
,직책코드	
,'' 직무코드	
,'' 직군코드	
,계좌번호	
,은행코드	
,사원명 as 예금주
,case when isnull(퇴사일자,'')='' then 'F' else 'T' end
,퇴사일자
,집전화 as 전화번호
,핸드폰
,(select Max(시작일자) from koinsf..조직변경이력(nolock) where 사원코드 =a.사원코드 ) 최종발령일
,유치자코드
,isnull(isnull(등록자,수정자),'ADMIN') 등록자	
,ISNULL(수정자,'ADMIN') 수정자
-- select 'a' 
,replace(위촉일자,'.','') 위촉일자
,replace(해촉일자,'.','') 해촉일자
,(case when 사원구분 ='임직원' then '002' else '001' end) 사원구분
,(case 재직구분 when '위촉' then '001'
                when '해촉' then '002'
				when '퇴직' then '101'
			else '100' end) as 재직구분 
,비고 
, (select cd_code from sy_hrcode where cl_code='IS01' and str_relation9=
      ( select 보험사코드 from koinsf..보험사코드 where 보험사명 =  a.생보사 )) as 생보사코드
, case 생보사자격 when '유자격' then '001'
                  when '사용인' then '002'
			  else '' end as 생보사자격
, (select cd_code from sy_hrcode where cl_code='IS01' and str_relation9=
      ( select 보험사코드 from koinsf..보험사코드 where 보험사명 =  a.손보사 )) as 손보사코드
,case 손보사자격 when '유자격' then '001'
                 when '사용인' then '002'
			  else '' end as 손보사자격
-- select *

from koinsf..사원마스터 a
 where not Exists(select 사원코드 from 사원마스터 where 사원코드 =a.사원코드) 
  -- and 사원코드 not in ('130001')

  update a set 사원코드='ADMIN' from 사원마스터 a
  where 사원코드 ='130001'

 /*  update a set 휴대폰 = b.핸드폰,전화번호=b.집전화
    from 사원마스터$$ a
    inner join koinsf..사원마스터 b on a.사원코드 = b.사원코드 
*/
-- update a set 휴대폰 = '01051323101'
--    from 사원마스터$$ a where 사원코드='ADMIN'
/*
  select 과거조직코드,count(*) from 점포마스터 group by 과거조직코드 having count(*) > 1
  select 점포코드,count(*) from 점포마스터 group by 점포코드 having count(*) > 1
*/
  -- ////  사원점포변경이력...
 truncate table 사원점포변경이력
 insert into 사원점포변경이력(사원코드, 시작년월 ,종료년월, 변경일자, 변경구분, 변경사유,  
                              회사코드,채널,본부,사업단,지사,지점,팀,
							  등록사원코드,등록일자,수정사원코드,수정일자)

 select ltrim(사원코드) 사원코드, left(시작일자,6) 시작년월,left(종료일자,6) 종료년월
        ,변경일자,변경구분,비고 as 변경사유 
		,'0000000001' 회사,'' 채널
		,(select 점포코드 from 점포마스터 where 점포코드 <> '0000000001' and 과거조직코드 = 본부코드 and isnull(과거조직코드,'') <> '' ) as 본부		
		, '' 사업단
		,(select 점포코드 from 점포마스터 where 점포코드 <> '0000000001' and 과거조직코드 = 지사코드 and isnull(과거조직코드,'') <> '') as 지사		
		,(select 점포코드 from 점포마스터 where 점포코드 <> '0000000001' and 과거조직코드 = 지점코드 and isnull(과거조직코드,'') <> '') as 지점		
		,(select 점포코드 from 점포마스터 where 점포코드 <> '0000000001' and 과거조직코드 = 팀코드 and isnull(과거조직코드,'') <> '') as 팀 
		, (case when (isnull(등록자,'')='' or 등록자='130001') then 'ADMIN' else 등록자 end) as 등록사원코드, 시스템일자 
		, (case when (isnull(등록자,'')='' or 등록자='130001') then 'ADMIN' else 등록자 end) as 수정사원코드, 시스템일자 as 수정일자  
  from koinsf..조직변경이력  
    
  /*
    SELECT * FROM 사원점포변경이력V
	select * from 사원마스터v
	 
  
 SELECT * FROM 사원점포변경이력 WHERE 사원코드 ='150805'

 SELECT * FROM KOINSF..조직변경이력 WHERE 사원코드 ='150805'

 SELECT * FROM 사원점포변경이력 a
   left outer join 사원점포변경이력 b on a.시작년월 = b.종료년월 and a.사원코드 = b.사원코드 
  WHERE a.사원코드 ='150805' 
  */



  -- 1. 일자 => 년월로 잘름, 중복년월처리.../////////////////////////////////
  -- select * into #tmp_org from 사원점포변경이력 
    select * into #max_종료일자  -- drop table #max_종료일자
	  from 사원점포변경이력 a where 종료년월 = (select max(종료년월) from 사원점포변경이력 where 사원코드 = a.사원코드 )
    -- 1. 최종일기준, 첫번째
    update a set 종료년월 = convert(varchar(6),dateadd(m, -1,a.종료년월+'01'),112)
    -- select *
	 from 사원점포변경이력 a
    inner join #max_종료일자 b on a.사원코드 = b.사원코드 and a.종료년월 = b.시작년월

	-- 2. 두번째
	   --  select a.사원코드,a.시작년월,a.종료년월, convert(varchar(6),dateadd(m, -1,a.종료년월+'01'),112),b.종료년월
	   update a set 종료년월 = convert(varchar(6),dateadd(m, -1,a.종료년월+'01'),112)
	    from 사원점포변경이력 a
	   inner join 사원점포변경이력 b on a.사원코드 = b.사원코드 and b.시작년월 = a.종료년월 and b.일련번호 <> a.일련번호



 -- 3. 시작년월 > 종료년월 이면서 같은건 중복 ---------------------------------------------
  SELECT 사원코드, 시작년월, 종료년월 ,count(*) cnt into #tmp_4  -- drop table  #tmp_4 
    from 사원점포변경이력 a
	where 시작년월 > 종료년월 
	group by 사원코드, 시작년월, 종료년월 
	--having count(*) > 1

	select a.사원코드, a.시작년월, a.종료년월, a.일련번호 ,'T' 삭제여부
	  into #tmp_44  -- drop table #tmp_44
	 from 사원점포변경이력 a
	  inner join #tmp_4 b on a.사원코드 = b.사원코드 and a.시작년월 = b.시작년월 and a.종료년월 = b.종료년월 -- and b.일련번호 <> a.일련번호
	  -- where a.사원코드 ='61001'

	  -- select 사원코드,시작년월,종료년월,일련번호, 
	   update a set 삭제여부='F'
	   from #tmp_44 a
	   where 일련번호 = (select max(일련번호) from #tmp_44 where a.사원코드=사원코드 and a.시작년월 = 시작년월 and a.종료년월 = 종료년월)
	    
      delete a from 사원점포변경이력 a
	      inner join #tmp_44 b on a.사원코드 = b.사원코드 and a.일련번호 = b.일련번호 and b.삭제여부 ='T'

      -- 중복건 체크..  
	   select 사원코드 ,시작년월, 종료년월, count(*) cnt --into #tmp_중복3
		from 사원점포변경이력 where 시작년월 = 종료년월 
		group by 사원코드,시작년월,종료년월 having count(*) > 1
	
	 -- 시작일자 > 종료일자			 
     --  SELECT * 
      update a set 시작년월 = convert(varchar(6),dateadd(m, -1,종료년월+'01'),112)
        from 사원점포변경이력 a
	   where 시작년월 > 종료년월  



	-- 4. 한번더..... 시작년월 > 종료년월 이면서 같은건 중복 ---------------------------------------------
	 --  select a.사원코드,a.시작년월,a.종료년월, convert(varchar(6),dateadd(m, -1,a.종료년월+'01'),112),b.종료년월
	  update a set 종료년월 = convert(varchar(6),dateadd(m, -1,a.종료년월+'01'),112)
	    from 사원점포변경이력 a
	   inner join 사원점포변경이력 b on a.사원코드 = b.사원코드 and b.시작년월 = a.종료년월 and b.일련번호 <> a.일련번호

  SELECT 사원코드, 시작년월, 종료년월 ,count(*) cnt into #tmp_5  -- drop table #tmp_5
    from 사원점포변경이력 a
	--where 시작년월 > 종료년월 
	group by 사원코드, 시작년월, 종료년월 
	 having count(*) > 1

	select a.사원코드, a.시작년월, a.종료년월, a.일련번호 ,'T' 삭제여부
	   into #tmp_55  -- drop table #tmp_55
	 from 사원점포변경이력 a
	  inner join #tmp_5 b on a.사원코드 = b.사원코드 and a.시작년월 = b.시작년월 and a.종료년월 = b.종료년월
	  -- where a.사원코드 ='61001'

	  -- select 사원코드,시작년월,종료년월,일련번호, 
	   update a set 삭제여부='F'
	   from #tmp_55 a
	   where 일련번호 = (select max(일련번호) from #tmp_55 where a.사원코드=사원코드 and a.시작년월 = 시작년월 and a.종료년월 = 종료년월)
	    
      delete a
	  -- select *
	   from 사원점포변경이력 a
	      inner join #tmp_55 b on a.사원코드 = b.사원코드 and a.일련번호 = b.일련번호 and b.삭제여부 ='T'

  -- 5. -- 시작일자 > 종료일자 , 최종...--------------
     --  SELECT * 
       SELECT 사원코드, 시작년월, 종료년월 ,count(*) cnt  -- into #tmp_6  -- drop table  #tmp_6
		from 사원점포변경이력 a 
		group by 사원코드, 시작년월, 종료년월 
	    having count(*) > 1

		SELECT 사원코드, 시작년월, 종료년월 ,count(*) cnt -- into #tmp_4 
		from 사원점포변경이력 a
		where 시작년월 > 종료년월 
		group by 사원코드, 시작년월, 종료년월 

		update a set 시작년월 = convert(varchar(6),dateadd(m, -1,종료년월+'01'),112)
        from 사원점포변경이력 a
	   where 시작년월 > 종료년월 


	     SELECT 사원코드, 시작년월, 종료년월 ,count(*) cnt into #tmp_8  -- drop table #tmp_8
		from 사원점포변경이력 a
		--where 시작년월 > 종료년월 
		group by 사원코드, 시작년월, 종료년월 
		 having count(*) > 1

		select a.사원코드, a.시작년월, a.종료년월, a.일련번호 ,'T' 삭제여부
		   into #tmp_88  -- drop table #tmp_88
		 from 사원점포변경이력 a
		  inner join #tmp_8 b on a.사원코드 = b.사원코드 and a.시작년월 = b.시작년월 and a.종료년월 = b.종료년월
		  -- where a.사원코드 ='61001'

		  -- select 사원코드,시작년월,종료년월,일련번호, 
		   update a set 삭제여부='F'
		   from #tmp_88 a
		   where 일련번호 = (select max(일련번호) from #tmp_88 where a.사원코드=사원코드 and a.시작년월 = 시작년월 and a.종료년월 = 종료년월)
	    
		  delete a
		  -- select *
		   from 사원점포변경이력 a
			  inner join #tmp_88 b on a.사원코드 = b.사원코드 and a.일련번호 = b.일련번호 and b.삭제여부 ='T'

	-- 6. 시작년월, 종료년월 처리 한번더 		   
        /*   update a set 종료년월 = convert(varchar(6),dateadd(m, -1,a.종료년월+'01'),112)
		   select *
	       from 사원점포변경이력 a
	        inner join 사원점포변경이력 b on a.사원코드 = b.사원코드 and b.시작년월 = a.종료년월 and b.일련번호 <> a.일련번호
        */
		--아직안된것,   조직종료일자가 뒤에 있는 시작일자보다 큰경우 있음...


  -- 시작년월 과 과거 종료년월 비교하기...
  -- select b.사원코드, b.시작년월,b.종료년월, c.시작년월,c.종료년월,b.일련번호,c.일련번호  
   update c set c.종료년월 =  convert(varchar(6),dateadd(m, -1,b.시작년월+'01'),112) -- C_종료년월
  from 사원점포변경이력 B (NOLOCK) 
  inner join 사원점포변경이력 c on B.사원코드 = c.사원코드 
         and b.시작년월 <= c.종료년월  
		 and b.시작년월 > c.시작년월
  -- where b.사원코드 in ('131241')
  
  
     -- 최종 검증 ./////////////////
	--select * from 사원점포변경이력 where 사원코드='131257'

    select 사원코드, count(*) cnt
     from 사원점포변경이력 B (NOLOCK) 
     where ('201709' BETWEEN LEFT(B.시작년월,6) AND LEFT(B.종료년월,6))
     group by 사원코드
     having count(*) > 1

	    select 사원코드, 시작년월, 종료년월, count(*) cnt from 사원점포변경이력 
		group by 사원코드, 시작년월, 종료년월
		having count(*) > 1

		SELECT 사원코드, 시작년월, 종료년월 ,count(*) cnt -- into #tmp_4 
		from 사원점포변경이력 a
		where 시작년월 > 종료년월 
		group by 사원코드, 시작년월, 종료년월 
		--having count(*) > 1
     
	  

  /*  
	-- 중복난 종료일자, 수작업 처리...
    select * 
   -- update B set 종료년월 = '201702' 
	from 사원점포변경이력 B (NOLOCK)
	where-- ('201704' BETWEEN LEFT(B.시작년월,6) AND LEFT(B.종료년월,6))
	--and 
	사원코드 in ('150580','150982','160129')
	and 시작년월 not in ('201703')
	*/
	
    -- 입사일자 오류자.
	 -- select * from 사원마스터 where 입사일자 like '0%'
	-- update a set 
	 --select
	-- 입사일자 ='20170112',위촉일자='20170112',* from 사원마스터 a where 사원코드 ='M1701007'

    -- 위촉일자 오류자.
	-- select * from 사원마스터 where 위촉일자 like '0%'
	-- update a set   위촉일자=입사일자  from 사원마스터 a where 사원코드 ='4016052'  
	-- update a set   위촉일자=입사일자  from koinsf..사원마스터 a where 사원코드 ='4016052'
	-- update a  set  위촉일자= 입사일자  from  사원마스터 a where 사원코드 in ('4016052','M1708019')

-- ///  예외처리, 수작업....///////////////////////////////////////////
  select 사원코드, 지사, 시작년월, 종료년월, 일련번호
    into #tmp_1   -- drop table #tmp_1
   from 사원점포변경이력 where '201707' between 시작년월 and 종료년월 

   select a.*,b.시작년월 from #tmp_1 a
     inner join 점포변경이력 b on a.지사 = b.점포코드 and b.시작년월 = (select min(시작년월) from 점포변경이력 where 점포코드 = b.점포코드 )
	where b.시작년월 >'201707'
	 
	 /* 
	select * from 사원점포변경이력 where 사원코드 in ('160829','170932') 	
	-- select *
	update a set 시작년월='201705' from 사원점포변경이력 a where 사원코드 in ( '170668' ) and 시작년월 = '201704'	
	update a set 시작년월='201705' from 사원점포변경이력 a where 사원코드 in ( '171681' ) and 시작년월 = '201704'
	delete from 사원점포변경이력 where 사원코드 in ('170549') and 시작년월 ='201703' and 지사 ='0000000177'
	delete from 사원점포변경이력 where 사원코드 in ('170529') and 시작년월 ='201703' and 지사 ='0000000179'

	delete from 사원점포변경이력 where 사원코드 in ('170521') and 시작년월 ='201703' and 지사 ='0000000180'
	update a set 시작년월='201705' from 사원점포변경이력 a where 사원코드 in ( '160697' ) and 지사='0000000994' and 시작년월 = '201704'  
	delete a   from 사원점포변경이력 a where 사원코드 in ( '151084' ) and 지사 = '0000000990'  and 시작년월 = '201704'	
	update a set 종료년월='201705' from 사원점포변경이력 a where 사원코드 in ( '151084' ) and 지점='0000000658' and 종료년월 = '201703' 
			
	delete a from 사원점포변경이력 a where 사원코드 in ( '140790' ) and 지사 = '0000000993'  and 시작년월 = '201704'	
	update a set 종료년월='201705' from 사원점포변경이력 a where 사원코드 in ( '140790' ) and 지사='0000000086' and 종료년월 = '201703'  
	delete a from 사원점포변경이력 a where 사원코드 in ( '150577' ) and 지사 = '0000000991'  and 시작년월 = '201704'	
	update a set 종료년월='201705' from 사원점포변경이력 a where 사원코드 in ( '150577' ) and 지사='0000000086' and 종료년월 = '201703'  
	 */

-- 사원점포변경이력의 Max 일자를 특정일자에서 '999912' 로 변경가능하게

    select 사원코드, max(종료년월) 종료년월
	  into #tmp_종료년월
	 from 사원점포변경이력 group by 사원코드 
	  

    update b
	   set 종료년월 ='999912'
	  from #tmp_종료년월 a
	   inner join 사원점포변경이력 b on a.사원코드 = b.사원코드 and b.종료년월 = a.종료년월 
	   where a.종료년월 <> '999912' -- and a.사원코드 ='13082001'

	 
  --////////////////////////////////////////////////////


  -- 팀 = 직상점포코드
   update a set 직상점포코드 = a.팀
   from 사원점포변경이력 a where 팀 <> ''
  -- 지점 = 직상점포코드
   update a set 직상점포코드 = a.지점
   from 사원점포변경이력 a where 지점 <> '' and isnull(팀,'')=''
  -- 지사 = 직상점포코드 
   update a set 직상점포코드 = a.지사
   from 사원점포변경이력 a where 지사 <> '' and isnull(지점,'')=''
  -- 본부 = 직상점포코드
    update a set 직상점포코드 = a.본부
   from 사원점포변경이력 a where 본부 <> '' and isnull(지사,'')=''

  -- 최종조직변경일자
   update a set 최종조직변경일 = b.변경일자
   --select a.최종조직변경일 , b.변경일자 
    from 사원마스터$$ a
	inner join 사원점포변경이력 b on a.사원코드 = b.사원코드 
	where b.종료년월 = (select Max(종료년월) from 사원점포변경이력(nolock) where 사원코드 =a.사원코드 )

	--select * from 사원점포변경이력
	
  -- select * from 사원마스터v 
  update a set 사원코드='ADMIN' from 사원점포변경이력 a
   where 사원코드 ='130001'

  -- select * from 사원점포변경이력 where 사원코드 in ('130002','admin')

   -- 사번공백제거
    update a set 사원코드 = ltrim(a.사원코드) from 사원마스터 a 
	
    update a set 사원코드 = ltrim(a.사원코드) from 사원점포변경이력 a 

   -- 사원마스터의 점포코드에 직상점포코드 넣어주기.
   update a
      set 점포코드 = b.직상점포코드
     from 사원마스터 a
      left outer join 사원점포변경이력 b on a.사원코드 = b.사원코드 
	   and b.종료년월 = (select Max(종료년월) from 사원점포변경이력(nolock) where 사원코드 =a.사원코드 )

	     

  --///  SYSUSER 에 사원정보 등록.../////////////////////////////////////////////////////////
 
 -- syuser 에 없는 사용자 등록...처리...
  -- DROP TABLE #TMP_SYSUSER
   select  (CASE WHEN 사원코드 = '130001' THEN 'ADMIN' ELSE LTRIM(사원코드) END) ID_USER
          ,(CASE WHEN 사원코드 = '130001' THEN 'ADMIN' ELSE LTRIM(사원코드) END) NO_EMP
		  ,비밀번호 NO_PASSWORD,'20170601' dt_password, '90' no_passperiod
          --,직책코드,개별권한, 
		  ,(case when a.개별권한 is null or a.개별권한='' 
		        then a.직책코드 else 
				      (case a.개별권한 when '전체'     then '06' 
					                   when '본부장'   then '01'
									   when '지사장'   then '02'
									   when '지점장'   then '03'
									   when '본부총무' then '07'
									   when '지사총무' then '08'
									   when '지점총무' then '09'
                                       when 'FC'       then '05'
						end 
												  ) 
			end) AS CD_AUTHORITY, '' CD_ORG_AUTHORITY
		  , 'F' YN_ADMIN, (CASE WHEN 로그인유무='Y' THEN 'T' ELSE 'F' END) AS YN_USE, 'T' AS YN_ONE
		  , ISNULL(권한변경자,'ADMIN') AS NO_REGIST,a.시스템일자 DT_REGIST,ISNULL(권한변경자,'ADMIN') AS NO_MODIST,a.시스템일자 DT_MODIST
	 INTO #TMP_SYSUSER   
	 from koinsf..사원마스터 a
	 left outer join koinsf..직급코드 b on a.직책코드 = b.직급코드 
 
   

	TRUNCATE TABLE SY_SYSUSER$$
  
    insert into SY_SYSUSER$$(id_user,no_emp,NO_PASSWORD,dt_password,no_passperiod
	                         ,CD_AUTHORITY,CD_ORG_AUTHORITY
							 ,yn_admin,yn_use,no_regist,dt_regist,NO_MODIST,DT_MODIFY)
	 SELECT A.ID_USER,A.NO_EMP,ISNULL(A.NO_PASSWORD,A.NO_EMP) NO_PASSWORD, A.dt_password,A.no_passperiod 
	        ,C.권한코드 AS CD_AUTHORITY, C.권한분류 AS CD_ORG_AUTHORITY
	        ,A.YN_ADMIN,A.YN_USE,A.NO_REGIST,ISNULL(A.DT_REGIST,GETDATE()),A.NO_MODIST,ISNULL(A.DT_MODIST,GETDATE()) 
	   FROM #TMP_SYSUSER A
	   LEFT OUTER JOIN koinsf..직급코드 B on A.CD_AUTHORITY = B.직급코드 
	   INNER JOIN SY_권한관리 C ON C.권한코드 = B.비고
     WHERE NOT EXISTS(select 'x' from SY_SYSUSER where no_emp = A.no_emp)
	    
    UPDATE A SET CD_AUTHORITY='00008' FROM SY_SYSUSER A WHERE NO_EMP = 'ADMIN' 

 
 -- 3. 사원직책변경이력셋팅 ////////////////////////////////////////////////////////////////////////////////////////////////////
-- select 사원코드,count(*)  from #사원직책이력최종 group by 사원코드 having count(*) > 1
 
   truncate table 사원_직급변경이력
   
   insert into 사원_직급변경이력 (사원코드, 시작일자, 종료일자, 재직구분, 변경구분,직급코드, 등록사원코드, 등록일자, 수정사원코드, 수정일자 )
  select 사원코드,left(시작일자,6),left(종료일자,6),재직구분,변경구분,b.cd_code
         ,case when 등록자='system' then 'ADMIN' else 등록자 end, isnull(시스템일자,getdate())
		 ,case when 등록자='system' then 'ADMIN' else 등록자 end, isnull(시스템일자,getdate())
   from koinsf..직급변경이력 a
     left outer join SY_HRCODE b on a.직급코드 = b.STR_RELATION2 and b.cl_code = 'IS10'

   update a set 직책코드 = b.직급코드
   -- select a.직책코드, b.직급코드
	 from 사원마스터$$ a
     left outer join 사원_직급변경이력 b on a.사원코드 = b.사원코드 
	     and b.종료일자 = (select max(종료일자) from 사원_직급변경이력 where 사원코드 = b.사원코드)


  -- 20333
  -- (20533개 행이 영향을 받음)
   /*
   select 일련번호, 사원코드,시작일자,종료일자,재직구분,직급코드,권한코드,a.비고,a.등록사원코드,a.수정사원코드,a.수정일자,a.등록일자,
          isnull(b.nm_code,'') as 직급명
    from 사원_직급변경이력 a --where isnull(직급코드,'') = ''
     left outer join SY_HRCODE b on a.직급코드 = b.cd_code  and b.cl_code = 'IS10'
	 */
  PRINT '사원직책이력이력...완료 ';
  PRINT GETDATE();

 

  -- 4.사용인코드 셋팅 /////////////////////////////////////////////////////////////////////////////////////////////
  
  --  보험사코드 매칭 : DGB생명 <= 우리아비바생명(X) 
  
   -- 없는 보험사 체크
   select a.보험사명,b.NM_CODE, b.str_relation9,* from koinsf..보험사코드 a
      LEFT OUTER JOIN SY_HRCODE b on a.보험사코드 = b.STR_RELATION9 and b.CL_CODE ='IS01'
   where b.nm_code is null  
    and a.비고 ='1'


	--/// CS 사원정보를 먼저 밀어넣고 작업할것...

  -- truncate table 사원_사용인코드

   insert into 사원_사용인코드(보험사코드,사용인코드,사원코드
                               ,정산점포코드
							   ,위촉일자,해촉일자,대표코드여부,재적산출제외대상여부,비고,등록사원코드,등록일자,수정사원코드,수정일자)
   select isnull(b.cd_code,'') 보험사코드, 등록코드 as 사용인코드, 사원코드,
          '0000000001' 정산점포코드,left(replace(시작일자,'-',''),8), left(replace(종료일자,'-',''),8), 'F','F', 비고 
          ,case when 등록자='system' then 'ADMIN' else 등록자 end, 시스템일자
		  ,case when 등록자='system' then 'ADMIN' else 등록자 end, 시스템일자
     from koinsf..사원사용인정보 a
	  LEFT OUTER JOIN SY_HRCODE b on a.보험사코드 = b.STR_RELATION9 and b.CL_CODE ='IS01'
	   where not exists(select 1 from 사원_사용인코드 where a.사원코드 = 사원코드 and a.등록코드 = 사용인코드)
	 
	 
	 -- update a set 정산점포코드 ='0000000001' from 사원_사용인코드 a


	-- select * into 사원_사용인코드_0915 from 사원_사용인코드
	 -- (143323개 행이 영향을 받음)
  /*
	 select b.직상점포코드,* from 사원_사용인코드 a
	  inner join 사원마스터v b on a.사원코드 = b.사원코드
	  where b.본부 ='0000000008'

	  select * from 사원마스터v 
	  */
	   

-- /// 사원_생손보협회등록말소이력  등록

 -- select top 5 * from 사원_생손보협회등록말소이력 
 --  select top 10 * from koinsf..사원마스터v 
  
  truncate table 사원_생손보협회등록말소이력

  insert into 사원_생손보협회등록말소이력(사원코드, 협회구분, 협회등록일자,협회말소일자,협회말소구분)
  select ltrim(사원코드), 'H01' 협회구분
        --, case when isnull(생보사등록일,'') = '' then '' else 생보사등록일 end as 협회등록일자
		, case when isnull(b.위촉일자,'') ='' then replace(isnull(b.입사일자,''),'.','') else replace(isnull(b.위촉일자,''),'.','') end as 협회등록일자 
		, case when isnull(b.해촉일자,'') ='' then replace(isnull(b.퇴사일자,''),'.','') else replace(isnull(b.해촉일자,''),'.','') end as 협회말소일자
		,'C'
   from koinsf..사원마스터v  b

   
  insert into 사원_생손보협회등록말소이력(사원코드, 협회구분, 협회등록일자,협회말소일자,협회말소구분)
     select ltrim(사원코드), 'H02' 협회구분
        --, case when isnull(생보사등록일,'') = '' then '' else 생보사등록일 end as 협회등록일자
		, case when isnull(b.위촉일자,'') ='' then replace(isnull(b.입사일자,''),'.','') else replace(isnull(b.위촉일자,''),'.','') end as 협회등록일자 
		, case when isnull(b.해촉일자,'') ='' then replace(isnull(b.퇴사일자,''),'.','') else replace(isnull(b.해촉일자,''),'.','') end as 협회말소일자
		,'C'
   from koinsf..사원마스터v  b

  --  select 사원코드, 입사일자,위촉일자,퇴사일자,해촉일자,생보사,손보사,생보사등록일,생보사말소일,손보사등록일,손보사말소일
  -- from koinsf..사원마스터v 
   


-- 5. 사원상세 1 등록  ////////////////////////////////////////////////

  select top 5 * from 사원_상세1
  
  select top 10 * from koinsf..사원마스터v 

   truncate table 사원_상세1
  insert into 사원_상세1(사원코드, 생보유자격여부, 손보유자격여부,특별위촉여부, 모경동여부, 사대보험가입여부)
  select 사원코드,case when 생보사자격='유자격' then 'T' else 'F' end,
         case when 손보사자격='유자격' then 'T' else 'F' end,
		 'F' 특별위촉여부, 'F' 모경동여부, 'F' 사대보험가입여부  
    from koinsf..사원마스터v 


-- 6. 보증보험 관련 자료 이관

 -- select top 5 * from koinsf..사원보증보험이력
 -- select top 5 * from 사원_FP입보관리

  truncate table 사원_FP입보관리

  insert into 사원_FP입보관리(신청일자, 사원코드, 사원명, 소속지점코드, 주민번호, 전화번호, 가입방식, 신용조회동의여부, 신청가입금액,사서함번호,증권번호,
                              보험시작일, 보험종료일, 심사상태, 가입금액, 보험상태, 비고1, 등록자ID,등록일자,수정자ID,수정일자  )
  select convert(varchar(8), 시스템일자, 112) 신청일자, a.사원코드, isnull(b.사원명,'') as 사원명, b.지점 소속지점코드, isnull(b.주민번호,'') 주민번호,
         b.휴대폰 as 전화번호, 
		 --보증보험구분 as 가입방식,
		 case 보증보험구분 
		   when '00001' then 'A'
		   when '00003' then 'C'
		   when '00004' then 'D'
		   when '00005' then 'E'
		   when '00006' then 'F'
		   when '00007' then 'G'
         end as 가입방식,

         'T' 신용조회동의여부, 가입금액 as 신청가입금액, 사서함번호, 증권번호, 시작일자 as 보험시작일, 종료일자 as 보험종료일,
		 'S02' 심사상태,  가입금액, 'IS8701' 보험상태, a.비고,
		 case when isnull(등록자,'') = '' then 'ADMIN' else 등록자 end as 등록자ID,
		 a.시스템일자 as 등록일자,case when isnull(a.등록자,'') = '' then 'ADMIN' else 등록자 end as 수정자ID, 시스템일자 as 수정일자
    from koinsf..사원보증보험이력 a
	left outer join 사원마스터v b on a.사원코드 = b.사원코드 
	where isnull(사원명,'') not in ('')
	 
/*
00001	보증보험     A
00003	질권(부동산) C
00004	질권(보험)   D
00005	질권(예금)   E 
00006	인보증       F
00007	수수료적립   G
*/
 -- select * from koinsf..공용코드 where 대표코드 ='00290'  -- 보증보험구분	 

-- 6. 사원상세 2 등록  ///////////////////////////////////////////////////////////////////
/*
truncate table 사원_상세2
insert into 사원_상세2(
사원코드          
,입사신청일자      
,퇴사신청일자      
,생보협회등록일자  
,생보협회말소일자  
,손보협회등록일자  
,손보협회말소일자  
,변액자격번호      
,변액자격취득일자  
,기타자격          
,기타자격취득일자  
,FP이행보증가입일자
,FP이행보증만기일자
,위촉계약서접수일  
,생보교육시작일자  
,생보교육종료일자  
,손보교육시작일자  
,손보교육종료일자  
,생보교육이수여부  
,손보교육이수여부  
,등록자ID          
,등록일자          
,수정자ID          
,수정일자          
)
*/

 
