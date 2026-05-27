
-- Pay_235MDRTWay_지급관리
-- drop table Pay_235MDRTWay_지급관리
/*
create table Pay_235MDRTWay_지급관리(
지급년월                 varchar(6) not null,
사원코드                 varchar(10) not null,
지급회차                 int not null default 0,
MDRT년도구분             varchar(1) not null,
구분코드                 varchar(10) null,        -- sy_hrcode : IS330
지급년월직책             varchar(10) not null,

유지율                   numeric(5,1) default 0,
기준유지율               numeric(5,1) default 0,
유지율달성여부           varchar(1) default 'N',
직전성적1                numeric(18,0) default 0,
직전성적2                numeric(18,0) default 0,
직전성적3				 numeric(18,0) default 0,
직전성적4				 numeric(18,0) default 0,
직전성적5				 numeric(18,0) default 0,
직전성적6                numeric(18,0) default 0,
성적합계                 numeric(18,0) default 0,   -- NMC
기준성적                 numeric(18,0) default 0,
성적달성여부             varchar(1) default 'N',

지급가능여부             varchar(1) default 'N',
지급액                   numeric(18,0) default 0,
지급일자                 varchar(8) null,
비고                     varchar(100) null,

마감ID                   int,
등록사원코드             varchar(10) not null,
등록일자                 datetime default getdate(),
수정사원코드             varchar(10) null,
수정일자                 datetime null,
primary key(지급년월, 사원코드)
)

insert into Pay_235MDRTWay_지급관리(지급년월, 사원코드, 지급회차, MDRT년도구분, 구분코드,지급년월직책, 등록사원코드)
select '201902',a.사원코드,1,'2',구분코드,b.직책코드_new, 'ADMIN'
 from Pay_지급수수료_예외처리_지급공제 a
   inner join 사원마스터v b on a.사원코드 = b.사원코드 
 where a.지급년월 = '201902'
 and a.구분코드 = '10002' 
 and a.지급공제항목 = '235 MDRT Way'

select * from Pay_235MDRTWay_지급관리

*/

-- P_Pay_235MDRTWay_지급관리 's','201902','0000000001',''
-- P_Pay_235MDRTWay_지급관리 'i','201903','0000000001',''
CREATE proc [dbo].[P_Pay_235MDRTWay_지급관리]
@작업구분     varchar(1) = 's',  -- s:조회, i: 집계
@지급년월     varchar(6) = '',
@점포코드     varchar(10) = '',
@사원코드     varchar(10) = '',
@기준유지율   numeric(4,1) = 80,
@기준성적     numeric(18,0) = 10000000,  -- 1천만이상
@지급일자     varchar(8) = '',
@등록사원코드 varchar(10) ='',
@지급가능여부 varchar(1) = ''
as

   set nocount on;
   declare @MSG  varchar(100)

 if @작업구분 = 'i' begin

    -- 자료삭제 : 해당월 기 지급 여부
	if exists(select 'x' from Pay_235MDRTWay_지급관리 where 지급년월 = @지급년월 and (isnull(지급일자,'') <> '' or 마감ID is not null))
	 begin
	   
	   RAISERROR(' 해당월에 이미 지급된 건이 존재합니다. [재생성 불가] ',16,-1)
	   RETURN;

	 end
    if exists(select 'x' from Pay_235MDRTWay_지급관리 where 지급년월 = convert(varchar(6),dateadd(M,-1,@지급년월+'01'),112) and 지급회차 = 12)
	 begin
	   
	   RAISERROR(' 이미 12회차 지급이 완료 되었습니다. [해당월 재생성 불가] ',16,-1)
	   RETURN;

	 end
   
   
	delete a from Pay_235MDRTWay_지급관리 a where 지급년월 = @지급년월 

   if (@지급년월 = '201902') begin       
		insert into Pay_235MDRTWay_지급관리(지급년월, 사원코드, 지급회차, MDRT년도구분, 구분코드,지급년월직책, 등록사원코드)
		select '201902',a.사원코드,1,'2',구분코드,b.직책코드_new, 'ADMIN'
		 from Pay_지급수수료_예외처리_지급공제 a
		   inner join 사원마스터v b on a.사원코드 = b.사원코드 
		 where a.지급년월 = '201902'
		 and a.구분코드 = '10002' 
		 and a.지급공제항목 = '235 MDRT Way'
	  end
   else
     begin
		insert into Pay_235MDRTWay_지급관리(지급년월, 사원코드, 지급회차, MDRT년도구분, 구분코드, 지급년월직책, 등록사원코드 )
		select @지급년월,a.사원코드, 지급회차+1,MDRT년도구분,구분코드, hu.직책코드_new , @등록사원코드 
		  from Pay_235MDRTWay_지급관리 a
		   inner join 사원마스터v hu on a.사원코드 = hu.사원코드 
		  where 지급년월 = convert(varchar(6),dateadd(M,-1,@지급년월+'01'),112) 
		  and 지급회차 < 12
      end
   --1. 직전 6개월 누게NMC : 10,000,000 이상
    
    select a.사원코드, b.산출년월, sum(b.성적이월NMC) as NMC 
	  into #tmp_NMC   -- drop table #tmp_NMC
	  from Pay_235MDRTWay_지급관리 a 
	 left outer join 계약_유지율_보험사별 b on a.사원코드 = b.사원코드 
	        and b.산출년월 between convert(varchar(6),dateadd(M,-7,a.지급년월+'01'),112) and convert(varchar(6),dateadd(M,-2,a.지급년월+'01'),112)
	 where a.지급년월 = @지급년월
	  -- and a.사원코드 ='000017'
     group by a.사원코드, b.산출년월      
	   


	 -- 직전성적 -1
	 update a
	   set 직전성적1 = b.NMC
	  from Pay_235MDRTWay_지급관리 a
	   inner join #tmp_NMC b on a.사원코드 = b.사원코드 and b.산출년월 =  convert(varchar(6),dateadd(M,-2,a.지급년월+'01'),112)
	 where a.지급년월 = @지급년월
	  -- 직전성적 -2
	 update a
	   set 직전성적2 = b.NMC
	  from Pay_235MDRTWay_지급관리 a
	   inner join #tmp_NMC b on a.사원코드 = b.사원코드 and b.산출년월 =  convert(varchar(6),dateadd(M,-3,a.지급년월+'01'),112)
	 where a.지급년월 = @지급년월
	  -- 직전성적 -3
	 update a
	   set 직전성적3 = b.NMC
	  from Pay_235MDRTWay_지급관리 a
	   inner join #tmp_NMC b on a.사원코드 = b.사원코드 and b.산출년월 =  convert(varchar(6),dateadd(M,-4,a.지급년월+'01'),112)
	 where a.지급년월 = @지급년월
	  -- 직전성적 -4
	 update a
	   set 직전성적4 = b.NMC
	  from Pay_235MDRTWay_지급관리 a
	   inner join #tmp_NMC b on a.사원코드 = b.사원코드 and b.산출년월 =  convert(varchar(6),dateadd(M,-5,a.지급년월+'01'),112)
	 where a.지급년월 = @지급년월
	  -- 직전성적 -5
	 update a
	   set 직전성적5 = b.NMC
	  from Pay_235MDRTWay_지급관리 a
	   inner join #tmp_NMC b on a.사원코드 = b.사원코드 and b.산출년월 =  convert(varchar(6),dateadd(M,-6,a.지급년월+'01'),112)
	 where a.지급년월 = @지급년월  
	  -- 직전성적 -6
	 update a
	   set 직전성적6 = b.NMC
	  from Pay_235MDRTWay_지급관리 a
	   inner join #tmp_NMC b on a.사원코드 = b.사원코드 and b.산출년월 =  convert(varchar(6),dateadd(M,-7,a.지급년월+'01'),112)
	 where a.지급년월 = @지급년월

	 update a
	   set 성적합계 = 직전성적1+직전성적2+직전성적3+직전성적4+직전성적5+직전성적6,
	       기준성적 = 10000000
	 from Pay_235MDRTWay_지급관리 a
	 where a.지급년월 = @지급년월 

   --2. 전월 산출 유지율...2~25IQA 
	  update a
	     set 유지율 = y3.유지율_225_IQA ,
		     기준유지율 = 80
	    from Pay_235MDRTWay_지급관리 a
	  inner join (
	    select 사원코드, ROUND(((SUM(유지고) / 1000) / (SUM(모집고) / 1000)) * 100, 1, 1) 유지율_225_IQA 
	    from [dbo].[계약_유지율_보험사항목별] 
	    where 산출년월 = convert(varchar(6),dateadd(M,-2,@지급년월+'01'),112)
		 and 유지율구분 in ('확정2','확정3','확정4','확정5','확정6','확정7','확정8','확정9','확정10',
		                                             '확정11','확정12','확정13','확정14','확정15','확정16','확정17','확정18','확정19','확정20',
													 '확정21','확정22','확정23','확정24','확정25')
	   group by 사원코드 )  y3 on a.사원코드 = y3.사원코드 

   -- 달성여부...
     update a
	  set 유지율달성여부 = case when 유지율 >= 기준유지율 then 'Y' else 'N' end,
	      성적달성여부   = case when 성적합계 >= 기준성적 then 'Y' else 'N' end
	   from Pay_235MDRTWay_지급관리 a
	 where a.지급년월 = @지급년월

	 update a
	   set 지급가능여부 = case when (유지율달성여부 ='Y' and 성적달성여부='Y') then 'Y' else 'N' end,
	       지급액 = case when (유지율달성여부 ='Y' and 성적달성여부='Y') then 1000000 else 0 end
		  -- 지급일자 ='20190203'
	  from Pay_235MDRTWay_지급관리 a
	 where a.지급년월 = @지급년월
	   
  end

  if @작업구분 = 'u'
     
	 update a
	   set  지급일자 = @지급일자 ,
	        수정사원코드 = @등록사원코드,
			수정일자 = getdate(),
			지급가능여부 = @지급가능여부,
			지급액 = case when @지급가능여부 ='Y' then 1000000 else 0 end
	  from Pay_235MDRTWay_지급관리 a
	 where a.지급년월 = @지급년월
	   and a.사원코드 = @사원코드 

  if @작업구분 = 's'
     
	   select hu.사원명,hu.본부명,hu.지점명,hu.팀명, hu.재직구분명 as 재직여부 , a.* from Pay_235MDRTWay_지급관리 a
	     inner join 사원마스터v hu on a.사원코드 = hu.사원코드 
		 inner join F_ORG_TopDown(@점포코드) org on hu.직상점포코드 = org.점포코드 
	   where a.지급년월 = @지급년월
	     and a.사원코드 like isnull(@사원코드,'') + '%'
		 and a.지급가능여부 like isnull(@지급가능여부,'')+'%'
	 /*
	select 지급공제액, * from Pay_지급수수료_예외처리_지급공제 a
   inner join 사원마스터v b on a.사원코드 = b.사원코드 
 where a.지급년월 = '201902'
 and a.구분코드 = '10002' 
 and a.지급공제항목 = '235 MDRT Way'
 */


