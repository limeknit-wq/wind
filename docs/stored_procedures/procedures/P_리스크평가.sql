/*
-- DESC : 리스크평가
-- IC,Kim  2019.05.21

  P_리스크평가 '201904','0000000001'
*/
CREATE proc [dbo].[P_리스크평가] 
@기준년월   varchar(6)='',
@점포코드   varchar(10)='',
@사원코드   varchar(10)=''
as

set nocount on;

 set @점포코드 = isnull(@점포코드,'')
 set @사원코드 = isnull(@사원코드,'')

-- drop table #tmp_리스크평가
create table #tmp_리스크평가(
사원코드      varchar(10) not null,
MC1           numeric(18,0) default 0,
MC2           numeric(18,0) default 0,
MC3			  numeric(18,0) default 0,
MC4			  numeric(18,0) default 0,
MC			  numeric(18,0) default 0,
분급여부      varchar(1) null,
이행보증      numeric(18,0) default 0,
적립금        numeric(18,0) default 0,
리스크평가    numeric(10,1)  default 0,
증액금액      numeric(18,0) default 0,
)

-- 1.대상자 추출 : 위촉중인 MP,CM,FP

insert into #tmp_리스크평가( 사원코드 )
select 사원코드  --, 사원구분, 재직구분, 직책코드_new as 직책코드,직책명_new as 직책명, 위촉일자, 해촉일자 , 직급명_new as 직급명 
  from 사원마스터V hu 
  inner join F_ORG_TopDown(@점포코드) OG on hu.직상점포코드 = OG.점포코드  
  where 사원구분 = '001' 
	and 재직구분 = '001' 
	and 사원코드 like @사원코드 + '%'
   

   select a.사원코드, b.산출년월, sum(b.MC) as MC 
	  into #tmp_MC   -- drop table #tmp_NMC
	  from #tmp_리스크평가 a 
	 left outer join 계약_유지율_보험사별 b on a.사원코드 = b.사원코드 
	        and b.산출년월 between convert(varchar(6),dateadd(M,-4,@기준년월+'01'),112) and convert(varchar(6),dateadd(M,-1,@기준년월+'01'),112) 
     group by a.사원코드, b.산출년월 
	  
   
    -- 직전성적 -1
	 update a
	   set MC1 = b.MC
	  from #tmp_리스크평가 a
	   inner join #tmp_MC b on a.사원코드 = b.사원코드 and b.산출년월 =  convert(varchar(6),dateadd(M,-1,@기준년월+'01'),112) 
	 -- 직전성적 -2
	 update a
	   set MC2 = b.MC
	  from #tmp_리스크평가 a
	   inner join #tmp_MC b on a.사원코드 = b.사원코드 and b.산출년월 =  convert(varchar(6),dateadd(M,-2,@기준년월+'01'),112) 
	 -- 직전성적 -3
	 update a
	   set MC3 = b.MC
	  from #tmp_리스크평가 a
	   inner join #tmp_MC b on a.사원코드 = b.사원코드 and b.산출년월 =  convert(varchar(6),dateadd(M,-3,@기준년월+'01'),112) 
	 -- 직전성적 -4
	 update a
	   set MC4 = b.MC
	  from #tmp_리스크평가 a
	   inner join #tmp_MC b on a.사원코드 = b.사원코드 and b.산출년월 =  convert(varchar(6),dateadd(M,-4,@기준년월+'01'),112) 

      update a set MC = MC1+MC2+MC3+MC4
	   from #tmp_리스크평가 a

   --  2019.07.17 노은봉 : 이행보증(보험수당),이행보증(special subsidy),app(이행보증),근저당설정,예금질권,app(special subsidy) 
  -- 2. 이행보증 : B:이행보증(보험수당), P:APP(보험수당), O:예금질권, G:근저당설정, D:이행보증(special subsidy), Q:app(special subsidy) 
   update a
     set 이행보증 = b.가입금액
    from #tmp_리스크평가 a
	inner join (
    select 사원코드, sum(가입금액 + isnull(증액금액,0)) 가입금액 
      from 사원_FP입보관리
     where 가입방식 in ('B','P','O','G','D','Q')
	   and 심사상태 ='S02'  -- 승인건
	  group by 사원코드 ) b on a.사원코드 = b.사원코드 


	 update a
	   set 분급여부 = 'Y'
	   from  #tmp_리스크평가 a
	    inner join 사원_FP입보관리 b on a.사원코드 = b.사원코드 and b.가입방식 ='R'


 -- 3. 적립금 : 수수료 적립금의 합..
 update a
     set 적립금 = b.적립금
    from #tmp_리스크평가 a
	inner join (
	   select 사원코드, sum(당월적립합계 + 당월분급적립합계) 적립금 
		 from 수수료집계_사원 
		where 지급년월 = convert(varchar(6),dateadd(M,-1,@기준년월+'01'),112)
		group by 사원코드  
	) b on a.사원코드 = b.사원코드 

 -- 4.리스크평가액 산출
 
   update a
     set 리스크평가 =  case when 이행보증+적립금 = 0 then 0
                       else  ROUND((( MC / 1000) / ((이행보증+적립금)/1000)) * 100,1,1) end 
    from #tmp_리스크평가 a

  update a  
    set 증액금액 = 
       case when 리스크평가  >= 400 then 70000000 
	        when 리스크평가 < 400 and 리스크평가 >= 300 then 50000000
			when 리스크평가 < 300 and 리스크평가 >= 250 then 40000000
			when 리스크평가 < 250 and 리스크평가 >= 200 then 30000000
			when 리스크평가 < 200 and 리스크평가 >= 150 then 20000000
			when 리스크평가 < 150 and 리스크평가 >= 125 then 10000000
			else 0 end
    from #tmp_리스크평가 a

   -- 최종결과...
	select b.사원코드, b.사원명, b.직책명_new as 직책,본부명, 지점명, 팀명, 
	       a.MC4 as 검색월4MC,
		   a.MC3 as 검색월3MC,
		   a.MC2 as 검색월2MC,
		   a.MC1 as 검색월1MC,
		   MC as MC합,
		   분급여부,
		   이행보증 as 이행보증합,
		   적립금 as 적립합,
		   convert(varchar(20),리스크평가)+'%' as 리스크평가액,
		   증액금액
	 from #tmp_리스크평가 a
	  inner join 사원마스터v b on a.사원코드 = b.사원코드 
	where 증액금액 > 0
	order by 리스크평가 desc

