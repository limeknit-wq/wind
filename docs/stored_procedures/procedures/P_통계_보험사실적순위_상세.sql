/*
  생보(L), 손보(N) 별 순위
  202003.23

  조직별, 인별 순위 구하기...

  P_통계_보험사실적순위_상세 'B', '0000000000','202003','1','ISR103','P'
  P_통계_보험사실적순위_상세 'B', '0000000000','202003','1','ISR103','P'

  P_통계_보험사실적순위_상세 'A', '0000000000','202002','0','ISR103' ,'P'
  P_통계_보험사실적순위_상세 'B', '0000000000','202002','0','ISR101','G'
*/
CREATE proc [dbo].[P_통계_보험사실적순위_상세]
@순위구분   varchar(10) = '' , -- A:건수, B:월초보험료  기준,,
@점포코드   varchar(10) = '',
@업적년월   varchar(6) = '' ,
@등록구분   varchar(1) = '' ,   -- 0:본사, 1:사업단
@보험사코드 varchar(10) = '',
@인별조직별 varchar(1) = '' -- P:인별, G:조직별
as

    set nocount on;

    declare @월초 numeric(18,0) = 0, 
		    @건수 numeric(18,0) = 0 

    -- 1. 생보사 조직별 실적순위...
    create table #tmp_기본자료(
      수금사원코드    varchar(10)    null,
      보험사구분      varchar(1)     null,
      보험사코드      varchar(10)    null,
      건수            int            default 0,
      월납화보험료    numeric(18,0)  default 0, -- 2025.04.03 추가
      월초보험료      numeric(18,0)  default 0
    )

	if (@등록구분 = '0') 
    begin  -- 본사관리 계약

        insert into #tmp_기본자료
        select  수금사원코드
                , 보험사구분
                , 보험사코드
                , count(*) 건수
                , sum(case when 납입주기 = '일시납' then 0 else 월납화보험료 end) 월납화보험료 
                , sum(원보험료) 월초보험료 
        from    계약마스터_통계V a
        inner join 
                F_ORG_TopDown(@점포코드) b 
        on      a.수금_직상점포 = b.점포코드 
        where   계약일자 like @업적년월 +'%'  
        and     계약상태 ='C01'  -- 정상만...
        and     a.납입주기 = '월납'  -- 남광현 2023-05-18 추가
        and     보험사코드 = @보험사코드
        group by 수금사원코드,보험사구분, 보험사코드

	end
	else 
    begin

        insert into #tmp_기본자료
        select  수금사원코드
                , case when 보험사구분='생보' then 'L'  else 'N' end as 보험사구분 
                , 제휴사
                , count(*) 건수
                , sum(case when 납입방법 = '일시납' then 0 else 월납화보험료 end) 월납화보험료 
                , sum(납입보험료) 월초보험료 
        from    계약마스터_GA_2V a
        inner join 
                F_ORG_TopDown(@점포코드) b 
        on      a.수금_직상점포 = b.점포코드 
        where   계약일자 like @업적년월 +'%'  
        and     계약상태 ='C01'  -- 정상만...
        and     a.납입방법 = '월납'  -- 남광현 2023-05-18 추가
        and     제휴사 =  @보험사코드
        group by 수금사원코드,보험사구분, 제휴사

	end

    -- select * from #tmp_기본자료 a
   

    -- 1. 인별순위...
    if @인별조직별 = 'P' 
    begin  --------------------------------------------------------------------

	    create table #순위_인별(
	        사원코드        varchar(10)    null, 
	        건수            int           default 0,
            월납화보험료    numeric(18,0) default 0, -- 2025.04.03 추가
	        월초보험료      numeric(18,0) default 0
	    )

	    -- 집계..
	    insert into #순위_인별  -- drop table #순위_보험사별
	    select  a.수금사원코드
                , sum(건수) 건수
                , sum(월납화보험료) 월납화보험료
                , sum(월초보험료) 월초보험료 
	    from    #tmp_기본자료 a 
	    group by 수금사원코드

	    -- select * from #순위_인별 
	   
 
	    --  ROUND(((유지고0206 / 1000) / (모집고0206 / 1000)) * 100, 1, 1)
	    if (@순위구분 = 'A') 
        begin -- 건수기준
      
		    select @건수 = sum(건수) from #순위_인별  

		    select  top 10  
                    Rank() over(   order by 건수 desc) 순위, 
				    건수, 
                    월납화보험료,
                    월초보험료,  
				    case when 건수 = 0 then 0 else round(( 건수*1.0 / ( @건수*1.0))*100,1,1) end as 점유율,
                    b.사원명, 
                    b.소속조직명 
		    from    #순위_인별 a 
		    inner join 
                    사원마스터v b(nolock) 
            on      a.사원코드 = b.사원코드 
	    end
	    else 
        begin  -- 월초기준.
   
		    select @월초 = sum(월초보험료) from #순위_인별  

		    select  top 10  
                    Rank() over(   order by 월초보험료 desc) 순위, 
				    건수, 
                    월납화보험료,
                    월초보험료, 
				    case when 건수 = 0 then 0 else round(( 월초보험료*1.0 / ( @월초*1.0))*100,1,1) end as 점유율,
                    b.사원명, 
                    b.소속조직명 
		    from    #순위_인별 a 
		    inner join 
                    사원마스터v b(nolock) 
            on      a.사원코드 = b.사원코드
	    end
    end -- end of if : P

    if @인별조직별 = 'G' 
    begin -----2. 조직별순위----------------------------------------------------------------------
   
        declare @점포레벨 varchar(1)

	    create table #순위_조직별(
	        점포코드        varchar(10)   null,  
	        건수            int           default 0,
            월납화보험료    numeric(18,0) default 0, -- 2025.04.03 추가
	        월초보험료      numeric(18,0) default 0
	    )

        select @점포레벨 = 점포레벨 from 점포마스터 where 점포코드 = @점포코드 

        if @점포레벨 = '0'  -- 회사 => 사업단별 순위보기.
	            insert into #순위_조직별
		        select  b.사업단 as 점포코드
                        , sum(건수) 건수
                        , sum(월납화보험료) 월납화보험료 
                        , sum(월초보험료) 월초보험료 
		        from    #tmp_기본자료 a
		        inner join 
                        사원마스터v b(nolock) 
                on      a.수금사원코드 = b.사원코드 
		        group by b.사업단 
    
        if @점포레벨 = '1'  -- 사업단 => 본부별 순위보기.
	            insert into #순위_조직별
		        select  b.본부 as 점포코드
                        , sum(건수) 건수
                        , sum(월납화보험료) 월납화보험료 
                        , sum(월초보험료) 월초보험료 
		        from    #tmp_기본자료 a
		        inner join 
                        사원마스터v b(nolock) 
                on      a.수금사원코드 = b.사원코드 
		        group by b.본부 

        if @점포레벨 = '2'  -- 본부 => 지점별 순위보기.
	            insert into #순위_조직별
		        select  b.지점 as 점포코드
                        , sum(건수) 건수
                        , sum(월납화보험료) 월납화보험료 
                        , sum(월초보험료) 월초보험료 
		        from    #tmp_기본자료 a
		        inner join 
                        사원마스터v b(nolock) 
                on      a.수금사원코드 = b.사원코드 
		        group by b.지점 
	
        if @점포레벨 = '4'  -- 지점 => 센터별 순위보기.
	            insert into #순위_조직별
		        select  b.센터 as 점포코드
                        , sum(건수) 건수
                        , sum(월납화보험료) 월납화보험료 
                        , sum(월초보험료) 월초보험료 
		        from    #tmp_기본자료 a
		        inner join 
                        사원마스터v b(nolock) 
                on      a.수금사원코드 = b.사원코드 
		        group by b.센터 
 
        if @점포레벨 = '5'  -- 센터 => 팀별 순위보기.
	            insert into #순위_조직별
		        select  b.팀 as 점포코드
                        , sum(건수) 건수
                        , sum(월납화보험료) 월납화보험료 
                        , sum(월초보험료) 월초보험료 
		        from    #tmp_기본자료 a
		        inner join 
                        사원마스터v b(nolock) 
                on      a.수금사원코드 = b.사원코드 
		        group by b.팀 


        -- 순위추출 
        if (@순위구분 = 'A') 
        begin -- 건수기준
      
		    select @건수 =  sum(건수) from #순위_조직별  

		    select  top 10  
                    Rank() over(   order by 건수 desc) 순위, 
				    건수, 
                    월납화보험료,
                    월초보험료, 
				    case when 건수 = 0 then 0 else round(( 건수*1.0 / ( @건수*1.0))*100,1,1) end as 점유율,
                    b.점포명  --, b.소속조직명 
		    from    #순위_조직별 a 
		    inner join 
                    점포마스터v b(nolock) 
            on      a.점포코드 = b.점포코드 
	    end
	    else 
        begin  -- 월초기준.
   
		    select @월초 = sum(월초보험료) from #순위_조직별  

		    select  top 10  
                    Rank() over(   order by 월초보험료 desc) 순위, 
				    건수, 
                    월납화보험료,
                    월초보험료, 
				    case when 건수 = 0 then 0 else round(( 월초보험료*1.0 / ( @월초*1.0))*100,1,1) end as 점유율,
                    b.점포명  --, b.소속조직명 
		    from    #순위_조직별 a 
		    inner join 
                    점포마스터v b(nolock) 
            on      a.점포코드 = b.점포코드 
	    end

    end  -- end of if : G