

-- ==================================================
-- Author:		임준용
-- Create date: 2017-01-18
-- Description:	자동차 계약 수납/배서 조회

-- select * from 자동차_계약마스터
-- select * from 자동차_수납
-- select * from 자동차_배서
-- select * from gasys.dbo.자동차_공용코드

-- exec P_자동차_계약마스터_수납_배서현황 '20200501' ,'99991231', '','', '조직','','0000000001'
-- exec P_자동차_계약마스터_수납_배서현황 '20160101' ,'99991231', '','', '전체','130824', ''
-- ==================================================
CREATE PROCEDURE [dbo].[P_자동차_계약마스터_수납_배서현황]
    @시작일자      varchar(10) = ''
    ,@종료일자     varchar(10) = ''
    ,@수납배서구분 varchar(10) = '' -- '':전체, 수납:수납만, 배서:배서만
    ,@보험사코드   varchar(20) = ''
    ,@사원구분     varchar(15) = '' -- 전체, 수금사원, 설계사원, 조직
    ,@사원코드     varchar(15) = ''
    ,@점포코드     varchar(15) = ''
AS
BEGIN
    SET NOCOUNT ON;

    create table #기초데이터(
        구분       varchar(20)
        ,계약번호  numeric(18,0)
        ,수납구분  varchar(10)
        ,배서구분  varchar(10)
        ,회차      varchar(5)
        ,보험료    numeric(18,0)
        ,영수일자  varchar(10)
        ,등록자    varchar(15)
    )
	/*
	declare @max_조회기간  int;
	declare @MSG           varchar(100);
	 
	select @max_조회기간 = datediff(m,@시작일자,@종료일자)
	if (@max_조회기간 > 12 )
	BEGIN
			SET @MSG = '13개월 이상 자료조회는 시스템 운영상 불가능 합니다.';

			RAISERROR(@MSG,16,-1)
			RETURN
	END
	*/


    -- 1. 수납 데이터 생성
    insert into #기초데이터(
        구분 ,계약번호 ,수납구분 ,회차 ,보험료 ,영수일자 ,등록자
    )
    select  '수납' as 구분
            ,a.계약번호
            --,(select 상세명칭 from gasys.dbo.자동차_공용코드 where 대표코드 = '00025' and 상세코드 = 수납구분) as 수납구분
			, b.상세명칭 as 수납구분
            ,convert(varchar(5),회차) as 회차
            ,a.보험료 ,영수일자 , a.등록자
    from    자동차_수납 (nolock) a
	
            inner join 자동차_계약마스터 b2 (nolock) on a.계약번호 = b2.계약번호
            inner join 사원마스터v c (nolock) on b2.수금사원코드 = c.사원코드
			inner join F_ORG_TopDown(@점포코드) as OG on c.직상점포코드 = OG.점포코드

	        left outer join gasys.dbo.자동차_공용코드 b (nolock) on a.수납구분 = b.상세코드 and b.대표코드 ='00025'
    where   영수일자 between @시작일자 and @종료일자

    -- 2. 배서 데이터 생성
    insert into #기초데이터(
        구분 ,계약번호 ,배서구분 ,보험료 ,영수일자 ,등록자
    )
    select  '배서' as 구분
            ,a.계약번호
           -- ,(select 상세명칭 from gasys.dbo.자동차_공용코드 where 대표코드 = '00028' and 상세코드 = 배서구분) as 배서구분
		   , b.상세명칭 as 배서구분
            ,a.보험료 ,영수일자 , a.등록자
    from    자동차_배서 (nolock) a
	         inner join 자동차_계약마스터 b2 (nolock) on a.계약번호 = b2.계약번호
            inner join 사원마스터v c (nolock) on b2.수금사원코드 = c.사원코드
			inner join F_ORG_TopDown(@점포코드) as OG on c.직상점포코드 = OG.점포코드
	 left outer join gasys.dbo.자동차_공용코드 b (nolock) on a.배서구분 = b.상세코드 and b.대표코드 ='00028'
    where   영수일자 between @시작일자 and @종료일자

    -- 3.수납배서현황 데이터 생성
    select  a.구분
            ,d.nm_code as 보험사명
            ,b.증권번호 ,b.계약일자 ,b.보험시작일자 ,b.보험종료일자 ,b.차량번호
            ,b.피보험자명 ,a.영수일자 ,a.회차 ,a.보험료 ,a.수납구분 ,a.배서구분,b.계약자명
            
            --,(select 상세명칭 from gasys.dbo.자동차_공용코드 (nolock) where 대표코드 = '00024' and 상세코드 = b.물건구분) as 물건구분
			, CM.상세명칭 as 물건구분
           -- ,(select 상세명칭 from gasys.dbo.자동차_공용코드 (nolock) where 대표코드 = '00019' and 상세코드 = b.보험종목) as 보험종목명
			, CM2.상세명칭 as 보험종목명
            ,b.수금사원코드 ,c.사원명 as 수금사원명
            ,c.사업단 as 사업단코드 ,c.사업단명
            ,c.본부 as 본부코드 ,c.본부명
            ,c.지점 as 지점코드 ,isnull(c.지점명,'') as 지점명
            ,c.센터 as 센터코드 ,isnull(c.센터명,'') as 센터명
            ,c.팀 as 팀코드 ,isnull(c.팀명,'') as 팀명
            ,c.직상점포코드
            
            ,a.등록자 as 입력사원코드  --, (select 사원명 from 사원마스터v (nolock) where 사원코드 = a.등록자) as 입력사원명
			,CM3.사원명 as 입력사원명
    into    #수납배서현황
    from    #기초데이터 a
            inner join 자동차_계약마스터 b (nolock) on a.계약번호 = b.계약번호
            inner join 사원마스터v c (nolock) on b.수금사원코드 = c.사원코드
			inner join F_ORG_TopDown(@점포코드) as OG on c.직상점포코드 = OG.점포코드
            inner join sy_hrcode d (nolock) on b.보험사코드 = d.cd_code and cl_code = 'IS01'			
			left outer join gasys.dbo.자동차_공용코드 CM (nolock) on b.물건구분 = CM.상세코드 and CM.대표코드 ='00024'
			left outer join gasys.dbo.자동차_공용코드 CM2 (nolock) on b.보험종목 = CM2.상세코드 and CM2.대표코드 ='00019'
			left outer join 사원마스터v CM3(nolock) on a.등록자 = CM3.사원코드 
    where   a.구분 like @수납배서구분+'%'
    and     b.보험사코드 like @보험사코드+'%'

    -- 4.결과
    if @사원구분 = '수금사원'
    begin
        select  구분 ,보험사명 ,증권번호 ,계약일자 ,보험시작일자 ,보험종료일자
                ,차량번호 ,피보험자명,영수일자 ,회차 ,보험료 ,수납구분
                ,배서구분,계약자명,물건구분,보험종목명,수금사원코드 ,수금사원명
                ,입력사원코드,입력사원명,사업단코드,사업단명,본부코드,본부명
                ,지점코드,지점명,센터코드,센터명,팀코드,팀명
        from    #수납배서현황
        where   수금사원코드 = @사원코드
        order by 영수일자 desc
    end

    if @사원구분 = '설계사원'
    begin
        select  구분 ,보험사명 ,증권번호 ,계약일자 ,보험시작일자 ,보험종료일자
                ,차량번호 ,피보험자명,영수일자 ,회차 ,보험료 ,수납구분
                ,배서구분,계약자명,물건구분,보험종목명,수금사원코드 ,수금사원명
                ,입력사원코드,입력사원명,사업단코드,사업단명,본부코드,본부명
                ,지점코드,지점명,센터코드,센터명,팀코드,팀명
        from    #수납배서현황
        where   입력사원코드 = @사원코드
        order by 영수일자 desc
    end

    if @사원구분 = '전체'
    begin
        select  구분 ,보험사명 ,증권번호 ,계약일자 ,보험시작일자 ,보험종료일자
                ,차량번호 ,피보험자명,영수일자 ,회차 ,보험료 ,수납구분
                ,배서구분,계약자명,물건구분,보험종목명,수금사원코드 ,수금사원명
                ,입력사원코드,입력사원명,사업단코드,사업단명,본부코드,본부명
                ,지점코드,지점명,센터코드,센터명,팀코드,팀명
        from    #수납배서현황
        where   @사원코드 in(수금사원코드,입력사원코드)
        order by 영수일자 desc
    end

    if @사원구분 = '조직'
    begin
        select  a.구분 ,a.보험사명 ,a.증권번호 ,a.계약일자 ,a.보험시작일자 ,a.보험종료일자
                ,a.차량번호 ,a.피보험자명,a.영수일자 ,a.회차 ,a.보험료 ,a.수납구분
                ,a.배서구분,a.계약자명,a.물건구분,a.보험종목명,a.수금사원코드 ,a.수금사원명
                ,a.입력사원코드,a.입력사원명,a.사업단코드,a.사업단명,a.본부코드,a.본부명
                ,a.지점코드,a.지점명,a.센터코드,a.센터명,a.팀코드,a.팀명
        from    #수납배서현황 as a
        inner join
                F_ORG_TopDown(@점포코드) as b
        on      a.직상점포코드 = b.점포코드
        order by 영수일자 desc
    end
END


