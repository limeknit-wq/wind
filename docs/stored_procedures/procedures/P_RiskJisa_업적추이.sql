/*
   지사관리 - 업적추이, 환수추이
   2018.04.19  
   IC,Kim
*/
-- P_RiskJisa_업적추이 '201802','S','adm1n','0000000001','',0 ,0,'F','F'
-- P_RiskJisa_업적추이 '201802','B','adm1n','0000000001','',0 ,0,'F','T'
-- P_RiskJisa_업적추이 '201802','M','adm1n','0000000001','',0 ,0,'F','T'
-- P_RiskJisa_업적추이 '201802','R','adm1n','0000000001','',0 ,0,'F','F','T'
-- select * from RiskJisa_업적추이
 

 CREATE proc [dbo].[P_RiskJisa_업적추이]
   @업적년월         varchar(6)  = '',
   @구분             varchar(1)  = '',   -- 'B' 생성, 'S' 조회, 'R' 환수조회
   @작업사원코드     varchar(10) = '',

   @점포코드         varchar(10) = '',
   @사원코드         varchar(10) = '',
   @수수료신장율     int = 0,
   @당월수수료       numeric(18,0) = 0,
   @삼개월평균       varchar(1) = 'F',
   @인사유의자포함   varchar(1) = 'T',
   @총수수료마이너스 varchar(1) = 'T'
    
 as
    set nocount on;
 
    declare @삼개월평균신장율 int,
	        @총수수료마이너스금액 numeric 

  if isnull(@수수료신장율,'') = 0
     set @수수료신장율 ='-1000'

  if isnull(@당월수수료,0) = 0 
     set @당월수수료 = -1000000000

  if isnull(@삼개월평균,'F') = 'F' begin
     if @구분 = 'R' 
	    set @삼개월평균신장율 = -100000
	 else 
        set @삼개월평균신장율 = 0
	end
  else begin
     if @구분 = 'R' 
        set @삼개월평균신장율 = 150
	 else 
	    set @삼개월평균신장율 = 30
  end

  set @인사유의자포함 =  isnull(@인사유의자포함,'') 
   
  if @인사유의자포함 = 'F'  set @인사유의자포함 = ''

  set @사원코드 = isnull(@사원코드,'')

  if (isnull(@총수수료마이너스,'') ='')
     set @총수수료마이너스 = 'F'

 if @구분 = 'S'  -- 조회쿼리 ------------------------------------------------------------------------------
 begin
   
   if (@당월수수료 = 9999999)  -- 1천만 미만

	 select a.* , b.본부명,b.지사명,b.지점명,b.팀명,b.사원명
	   from RiskJisa_업적추이 a(nolock)
	   left outer join 사원마스터v b(nolock) on a.사원코드 = b.사원코드 
	   inner join F_ORG_TopDown(@점포코드) c on b.직상점포코드 = c.점포코드 
	 where a.업적년월 = @업적년월
	   and a.사원코드 like @사원코드+'%'
	   and a.전월대비신장율 >=  @수수료신장율
	   and a.삼개월평균대비신장율 >= @삼개월평균신장율
	   and a.당월수수료 <= convert(numeric,@당월수수료)
	   and a.인사유의자 like @인사유의자포함+'%'
      order by c.순서3
 else
     select a.* , b.본부명,b.지사명,b.지점명,b.팀명,b.사원명
	   from RiskJisa_업적추이 a(nolock)
	   left outer join 사원마스터v b(nolock) on a.사원코드 = b.사원코드 
	   inner join F_ORG_TopDown(@점포코드) c on b.직상점포코드 = c.점포코드 
	 where a.업적년월 = @업적년월
	   and a.사원코드 like @사원코드+'%'
	   and a.전월대비신장율 >=  @수수료신장율
	   and a.삼개월평균대비신장율 >= @삼개월평균신장율
	   and a.당월수수료 >= convert(numeric,@당월수수료)
	   and a.인사유의자 like @인사유의자포함+'%'
      order by c.순서3
 end


 if @구분 = 'R'  -- 환수조회쿼리 ------------------------------------------------------------------------------
 begin
    
	if (@당월수수료 = 9999999) begin  -- 1천만 미만

	 select a.* , b.본부명,b.지사명,b.지점명,b.팀명,b.사원명
	   into #tmp_환수
	   from RiskJisa_업적추이 a(nolock)
	   left outer join 사원마스터v b(nolock) on a.사원코드 = b.사원코드 
	   inner join F_ORG_TopDown(@점포코드) c on b.직상점포코드 = c.점포코드 
 	 where a.업적년월 = @업적년월
	   and a.사원코드 like @사원코드+'%'
	   and a.당월점유율_환수 >=  @수수료신장율
	   and a.삼개월평균대비환수점유율 >= @삼개월평균신장율
	   and a.당월수수료 <= convert(numeric,@당월수수료)
	   and a.인사유의자 like @인사유의자포함+'%'
      order by c.순서3

	    if @총수수료마이너스 = 'T' 
	     select * from #tmp_환수 where 당월수수료 < 0
	    else 
	     select * from #tmp_환수 
   end
   else begin

     select a.* , b.본부명,b.지사명,b.지점명,b.팀명,b.사원명
	   into #tmp_환수2
	   from RiskJisa_업적추이 a(nolock)
	   left outer join 사원마스터v b(nolock) on a.사원코드 = b.사원코드 
	   inner join F_ORG_TopDown(@점포코드) c on b.직상점포코드 = c.점포코드 
 	 where a.업적년월 = @업적년월
	   and a.사원코드 like @사원코드+'%'
	   and a.당월점유율_환수 >=  @수수료신장율
	   and a.삼개월평균대비환수점유율 >= @삼개월평균신장율
	   and a.당월수수료 >= convert(numeric,@당월수수료)
	   and a.인사유의자 like @인사유의자포함+'%'
      order by c.순서3
    
	  if @총수수료마이너스 = 'T' 
	     select * from #tmp_환수2  where 당월수수료 < 0
	  else 
	     select * from #tmp_환수2 
   end
 end


 if @구분 = 'M'	 -- 기준년월 기준, 6개월 년월 가져오기  ---------------------------------------------------
 begin
    
	   select  
			  convert(varchar(6),dateadd(m,-3,@업적년월+'01'),112) yymm3,
			  convert(varchar(6),dateadd(m,-2,@업적년월+'01'),112) yymm2,
			  convert(varchar(6),dateadd(m,-1,@업적년월+'01'),112) yymm1

 end
 
 if @구분 = 'B' begin  -- 리스크생성, batch 작업 ////////////////////////////////////////////////////////////////////////////////////////////////////

           delete RiskJisa_업적추이 where 업적년월 = @업적년월 

		  insert into RiskJisa_업적추이(업적년월, 사원코드, 당월수수료,당월수수료_환수, 등록사원코드)


		  select 업적년월,FP코드, sum(수수료합계) 수수료합계, sum(case when 수수료합계 < 0 then 수수료합계 else 0 end) 환수수수료 , @작업사원코드
		    from Pay_증권번호별수수료V 
		   where 업적년월 = @업적년월
		     and isnull(FP코드,'') not in ('0000000001', '') 
		   group by 업적년월,FP코드 
  
		   			  
	-- 3.기지급수수료  ------------------------------------------------------------------------------------------------------------------------------------
	-- 조회년월 포함 전월, 3개월 수수료
	--select convert(varchar(6),dateadd(m,-3,'20171101'),112)

	select 업적년월, FP코드 as 사원코드,sum(수수료합계) 수수료합계 
	      , sum(case when 수수료합계 < 0 then 수수료합계 else 0 end) 환수수수료
	      , DATEDIFF(month, 업적년월+'01',@업적년월+'01')  as 월차구분 -- convert(int,@기준년월) - convert(int,업적년월) as 월차구분 
 	 into #tmp_기지급수수료
	 from  Pay_증권번호별수수료V  
	where 업적년월 between convert(varchar(6),dateadd(m,-3,@업적년월+'01'),112) and @업적년월
	 group by 업적년월, FP코드 
	   
	   update a set 기지급수수료3 = b.수수료합계, 기지급수수료3_환수 = b.환수수수료
	     from RiskJisa_업적추이 a
	          inner join #tmp_기지급수수료 b on a.사원코드 = b.사원코드 and b.월차구분 = 3
		where a.업적년월 = @업적년월

	   update a set 기지급수수료2 = b.수수료합계, 기지급수수료2_환수 = b.환수수수료
	     from RiskJisa_업적추이 a
	    inner join #tmp_기지급수수료 b on a.사원코드 = b.사원코드 and b.월차구분 = 2
		where a.업적년월 = @업적년월

	   update a set 기지급수수료1 = b.수수료합계, 기지급수수료1_환수 = b.환수수수료
	     from RiskJisa_업적추이 a
	    inner join #tmp_기지급수수료 b on a.사원코드 = b.사원코드 and b.월차구분 = 1
		where a.업적년월 = @업적년월
		 
   -- 직전 3개월평균
	    update a set   삼개월평균 =  case when (기지급수수료3+기지급수수료2+기지급수수료1) <> 0 then floor((기지급수수료3+기지급수수료2+기지급수수료1) / 3) else 0 end
		             , 삼개월평균_환수 = case when (기지급수수료3_환수+기지급수수료2_환수+기지급수수료1_환수) <> 0 then floor((기지급수수료3_환수+기지급수수료2_환수+기지급수수료1_환수) / 3) else 0 end
	     from RiskJisa_업적추이 a
	    where 업적년월 = @업적년월
		 -- and (기지급수수료3+기지급수수료2+기지급수수료1) <> 0
	 
   
   -- 전월대비 신장율-----------------------------------------
       update a 
	      set 전월대비신장율 =   case when (당월수수료 / 기지급수수료1) >= 1 then floor(round((당월수수료 / 기지급수수료1)*100,0)) else floor((당월수수료 / 기지급수수료1)*100) end   
	          -- floor(round((당월수수료 / 기지급수수료1)*100,0)),
	     from RiskJisa_업적추이 a
	    where 업적년월 = @업적년월
		  and (당월수수료 > 0 and 기지급수수료1 > 0)
		 -- and 사원코드 ='150657'
	
	-- 3개월 평균대비 신장율 ------------------------------   
		 update a 
	      set 삼개월평균대비신장율 =   case when (당월수수료 / 삼개월평균) >= 1 then floor(round((당월수수료 / 삼개월평균)*100,0)) else floor((당월수수료 / 삼개월평균)*100) end  
	          -- floor(round((당월수수료 / 기지급수수료1)*100,0)),
	     from RiskJisa_업적추이 a
	    where 업적년월 = @업적년월
		  and (당월수수료 > 0 and 삼개월평균 > 0)
	  
	-- 환수 : 당월(-)점유율  --------------------------------
	   update a
	      set 당월점유율_환수 =
	      abs(case when (당월수수료_환수 / 당월수수료)*-1 >= 1 then floor(round((당월수수료_환수 / 당월수수료)*100,0)) else floor((당월수수료_환수 / 당월수수료)*100) end)  
	   from RiskJisa_업적추이 a
		where 당월수수료_환수 <> 0 and 당월수수료 <> 0

	-- 환수 : 3개월 평균 환수 점유율  --------------------------------
	   update a
	      set 삼개월평균대비환수점유율 =
	      abs(case when (삼개월평균_환수 / 삼개월평균)*-1 >= 1 then floor(round((삼개월평균_환수 / 삼개월평균)*100,0)) else floor((삼개월평균_환수 / 삼개월평균)*100) end)  
	   from RiskJisa_업적추이 a
		where 삼개월평균_환수 <> 0 and 삼개월평균 <> 0
	    
	      
    -- 인사유의자 처리
	 update a set 인사유의자 ='T'
	   from RiskJisa_업적추이 a
	   inner join  사원_인사유의자관리 b on a.사원코드 = b.사원코드 
	 where a.업적년월 = @업적년월


end		




		   /*
					  create table RiskJisa_업적추이(
						   업적년월                  varchar(6)  not null,
						   사원코드                  varchar(10) not null,
						   인사유의자                varchar(1)  null default 'F',  -- T/F
						   기지급수수료3             numeric(18,0) default 0,
						   지지급수수료2             numeric(18,0) default 0,
						   기지급수수료1             numeric(18,0) default 0,
						   당월수수료                numeric(18,0) default 0,
						   전월대비신장율            varchar(10) default '0',
						   삼개월평균                numeric(18,0) default 0,
						   삼개월평균대비신장율      varchar(10) default '0',
						   등록사원코드              varchar(10) null,
						   등록일자					 datetime default getdate(),
						   primary key (업적년월, 사원코드)
					  )
            */ 		  