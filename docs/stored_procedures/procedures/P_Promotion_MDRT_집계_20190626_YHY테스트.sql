
  /*
  DESC : MDRT 집계,  말일자, 15일날,  Job 으로 생성해야함.
         현재월에서, M-3월을 돌린다.
  2019.04.03
  IC,Kim

  select * from  SY_JOB_이력관리
  -- drop table SY_JOB_이력관리
  create table SY_JOB_이력관리(
  프로시저명       varchar(50) null,
  처리빈도         varchar(10) null,  -- D:daily, D2:일2회, D3:일3회..., T:timely, W:weekly, w1 :주1회,W2:주2회,M:monthly, M1,M2... 
  처리내용         varchar(100) null,
  처리구분         varchar(1) null,   -- ' S:시작 , E:종료 '
  처리시간         datetime default getdate(),
  처리메시지       varchar(100) null
  )
 --  select distinct 업적년월 from Promotion_MDRT_Racing
  */
-- P_Promotion_MDRT_집계 
-- exec P_Promotion_MDRT_집계_20190626_YHY테스트 '2019'
-- select * from Promotion_MDRT_Racing

 CREATE proc [dbo].[P_Promotion_MDRT_집계_20190626_YHY테스트]
  @기준년도  varchar(4) 
 as

 declare @nowYY varchar(4),
         @nowDD varchar(2),
		 @fromYYMM varchar(6),
		 @toYYMM varchar(6),
		 @시작년월 varchar(6),
		 @종료년월 varchar(6)

		 select @toYYMM   =  convert(varchar(6), dateadd(m,-1,getdate()),112) 
         select @fromYYMM =  convert(varchar(6), dateadd(m,-3,getdate()),112)
         select @nowDD = right(convert(varchar(8),getdate(),112),2)
		 
		 select @시작년월 =  convert(varchar(4),dateadd(y,-1,@기준년도),112) + '12'
         select @종료년월 =  @기준년도 + '11'

  -- 매월 특정일에 돌릴것.
  if @nowDD not in ('01','02','03','15','16','17','22') begin  
     return;
  end;

 -- job 처리이력 생성
  exec P_SY_JOB_이력관리 'P_Promotion_MDRT_집계','M3','MDRT 월별집계생성','S','start'

  -- drop table   #tmp_Promotion_MDRT_Racing
create table #tmp_Promotion_MDRT_Racing(
업적년월               varchar(6) not null,
사원코드               varchar(10) not null,

MMC_MET                numeric(18,0) default 0,
MMC_PB                 numeric(18,0) default 0,
MMC_타생보             numeric(18,0) default 0,
MMC_TOTAL              numeric(18,0) default 0,  -- 성적이월NMC (합계)
 
FYC_MET                numeric(18,0) default 0,
FYC_타생보             numeric(18,0) default 0,
FYC_타손보             numeric(18,0) default 0,
FYC_TOTAL              numeric(18,0) default 0,  -- 초년도 수수료 기준(합계)

FYP_MET                numeric(18,0) default 0,
FYP_타생보             numeric(18,0) default 0,
FYP_타손보             numeric(18,0) default 0,
FYP_TOTAL              numeric(18,0) default 0,

--AGI                    numeric(18,0) default 0  -- 년간 총수익 기준
AGI_실지급액           numeric(18,0) default 0,  -- 년간 총수익 기준
AGI_구수당			   numeric(18,0) default 0,
AGI_수수료			   numeric(18,0) default 0,
AGI_TOTAL			   numeric(18,0) default 0
)
-- select * from #tmp_Promotion_MDRT_Racing

  -- ※성적이월NMC : 성적이월되지 않는 NMC (당월MC - 환수성적 + 부활성적 +(-) 대체성적) 
  -- 성적이월NMC는 당월 성적값.(이월 되지 않는 값)
  -- NMC평가기간(년월) : 조회년도-1.12 ~ 조회년도.11
  insert into #tmp_Promotion_MDRT_Racing(업적년월, 사원코드, MMC_MET,MMC_타생보)
  select convert(varchar(6),dateadd(m,1,산출년월+'01'),112) 산출년월, 사원코드, 
         sum(case when 보험사코드 = 'ISR112' then 본인계약제외NMC else 0 end) as MMC_MET,  -- 본인계약 제외..
         sum(case when 보험사코드 = 'ISR112' then 0 else 성적이월NMC end) as MMC_타생보
    from 계약_유지율_보험사별 a  
   inner join sy_hrcode c on a.보험사코드 = c.CD_CODE and c.cl_code = 'IS01' and c.yn_use = 'T' and c.STR_RELATION2 = 'L' -- 생보만. 
   where 산출년월 between  convert(varchar(6),dateadd(m,-1,@시작년월+'01'),112)  and convert(varchar(6),dateadd(m,-1,@종료년월+'01'),112)
   group by 산출년월, 사원코드 
  --select 산출년월, 사원코드, 
  --       sum(case when 보험사코드 = 'ISR112' then 성적이월NMC else 0 end) as MMC_MET,
  --       sum(case when 보험사코드 = 'ISR112' then 0 else 성적이월NMC end) as MMC_타생보
  --from 계약_유지율_보험사별 a  
  -- inner join sy_hrcode c on a.보험사코드 = c.CD_CODE and c.cl_code = 'IS01' and c.yn_use = 'T' and c.STR_RELATION2 = 'L' -- 생보만. 
  -- where 산출년월 between @시작년월 and @종료년월
  -- group by 산출년월, 사원코드 
  
  -- 2.PB
  -- 평가기간(년월) : 조회년도-1.12 ~ 조회년도.11
  --insert into #tmp_Promotion_MDRT_Racing(업적년월, 사원코드,MMC_PB)
  select 지급년월, 사원코드,
	        sum(지급액) PB
	  into #tmp_PB
	  from Pay_지급수수료_수수료합계 
    where convert(varchar(6),dateadd(m,-1,지급년월+'01'),112) between convert(varchar(6),dateadd(m,-1,@시작년월+'01'),112)  and convert(varchar(6),dateadd(m,-1,@종료년월+'01'),112)  -- 수수료의 지급년도는 업적년월 +1 월임.
	  and 수수료코드 ='MT00002'  -- Met PB1
	  group by 지급년월, 사원코드
	  order by 사원코드, 지급년월
--   select 지급년월--지급년월
--		  ,사원코드, sum(지급액) PB
--     from Pay_지급수수료_수수료합계 
--    where 지급년월 between  @시작년월 and @종료년월--지급년월 between  @fromYYMM and @toYYMM
--	  and 수수료코드 ='MT00002'  -- Met PB1
--	group by 지급년월, 사원코드

	 update a
      set MMC_PB = b.PB
	 from #tmp_Promotion_MDRT_Racing a
	 inner join #tmp_PB b on a.사원코드 = b.사원코드 and a.업적년월 = b.지급년월 

   -- 3. FYC  
   -- 보험사별 수수료합계(회차X)
   -- 평가기간(년월) : 조회년도.01 ~ 조회년도.12

   --FYC MET
   insert into #tmp_Promotion_MDRT_Racing(업적년월, 사원코드,FYC_MET)
   select 지급년월--지급년월
		  , 사원코드, 
          sum(case when 보험사코드 = 'ISR112' then 지급액 else 0 end) as FYC_MET
    from Pay_지급수수료_수수료합계 a
	 inner join sy_hrcode c on a.보험사코드 = c.CD_CODE and c.cl_code = 'IS01' and c.yn_use = 'T'
	where 지급년월 between  @기준년도+'01' and @기준년도+'12' 
	  and 보험사코드 = 'ISR112'	--met
	  and 수수료코드 IN ('MT00001','MT00002') --MT00001:COMMISSION, MT00002:PB1  
	group by 지급년월, 사원코드

	--FYC 타생보(손보)
   insert into #tmp_Promotion_MDRT_Racing(업적년월, 사원코드,FYC_타생보,FYC_타손보)
   select 지급년월--지급년월
		  , 사원코드, 
		  sum(case when (c.STR_RELATION2 = 'L' and 보험사코드 <> 'ISR112') then 지급액 else 0 end) as FYC_타생보,
		  sum(case when (c.STR_RELATION2 = 'N' and 보험사코드 <> 'ISR112') then 지급액 else 0 end) as FYC_타손보
    from Pay_지급수수료_수수료합계 a
	 inner join sy_hrcode c on a.보험사코드 = c.CD_CODE and c.cl_code = 'IS01' and c.yn_use = 'T'
	where 지급년월 between  @기준년도+'01' and @기준년도+'12' --@fromYYMM and @toYYMM
	  and 보험사코드 <> 'ISR112'
	  AND ISNULL(수수료코드,'') = ''
	  AND 수수료명 <> '시책'
	  AND ISNULL(작업구분,'수입일반') = '수입일반'
	group by 지급년월, 사원코드
	
	
  
   --4. FYP
   -- 평가기간(년월) : 조회년도-1.12 ~ 조회년도.11 , 상품구분 : 연금,저축이면 6%, 일시납 6%, 단체계약시 10%
   -- 실제, 입금된 보험료에 해당, (수금마스터에는 정상적으로 온것만 반영)
    insert into #tmp_Promotion_MDRT_Racing(업적년월, 사원코드,FYP_MET,FYP_타생보,FYP_타손보) 

    select 업적년월, 수금인사번, --b.보종코드 , b.계약일자, a.납입회차, b.최종납입회차,b.납입주기,a.입금보험료,
         sum(case when a.보험사코드 = 'ISR112' then
		                case when b.납입주기='일시납' then floor(입금보험료*0.06) 
						else
						    case when b.보종코드 in ('생연','생저') then floor(입금보험료*0.06)  -- 연금,저축성,vul
							     when b.보종코드 in ('생단') then floor(입금보험료*0.1) -- 단체
						    else 입금보험료 end
						end 
		      else 0 end) as FYP_MET,

         sum(case when (c.STR_RELATION2 = 'L' and a.보험사코드 <> 'ISR112') then
		                case when b.납입주기='일시납' then floor(입금보험료*0.06) 
						else
						    case when b.보종코드 in ('생연','생저') then floor(입금보험료*0.06) 
							     when b.보종코드 in ('생단') then floor(입금보험료*0.1) 
						    else 입금보험료 end
						end 						
			 else 0 end) as FYP_타생보,

		 sum(case when (c.STR_RELATION2 = 'N' and a.보험사코드 <> 'ISR112') then 
		      case when b.납입주기='일시납' then floor(입금보험료*0.06) 
						else
						    case when b.보종코드 in ('생연','생저') then floor(입금보험료*0.06) 
							     when b.보종코드 in ('생단') then floor(입금보험료*0.1) 
						    else 입금보험료 end
						end  
		     else 0 end) as FYP_타손보
	 from 계약_수금마스터 a(nolock)
	  inner join 계약마스터 b(nolock)    on a.보험사코드 = b.보험사코드 and a.증권번호 = b.증권번호  and b.모집사원코드 = b.수금사원코드 
	  inner join 계약상태이력 b2(nolock) on a.보험사코드 = b2.보험사코드 and a.증권번호 = b2.증권번호 and b2.계약상태 ='C01' and left(b2.종료일자,6) > a.업적년월 	   
	  inner join sy_hrcode c(nolock)     on a.보험사코드 = c.CD_CODE and c.cl_code = 'IS01' and c.yn_use = 'T' 
	  where a.업적년월 between   @시작년월 and @종료년월
	     and a.납입회차 < 13
		 and a.납입회차 <> 0
	    and a.수금인사번 is not null
		-- and a.수금인사번 = '000696'
	  group by 업적년월, 수금인사번 



   --5.[AGI]  : 실지급액 + 구수당 - Override 모든 수수료 (MP Override(생보),MP Override(손보),타생보M.B,MP Override,Mentoring Bonus,시책)
 
	 --실지급액
	 insert into #tmp_Promotion_MDRT_Racing(업적년월, 사원코드,AGI_실지급액)
	  SELECT
	 지급년월, 사원코드, SUM(실지급액) as 실지급액
	 FROM 수수료집계_사원
	 where 지급년월 between @기준년도+'01' and @기준년도+'12'
	   and 사원코드 is not null
	 group by 지급년월, 사원코드
	
	 --구수당
	 insert into #tmp_Promotion_MDRT_Racing(업적년월, 사원코드,AGI_구수당)
	 select
	 지급년월, 사원코드, SUM(금월수당계) as 구수당
	 from 수수료집계_사원_구수당
	 where 지급년월 between @기준년도+'01' and @기준년도+'12'
	 group by 지급년월, 사원코드
	
	 --Override 모든 수수료 (MP Override(생보)MT00010,MP Override(손보)MT00011,타생보M.BMT00014,MP OverrideMT00009,Mentoring BonusMT00005,시책)
	 insert into #tmp_Promotion_MDRT_Racing(업적년월, 사원코드,AGI_수수료)
	  SELECT
	지급년월,사원코드, SUM(지급액) as 모든수수료
	FROM Pay_지급수수료_수수료합계
	WHERE 지급년월 between @기준년도+'01' and @기준년도+'12'
	and (수수료코드 in ('MT00010','MT00011','MT00014','MT00009','MT00005') or 수수료명 = '시책')
	AND 수수료코드 NOT LIKE 'HR%' -- 인사수수료 제외.(불포함내용 제외)
	GROUP BY 지급년월,사원코드


   -- Total 값셋팅
   update a
    set MMC_TOTAL =  MMC_MET + MMC_PB + MMC_타생보,
	    FYC_TOTAL =  FYC_MET + FYC_타생보 + FYC_타손보,
		FYP_TOTAL =  FYP_MET + FYP_타생보 + FYP_타손보
   from #tmp_Promotion_MDRT_Racing a

   delete a from Promotion_MDRT_Racing a
     where 기준년도 = @기준년도--업적년월 between @시작년월 and @종료년월--

    insert into Promotion_MDRT_Racing(기준년도,업적년월,사원코드, MMC_MET, MMC_PB, MMC_타생보,MMC_TOTAL
	                                                   , FYC_MET, FYC_타생보, FYC_타손보,FYC_TOTAL
													   , FYP_MET, FYP_타생보, FYP_타손보,FYP_TOTAL
													   , AGI_실지급액, AGI_구수당, AGI_수수료, AGI_TOTAL,등록사원코드)
    select @기준년도,업적년월, 사원코드, sum(MMC_MET),SUM(MMC_PB),SUM(MMC_타생보),SUM(MMC_TOTAL),
	                           SUM(FYC_MET),SUM(FYC_타생보),SUM(FYC_타손보),SUM(FYC_TOTAL),
							   SUM(FYP_MET),SUM(FYP_타생보),SUM(FYP_타손보),SUM(FYP_TOTAL),
							   SUM(AGI_실지급액),SUM(AGI_구수당),SUM(AGI_수수료),SUM(AGI_실지급액) + SUM(AGI_구수당) - SUM(AGI_수수료), 'admin'
	 from #tmp_Promotion_MDRT_Racing
	 group by 업적년월, 사원코드 
	 
	-- 작업이력...E end  
	declare @errMSG varchar(100) = ERROR_MESSAGE(); 
	exec P_SY_JOB_이력관리 'P_Promotion_MDRT_집계','M3','MDRT 월별집계생성','E',@errMSG

     /*
	 -- ㅡ MDRT 진행현황 조회
	 select  hu.본부명, hu.지점명,  A.사원코드, hu.사원명, hu.권한명 as 직책,hu.위촉일자 ,org.순서3,
	         '' Grade, 
			 SUM(MMC_TOTAL)		MMC, 
			 SUM(FYC_TOTAL)		FYC, 
			 SUM(FYP_TOTAL)		FYP,
			 SUM(AGI)			AGI
	   from Promotion_MDRT_Racing A
	   inner join 사원마스터v hu on A.사원코드 = hu.사원코드 
	   inner join F_ORG_TopDown('0000000001') org on hu.직상점포코드 = org.점포코드 
	  where a.업적년월 between '201712' and '201811'
	   and hu.본부 not in ('0000000180')	-- 본사제외,,   
	  group by hu.본부명, hu.지점명,  A.사원코드, hu.사원명, hu.권한명,hu.위촉일자 ,org.순서3
	  having SUM(MMC_TOTAL) + SUM(FYC_TOTAL) + SUM(FYP_TOTAL) > 0
	  order by org.순서3


     -- 사원한명, 상세조회
		 select * from Promotion_MDRT_Racing
	     where 사원코드 ='000019' 
		  and 업적년월 between '201712' and '201811'
		  order by 업적년월 
*/


   /*
   -- 5. AGI
      
   -- 보험사,증권번호별,납입회차별 수수료
   select 업적년월,보험사코드, 납입회차,FP코드, 계약구분정보,수수료합계,FP금액
     from Pay_증권번호별수수료 where 업적년월 = '201810'
   -- 중번 항목별,,
   select 지급년월, 수수료코드, 사원코드, 보험사코드, 회차, 수수료명, 지급액,쉐어율 
    from Pay_지급수수료_증권번호별항목 a
    where 지급년월 between '201810' and '201812'
*/
