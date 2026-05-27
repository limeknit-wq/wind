

-- ==================================================
-- Author:		임준용
-- Create date: 2016-12-02
-- Description:	자동차 비교견적 출력(레포팅툴)

-- exec P_자동차_비교견적_출력 '입력정보','02어5055','20160826','26'
-- exec P_자동차_비교견적_출력 '견적결과','02어5055','20160826','26'

-- exec P_자동차_비교견적_출력 '견적결과','56도5605','20161021','9'

-- select * from 자동차비교견적 where 차량번호 = '56도5605'

-- select * from 자동차비교견적 where 차량번호 = '30오7207'
-- ==================================================
CREATE PROCEDURE [dbo].[P_자동차_비교견적_출력]
    @구분          Varchar(20) = ''
    ,@차량번호	   Varchar(20) = ''
    ,@비교견적일자 Varchar(10) = ''
    ,@비교견적번호 Varchar(5) = ''
AS
BEGIN
    SET NOCOUNT ON;

    if @구분 = '입력정보'
    begin
        select  차량번호
                ,left(a.비교견적일자, 4)+'-'+substring(a.비교견적일자, 5, 2)+'-'+right(a.비교견적일자, 2) as 비교견적일자
                ,(select 상세명칭 from gasys.dbo.자동차_공용코드 (nolock) where 대표코드 = '00019' and 상세코드 = a.보험종목) as 보험종목
                ,left(a.보험시작일자, 4)+'-'+substring(a.보험시작일자, 5, 2)+'-'+right(a.보험시작일자, 2) as 보험시작일자
                ,left(보험종료일자, 4)+'-'+substring(a.보험종료일자, 5, 2)+'-'+right(a.보험종료일자, 2) as 보험종료일자
                ,case a.보험종목 when '3'
                    then left(a.피보험자번호, 3)+'-**-*****'
                    else left(a.피보험자번호, 6)+'-'+substring(a.피보험자번호, 7 ,1)+'******'
                end as 피보험자번호
                ,a.피보험자명
                ,(select 상세명칭 from gasys.dbo.자동차_공용코드 where 대표코드 = '00020' and 상세코드 = a.가입경력) as 가입경력
                ,(select 상세코드+' ('+구분1+')' from gasys.dbo.자동차_공용코드 (nolock) where 대표코드 = '00006' and 상세코드 = a.법규위반) as 법규위반
                ,a.할인할증
                ,a.특별할증_1+', '+a.특별할증_2  as 특별할증
                ,a.사고건수_3년간 ,(select 상세명칭 from gasys.dbo.자동차_공용코드 (nolock) where 대표코드 = '00021' and 상세코드 = a.사고건수_3년간) as 사고건수_3년간_명칭
                ,case
                    when a.사고점수_1년간 in('','1') and isnull(a.사고건수_3년간,'') in('','B00', 'C00', 'D00', 'N', 'ZZZ','N3')
                        then '없음'
                    when a.사고점수_1년간 = '2'
                        then '0.5점 초과'
                    else '0.5점 이하'
                end as 사고점수_1년간
                ,case
                    when a.사고점수_3년간 in('','1') and isnull(a.사고건수_3년간,'') in('','N', 'ZZZ','N3')
                        then '없음'
                    when a.사고점수_3년간 = '2'
                        then '0.5점 초과'
                    else '0.5점 이하'
                end as 사고점수_3년간
                ,(select 상세명칭 from gasys.dbo.자동차_공용코드 (nolock) where 대표코드 = '00029' and 상세코드 = a.차량가입경력) as 차량가입경력
                ,case a.그외_보유차량
                    when '2' then '승용,업무용소형(2대)' -- when '2' then '승용, 업무용소형'
                    when '3' then '1,2,3종 승합/화물'
                    when '4' then '4승용,업무용소형(3대이상)'
                    else '없음'
                end as 그외_보유차량

                ,(select 상세명칭 from gasys.dbo.자동차_공용코드 where 대표코드 = '00033' and 상세코드 = a.자녀할인특약) as 자녀할인특약
                -- 2025.02.18 추가
                ,(case when isnull(a.자녀수, '') <> '' then a.자녀수 else '없음' end) as 자녀수
                ,(case when isnull(a.자녀생년월일, '') <> '' then a.자녀생년월일 else '없음' end) as 자녀생년월일
                ,(case when a.태아여부 = '1' then 'Y' else 'N' end) as 태아여부

                ,a.차량구분 ,a.년도 ,a.차량분기 ,a.차량코드
                ,left(a.차량코드, 2)+'***' as 차량코드_h
                ,a.연식 ,a.등급 ,a.CC ,a.톤_탑승자수 ,a.차종코드
                ,(select 상세명칭 from gasys.dbo.자동차_공용코드 (nolock) where 대표코드 = '00001' and 상세코드 = a.차종코드) as 차량종류
                ,a.차량명 ,a.차량가액 ,a.부속품가액 ,a.차량합계, a.일부가액
                ,case when a.구입형태 = '1' then '신차구입' else '중고차구입' end as 구입형태
                ,case a.차량구분
                    when  '개인용' then (select dec from gasys.dbo.자동차_개인용차량 (nolock) where year = a.년도 and term = a.차량분기 and carcode = a.차량코드)
                    when  '업무용' then (select dec from gasys.dbo.자동차_업무용차량 (nolock) where year = a.년도 and term = a.차량분기 and carcode = a.차량코드)
                    when  '외제차' then (select dec from gasys.dbo.자동차_외제차량 (nolock) where year = a.년도 and term = a.차량분기 and carcode = a.차량코드)
                    else ''
                end as 특별요율텍스트
                ,a.지정1인번호 ,a.지정1인명 ,a.최저운전자번호 ,a.최저운전자명 ,a.배우자번호 ,a.배우자명
                ,a.업무 ,a.설계상태 ,a.선택회사 ,a.재상담예약일 ,a.재상담예약시 ,a.설계번호 ,a.입력일시 ,a.사전동의 ,a.동의회사 ,a.동의일자 ,a.동의번호 ,a.기타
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
                ,'출력일시 : '+convert(varchar(16), getdate(), 120) as 시스템일자
                ,b.사원명 as 수금사원명
                ,b.본부명+' - '+b.지점명 as 수금사원조직
                ,case len(b.전화번호)
                    when 9 then left(b.전화번호, 2)+'-'+substring(b.전화번호, 3, 3)+'-'+right(b.전화번호, 4) -- 99-999-9999
                    when 10 then
                        case when left(b.전화번호, 2) = '02' -- 지역번호 02 인 경우
                            then left(b.전화번호, 2)+'-'+substring(b.전화번호, 3, 4)+'-'+right(b.전화번호, 4) -- 99-9999-9999
                            else left(b.전화번호, 3)+'-'+substring(b.전화번호, 4, 3)+'-'+right(b.전화번호, 4) -- 999-999-9999
                        end 
                    when 11 then left(b.전화번호, 3)+'-'+substring(b.전화번호, 4, 4)+'-'+right(b.전화번호, 4) -- 999-9999-9999
                    else b.전화번호
                end as 수금사원전화번호
                ,case len(b.휴대폰)
                    -- when 9 then left(b.핸드폰, 2)+'-'+substring(b.핸드폰, 3, 3)+'-'+right(b.핸드폰, 4) -- 99-999-9999
                    when 10 then left(b.휴대폰, 3)+'-'+substring(b.휴대폰, 4, 3)+'-'+right(b.휴대폰, 4) -- 999-999-9999
                    when 11 then left(b.휴대폰, 3)+'-'+substring(b.휴대폰, 4, 4)+'-'+right(b.휴대폰, 4) -- 999-9999-9999
                    else b.휴대폰
                end as 수금사원휴대전화
                ,isnull(c.NM_CODE,'') as 이전보험사
                ,(select 상세명칭 from gasys.dbo.자동차_공용코드 (nolock) where 대표코드 = '00034' and 상세코드 = a.연료형태) as 연료형태
                ,(select 상세명칭 from gasys.dbo.자동차_공용코드 (nolock) where 대표코드 = '00035' and 상세코드 = a.고가수리비) as 고가수리비
        from    자동차비교견적 as a (nolock)
        inner join
                사원마스터v as b (nolock)
        on      a.수금사원코드 = b.사원코드
        left outer join
                SY_HRCODE as c (nolock)
        on      a.이전보험사 = c.CD_CODE
        and     c.CL_CODE = 'IS01'
        where   차량번호 = @차량번호
        and     비교견적일자 = @비교견적일자
        and     비교견적번호 = @비교견적번호
    end -- End of if : 입력정보

    if @구분 = '견적결과'
    begin
        select  b.NM_CODE as 보험사명
                ,a.총보험료, 0 as 가격비교 ,a.대인1 ,a.대인2 ,a.대물배상 ,a.자손
                ,a.무보험차 ,a.자차손해 ,a.긴급출동
                ,(select 상세명칭 from gasys.dbo.자동차_공용코드 (nolock) where 대표코드 = '00017' and 상세코드 = c.연령한정) as 연령한정
                ,(select 상세명칭 from gasys.dbo.자동차_공용코드 (nolock) where 대표코드 = '00018' and 상세코드 = c.운전자한정) as 운전자한정
        from    자동차비교견적_결과 as a (nolock)
        inner join
                SY_HRCODE as b (nolock)
        on      a.보험사코드 = b.CD_CODE
        and     b.CL_CODE = 'IS01' -- 생보사
        inner join
                자동차비교견적 as c (nolock)
        on      a.차량번호 = c.차량번호
        and     a.비교견적일자 = c.비교견적일자
        and     a.비교견적번호 = c.비교견적번호
        where   a.차량번호 = @차량번호
        and     a.비교견적일자 = @비교견적일자
        and     a.비교견적번호 = @비교견적번호
        and     a.선택여부 = 'Y'
        order by a.총보험료
    end -- End of if : 견적결과
END