 /*
  본사관리, 사업단관리 계약
  업적순위 조회..
  2020.03.23
  IC,Kim
  변경사항
  - 2024.12.16 최종혁 수정 : 강현미 팀장 요청으로 사업단, 본부, 지점 코드 추가
						N'20200101',N'20200131',N'0000000000',N'총건수',N'',N'',N'장기',N'',N'사원',N'C01',N'본사'
-- exec P_통계_업적순위 '20200101','20200131', '0000000000', '총건수','','','장기','','사원','C01','본사'
-- exec P_통계_업적순위 '20200101','20200131', '0000000000', '총건수','L','','장기','','사원','C01','사업단'
 */
-- exec P_통계_업적순위  '20200301','20200323', '0000000000', '총건수','','','장기',''  ,'사원' ,'','본사' 
-- exec P_통계_업적순위  '20200301','20200323', '0000000000', '총건수','','ISR103', '장기', '' ,'사원','','사업단' 
-- exec P_통계_업적순위_TEST  '20250301','20250310', '0000000000', '총건수','','', '장기', '' ,'사원','','사업단' 
-- exec P_통계_업적순위_TEST  '20250301','20250310', '0000000000', '총건수','','', '장기', '' ,'사원','','본사' 
CREATE procedure [dbo].[P_통계_업적순위] 
    @시작일자      varchar(8) = '',
	@종료일자      varchar(8) = '',	
	@점포코드      varchar(10) = '', 

	@순위구분      varchar(30) = '',
	@보험사구분  varchar(20) = '',
	@보험사코드  varchar(20) = '', 
	@상품구분    varchar(20) = '',
	@납입방법    varchar(20) = '',
	
	@조회구분    varchar(50) = '',
	@계약상태    varchar(50) = '',
	@본사구분    varchar(50) = ''    -- 04010607 : 사업단등록.  
as

    SET NOCOUNT ON;   
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	 
    declare @당월시작일 char(10) 
            ,@권한명 varchar(20) 
		    ,@말일 varchar(8)

	set @보험사구분 = isnull(@보험사구분,'');
	set @보험사코드 = isnull(@보험사코드,'');
	set @상품구분   = isnull(@상품구분,'');
	set @납입방법   = isnull(@납입방법,'');
	set @계약상태   = isnull(@계약상태,'');
   
    --//////////////////////////////////////////////////////////  데이터 작업 START ////////////////////////////////////////////////////////////////////////////////////////
     
    -- drop table #tmp_실적결과 
    create table #tmp_실적결과(
        사원코드       varchar(20) null, 
        사원명         varchar(50) null,
        직급명         varchar(30) null,

        사업단		 varchar(80) null,
        사업단명		 varchar(80) null,
        본부			 varchar(80) null,
        본부명		 varchar(80) null, 
        지점			 varchar(80) null,
        지점명         varchar(80) null,
        센터명         varchar(80) null,
        팀명           varchar(80) null,
  
        총건수              int,
        총월납화보험료      numeric(18,0) default 0, -- 2025.04.03 추가
        총초회보험료        numeric(18,0) default 0, 
        총보험료            numeric(18,0) default 0, 
        총환산              numeric(18,0) default 0, 

        생보_건수           int default 0,
        생보_월납화보험료   numeric(18,0) default 0, -- 2025.04.03 추가
        생보_초회보험료     numeric(18,0) default 0, 
        생보_월납보험료     numeric(18,0) default 0,
        생보_환산           numeric(18,0) default 0,  

        손보_건수           int default 0,
        손보_월납화보험료   numeric(18,0) default 0, -- 2025.04.03 추가
        손보_초회보험료     numeric(18,0) default 0, 
        손보_월납보험료     numeric(18,0) default 0,
        손보_환산           numeric(18,0) default 0,  

        자동차_건수         int default 0,
        자동차_월납화보험료 numeric(18,0) default 0, -- 2025.04.03 추가
        자동차_초회보험료   numeric(18,0) default 0,

        일반_건수           int default 0,
        일반_월납화보험료   numeric(18,0) default 0, -- 2025.04.03 추가
        일반_초회보험료     numeric(18,0) default 0
    )   
 
    -- drop table #tmp_실적
    create table #tmp_실적(
        수금사원코드     varchar(30) null,
        계약일자         varchar(8) null,
        보험사구분       varchar(30) null,
        계약구분         varchar(30) null, 
        월납화보험료     numeric(18,0) default 0, -- 2025.04.03 추가
        초회보험료       numeric(18,0) default 0,
        월납보험료       numeric(18,0) default 0,
        환산보험료       numeric(18,0) default 0
    )

    if @본사구분 ='사업단'   -- 사업단 입력.
        insert into #tmp_실적
        select  수금사원코드,계약일자,보험사구분,계약구분,
                (case when 납입방법 = '일시납' then 0 else 월납화보험료 end) as 월납화보험료,
                납입보험료 as 초회보험료,
                (case when 납입방법 ='월납' then 납입보험료 else 0 end) 월납보험료 ,
                환산보험료 
        from    계약마스터_GA_2v a (nolock)
        inner join 
                F_ORG_TopDown(@점포코드) b 
        on      a.수금_직상점포 = b.점포코드 
        where   계약일자 between  @시작일자 and @종료일자 
        and	    isnull(보험사구분,'') like case @보험사구분	  
                                                when 'L' then '생보'
											    when 'N' then '손보'
											    when ''	 then  @보험사구분+'%'
						                   end 
        and	    isnull(보험사코드,'') like case @보험사코드	
                                                when 'ISR100' then 'ISR1%'
    									        when 'ISR200' then 'ISR2%'
    									        else  @보험사코드+'%'
						                   end
        --and   계약구분 like @상품구분+'%' 
        and     계약상태 like @계약상태+'%'
        and     납입방법 like @납입방법+'%'
        --and   isnull(본부코드,'') <> ''
        and     수금사원명 is not null  
    else
        insert into #tmp_실적
        select  수금사원코드,계약일자,보험사구분,계약구분, 
                (case when 납입주기 = '일시납' then 0 else 월납화보험료 end) as 월납화보험료,
                초회보험료,
                원보험료 as 월납보험료 ,
                보험사환산P_1차년도 as 환산보험료  
        from    계약마스터_통계v a (nolock)
        inner join 
                F_ORG_TopDown(@점포코드) b 
        on      a.수금_직상점포 = b.점포코드 
        where   계약일자 between   @시작일자 and @종료일자 
        and	    isnull(보험사코드,'') like case @보험사코드	
                                                when 'ISR100' then 'ISR1%'
    											when 'ISR200' then 'ISR2%'
    											else  @보험사코드+'%'
								           end
	    and     보험사구분 like @보험사구분+'%' 
        --and   계약구분 like @상품구분+'%' 
        and     계약상태 like @계약상태+'%'
        and     납입주기 like @납입방법+'%' 
        --and   수금사원명 is not null  


    if @상품구분 = '장기'
        delete  #tmp_실적 where ISNULL(계약구분,'')   in ('자동차','일반')

    if @상품구분 = '자동차'
        delete  #tmp_실적 where ISNULL(계약구분,'') <> '자동차'

    if @상품구분 = '일반'
        delete  #tmp_실적 where ISNULL(계약구분,'') <> '일반'



    insert into #tmp_실적결과(
            사원코드
            ,총건수,총월납화보험료,총초회보험료,총보험료,총환산
            ,생보_건수,생보_월납화보험료,생보_초회보험료,생보_월납보험료,생보_환산
            ,손보_건수,손보_월납화보험료,손보_초회보험료,손보_월납보험료,손보_환산
            ,자동차_건수,자동차_월납화보험료,자동차_초회보험료
            ,일반_건수,일반_월납화보험료,일반_초회보험료
    )
    select  수금사원코드,
            count(*) 총건수,
            sum(월납화보험료) 월납화보험료,
            sum(초회보험료)   총초회보험료,
            sum(월납보험료)   총보험료,
            sum(환산보험료)   총환산,
            sum(case when 보험사구분 IN ('L','생보') then 1 else 0 end) as 생보_건수,
            sum(case when 보험사구분 IN ('L','생보') then 월납화보험료 else 0 end) as 생보_월납화보험료,
			sum(case when 보험사구분 IN ('L','생보') then 초회보험료 else 0 end) as 생보_초회보험료,
			sum(case when 보험사구분 IN ('L','생보') then 월납보험료 else 0 end) as 생보_월납보험료,
			sum(case when 보험사구분 IN ('L','생보') then 환산보험료 else 0 end) as 생보_환산,
					 
			sum(case when 보험사구분 IN ('N','손보') and 계약구분 in ('장기','') then 1 else 0 end) as 손보_건수,
            sum(case when 보험사구분 IN ('N','손보') and 계약구분 in ('장기','') then 월납화보험료 else 0 end) as 손보_월납화보험료,
			sum(case when 보험사구분 IN ('N','손보') and 계약구분 in ('장기','') then 초회보험료 else 0 end) as 손보_초회보험료,
			sum(case when 보험사구분 IN ('N','손보') and 계약구분 in ('장기','') then 월납보험료 else 0 end) as 손보_월납보험료,
			sum(case when 보험사구분 IN ('N','손보') and 계약구분 in ('장기','') then 환산보험료 else 0 end) as 손보_환산, 

			sum(case when 계약구분 ='자동차' then 1 else 0 end) as          자동차_건수,
            sum(case when 계약구분 ='자동차' then 월납화보험료 else 0 end) as 자동차_월납화보험료,
			sum(case when 계약구분 ='자동차' then 초회보험료 else 0 end) as 자동차_초회보험료,

			sum(case when 계약구분 ='일반' then 1 else 0 end) as             일반_건수,
            sum(case when 계약구분 ='일반' then 월납화보험료 else 0 end) as    일반_월납화보험료,
			sum(case when 계약구분 ='일반' then 초회보험료 else 0 end) as    일반_초회보험료  
    from    #tmp_실적
    group by 수금사원코드

    CREATE NONCLUSTERED INDEX [tmp_idx_#tmp_실적결과] ON #tmp_실적결과 ( 사원코드 ASC )
  
    update  a 
    set     사원명 = b.사원명
	        --직급명 = b.직급명_new,
	        ,사업단   = b.사업단
	        ,사업단명 = b.사업단명
	        ,본부     = b.본부
	        ,본부명   = b.본부명 
	        ,지점	  = b.지점
            ,지점명   = b.지점명
	        ,센터명   = b.센터명 
	        ,팀명     = b.팀명 
    from    #tmp_실적결과 a, 사원마스터v b 
    where   a.사원코드 = b.사원코드 


    create table #최종결과(
        사원코드       varchar(20) null, 
        사원명         varchar(50) null,
        직급명         varchar(30) null,

        사업단         varchar(80) null,
        사업단명       varchar(80) null,
        본부			 varchar(80) null,
        본부명		 varchar(80) null,
        지점           varchar(80) null,
        지점명         varchar(80) null,
        센터명         varchar(80) null,
        팀명           varchar(80) null,
  
        총건수              int default 0,
        총월납화보험료      numeric(18,0) default 0, -- 2025.04.03 추가
        총초회보험료        numeric(18,0) default 0, 
        총보험료            numeric(18,0) default 0, 
        총환산              numeric(18,0) default 0, 

        생보_건수           int default 0,
        생보_월납화보험료   numeric(18,0) default 0, -- 2025.04.03 추가
        생보_초회보험료     numeric(18,0) default 0, 
        생보_월납보험료     numeric(18,0) default 0,
        생보_환산           numeric(18,0) default 0,  

        손보_건수           int default 0,
        손보_월납화보험료   numeric(18,0) default 0, -- 2025.04.03 추가
        손보_초회보험료     numeric(18,0) default 0, 
        손보_월납보험료     numeric(18,0) default 0,
        손보_환산           numeric(18,0) default 0,  

        자동차_건수         int default 0,
        자동차_월납화보험료 numeric(18,0) default 0, -- 2025.04.03 추가
        자동차_초회보험료   numeric(18,0) default 0,

        일반_건수           int default 0,
        일반_월납화보험료   numeric(18,0) default 0, -- 2025.04.03 추가
        일반_초회보험료     numeric(18,0) default 0
    )   
    -- /// 조회구분에 따라... 사원,사업단,본부,지점,팀
     
	if @조회구분 = '사원'
	    insert into #최종결과
	    select  *  
        from    #tmp_실적결과 
        where   사원명 is not null

     if @조회구분 ='사업단' 	
	    insert into #최종결과(
                사원코드, 사원명, 직급명
                , 사업단명, 본부명, 지점명, 센터명, 팀명
                , 총건수, 총월납화보험료, 총초회보험료, 총보험료, 총환산
                , 생보_건수, 생보_월납화보험료, 생보_초회보험료, 생보_월납보험료, 생보_환산
                , 손보_건수, 손보_월납화보험료, 손보_초회보험료, 손보_월납보험료, 손보_환산
                , 자동차_건수, 자동차_월납화보험료, 자동차_초회보험료
                , 일반_건수, 일반_월납화보험료, 일반_초회보험료
        )  
		select  '' 사원코드,'' 사원명,'' 직급명, 사업단명, '' 본부명,'' 지점명,'' 센터명,'' 팀명,
		        sum(총건수) 총건수,
                sum(총월납화보험료) 총월납화보험료,
                sum(총초회보험료) 총초회보험료,
                sum(총보험료) 총보험료,
                sum(총환산) 총환산,
				sum(생보_건수) 생보_건수,
                sum(생보_월납화보험료) 생보_월납화보험료,
                sum(생보_초회보험료) 생보_초회보험료,
                sum(생보_월납보험료) 생보_월납보험료,
                sum(생보_환산) 생보_환산,
				sum(손보_건수) 손보_건수,
                sum(손보_월납화보험료) 손보_월납화보험료,
                sum(손보_초회보험료) 손보_초회보험료,
                sum(손보_월납보험료) 손보_월납보험료,
                sum(손보_환산) 손보_환산,
				sum(자동차_건수) 자동차_건수,
                sum(자동차_월납화보험료) 자동차_월납화보험료,
                sum(자동차_초회보험료) 자동차_초회보험료,
				sum(일반_건수) 일반_건수,
                sum(일반_월납화보험료) 일반_월납화보험료,
                sum(일반_초회보험료) 일반_초회보험료 
		from    #tmp_실적결과 
		where   사업단명 is not null
		group by 사업단명

    if @조회구분 ='본부' 	
	    insert into #최종결과(
                사원코드, 사원명, 직급명
                , 사업단명, 본부명, 지점명, 센터명, 팀명
                , 총건수, 총월납화보험료, 총초회보험료, 총보험료, 총환산
                , 생보_건수, 생보_월납화보험료, 생보_초회보험료, 생보_월납보험료, 생보_환산
                , 손보_건수, 손보_월납화보험료, 손보_초회보험료, 손보_월납보험료, 손보_환산
                , 자동차_건수, 자동차_월납화보험료, 자동차_초회보험료
                , 일반_건수, 일반_월납화보험료, 일반_초회보험료
        ) 
	    select  '' 사원코드,'' 사원명,'' 직급명,사업단명, 본부명,'' 지점명,'' 센터명,'' 팀명,
		        sum(총건수) 총건수,
                sum(총월납화보험료) 총월납화보험료,
                sum(총초회보험료) 총초회보험료,
                sum(총보험료) 총보험료,
                sum(총환산) 총환산,
				sum(생보_건수) 생보_건수,
                sum(생보_월납화보험료) 생보_월납화보험료,
                sum(생보_초회보험료) 생보_초회보험료,
                sum(생보_월납보험료) 생보_월납보험료,
                sum(생보_환산) 생보_환산,
				sum(손보_건수) 손보_건수,
                sum(손보_월납화보험료) 손보_월납화보험료,
                sum(손보_초회보험료) 손보_초회보험료,
                sum(손보_월납보험료) 손보_월납보험료,
                sum(손보_환산) 손보_환산,
				sum(자동차_건수) 자동차_건수,
                sum(자동차_월납화보험료) 자동차_월납화보험료,
                sum(자동차_초회보험료) 자동차_초회보험료,
				sum(일반_건수) 일반_건수,
                sum(일반_월납화보험료) 일반_월납화보험료,
                sum(일반_초회보험료) 일반_초회보험료 
	    from    #tmp_실적결과 
	    where   본부명 is not null
	    group by 사업단명, 본부명

    if @조회구분 ='지점' 	
	    insert into #최종결과(
                사원코드, 사원명, 직급명
                , 사업단명, 본부명, 지점명, 센터명, 팀명
                , 총건수, 총월납화보험료, 총초회보험료, 총보험료, 총환산
                , 생보_건수, 생보_월납화보험료, 생보_초회보험료, 생보_월납보험료, 생보_환산
                , 손보_건수, 손보_월납화보험료, 손보_초회보험료, 손보_월납보험료, 손보_환산
                , 자동차_건수, 자동차_월납화보험료, 자동차_초회보험료
                , 일반_건수, 일반_월납화보험료, 일반_초회보험료
        ) 
	    select  '' 사원코드,'' 사원명,'' 직급명, 사업단명, '' 본부명,'' 지점명,'' 센터명,'' 팀명,
		        sum(총건수) 총건수,
                sum(총월납화보험료) 총월납화보험료,
                sum(총초회보험료) 총초회보험료,
                sum(총보험료) 총보험료,
                sum(총환산) 총환산,
				sum(생보_건수) 생보_건수,
                sum(생보_월납화보험료) 생보_월납화보험료,
                sum(생보_초회보험료) 생보_초회보험료,
                sum(생보_월납보험료) 생보_월납보험료,
                sum(생보_환산) 생보_환산,
				sum(손보_건수) 손보_건수,
                sum(손보_월납화보험료) 손보_월납화보험료,
                sum(손보_초회보험료) 손보_초회보험료,
                sum(손보_월납보험료) 손보_월납보험료,
                sum(손보_환산) 손보_환산,
				sum(자동차_건수) 자동차_건수,
                sum(자동차_월납화보험료) 자동차_월납화보험료,
                sum(자동차_초회보험료) 자동차_초회보험료,
				sum(일반_건수) 일반_건수,
                sum(일반_월납화보험료) 일반_월납화보험료,
                sum(일반_초회보험료) 일반_초회보험료 
	    from    #tmp_실적결과 
	    where   지점명 is not null
	    group by 사업단명, 본부명, 지점명

    if @조회구분 ='센터' 	
	    insert into #최종결과(
                사원코드, 사원명, 직급명
                , 사업단명, 본부명, 지점명, 센터명, 팀명
                , 총건수, 총월납화보험료, 총초회보험료, 총보험료, 총환산
                , 생보_건수, 생보_월납화보험료, 생보_초회보험료, 생보_월납보험료, 생보_환산
                , 손보_건수, 손보_월납화보험료, 손보_초회보험료, 손보_월납보험료, 손보_환산
                , 자동차_건수, 자동차_월납화보험료, 자동차_초회보험료
                , 일반_건수, 일반_월납화보험료, 일반_초회보험료
        ) 
	    select  '' 사원코드,'' 사원명,'' 직급명, 사업단명, 본부명, 지점명, 센터명, '' 팀명,
		        sum(총건수) 총건수,
                sum(총월납화보험료) 총월납화보험료,
                sum(총초회보험료) 총초회보험료,
                sum(총보험료) 총보험료,
                sum(총환산) 총환산,
				sum(생보_건수) 생보_건수,
                sum(생보_월납화보험료) 생보_월납화보험료,
                sum(생보_초회보험료) 생보_초회보험료,
                sum(생보_월납보험료) 생보_월납보험료,
                sum(생보_환산) 생보_환산,
				sum(손보_건수) 손보_건수,
                sum(손보_월납화보험료) 손보_월납화보험료,
                sum(손보_초회보험료) 손보_초회보험료,
                sum(손보_월납보험료) 손보_월납보험료,
                sum(손보_환산) 손보_환산,
				sum(자동차_건수) 자동차_건수,
                sum(자동차_월납화보험료) 자동차_월납화보험료,
                sum(자동차_초회보험료) 자동차_초회보험료,
				sum(일반_건수) 일반_건수,
                sum(일반_월납화보험료) 일반_월납화보험료,
                sum(일반_초회보험료) 일반_초회보험료 
	    from    #tmp_실적결과 
	    where   센터명 is not null
	    group by 사업단명, 본부명, 지점명, 센터명 

    if @조회구분 ='팀' 	
	    insert into #최종결과(
                사원코드, 사원명, 직급명
                , 사업단명, 본부명, 지점명, 센터명, 팀명
                , 총건수, 총월납화보험료, 총초회보험료, 총보험료, 총환산
                , 생보_건수, 생보_월납화보험료, 생보_초회보험료, 생보_월납보험료, 생보_환산
                , 손보_건수, 손보_월납화보험료, 손보_초회보험료, 손보_월납보험료, 손보_환산
                , 자동차_건수, 자동차_월납화보험료, 자동차_초회보험료
                , 일반_건수, 일반_월납화보험료, 일반_초회보험료
        ) 
	    select  '' 사원코드,'' 사원명,'' 직급명, 사업단명, 본부명, 지점명, 센터명, 팀명,
		        sum(총건수) 총건수,
                sum(총월납화보험료) 총월납화보험료,
                sum(총초회보험료) 총초회보험료,
                sum(총보험료) 총보험료,
                sum(총환산) 총환산,
				sum(생보_건수) 생보_건수,
                sum(생보_월납화보험료) 생보_월납화보험료,
                sum(생보_초회보험료) 생보_초회보험료,
                sum(생보_월납보험료) 생보_월납보험료,
                sum(생보_환산) 생보_환산,
				sum(손보_건수) 손보_건수,
                sum(손보_월납화보험료) 손보_월납화보험료,
                sum(손보_초회보험료) 손보_초회보험료,
                sum(손보_월납보험료) 손보_월납보험료,
                sum(손보_환산) 손보_환산,
				sum(자동차_건수) 자동차_건수,
                sum(자동차_월납화보험료) 자동차_월납화보험료,
                sum(자동차_초회보험료) 자동차_초회보험료,
				sum(일반_건수) 일반_건수,
                sum(일반_월납화보험료) 일반_월납화보험료,
                sum(일반_초회보험료) 일반_초회보험료 
	    from    #tmp_실적결과 
	    where   팀명 is not null
	    group by 사업단명, 본부명, 지점명, 센터명 , 팀명

    --/// 순위구분에 따라...

    if @순위구분 = '총건수'
        select  ROW_NUMBER() OVER (ORDER BY 총건수 desc ) AS  순위, * 
        from    #최종결과  
        order by 총건수 desc

    if @순위구분 = '생보건수'
        select  ROW_NUMBER() OVER (ORDER BY 생보_건수 desc ) AS  순위, * 
        from    #최종결과  
        order by 생보_건수 desc
 
    if (@순위구분 = '손보건수' and @상품구분 in ('장기',''))
        select  ROW_NUMBER() OVER (ORDER BY 손보_건수 desc ) AS  순위, * 
        from    #최종결과  
        order by 손보_건수 desc

    if (@순위구분 = '손보건수' and @상품구분 ='자동차')
        select  ROW_NUMBER() OVER (ORDER BY 자동차_건수 desc ) AS  순위, * 
        from    #최종결과  
        order by 자동차_건수 desc

    if (@순위구분 = '손보건수' and @상품구분 ='일반')
        select  ROW_NUMBER() OVER (ORDER BY 일반_건수 desc ) AS  순위, * 
        from    #최종결과  
        order by 일반_건수 desc
     
    if @순위구분 = '총보험료'
        select  ROW_NUMBER() OVER (ORDER BY 총보험료 desc ) AS  순위, * 
        from    #최종결과  
        order by 총보험료 desc

    if @순위구분 = '생보보험료'
        select  ROW_NUMBER() OVER (ORDER BY 생보_초회보험료 desc ) AS  순위, * 
        from    #최종결과  
        order by 생보_초회보험료 desc

    if (@순위구분 = '손보보험료' and @상품구분 in ('장기',''))
        select  ROW_NUMBER() OVER (ORDER BY 손보_초회보험료 desc ) AS  순위, * 
        from    #최종결과  
        order by 손보_초회보험료 desc

    if (@순위구분 = '손보보험료' and @상품구분 = '자동차')
        select  ROW_NUMBER() OVER (ORDER BY 자동차_초회보험료 desc ) AS  순위, * 
        from    #최종결과  
        order by 자동차_초회보험료 desc

    if (@순위구분 = '손보보험료' and @상품구분 = '일반')
        select  ROW_NUMBER() OVER (ORDER BY 일반_초회보험료 desc ) AS  순위, * 
        from    #최종결과  
        order by 일반_초회보험료 desc

    -- 2025.04.03 추가
    if @순위구분 = '총월납화보험료'
        select  ROW_NUMBER() OVER (ORDER BY 총보험료 desc ) AS  순위, * 
        from    #최종결과  
        order by 총월납화보험료 desc

    if @순위구분 = '생보월납화보험료'
        select  ROW_NUMBER() OVER (ORDER BY 생보_초회보험료 desc ) AS  순위, * 
        from    #최종결과  
        order by 생보_월납화보험료 desc

    if (@순위구분 = '손보월납화보험료' and @상품구분 in ('장기',''))
        select  ROW_NUMBER() OVER (ORDER BY 손보_월납화보험료 desc ) AS  순위, * 
        from    #최종결과  
        order by 손보_월납화보험료 desc

    if (@순위구분 = '손보월납화보험료' and @상품구분 = '자동차')
        select  ROW_NUMBER() OVER (ORDER BY 자동차_월납화보험료 desc ) AS  순위, * 
        from    #최종결과  
        order by 자동차_월납화보험료 desc

    if (@순위구분 = '손보월납화보험료' and @상품구분 = '일반')
        select  ROW_NUMBER() OVER (ORDER BY 일반_월납화보험료 desc ) AS  순위, * 
        from    #최종결과  
        order by 일반_월납화보험료 desc


   SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
