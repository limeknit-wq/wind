/* 코인스RMS   ////////////////////////////////////////////////////////////////////////////////////////////////
   
    Made by IC,Kim

    기초코드 : 보험사별 지급율, 
               익월예상수수료추출 기준율
	       수수료급등구분 : 정상 / 요주의
	       증액보증여부   : 보증가입 / 증액대상
	       RISK등급  : 4등급 / 안전등급
	       매월영업말일자 지정 => 말일자 주문체크를 위해


    신계약 - 개인별 신계약sum -> 환산P -> 각보험사별 익월지급율 표
    

     => 신계약의 환산P * 보험사별 보종별지급율 = 익월 예상수수료 추출 * 65%  (사용자 설정하기 나름)
     => 최종익월예상수수료  
     => A : 직전 6개월 지급수수료 합산(산출포함) 
     => B : 보증금액합계액 : (보증보험 + 예금질권) * 1 + (인보증) * 0.5 + 질권(부동산+보험+예금) * 1
     
        B = B * 1.5 : 선지급한도
       
      Result :  A B 를 비교하여, A > B 한도초과금액 의 일정 %를 적립한다. 
                보증금액합이 2000 이상이면 30% 적립, 그 미만은 40%적립을함  => 적립금액을 보여주면됨.
 
  	월초P : 보험료
		종신보험점율율 => 생종 (보종)

 	P_RMS_리스크관리 '201711','S','admin','0000000002'
	P_RMS_리스크관리 '201808','B','admin','0000000001'
 */--////////////////////////////////////////////////////////////////////////////////////////////////////////////

 CREATE proc [dbo].[P_RMS_리스크관리]
   @기준년월      varchar(6)  = '',
   @구분          varchar(1)  = '',   -- 'B' 생성, 'S' 조회
   @작업사원코드  varchar(10) = '',

   @점포코드      varchar(10) = '',
   @사원코드      varchar(10) = '',
   @RISK등급      varchar(10) = '',
   @당월실적구분  varchar(1) = 'T'
 as
    set nocount on;

 if @구분 = 'M'	 -- 기준년월 기준, 6개월 년월 가져오기  ---------------------------------------------------
 begin
    
	   select convert(varchar(6),dateadd(m,-5,@기준년월+'01'),112)+' 월' yymm5,
	          convert(varchar(6),dateadd(m,-4,@기준년월+'01'),112)+' 월' yymm4,
			  convert(varchar(6),dateadd(m,-3,@기준년월+'01'),112)+' 월' yymm3,
			  convert(varchar(6),dateadd(m,-2,@기준년월+'01'),112)+' 월' yymm2,
			  convert(varchar(6),dateadd(m,-1,@기준년월+'01'),112)+' 월' yymm1

 end
 if @구분 = 'S' -------------------------------------------------------------------------------------------
 begin
      
	 set @사원코드 = isnull(@사원코드,'')
	 set @RISK등급 = isnull(@RISK등급,'')
     
     if @당월실적구분 = 'T'
		  select a.*  
		   from RMS_리스크관리V a  
			inner join F_ORG_TopDown(@점포코드) c on a.직상점포코드 = c.점포코드 
		  where a.기준년월 = @기준년월
			and a.당월신계약_월초P > 0
			and a.사원코드 like @사원코드+'%' 
			and a.RISK등급 like @RISK등급+'%'
		  order by c.순서3 , a.직책

     else
	    select a.* 
		   from RMS_리스크관리V a  
			inner join F_ORG_TopDown(@점포코드) c on a.직상점포코드 = c.점포코드 
		  where a.기준년월 = @기준년월 
		    and a.사원코드 like @사원코드+'%' 
			and a.RISK등급 like @RISK등급+'%'
		  order by c.순서3 , a.직책
 
 end

 if @구분 = 'B' begin  -- 리스크생성, batch 작업 ////////////////////////////////////////////////////////////////////////////////////////////////////

    delete  RMS_리스크관리 where 기준년월 = @기준년월 

   -- 0. 재직중인 사원가져오기   ----------------------------------------------------------------------------------------------------  
	 insert into RMS_리스크관리(기준년월, 사원코드, 사원명, 직책, 본부, 지사, 지점 , 입사일자, 입사차월)
	 select @기준년월, a.사원코드, a.사원명,  a.직책,    a.본부명,   a.지사명,  a.지점명, a.입사일자,
	         datediff(m,a.입사일자, case when isdate(a.퇴직일자) = 0 then convert(varchar(10),getdate(),112)  else  
		                            (case when a.퇴직일자 > convert(varchar(8),getdate(),112) then convert(varchar(8),getdate(),112) else a.퇴직일자 end) 
				              end)+1 입사차월   -- 차월수 계산.
      from 사원마스터v a(nolock)
	  --inner join F_ORG_TopDown('0000000001') b on a.직상점포코드 = b.점포코드 
	  where a.퇴직여부 = 'F'
	    and a.사원코드 not in ('admin','130001','130002')
	  -- (5192개 행이 영향을 받음)


   -- 1. 당월신계약 가져오기  ------------------------------------------------------------------------------------------------------
  -- select * from 계약_장기신계약업로드 where 계약일자 like '201711%' and 모집인사원코드 ='140968'

    select  a.모집인사원코드 as 사원코드,a.보험사코드, a.증권번호, a.원보험료 월초P, 
	        --isnull(a.환산보험료,0) 환산보험료 ,
			case when isnull(a.환산보험료,0) = 0 then c.총환산P else a.환산보험료 end as 환산보험료,  -- 신계약에 환산보험료 없으면, 보유계약에서 가져올것. 2018.08.17
			a.보종코드, a.계약일자, b.지급율
	  into #tmp_장기신계약  
	  from 계약_장기신계약업로드 a(nolock)
	  inner join RMS_보험사보종별지급율 b on a.보험사코드 = b.보험사코드 and a.보종코드 = b.보종코드  
	  left outer join 계약마스터 c(nolock) on a.보험사코드 = c.보험사코드 and a.증권번호 = c.증권번호 
	 where a.계약일자 like @기준년월+'%' 
	  and  a.접수상태 = '접수'
	  and  isnull(a.계약상태,'') in ('C01','')

	    -- 임시 인텍스 생성
     CREATE NONCLUSTERED INDEX [tmp_idx_20171210] ON #tmp_장기신계약 ( 보종코드 )

     -- 1-1.당월신계약 월초P,건수----------------------------------------------------------------------------------------
     select 사원코드, sum(월초P) 월초P, count(*) 건수 
	   into #tmp_당월신계약
	   from #tmp_장기신계약 	  
	 group by 사원코드 
	 
	  update a set 당월신계약_월초P = b.월초P, 당월신계약_건수 = b.건수 
	    from RMS_리스크관리 a
	    inner join #tmp_당월신계약 b on a.사원코드 = b.사원코드 
		where a.기준년월 = @기준년월

	 -- 1-2.종신보험점유율,  월초P,건수----------------------------------------------------------------------------------
     select 사원코드, sum(월초P) 월초P, count(*) 건수 
	   into #tmp_당월종신계약
	   from #tmp_장기신계약 
	 where 보종코드 in ('생종','생변종')
	 group by 사원코드 

	    update a set 종신보험점유율_월초P = b.월초P, 종신보험점유율_건수 = b.건수 
	     from RMS_리스크관리 a
	    inner join #tmp_당월종신계약 b on a.사원코드 = b.사원코드 
		where a.기준년월 = @기준년월

		 update a
		    set 종신보험점유율_월초율 = convert(numeric(4,1),(종신보험점유율_월초P / 당월신계약_월초P) * 100) , 
		        종신보험점유율_건수율 = convert(numeric(4,1),(종신보험점유율_건수 / 당월신계약_건수) * 100)  
		   from RMS_리스크관리 a
          where 기준년월 = @기준년월
		    and 종신보험점유율_건수 > 0
			and 당월신계약_월초P > 0
		
	 -- 1-3. 말일자계약,  월초P,건수 , 종신월초P , 종신_건수 ----------------------------------------------------------	 
	 create table #tmp_말일자계약(
	   사원코드     varchar(10) null,
	   월초P        numeric(18,0) default 0,
	   건수         int default 0,
	   종신_월초P   numeric(18,0) default 0,
	   종신_건수    int default 0
	 )
	 declare @기준년월_말일자     varchar(8),
	         @기준년월_영업말일자 varchar(8)
	 SELECT @기준년월_말일자 = convert(varchar(8),DATEADD(mm,DATEDIFF(mm,-1,@기준년월+'01'),-1),112) 
	 /*
	  if exists(select 'x' from sy_hrcode where cl_code ='CRM001' and CD_CODE = @기준년월) begin
		 -- 공통코드에 해당월 말일자가 등록되어 있으면,,,,,
		 insert into #tmp_말일자계약
		 select 사원코드, sum(월초P) 월초P, count(*) 건수, 
				sum(case when 보종코드 in ('생종','생변종') then 월초P else 0 end) 종신_월초P , 
				sum(case when 보종코드 in ('생종','생변종') then 1 else 0 end) 종신_건수  
		   from #tmp_장기신계약 a
		   inner join sy_hrcode b on b.cl_code ='CRM001' and b.CD_CODE = @기준년월
		 where a.계약일자 = b.NM_CODE
		 group by 사원코드 
	  end
	  else begin  -- 공통코드에 해당월 말일자 등록이 되어 있지 않으면, 자동으로 구해야함.
	  */ 
		if DATEPART (WEEKDAY, @기준년월_말일자)     = 1  -- 일요일
		   select @기준년월_영업말일자 =  convert(varchar(8),DATEADD(d,-2,@기준년월_말일자),112) 
		if DATEPART (WEEKDAY, @기준년월_말일자)     = 7  -- 토요일 
		   select  @기준년월_영업말일자 =  convert(varchar(8),DATEADD(d,-1,@기준년월_말일자),112) 
        if DATEPART (WEEKDAY, @기준년월_말일자) not in (1,7) -- 평일..
		   select @기준년월_영업말일자 = @기준년월_말일자

	       insert into #tmp_말일자계약
		   select 사원코드, sum(월초P) 월초P, count(*) 건수, 
					sum(case when 보종코드 in ('생종','생변종') then 월초P else 0 end) 종신_월초P , 
					sum(case when 보종코드 in ('생종','생변종') then 1 else 0 end) 종신_건수   
			   from #tmp_장기신계약 a
			   --inner join sy_hrcode b on b.cl_code ='CRM001' and b.CD_CODE = @기준년월
			 where a.계약일자 = @기준년월_영업말일자
			 group by 사원코드 

	 -- end

	  update a set 말일자계약_월초P = b.월초P, 말일자계약_건수 = b.건수 ,
	               말일자종신_월초P = b.종신_월초P, 
				   말일자종신_건수  = b.종신_건수
	     from RMS_리스크관리 a
	          inner join #tmp_말일자계약 b on a.사원코드 = b.사원코드 
		where a.기준년월 = @기준년월
 
         update a
		    set 말일자계약_월초율 = case when (말일자계약_월초P > 0 and 당월신계약_월초P > 0 ) then convert(numeric(6,1),(말일자계약_월초P / 당월신계약_월초P) * 100) else 0 end , 
		        말일자계약_건수율 = case when (말일자계약_건수  > 0 and 당월신계약_건수  > 0 ) then convert(numeric(6,1),(말일자계약_건수  / 당월신계약_건수) * 100)  else 0 end
		   from RMS_리스크관리 a
          where 기준년월 = @기준년월 
		    and 말일자계약_건수 > 0
			--and 말일자계약_월초P > 0 
			--and 당월신계약_월초P > 0
	     
	--  select * from 사원_인사유의자관리 
	-- 2. 보증금액합계액 : (보증보험 + 예금질권) * 1 + (인보증) * 0.5 + 질권(부동산+보험+예금) * 1   ---------------------------------------------
	 
	   select a.사원코드,  
			  floor((가입금액 + 증액금액 -감액금액) * convert(numeric(5,2),b.STR_RELATION2)) 보증금액,
			  floor(((가입금액 + 증액금액 -감액금액) * convert(numeric(5,2),b.STR_RELATION2)) * convert(numeric(5,1), case when f.사원코드 is null then c.STR_RELATION1 else d.STR_RELATION1 end )) 선지급한도
		 into #tmp_보증보험
		 from 사원_FP입보관리 a		   
	       left outer join sy_hrcode b on a.가입방식 = b.CD_CODE and b.CL_CODE = 'IS85'  -- 가중치가져오기
		   left outer join sy_hrcode c on c.CL_CODE = 'CRM006' and c.CD_CODE='01'  -- 선지급한도
		   left outer join sy_hrcode d on d.CL_CODE = 'CRM006' and d.CD_CODE='02' -- 선지급한도-인사유의자
		   left outer join 사원_인사유의자관리 f on a.사원코드 = f.사원코드 and 사전통보 not in ('99')
		where --convert(varchar(6),dateadd(m,1,@기준년월+'01'),112)  --- 보증관련은 업적년월 + 1개월 을 기준으로 조회, 2018.07.19 수정.
		      --      between left(보험시작일,6) and left(보험종료일,6)
		      --and 
		  a.보험상태 in ('IS8701')  -- 정상건만.. , 2018.11.19
		   

		select 사원코드 , sum(보증금액) 보증금액, sum(선지급한도) 선지급한도
		  into #tmp_보증보험결과
		  from #tmp_보증보험
		group by 사원코드 
		
		update a set 보증금액 = b.보증금액,
		             선지급한도 = b.선지급한도 
		  from RMS_리스크관리 a
		       inner join #tmp_보증보험결과 b on a.사원코드 = b.사원코드 
         where a.기준년월 = @기준년월
		 
        -- 메이저(0000000128), 에프에이지(0000000195) 지사 는 보증대비 한도 1배 적용.
		update a 
		   set 선지급한도 = 보증금액 		   
		  --  select 선지급한도 , 보증금액, b.지사 
		  from RMS_리스크관리 a
		  inner join 사원마스터v b on a.사원코드 = b.사원코드 
		 where a.기준년월 = @기준년월
		   and b.지사 in ('0000000128','0000000195')
		
     -------------------------------------------------------------------------------------------------------
 
	-- 3.기지급수수료  ------------------------------------------------------------------------------------------------------------------------------------
	-- 조회년월 포함 전월, 6개월 수수료
	--select convert(varchar(6),dateadd(m,-5,'20171101'),112)

	select 업적년월, 사원코드, case when 실지급액 < 0 then 0 else 실지급액 end as 실지급액 , -- 임시로, (-)금액발생시 0 으로 셋팅, 2018.07.18 ,정명선대리요청
	       DATEDIFF(month, 업적년월+'01',@기준년월+'01')  as 월차구분 -- convert(int,@기준년월) - convert(int,업적년월) as 월차구분 
	 into #tmp_기지급수수료
	 from  수수료집계_사원 
	where 업적년월 between convert(varchar(6),dateadd(m,-5,@기준년월+'01'),112) and @기준년월
	 
	
	   update a set 기지급수수료_5 = b.실지급액
	     from RMS_리스크관리 a
	          inner join #tmp_기지급수수료 b on a.사원코드 = b.사원코드 and b.월차구분 = 5
        where a.기준년월 = @기준년월

       update a set 기지급수수료_4 = b.실지급액
	     from RMS_리스크관리 a
	          inner join #tmp_기지급수수료 b on a.사원코드 = b.사원코드 and b.월차구분 = 4
		where a.기준년월 = @기준년월

	   update a set 기지급수수료_3 = b.실지급액
	     from RMS_리스크관리 a
	          inner join #tmp_기지급수수료 b on a.사원코드 = b.사원코드 and b.월차구분 = 3
		where a.기준년월 = @기준년월

	   update a set 기지급수수료_2 = b.실지급액
	     from RMS_리스크관리 a
	    inner join #tmp_기지급수수료 b on a.사원코드 = b.사원코드 and b.월차구분 = 2
		where a.기준년월 = @기준년월

	   update a set 기지급수수료_1 = b.실지급액
	     from RMS_리스크관리 a
	    inner join #tmp_기지급수수료 b on a.사원코드 = b.사원코드 and b.월차구분 = 1
		where a.기준년월 = @기준년월
		 
   -- 직전 3개월평균
	    update a set 직전3개월평균 = floor((기지급수수료_3+기지급수수료_2+기지급수수료_1) / 3)
	     from RMS_리스크관리 a
	    where 기준년월 = @기준년월 and (기지급수수료_3+기지급수수료_2+기지급수수료_1) > 0
	 

	 -- 3-1. 직전3개월 유지분, 평균수수료 	 ---------------------------------------------------------------------------------------------------
	/* select 업적년월, 사원코드, sum(지급액) 수수료
	  from 수수료상세_사원 
	 where 업적년월 ='201710' 
	   and 수수료구분  in ('FC')
	   and 상품종류 = '장기'
	   and 수수료명 = '유지수수료'
	   group by 업적년월, 사원코드 
	  */   

	select 업적년월, 사원코드,지급액 , DATEDIFF(month, 업적년월+'01',@기준년월+'01')  as 월차구분 
	 into #tmp_유지수수료_상세
	 from  수수료상세_사원 (nolock)
	where 업적년월 between convert(varchar(6),dateadd(m,-3,@기준년월+'01'),112) and @기준년월
	  and 수수료구분  in ('FC')
	  and 상품종류 = '장기'
	  and 수수료명 = '유지수수료'
	 -- group by 업적년월, 사원코드 

	 select 업적년월, 월차구분, 사원코드, sum(지급액) 유지수수료
	   into #tmp_유지수수료
	  from #tmp_유지수수료_상세
	  group by 업적년월, 월차구분, 사원코드 
	   
		update a set 유지수수료_3 = b.유지수수료
	      from RMS_리스크관리 a
	           inner join #tmp_유지수수료 b on a.사원코드 = b.사원코드 and b.월차구분 = 3
         where a.기준년월 = @기준년월

		 update a set 유지수수료_2 = b.유지수수료
	       from RMS_리스크관리 a
	            inner join #tmp_유지수수료 b on a.사원코드 = b.사원코드 and b.월차구분 = 2
          where a.기준년월 = @기준년월

		 update a set 유지수수료_1 = b.유지수수료
	       from RMS_리스크관리 a
	            inner join #tmp_유지수수료 b on a.사원코드 = b.사원코드 and b.월차구분 = 1
          where a.기준년월 = @기준년월

	  -- 직전 3개월평균
        update a set 유지수수료_직전3개월평균 = floor((유지수수료_3+유지수수료_2+유지수수료_1) / 3)
	      from RMS_리스크관리 a
	     where 기준년월 = @기준년월 and (유지수수료_3+유지수수료_2+유지수수료_1) > 0 
	 
 
   --  보종별 지급율
   -- select * from RMS_보험사보종별지급율

   -- 4. 익월예상수수료 구하기 =  신계약의 환산P * 보험사별 보종별지급율 = 익월 예상수수료 추출 * 65%  (사용자 설정하기 나름)  --------------------------------------------------
    
     declare @수수료추출기준율 numeric(10,5)
          ,@공통_기준율 numeric(10,5)
		  ,@지사장_기준율 numeric(10,5)
		  ,@1인지점장_기준율 numeric(10,5)

   select @공통_기준율 =  convert(numeric,nm_code) / 100 from SY_HRCODE where CL_CODE ='CRM002' and cd_code ='ALL' --and yn_use = 'T'
   select @지사장_기준율 =  convert(numeric,nm_code) / 100 from SY_HRCODE where CL_CODE ='CRM002' and cd_code ='jisa' --and yn_use = 'T'
   select @1인지점장_기준율 =  convert(numeric,nm_code) / 100 from SY_HRCODE where CL_CODE ='CRM002' and cd_code ='jijum' --and yn_use = 'T'

    select  a.사원코드,
	        sum(floor((case when a.보험사코드 ='ISR122' then 월초P else 환산보험료 end) * (지급율 / 100)) * 
			  case b.직책 when '지사장'    then @지사장_기준율
			              when '1인지점장' then @1인지점장_기준율
						  else @공통_기준율 
			  end 
			-- @수수료추출기준율
			)  as 예상수수료
	  into #tmp_예상수수료
	  from #tmp_장기신계약 a 
	  left outer join 사원마스터v b on a.사원코드 = b.사원코드
	 -- left outer join SY_HRCODE c   on CL_CODE ='CRM002' and cd_code not in ('*') and yn_use = 'T'
	 group by  a.사원코드 

	 /*
	 select a.사원코드, b.사원명, b.직책, b.본부,b.본부명, b.지사,b.지사명, b.지점, b.지점명, b.입사일자,
	         datediff(m,b.입사일자, case when b.퇴직일자 is null or b.퇴직일자 ='' then convert(varchar(10),getdate(),112)  else  
		                            (case when b.퇴직일자 > convert(varchar(8),getdate(),112) then convert(varchar(8),getdate(),112) else b.퇴직일자 end) 
				              end)+1 차월수   -- 차월수 계산.
	   from #tmp_예상수수료 a
	   inner join 사원마스터v b on a.사원코드 = b.사원코드 
    */
	 
        update a set 당월예상수수료 = b.예상수수료
		  from RMS_리스크관리 a
		  inner join #tmp_예상수수료 b on a.사원코드 = b.사원코드 
		 where a.기준년월 = @기준년월  
		
		
    -- 수수료상승율 
	  update a set 수수료상승율 = convert(numeric(10,0),(당월예상수수료 / 직전3개월평균)*100)
	    from RMS_리스크관리 a 
	   where 기준년월 = @기준년월 
	     and 당월예상수수료 > 0 and 직전3개월평균 > 0
	
	-- 수수료급등 구분.,  01:정상, 02: 요주의
	/*  당월예상수수료 >= 5000000 and 수수료상승 >= 200  :  요주의
	    or 직전3개월수수료 = 0 and 당월예상수수료 >= 3000000  : 요주의
	   
	  */  
	  update a set 수수료급등 = case when (당월예상수수료 >= 5000000 and 수수료상승율 >= 200) or (직전3개월평균 = 0 and 당월예상수수료 >= 3000000 )
	                                 then '02' else '01' end
	   from RMS_리스크관리 a
	   where a.기준년월 = @기준년월

     -- 누계 선지급
	  update a set 누계선지급 = (기지급수수료_5+기지급수수료_4+기지급수수료_3+기지급수수료_2+기지급수수료_1+당월예상수수료) 
	    from RMS_리스크관리 a
	   where a.기준년월 = @기준년월

     -- 한도초과액
	   update a set 한도초과액 = 누계선지급 - 선지급한도 
	     from RMS_리스크관리 a
	    where a.기준년월 = @기준년월

	 -- 누계적립금 
	    select a.사원코드, max(적립일자) 적립일자, count(*) 건수
		into	#적립최종리스트
		from	Pay_수수료적립v as a (nolock)  
		where	적립일자 <= @기준년월+'31' 
		group by a.사원코드

		select	a.사원코드,   a.당월잔액
		into #tmp_누계적립금
		from	Pay_수수료적립v as a (nolock) 
				inner join #적립최종리스트 c on a.사원코드 = c.사원코드
		where	a.적립일자 = c.적립일자
	 		
        update a set 누계적립금 = b.당월잔액
		  from RMS_리스크관리 a
		       inner join #tmp_누계적립금 b on a.사원코드 = b.사원코드  
         where a.기준년월 = @기준년월

	-- 증액 / 보증여부 :  01:보증가입, 02:증액대상	
	-- 한도초과액 > 0 and 보증금액 > 0  : 증액대상
	-- 한도초과액 > 0 and 보증금액 <= 0  : 보증가입

	 update a set 증액보증여부 = case when 한도초과액 > 0 then 
	                                       case when 보증금액 > 0 then '02' else '01' end 
                                      else '' end
	   from RMS_리스크관리 a
	  where a.기준년월 = @기준년월

	  -- 증액요청금액 
	   update a set 증액요청금액 = round(floor(한도초과액 / 1.5),-6,1)
	     from RMS_리스크관리 a 
		where 기준년월 = @기준년월 and 한도초과액 > 7500000
	    
      -- 한도 초과시 적립율
	  /* 보증금액 >= 2천 => 30%
	     보증금액 > 0 ~ < 2천 => 40%
	     보증금액 = 0 => 80% 
      */
	   update a
	       set 한도초과시적립율 = case when 보증금액 >= 20000000 then 30 else
	                                 case when 보증금액 > 0 and 보증금액 < 20000000 then 40
				    			     else 80 end
			                      end	   
	      from RMS_리스크관리 a
         where a.기준년월 = @기준년월

      -- 당월적립액 
	  --한도초과액 >= 0  and 당월예상수수료 >= 한도초과액  => 한도초과액 * 한도초과시적립율 
	  --한도초과액 >= 0  and 한도초과액 >= 당월예상수수료  => 당월예상수수료 * 한도초과시적립율 

	  update a
             set 당월적립액 = case when 한도초과액 >= 0 then 
	                                case when 당월예상수수료 >= 한도초과액 then floor((한도초과액 * 한도초과시적립율)*0.01)
									else 
									    case when 한도초과액 >= 당월예상수수료 then floor((당월예상수수료 * 한도초과시적립율)*0.01) 
									    else 0 end
                                    end
						  else 0 end
	    from RMS_리스크관리 a 
	   where a.기준년월 = @기준년월

	  -- where 한도초과액 > 0

	  -- 당월지급예상액
	  update a set 당월지급예상액 = 당월예상수수료 - 당월적립액 from RMS_리스크관리 a 
	  where 기준년월 = @기준년월

	  -- 가중치 셋팅 ////////////////////////////////////////////////////////////////////////////////----------------------------------------------------
	  -- 1.종신점유율, ----------------------------------------------------------
	 -- select 종신보험점유율_건수율, 가중치_종신점유율,b.str_relation1,*
	  update a set 가중치_종신점유율 = b.STR_RELATION1
	    from RMS_리스크관리 a 
	         left outer join SY_HRCODE b on b.CL_CODE = 'CRM010' and b.cd_code not in ('*') 
	                     and (a.종신보험점유율_건수율 >= b.STR_RELATION2 and a.종신보험점유율_건수율 < b.STR_RELATION3 ) 
		where a.기준년월 = @기준년월
	  --where 종신보험점유율_건수율 > 0
	  --  and a.사원코드 ='12042011'

	   -- 2.말일자점유율, --------------------------------------------------------
	 -- select 말일자계약_월초율, 가중치_말일자점유율,b.str_relation1,*
	   update a set 가중치_말일자점유율 = b.STR_RELATION1
	    from RMS_리스크관리 a 
	         left outer join SY_HRCODE b on b.CL_CODE = 'CRM011' and b.cd_code not in ('*') 
	                     and (a.말일자계약_월초율 >= b.STR_RELATION2 and a.말일자계약_월초율 < b.STR_RELATION3 ) 
        where a.기준년월 = @기준년월

	  -- 3.말일자종신, ----------------------------------------------------------
	 -- select 말일자종신_월초P, 가중치_말일자종신,b.str_relation1,*
	   update a set 가중치_말일자종신 = b.STR_RELATION1
	    from RMS_리스크관리 a 
	         left outer join SY_HRCODE b on b.CL_CODE = 'CRM012' and b.cd_code not in ('*') 
	                     and (a.말일자종신_월초P >= b.STR_RELATION2 and a.말일자종신_월초P < b.STR_RELATION3 )
	   where a.기준년월 = @기준년월
		     
	   -- 4. 증액요청금액 --------------------------------------------------------
	 -- select 증액요청금액, 가중치_증액요청금액,b.str_relation1,*
	   update a set 가중치_증액요청금액 = b.STR_RELATION1
	    from RMS_리스크관리 a 
	         left outer join SY_HRCODE b on b.CL_CODE = 'CRM013' and b.cd_code not in ('*') 
	                     and (a.증액요청금액 >= b.STR_RELATION2 and a.증액요청금액 < b.STR_RELATION3 )
		where a.기준년월 = @기준년월
		    
	    -- 5. 수수료급등 ----------------------------------------------------------
	 -- select 수수료급등, 가중치_수수료급등, b.str_relation1,*
	   update a set 가중치_수수료급등 = b.STR_RELATION1
	    from RMS_리스크관리 a 
	         left outer join SY_HRCODE b on b.CL_CODE = 'CRM014' and b.cd_code not in ('*') 
	                     and a.수수료급등 = b.cd_code
		where a.기준년월 = @기준년월
		    
     -- 6. 가중치 합계 ------------------------------------------------------------------

	    update a
		   set 가중치_합계 = convert(numeric(5,1),가중치_종신점유율) + convert(numeric(5,1),가중치_말일자점유율)
		                     + convert(numeric(5,1),가중치_말일자종신) + convert(numeric(5,1),가중치_증액요청금액) + convert(numeric(5,1),가중치_수수료급등)
		  from RMS_리스크관리 a
		 where a.기준년월 = @기준년월

      -- 7. 장기근속우대.. ----------------------------------------------------------------------
	 -- select 입사차월, 가중치_장기근속우대,가중치_합계, convert(numeric(5,1),가중치_합계) * convert(numeric(5,1),b.str_relation1) 
	    update a 
	       set 가중치_장기근속우대 = convert(numeric(5,1),가중치_합계) * convert(numeric(5,1),b.str_relation1)  --가중치_합계 * b.STR_RELATION1
	      from RMS_리스크관리 a 
	           left outer join SY_HRCODE b on b.CL_CODE = 'CRM015' and b.cd_code not in ('*') 
	           and (a.입사차월 >= b.STR_RELATION2 and a.입사차월 < b.STR_RELATION3 )
         where a.기준년월 = @기준년월

     -- 8. 유대적용..-----------------------------------------------------------------------------
	 -- select 입사차월, 가중치_장기근속우대, 가중치_유대적용등급,b.cd_code,*
        update a set 가중치_유대적용등급 = b.cd_code
	      from RMS_리스크관리 a 
	           left outer join SY_HRCODE b on b.CL_CODE = 'CRM016' and b.cd_code not in ('*') 
	           and (a.가중치_장기근속우대 >= b.STR_RELATION2 and a.가중치_장기근속우대 < b.STR_RELATION3 )
         where a.기준년월 = @기준년월

    -- 9. RISK등급  -----------------------------------------------------------------------------------
	  -- select 가중치_합계, RISK등급,b.cd_code,*
         update a set RISK등급 = b.cd_code
	      from RMS_리스크관리 a 
	           left outer join SY_HRCODE b on b.CL_CODE = 'CRM005' and b.cd_code not in ('*') 
	           and (a.가중치_합계 >= b.STR_RELATION2 and a.가중치_합계 < b.STR_RELATION3 )
         where a.기준년월 = @기준년월
		   
    -- 10. 인사유의자 여부	-----------------------------------------------------------------------------
	 update a set 인사유의자여부 = 'T'
	   from RMS_리스크관리 a
	        inner join 사원_인사유의자관리 f on a.사원코드 = f.사원코드 and 사전통보 not in ('99')
      where a.기준년월 = @기준년월




 end

	 --  select * from #tmp_결과 a where 사원코드 ='160432'
	    
/*

-- // 보험사별, 보종별, 수수료지급율

IBK 는 보험료 * 지급율
나머지는 환산P * 지급율

 create table RMS_보험사보종별지급율(
 보험사코드       varchar(10) not null,
 보종코드         varchar(20) not null,
 지급율           numeric(13,1) default 0,
 비고             varchar(200) null,
 등록사원코드     varchar(10) not null default 'ADMIN',
 등록일자         datetime default getdate(),
 수정사원코드     varchar(10) not null default 'ADMIN',
 수정일자         datetime default getdate(),
 primary key (보험사코드, 보종코드)
 )

   select * from RMS_보험사보종별지급율

    insert into RMS_보험사보종별지급율(보험사코드, 보종코드, 지급율)
	select 보험사코드, 보종코드, 지급율 * 100
   from tmp_보험사보종별지급율 a

  -- 보종코드
  select *
  -- update a set 보종코드 = b.CD_CODE
   from tmp_보험사보종별지급율 a
    left outer join  SY_HRCODE b on a.보종명 = b.NM_CODE and b.CL_CODE = 'IS22'

 -- 보험사코드 
  select *
  -- update a set 보험사코드 = b.CD_CODE
   from tmp_보험사보종별지급율 a
    left outer join  SY_HRCODE b on a.보험사명 = b.NM_CODE and b.CL_CODE = 'IS01'

	update a set 보험사명 ='메트라이프생명'
	from tmp_보험사보종별지급율 a
	where 보험사명 = '메트라이프'

 create table tmp_보험사보종별지급율(
 보험사명       varchar(50) not null,
 보종코드       varchar(10) null,
 보종명         varchar(100) not null,
 지급율           numeric(13,1) default 0 ,
 지급율2        varchar(10)
 )

 */