/*
  생보(L), 손보(N) 별 순위
  202003.23

  P_통계_보험사실적순위 'B', '0000000000','202002','1'
  EXEC P_통계_보험사실적순위 'B', '0000000000', '202503', '0'
  EXEC P_통계_보험사실적순위 'B', '0000000000', '202503', '1'
*/
CREATE PROCEDURE [dbo].[P_통계_보험사실적순위_백업_20250414]
    @순위구분   varchar(10) = '',   -- A:건수, B:월초보험료  기준,,
    @점포코드   varchar(10) = '',
    @업적년월   varchar(6)  = '',
    @등록구분   varchar(1)  = ''    -- 0:본사, 1:사업단
AS

	SET NOCOUNT ON;

	-- 1. 생보사 조직별 실적순위...
	CREATE TABLE #tmp_기본자료(
        수금사원코드    varchar(10)     null,
        보험사구분      varchar(1)      null,
        보험사코드      varchar(10)     null,
        건수            int             default 0,
        월납화보험료    numeric(18,0)   default 0, -- 2025.04.03 추가
        월초보험료      numeric(18,0)   default 0
	)

	IF (@등록구분 = '0') 
    BEGIN  -- 본사관리 계약
        insert into #tmp_기본자료
        select  수금사원코드
                , 보험사구분
                , 보험사코드
                , count(*) 건수
                , sum(case when 납입주기 = '일시납' then 0 else 월납화보험료 end) 월납화보험료 
                , sum(원보험료) 월초보험료 
        from    계약마스터_통계V a (nolock)
        inner join 
                F_ORG_TopDown(@점포코드) b 
        on      a.수금_직상점포 = b.점포코드 
        where   계약일자 like @업적년월 +'%'  
        and     계약상태 ='C01'  -- 정상만...
        and     a.납입주기 IN('월납', '6월납', '연납', '년납')  -- 2023-06-14 연납, 6개월납도 포함요청
        -- and  보험사코드 like 'ISR1%'  -- 생보 
        group by 수금사원코드,보험사구분, 보험사코드
	END -- END OF IF : 등록구분 0
	ELSE 
    BEGIN   -- 사업단
        insert into #tmp_기본자료
        select  수금사원코드
                , (case when 보험사구분='생보' then 'L' else 'N' end) as 보험사구분 
                , 제휴사
                , count(*) 건수
                , sum(case when 납입방법 = '일시납' then 0 else 월납화보험료 end) 월납화보험료 
                , sum(납입보험료) 월초보험료 
        from    계약마스터_GA_2V a (nolock)
        inner join 
                F_ORG_TopDown(@점포코드) b 
        on      a.수금_직상점포 = b.점포코드 
        where   계약일자 like @업적년월 +'%'  
        and     계약상태 ='C01'  -- 정상만...
        and     a.납입방법 IN('월납', '6월납', '연납', '년납')  -- 2023-06-14 연납, 6개월납도 포함요청
        -- and  보험사코드 like 'ISR1%'  -- 생보 
        group by 수금사원코드,보험사구분, 제휴사
	END
 	-- select * from #tmp_기본자료 a

	create table #순위_보험사별(
		보험사구분      varchar(1)    null,
		보험사코드      varchar(10)   null,
		건수            int           default 0,
        월납화보험료    numeric(18,0) default 0, -- 2025.04.03 추가
		월초보험료      numeric(18,0) default 0
	)
	
    -- 집계..
	insert into #순위_보험사별  -- drop table #순위_보험사별
	select  보험사구분
            , 보험사코드
            , sum(건수) 건수
            , sum(월납화보험료) 월납화보험료
            , sum(월초보험료) 월초보험료 
	from    #tmp_기본자료 a
	group by 보험사구분, 보험사코드 

	declare @생보월초 numeric(18,0) = 0, 
	        @생보건수 numeric(18,0) = 0,
	        @손보월초 numeric(18,0) = 0,
	        @손보건수 numeric(18,0) = 0

 
 --  ROUND(((유지고0206 / 1000) / (모집고0206 / 1000)) * 100, 1, 1)
  if (@순위구분 = 'A') begin -- 건수기준
      
       select @생보건수 = sum(건수) from #순위_보험사별 where 보험사구분 ='L'
       select @손보건수 = sum(건수) from #순위_보험사별 where 보험사구분 ='N' 

       select  0 as 순위
              , '생보합계' as 보험사명
              , 'L' as 보험사구분
              , '합계' as 보험사코드
              , sum(a.건수) as 건수
              , sum(a.월납화보험료) as 월납화보험료
              , sum(a.월초보험료) as 월초보험료
              , sum(case 
                      when a.건수 = 0 then 0 
                      else round(( 건수 * 1.0 / (case 
                                                    when 보험사구분 = 'L' then @생보건수*1.0 
                                                    else @손보건수 * 1.0 
                                                end)) * 100, 1, 1) 
                    end) as 점유율
      from    #순위_보험사별 as a
      where   보험사구분 = 'L'
      
      union all
      
      select  0 as 순위
              , '손보합계' as 보험사명
              , 'N' as 보험사구분
              , '합계' as 보험사코드
              , sum(a.건수) as 건수
              , sum(a.월납화보험료) as 월납화보험료
              , sum(a.월초보험료) as 월초보험료
              , sum(case 
                      when a.건수 = 0 then 0 
                      else round(( 건수 * 1.0 / (case 
                                                    when 보험사구분 = 'L' then @생보건수*1.0 
                                                    else @손보건수 * 1.0 
                                                end)) * 100, 1, 1) 
                    end) as 점유율
      from    #순위_보험사별 as a
      where   보험사구분 = 'N'      

      union all

      select  Rank() over( PARTITION BY 보험사구분  order by 건수 desc) 순위, 
		      b.NM_CODE as 보험사명, 
              보험사구분, 
              보험사코드, 
              건수, 
              월납화보험료,
              월초보험료,
		      case when 건수 = 0 then 0 else round(( 건수*1.0 / (case when 보험사구분 = 'L' then @생보건수*1.0 else @손보건수*1.0 end))*100,1,1) end as 점유율 
		      --,(case when 보험사구분 = 'L' then @생보건수 else @손보건수 end) 전체건수 
      from    #순위_보험사별 a
      inner join 
              SY_HRCODE b(nolock) 
      on      a.보험사코드 = b.CD_CODE 
      and     b.CL_CODE ='IS01'
  end
  else 
  begin  
      
      select @생보월초 = sum(월초보험료) from #순위_보험사별 where 보험사구분 ='L'
      select @손보월초 = sum(월초보험료) from #순위_보험사별 where 보험사구분 ='N'

      select  0 as 순위
              , '생보합계' as 보험사명
              , 'L' as 보험사구분
              , '합계' as 보험사코드
              , sum(a.건수) as 건수
              , sum(a.월납화보험료) as 월납화보험료
              , sum(월초보험료) as 월초보험료
              , sum(case 
                      when 월초보험료 = 0 then 0 
                      else round(( 월초보험료*1.0 / (case 
                                                          when 보험사구분 = 'L' then @생보월초*1.0 
                                                          else @손보월초 * 1.0 
                                                     end)) * 100, 1, 1) 
                    end) as 점유율
      from    #순위_보험사별 as a
      where   보험사구분 = 'L'
      
      union all
      
      select  0 as 순위
              , '손보합계' as 보험사명
              , 'N' as 보험사구분
              , '합계' as 보험사코드
              , sum(a.건수) as 건수
              , sum(a.월납화보험료) as 월납화보험료
              , sum(월초보험료) as 월초보험료
              , sum(case 
                      when 월초보험료 = 0 then 0 
                      else round(( 월초보험료*1.0 / (case 
                                                          when 보험사구분 = 'L' then @생보월초*1.0 
                                                          else @손보월초 * 1.0 
                                                     end)) * 100, 1, 1) 
                    end) as 점유율
      from    #순위_보험사별 as a
      where   보험사구분 = 'N'      

      union all

	  select  Rank() over( PARTITION BY 보험사구분  order by 월초보험료 desc) 순위, 
			  b.NM_CODE as 보험사명
              , 보험사구분
              , 보험사코드
              , 건수
              , 월납화보험료
              , 월초보험료 
              , case when 월초보험료 = 0 then 0 else round(( 월초보험료*1.0 / (case when 보험사구분 = 'L' then @생보월초*1.0 else @손보월초*1.0 end))*100,1,1) end as 점유율 			  
	   from   #순위_보험사별 a
	   inner join 
              SY_HRCODE b(nolock) 
       on     a.보험사코드 = b.CD_CODE 
       and    b.CL_CODE = 'IS01'
  end
