

-- ==================================================
-- Author:		임준용
-- Create date: 2017-09-06
-- Description:	자동차 비교견적 현황 조회

-- exec P_자동차_비교견적_현황조회 '', '견적일자', '20000101' ,'99991231' ,'' ,'' ,'' ,''

-- select * from 자동차비교견적

-- ==================================================
CREATE PROCEDURE [dbo].[P_자동차_비교견적_현황조회]
    @기준일자     Varchar(15) = '' -- 견적일자:비교견적을 등록한 일자를 기준으로 조회, 보험기간:보험시작일자를 기준으로 조회
    ,@시작일자     Varchar(10) = ''
    ,@종료일자     Varchar(10) = ''
    ,@점포코드     Varchar(10) = ''
    ,@수금사원코드 Varchar(15) = ''
    ,@보험종목     Varchar(20) = ''
    ,@검색구분     varchar(30) = ''
	,@검색조건	   Varchar(100) = ''
AS
BEGIN
    SET NOCOUNT ON;

    set @보험종목 = case when @보험종목 in('','전체','00000') then '%' else @보험종목 end

    create table #결과(
        차량번호              varchar(20)
        ,비교견적일자         varchar(10)
        ,비교견적번호         varchar(5)
        ,보험종목             varchar(50)
        ,설계사원코드         varchar(20)
        ,설계사원명           varchar(50)
        ,수금사원코드         varchar(20)
        ,수금사원명           varchar(50)
        ,피보험자명           varchar(50)
        ,피보험자번호         varchar(50)
        ,보험시작일자         varchar(10)
        ,보험종료일자         varchar(10)
        ,가입경력             varchar(50)
        ,법규위반             varchar(50)
        ,할인할증             varchar(50)
        ,특별할증_1           varchar(50)
        ,특별할증_2           varchar(50)
        ,사고건수_3년간       varchar(50)
        ,사고건수_3년간_명칭  varchar(50)
        ,사고점수_1년간       varchar(50)
        ,사고점수_3년간       varchar(50)
        ,차량가입경력         varchar(50)
        ,그외_보유차량        varchar(50)
        ,자녀할인특약         varchar(50)
        ,차량구분             varchar(20)
        ,년도                 varchar(6)
        ,차량분기             varchar(2)
        ,차량코드             varchar(20)
        ,연식                 varchar(15)
        ,등급                 varchar(30)
        ,CC                   varchar(20)
        ,톤_탑승자수          varchar(20)
        ,차량종류             varchar(100)
        ,차량명               varchar(50)
        ,차량가액             numeric(18,0)
        ,부속품가액           numeric(18,0)
        ,차량합계             numeric(18,0)
        ,일부가액             numeric(18,0)
        ,구입형태             varchar(50)
        ,지정1인번호          varchar(20)
        ,지정1인명            varchar(50)
        ,최저운전자번호       varchar(20)
        ,최저운전자명         varchar(50)
        ,배우자번호           varchar(20)
        ,배우자명             varchar(50)
        ,설계상태             varchar(20)
        ,기타                 varchar(100)
        ,연령한정             varchar(50)
        ,운전자한정           varchar(50)
        ,대인2                varchar(50)
        ,대물배상             varchar(50)
        ,자손자상_구분        varchar(50)
        ,자손자상             varchar(50)
        ,무보험차             varchar(50)
        ,자차손해             varchar(50)
        ,물적할증             varchar(50)
        ,긴급출동             varchar(50)
        ,마일리지할인         varchar(20)
        ,연간주행거리         varchar(20)
        ,현재주행거리         varchar(20)
        ,분납                 varchar(20)
        ,사업단명             varchar(100)
        ,본부명               varchar(100)
        ,지점명               varchar(100)
        ,센터명               varchar(100)
        ,팀명                 varchar(100)
        ,시스템일자           datetime
    )

    -- 1. 기초데이터 생성 ---------------------------------------------------------
    if @기준일자 = '견적일자'
    begin
        insert into #결과(
            차량번호 ,비교견적일자 ,비교견적번호         
            ,보험종목
            ,설계사원코드 ,설계사원명
            ,수금사원코드 ,수금사원명 ,피보험자명
            ,피보험자번호         
            ,보험시작일자 ,보험종료일자
            ,가입경력
            ,법규위반
            ,할인할증 ,특별할증_1 ,특별할증_2           
            ,사고건수_3년간 ,사고건수_3년간_명칭  
            ,사고점수_1년간
            ,사고점수_3년간
            ,차량가입경력
            ,그외_보유차량
            ,자녀할인특약
            ,차량구분 ,년도 ,차량분기 ,차량코드 ,연식 ,등급 ,CC ,톤_탑승자수
            ,차량종류             
            ,차량명 ,차량가액 ,부속품가액 ,차량합계 ,일부가액
            ,구입형태             
            ,지정1인번호 ,지정1인명 ,최저운전자번호 ,최저운전자명 ,배우자번호 ,배우자명
            ,설계상태             
            ,기타                 
            ,연령한정
            ,운전자한정
            ,대인2
            ,대물배상
            ,자손자상_구분
            ,자손자상
            ,무보험차
            ,자차손해
            ,물적할증
            ,긴급출동
            ,마일리지할인
            ,연간주행거리
            ,현재주행거리
            ,분납
            ,사업단명 ,본부명 ,지점명 ,센터명 ,팀명 ,시스템일자
        )
        select  a.차량번호 ,a.비교견적일자 ,a.비교견적번호
                ,isnull((select 상세명칭 from gasys.dbo.자동차_공용코드 where 대표코드 = '00019' and 상세코드 = a.보험종목), '') as 보험종목
                ,a.담당 as 설계사원코드 ,isnull((select 사원명 from 사원마스터v (nolock) where 사원코드 = a.담당), '') as 설계사원명
                ,a.수금사원코드 ,b.사원명 as 수금사원명 ,a.피보험자명
                ,case a.보험종목 when '3'
                    then left(a.피보험자번호, 3)+'-**-*****'
                    else left(a.피보험자번호, 6)+'-'+substring(a.피보험자번호, 7 ,1)+'******'
                end as 피보험자번호
                ,a.보험시작일자 ,a.보험종료일자
                ,(select 상세명칭 from gasys.dbo.자동차_공용코드 where 대표코드 = '00020' and 상세코드 = a.가입경력) as 가입경력
                ,(select 상세코드+' ('+구분1+')' from gasys.dbo.자동차_공용코드 where 대표코드 = '00006' and 상세코드 = a.법규위반) as 법규위반
                ,a.할인할증 ,a.특별할증_1 ,a.특별할증_2
                ,a.사고건수_3년간 ,(select 상세명칭 from gasys.dbo.자동차_공용코드 where 대표코드 = '00021' and 상세코드 = a.사고건수_3년간) as 사고건수_3년간_명칭
                ,case
                    when a.사고점수_1년간 = '1' and a.사고건수_3년간 in('B00', 'C00', 'D00', 'N') then '없음'
                    when a.사고점수_1년간 = '2' then '0.5점 초과'
                    else '0.5점 이하'
                end as 사고점수_1년간
                ,case
                    when a.사고점수_3년간 = '1' and a.사고건수_3년간 in('N', 'ZZZ') then '없음'
                    when a.사고점수_3년간 = '2' then '0.5점 초과'
                    else '0.5점 이하'
                end as 사고점수_3년간
                ,(select 상세명칭 from gasys.dbo.자동차_공용코드 where 대표코드 = '00029' and 상세코드 = a.차량가입경력) as 차량가입경력
                ,case a.그외_보유차량
                    when '2' then '승용, 업무용소형'
                    when '3' then '승합,화물'
                    else '없음'
                end as 그외_보유차량
                ,case when a.자녀할인특약 = '1' then '가입' else '미가입' end as 자녀할인특약
                ,a.차량구분 ,a.년도 ,a.차량분기 ,a.차량코드 ,a.연식 ,a.등급 ,a.CC ,a.톤_탑승자수
                ,(select 상세명칭 from gasys.dbo.자동차_공용코드 (nolock) where 대표코드 = '00001' and 상세코드 = a.차종코드) as 차량종류
                ,a.차량명 ,a.차량가액 ,a.부속품가액 ,a.차량합계, a.일부가액
                ,case when a.구입형태 = '1' then '신차구입' else '중고차구입' end as 구입형태
                ,left(a.지정1인번호,7) as 지정1인번호 ,a.지정1인명
                ,left(a.최저운전자번호,7) as 최저운전자번호 ,a.최저운전자명
                ,left(a.배우자번호,7) as 배우자번호 ,a.배우자명
                ,(select 상세명칭 from gasys.dbo.자동차_공용코드 (nolock) where 대표코드 = '00026' and 상세코드 = a.설계상태) as 설계상태
                ,a.기타
                ,(select 상세명칭 from gasys.dbo.자동차_공용코드 (nolock) where 대표코드 = '00017' and 상세코드 = a.연령한정) as 연령한정
                ,(select 상세명칭 from gasys.dbo.자동차_공용코드 (nolock) where 대표코드 = '00018' and 상세코드 = a.운전자한정) as 운전자한정
                ,(select 상세명칭 from gasys.dbo.자동차_공용코드 (nolock) where 대표코드 = '00011' and 상세코드 = a.대인2) as 대인2
                ,(select 상세명칭 from gasys.dbo.자동차_공용코드 (nolock) where 대표코드 = '00012' and 상세코드 = a.대물배상) as 대물배상
                ,(select 구분1 from gasys.dbo.자동차_공용코드 (nolock) where 대표코드 = '00013' and 상세코드 = a.자손자상) as 자손자상_구분
                ,(select 상세명칭 from gasys.dbo.자동차_공용코드 (nolock) where 대표코드 = '00013' and 상세코드 = a.자손자상) as 자손자상
                ,(select 상세명칭 from gasys.dbo.자동차_공용코드 (nolock) where 대표코드 = '00014' and 상세코드 = a.무보험차) as 무보험차
                ,(select 상세명칭 from gasys.dbo.자동차_공용코드 (nolock) where 대표코드 = '00015' and 상세코드 = a.자차손해) as 자차손해
                ,(select 상세명칭 from gasys.dbo.자동차_공용코드 (nolock) where 대표코드 = '00008' and 상세코드 = a.물적할증) as 물적할증
                ,(select 상세명칭 from gasys.dbo.자동차_공용코드 (nolock) where 대표코드 = '00016' and 상세코드 = a.긴급출동) as 긴급출동
                ,(select 상세명칭 from gasys.dbo.자동차_공용코드 (nolock) where 대표코드 = '00009' and 상세코드 = a.마일리지할인) as 마일리지할인
                ,(select 상세명칭 from gasys.dbo.자동차_공용코드 (nolock) where 대표코드 = '00010' and 상세코드 = a.연간주행거리) as 연간주행거리
                ,a.현재주행거리
                ,(select 상세명칭 from gasys.dbo.자동차_공용코드 (nolock) where 대표코드 = '00007' and 상세코드 = a.분납) as 분납
                ,b.사업단명, b.본부명 ,isnull(b.지점명, '') as 지점명 ,isnull(b.센터명, '') as 센터명 ,isnull(b.팀명, '') as 팀명 ,a.시스템일자
        from    자동차비교견적 as a (nolock)
        inner join
                사원마스터v as b
        on      a.수금사원코드 = b.사원코드
        inner join
                F_ORG_TopDown(@점포코드) as c
        on      b.직상점포코드 = c.점포코드
        where   비교견적일자 between @시작일자 and @종료일자
        and     a.수금사원코드 like @수금사원코드 + '%'
        and     a.보험종목 like @보험종목
    end
    else
    begin
        insert into #결과(
            차량번호 ,비교견적일자 ,비교견적번호         
            ,보험종목
            ,설계사원코드 ,설계사원명
            ,수금사원코드 ,수금사원명 ,피보험자명
            ,피보험자번호         
            ,보험시작일자 ,보험종료일자
            ,가입경력
            ,법규위반
            ,할인할증 ,특별할증_1 ,특별할증_2           
            ,사고건수_3년간 ,사고건수_3년간_명칭  
            ,사고점수_1년간
            ,사고점수_3년간
            ,차량가입경력
            ,그외_보유차량
            ,자녀할인특약
            ,차량구분 ,년도 ,차량분기 ,차량코드 ,연식 ,등급 ,CC ,톤_탑승자수
            ,차량종류             
            ,차량명 ,차량가액 ,부속품가액 ,차량합계 ,일부가액
            ,구입형태             
            ,지정1인번호 ,지정1인명 ,최저운전자번호 ,최저운전자명 ,배우자번호 ,배우자명
            ,설계상태             
            ,기타                 
            ,연령한정
            ,운전자한정
            ,대인2
            ,대물배상
            ,자손자상_구분
            ,자손자상
            ,무보험차
            ,자차손해
            ,물적할증
            ,긴급출동
            ,마일리지할인
            ,연간주행거리
            ,현재주행거리
            ,분납
            ,사업단명 ,본부명 ,지점명 ,센터명 ,팀명 ,시스템일자
        )
        select  a.차량번호 ,a.비교견적일자 ,a.비교견적번호
                ,isnull((select 상세명칭 from gasys.dbo.자동차_공용코드 where 대표코드 = '00019' and 상세코드 = a.보험종목), '') as 보험종목
                ,a.담당 as 설계사원코드 ,isnull((select 사원명 from 사원마스터v (nolock) where 사원코드 = a.담당), '') as 설계사원명
                ,a.수금사원코드 ,b.사원명 as 수금사원명 ,a.피보험자명
                ,case a.보험종목 when '3'
                    then left(a.피보험자번호, 3)+'-**-*****'
                    else left(a.피보험자번호, 6)+'-'+substring(a.피보험자번호, 7 ,1)+'******'
                end as 피보험자번호
                ,a.보험시작일자 ,a.보험종료일자
                ,(select 상세명칭 from gasys.dbo.자동차_공용코드 where 대표코드 = '00020' and 상세코드 = a.가입경력) as 가입경력
                ,(select 상세코드+' ('+구분1+')' from gasys.dbo.자동차_공용코드 where 대표코드 = '00006' and 상세코드 = a.법규위반) as 법규위반
                ,a.할인할증 ,a.특별할증_1 ,a.특별할증_2
                ,a.사고건수_3년간 ,(select 상세명칭 from gasys.dbo.자동차_공용코드 where 대표코드 = '00021' and 상세코드 = a.사고건수_3년간) as 사고건수_3년간_명칭
                ,case
                    when a.사고점수_1년간 = '1' and a.사고건수_3년간 in('B00', 'C00', 'D00', 'N') then '없음'
                    when a.사고점수_1년간 = '2' then '0.5점 초과'
                    else '0.5점 이하'
                end as 사고점수_1년간
                ,case
                    when a.사고점수_3년간 = '1' and a.사고건수_3년간 in('N', 'ZZZ') then '없음'
                    when a.사고점수_3년간 = '2' then '0.5점 초과'
                    else '0.5점 이하'
                end as 사고점수_3년간
                ,(select 상세명칭 from gasys.dbo.자동차_공용코드 where 대표코드 = '00029' and 상세코드 = a.차량가입경력) as 차량가입경력
                ,case a.그외_보유차량
                    when '2' then '승용, 업무용소형'
                    when '3' then '승합,화물'
                    else '없음'
                end as 그외_보유차량
                ,case when a.자녀할인특약 = '1' then '가입' else '미가입' end as 자녀할인특약
                ,a.차량구분 ,a.년도 ,a.차량분기 ,a.차량코드 ,a.연식 ,a.등급 ,a.CC ,a.톤_탑승자수
                ,(select 상세명칭 from gasys.dbo.자동차_공용코드 (nolock) where 대표코드 = '00001' and 상세코드 = a.차종코드) as 차량종류
                ,a.차량명 ,a.차량가액 ,a.부속품가액 ,a.차량합계, a.일부가액
                ,case when a.구입형태 = '1' then '신차구입' else '중고차구입' end as 구입형태
                ,left(a.지정1인번호,7) as 지정1인번호 ,a.지정1인명
                ,left(a.최저운전자번호,7) as 최저운전자번호 ,a.최저운전자명
                ,left(a.배우자번호,7) as 배우자번호 ,a.배우자명
                ,(select 상세명칭 from gasys.dbo.자동차_공용코드 (nolock) where 대표코드 = '00026' and 상세코드 = a.설계상태) as 설계상태
                ,a.기타
                ,(select 상세명칭 from gasys.dbo.자동차_공용코드 (nolock) where 대표코드 = '00017' and 상세코드 = a.연령한정) as 연령한정
                ,(select 상세명칭 from gasys.dbo.자동차_공용코드 (nolock) where 대표코드 = '00018' and 상세코드 = a.운전자한정) as 운전자한정
                ,(select 상세명칭 from gasys.dbo.자동차_공용코드 (nolock) where 대표코드 = '00011' and 상세코드 = a.대인2) as 대인2
                ,(select 상세명칭 from gasys.dbo.자동차_공용코드 (nolock) where 대표코드 = '00012' and 상세코드 = a.대물배상) as 대물배상
                ,(select 구분1 from gasys.dbo.자동차_공용코드 (nolock) where 대표코드 = '00013' and 상세코드 = a.자손자상) as 자손자상_구분
                ,(select 상세명칭 from gasys.dbo.자동차_공용코드 (nolock) where 대표코드 = '00013' and 상세코드 = a.자손자상) as 자손자상
                ,(select 상세명칭 from gasys.dbo.자동차_공용코드 (nolock) where 대표코드 = '00014' and 상세코드 = a.무보험차) as 무보험차
                ,(select 상세명칭 from gasys.dbo.자동차_공용코드 (nolock) where 대표코드 = '00015' and 상세코드 = a.자차손해) as 자차손해
                ,(select 상세명칭 from gasys.dbo.자동차_공용코드 (nolock) where 대표코드 = '00008' and 상세코드 = a.물적할증) as 물적할증
                ,(select 상세명칭 from gasys.dbo.자동차_공용코드 (nolock) where 대표코드 = '00016' and 상세코드 = a.긴급출동) as 긴급출동
                ,(select 상세명칭 from gasys.dbo.자동차_공용코드 (nolock) where 대표코드 = '00009' and 상세코드 = a.마일리지할인) as 마일리지할인
                ,(select 상세명칭 from gasys.dbo.자동차_공용코드 (nolock) where 대표코드 = '00010' and 상세코드 = a.연간주행거리) as 연간주행거리
                ,a.현재주행거리
                ,(select 상세명칭 from gasys.dbo.자동차_공용코드 (nolock) where 대표코드 = '00007' and 상세코드 = a.분납) as 분납
                ,b.사업단명, b.본부명 ,isnull(b.지점명, '') as 지점명 ,isnull(b.센터명, '') as 센터명 ,isnull(b.팀명, '') as 팀명 ,a.시스템일자
        from    자동차비교견적 as a (nolock)
        inner join
                사원마스터v as b
        on      a.수금사원코드 = b.사원코드
        inner join
                F_ORG_TopDown(@점포코드) as c
        on      b.직상점포코드 = c.점포코드
        where   보험시작일자 between @시작일자 and @종료일자
        and     a.수금사원코드 like @수금사원코드 + '%'
        and     a.보험종목 like @보험종목
    end -- End of if-else : 기초데이터 생성

    -- 2. @검색구분에 따른 조회 ----------------------------------------------
    if @검색구분 = '' begin
        select  차량번호 ,비교견적일자 ,비교견적번호
                ,보험종목
                ,설계사원코드 ,설계사원명
                ,수금사원코드 ,수금사원명 ,피보험자명
                ,피보험자번호
                ,보험시작일자 ,보험종료일자
                ,가입경력
                ,법규위반
                ,할인할증 ,특별할증_1 ,특별할증_2
                ,사고건수_3년간 ,사고건수_3년간_명칭
                ,사고점수_1년간
                ,사고점수_3년간
                ,차량가입경력
                ,그외_보유차량
                ,자녀할인특약
                ,차량구분 ,년도 ,차량분기 ,차량코드 ,연식 ,등급 ,CC ,톤_탑승자수
                ,차량종류
                ,차량명 ,차량가액 ,부속품가액 ,차량합계, 일부가액
                ,구입형태
                ,지정1인번호 ,지정1인명 ,최저운전자번호 ,최저운전자명 ,배우자번호 ,배우자명
                ,설계상태
                ,기타
                ,연령한정
                ,운전자한정
                ,대인2
                ,대물배상
                ,자손자상_구분
                ,자손자상
                ,무보험차
                ,자차손해
                ,물적할증
                ,긴급출동
                ,마일리지할인
                ,연간주행거리
                ,현재주행거리
                ,분납
                ,사업단명 ,본부명 ,지점명 ,센터명 ,팀명
        from    #결과
        order by 시스템일자 desc
    end -- End of if
    
    if @검색구분 = '차량번호' begin
        select  차량번호 ,비교견적일자 ,비교견적번호
                ,보험종목
                ,설계사원코드 ,설계사원명
                ,수금사원코드 ,수금사원명 ,피보험자명
                ,피보험자번호
                ,보험시작일자 ,보험종료일자
                ,가입경력
                ,법규위반
                ,할인할증 ,특별할증_1 ,특별할증_2
                ,사고건수_3년간 ,사고건수_3년간_명칭
                ,사고점수_1년간
                ,사고점수_3년간
                ,차량가입경력
                ,그외_보유차량
                ,자녀할인특약
                ,차량구분 ,년도 ,차량분기 ,차량코드 ,연식 ,등급 ,CC ,톤_탑승자수
                ,차량종류
                ,차량명 ,차량가액 ,부속품가액 ,차량합계, 일부가액
                ,구입형태
                ,지정1인번호 ,지정1인명 ,최저운전자번호 ,최저운전자명 ,배우자번호 ,배우자명
                ,설계상태
                ,기타
                ,연령한정
                ,운전자한정
                ,대인2
                ,대물배상
                ,자손자상_구분
                ,자손자상
                ,무보험차
                ,자차손해
                ,물적할증
                ,긴급출동
                ,마일리지할인
                ,연간주행거리
                ,현재주행거리
                ,분납
                ,사업단명 ,본부명 ,지점명 ,센터명 ,팀명
        from    #결과
        where   차량번호 like '%'+@검색조건+'%'
        order by 시스템일자 desc
    end -- End of if

    if @검색구분 = '피보험자번호' begin
        select  차량번호 ,비교견적일자 ,비교견적번호
                ,보험종목
                ,설계사원코드 ,설계사원명
                ,수금사원코드 ,수금사원명 ,피보험자명
                ,피보험자번호
                ,보험시작일자 ,보험종료일자
                ,가입경력
                ,법규위반
                ,할인할증 ,특별할증_1 ,특별할증_2
                ,사고건수_3년간 ,사고건수_3년간_명칭
                ,사고점수_1년간
                ,사고점수_3년간
                ,차량가입경력
                ,그외_보유차량
                ,자녀할인특약
                ,차량구분 ,년도 ,차량분기 ,차량코드 ,연식 ,등급 ,CC ,톤_탑승자수
                ,차량종류
                ,차량명 ,차량가액 ,부속품가액 ,차량합계, 일부가액
                ,구입형태
                ,지정1인번호 ,지정1인명 ,최저운전자번호 ,최저운전자명 ,배우자번호 ,배우자명
                ,설계상태
                ,기타
                ,연령한정
                ,운전자한정
                ,대인2
                ,대물배상
                ,자손자상_구분
                ,자손자상
                ,무보험차
                ,자차손해
                ,물적할증
                ,긴급출동
                ,마일리지할인
                ,연간주행거리
                ,현재주행거리
                ,분납
                ,사업단명 ,본부명 ,지점명 ,센터명 ,팀명
        from    #결과
        where   피보험자번호 = @검색조건
        order by 시스템일자 desc
    end -- End of if

    if @검색구분 = '피보험자명' begin
        select  차량번호 ,비교견적일자 ,비교견적번호
                ,보험종목
                ,설계사원코드 ,설계사원명
                ,수금사원코드 ,수금사원명 ,피보험자명
                ,피보험자번호
                ,보험시작일자 ,보험종료일자
                ,가입경력
                ,법규위반
                ,할인할증 ,특별할증_1 ,특별할증_2
                ,사고건수_3년간 ,사고건수_3년간_명칭
                ,사고점수_1년간
                ,사고점수_3년간
                ,차량가입경력
                ,그외_보유차량
                ,자녀할인특약
                ,차량구분 ,년도 ,차량분기 ,차량코드 ,연식 ,등급 ,CC ,톤_탑승자수
                ,차량종류
                ,차량명 ,차량가액 ,부속품가액 ,차량합계, 일부가액
                ,구입형태
                ,지정1인번호 ,지정1인명 ,최저운전자번호 ,최저운전자명 ,배우자번호 ,배우자명
                ,설계상태
                ,기타
                ,연령한정
                ,운전자한정
                ,대인2
                ,대물배상
                ,자손자상_구분
                ,자손자상
                ,무보험차
                ,자차손해
                ,물적할증
                ,긴급출동
                ,마일리지할인
                ,연간주행거리
                ,현재주행거리
                ,분납
                ,사업단명 ,본부명 ,지점명 ,센터명 ,팀명
        from    #결과
        where   피보험자명 like '%' + @검색조건 + '%'
        order by 시스템일자 desc
    end -- End of if
END


