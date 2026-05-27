

  /*
  DESC : 인별 마감 순위...
  IC,Kim  2019.04.17
  */

-- P_NewContractSalesHumanRating_인별순위조회_백업_20190602 '201901','201903','1','','L','0000000001'   
CREATE proc [dbo].[P_NewContractSalesHumanRating_인별순위조회_백업_20190602]
 @시작년월    varchar(6)='',
 @종료년월    varchar(6)='',
 @순위조건    varchar(10)='',  -- 1: MC , 2: 월납, 3 : 건수
 @직책코드    varchar(10)='',
 @생손보      varchar(10)='',   -- L : 생보, N : 손보
 @점포코드    varchar(10)=''
 as
  set nocount on;
   
    

   declare @시작년월_전월 varchar(6)
          ,@종료년월_전월 varchar(6)

		 -- set @시작년월_전월 = @시작년월  -- convert(varchar(6), dateadd(month,-1,@시작년월+'01'),112)
		  --set @종료년월_전월 = @종료년월  --convert(varchar(6), dateadd(month,-1,@종료년월+'01'),112)

              -- 집계대상자만 가지고 작업
			  -- drop table #tmp_업적현황_마스터
			  create table #tmp_업적현황_마스터( 
			  사원코드        varchar(10) not null,
			  사원명          varchar(50) null,
			  직상점포코드    varchar(10) null,
			  재적대상여부    varchar(1) null,
			  가동재적여부    varchar(1) null,
			  업적대상여부    varchar(1) null
			  ) 
			  insert into #tmp_업적현황_마스터( 사원코드, 사원명, 직상점포코드,재적대상여부, 가동재적여부, 업적대상여부 ) 
			  select  사원코드, 사원명, 직상점포코드, 재적대상여부, 가동재적여부, 업적대상여부 
				from dbo.F_재적기준(@점포코드,@종료년월) a
			   where 집계대상 ='Y' 


	  select a.산출년월, ma.사원코드, 
	         sum(신계약건수) AS 건수, --convert(numeric(4,1),0) as 건수,
			 sum(case when 보험사코드 =  'ISR112' then MC  else 0 end) as MC,
			 sum(case when 보험사코드 =  'ISR112' then 성적이월NMC else 0 end) as NMC,
			 sum(case when (보험사코드 <> 'ISR112' and c.STR_RELATION2 = 'L') then MC  else 0 end) as 신인C,  -- 타생손보.
			 sum(case when (보험사코드 <> 'ISR112' and c.STR_RELATION2 = 'L')  then 성적이월NMC else 0 end) as 신인NC,
			 0 as 월납,
			 0 as 비월납,
			 0 as 일시납 
	   into #tmp_인별마감순위
	   from #tmp_업적현황_마스터 ma
	     left outer join 계약_유지율_보험사별 a(nolock) on ma.사원코드 = a.사원코드 
	     inner join sy_hrcode c(nolock) on a.보험사코드 = c.CD_CODE and c.cl_code = 'IS01'  and c.STR_RELATION2 like @생손보+'%' -- 'L' -- 생보만.  --and c.yn_use = 'T' -- 
	   where  a.산출년월 between  @시작년월  and @종료년월   --convert(varchar(6),dateadd(month,-1,@시작년월+'01'),112) and convert(varchar(6),dateadd(month,-1,@종료년월+'01'),112)
	  group by a.산출년월 ,ma.사원코드 
     

       select left(계약일자,6) 산출년월 , 모집_사원코드
	          --, sum(공유_건수) 공유건수  --※건수 : 집계된 테이블 참조(계약_유지율_보험사별)
	          , sum(case when 납입주기 = '월납'                 then 공유_월납P else 0 end) as 월납
			  , sum(case when 납입주기 not in ('월납','일시납') then 공유_월납P else 0 end) as 비월납
			  , sum(case when 납입주기 = '일시납'               then 공유_원보험료 ELSE 0 end) as 일시납 
        into #tmp_신계약납방별금액  -- drop table #tmp_신계약납방별금액
	    from 계약마스터_보유계약V a
	    --inner join sy_hrcode c(nolock) on c.CL_CODE='IS01' and c.CD_CODE = a.보험사코드  --and c.STR_RELATION2 like @생손보+'%'
		where left(계약일자,6) between   @시작년월 and @종료년월
		  and 계약상태 not in ('C04','C02','C12') --  ( 반송, 청약철회, 마감후철회 만 제외됨... ) -- ('C01','C07','C08','C05') -- 정상, 실효, 해약, 해지  포함.  ( 반송, 청약철회, 마감후철회 
		  and 보험사구분  like @생손보+'%'
		--	and 모집_사원코드 ='000678'
        group by left(계약일자,6) ,모집_사원코드 
		  
      update a 
	     set --건수 = b.공유건수 ,
		     월납 = b.월납, 
		     비월납 = b.비월납,
			 일시납 = b.일시납
	   from #tmp_인별마감순위 a
	   inner join #tmp_신계약납방별금액 b on a.산출년월 = b.산출년월 
	          and a.사원코드 = b.모집_사원코드 
	  

   if (@순위조건 = '1' )
       select LEFT(a.산출년월,4) AS 산출년도, RIGHT(a.산출년월,2) AS 산출월, hu.본부명, hu.지점명, hu.팀명, hu.직책명_new, hu.사원명, dbo.UFN_GET_위촉차월수(a.사원코드, a.산출년월+'01') as 위촉차월수,a.*
	    from #tmp_인별마감순위 a
	    inner join 사원마스터v hu on a.사원코드 = hu.사원코드 
		inner join F_ORG_TopDown(@점포코드) OG on hu.직상점포코드 = OG.점포코드
		where -- (월납+비월납+일시납) > 0
		    직책코드_new like @직책코드+'%'
			--and hu.본부 <> '0000000180'
		order by MC desc

	 if (@순위조건 = '2' )
       select LEFT(a.산출년월,4) AS 산출년도, RIGHT(a.산출년월,2) AS 산출월, hu.본부명, hu.지점명, hu.팀명, hu.직책명_new, hu.사원명, dbo.UFN_GET_위촉차월수(a.사원코드, a.산출년월+'01') as 위촉차월수,a.*
	    from #tmp_인별마감순위 a
	    inner join 사원마스터v hu on a.사원코드 = hu.사원코드 
		inner join F_ORG_TopDown(@점포코드) OG on hu.직상점포코드 = OG.점포코드
		where --(월납+비월납+일시납) > 0
		   직책코드_new like @직책코드+'%'
		   --and hu.본부 <> '0000000180'
		order by 월납 desc

	 if (@순위조건 = '3' )
       select LEFT(a.산출년월,4) AS 산출년도, RIGHT(a.산출년월,2) AS 산출월, hu.본부명, hu.지점명, hu.팀명, hu.직책명_new, hu.사원명, dbo.UFN_GET_위촉차월수(a.사원코드, a.산출년월+'01') as 위촉차월수,a.*
	    from #tmp_인별마감순위 a
	    inner join 사원마스터v hu on a.사원코드 = hu.사원코드 
		inner join F_ORG_TopDown(@점포코드) OG on hu.직상점포코드 = OG.점포코드
		where --(월납+비월납+일시납) > 0
		  직책코드_new like @직책코드+'%'
		  --and hu.본부 <> '0000000180'
		order by 건수 desc
