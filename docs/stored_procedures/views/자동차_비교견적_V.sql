

-- select * from 자동차_비교견적_V

CREATE view [dbo].[자동차_비교견적_V]
as
	select  a.차량번호,a.비교견적일자,a.비교견적번호
            ,a.보험종목 ,(select 상세명칭 from gasys.dbo.자동차_공용코드 where 대표코드 = '00019' and 상세코드 = a.보험종목) as 보험종목명
            ,a.보험시작일자,a.보험종료일자,a.피보험자번호,a.피보험자명
            ,a.이전보험사 ,e.NM_CODE as 이전보험사명
            ,a.가입경력 ,(select 상세명칭 from gasys.dbo.자동차_공용코드 where 대표코드 = '00020' and 상세코드 = a.가입경력) as 가입경력명
            ,a.법규위반 ,(select 상세명칭 from gasys.dbo.자동차_공용코드 where 대표코드 = '00006' and 상세코드 = a.법규위반) as 법규위반명
            ,a.할인할증,a.특별할증_1,a.특별할증_2
            ,a.사고건수_3년간 ,(select 상세명칭 from gasys.dbo.자동차_공용코드 where 대표코드 = '00021' and 상세코드 = a.사고건수_3년간) as 사고건수_3년간명
            ,사고점수_1년간,사고점수_3년간
            ,차량가입경력 ,(select 상세명칭 from gasys.dbo.자동차_공용코드 where 대표코드 = '00029' and 상세코드 = a.차량가입경력) as 차량가입경력명
            
            ,a.그외_보유차량
            ,a.자녀할인특약
            ,a.차량구분,a.년도,a.차량분기,a.차량코드,a.등급
            ,a.CC,a.톤_탑승자수,a.차종코드,a.연식,a.차량명
            ,a.차량가액,a.부속품가액,a.차량합계,a.일부가액,a.구입형태
            ,a.지정1인번호,a.지정1인명,a.최저운전자번호,a.최저운전자명,a.배우자번호
            ,a.배우자명,a.담당,a.업무
            ,a.설계상태 ,(select 상세명칭 from gasys.dbo.자동차_공용코드 where 대표코드 = '00026' and 상세코드 = a.설계상태) as 설계상태명
            ,a.선택회사 ,f.NM_CODE as 선택회사명
            ,a.재상담예약일,a.재상담예약시,a.설계번호,a.입력일시,a.사전동의
            ,a.동의회사 ,g.NM_CODE as 동의회사명
            ,a.동의일자,a.동의번호,a.기타
            
            ,a.수금사원코드
            ,b.사원명 as 수금사원명
            ,b.점포코드 as 수금사원점포코드
            ,b.직상점포코드 as 수금사원직상점포코드
            ,isnull(b.사업단,'') as 수금사원사업단코드
            ,isnull(b.사업단명,'') as 수금사원사업단명
            ,isnull(b.본부,'') as 수금사원본부코드
            ,isnull(b.본부명,'') as 수금사원본부명
            ,isnull(b.지점,'') as 수금사원지점코드
            ,isnull(b.지점명,'') as 수금사원지점명
            ,isnull(b.센터,'') as 수금사원센터코드
            ,isnull(b.센터명,'') as 수금사원센터명
            ,isnull(b.팀,'') as 수금사원팀코드
            ,isnull(b.팀명,'') as 수금사원팀명

            ,a.연령한정 ,(select 상세명칭 from gasys.dbo.자동차_공용코드 (nolock) where 대표코드 = '00017' and 상세코드 = a.연령한정) as 연령한정명
            ,a.운전자한정 ,(select 상세명칭 from gasys.dbo.자동차_공용코드 (nolock) where 대표코드 = '00018' and 상세코드 = a.운전자한정) as 운전자한정명
            ,a.대인2 ,(select 상세명칭 from gasys.dbo.자동차_공용코드 (nolock) where 대표코드 = '00011' and 상세코드 = a.대인2) as 대인2명
            ,a.대물배상 ,(select 상세명칭 from gasys.dbo.자동차_공용코드 (nolock) where 대표코드 = '00012' and 상세코드 = a.대물배상) as 대물배상명

            ,a.자손자상 ,(select 상세명칭 from gasys.dbo.자동차_공용코드 (nolock) where 대표코드 = '00013' and 상세코드 = a.자손자상) as 자손자상명
            ,(select 구분1 from gasys.dbo.자동차_공용코드 (nolock) where 대표코드 = '00013' and 상세코드 = a.자손자상) as 자손자상구분
            
            ,a.무보험차 ,(select 상세명칭 from gasys.dbo.자동차_공용코드 (nolock) where 대표코드 = '00014' and 상세코드 = a.무보험차) as 무보험차명
            ,a.자차손해 ,(select 상세명칭 from gasys.dbo.자동차_공용코드 (nolock) where 대표코드 = '00015' and 상세코드 = a.자차손해) as 자차손해명
            ,a.물적할증 ,(select 상세명칭 from gasys.dbo.자동차_공용코드 (nolock) where 대표코드 = '00008' and 상세코드 = a.물적할증) as 물적할증명
            ,a.긴급출동 ,(select 상세명칭 from gasys.dbo.자동차_공용코드 (nolock) where 대표코드 = '00016' and 상세코드 = a.긴급출동) as 긴급출동명
            ,a.마일리지할인 ,(select 상세명칭 from gasys.dbo.자동차_공용코드 (nolock) where 대표코드 = '00009' and 상세코드 = a.마일리지할인) as 마일리지할인명
            ,a.연간주행거리 ,(select 상세명칭 from gasys.dbo.자동차_공용코드 (nolock) where 대표코드 = '00010' and 상세코드 = a.연간주행거리) as 연간주행거리명
            ,a.분납 ,(select 상세명칭 from gasys.dbo.자동차_공용코드 (nolock) where 대표코드 = '00007' and 상세코드 = a.분납) as 분납명
            ,a.직전3년가입경력 ,(select 상세명칭 from gasys.dbo.자동차_공용코드 (nolock) where 대표코드 = '00030' and 상세코드 = a.직전3년가입경력) as 직전3년가입경력명
            ,a.법규위반횟수 ,(select 상세명칭 from gasys.dbo.자동차_공용코드 (nolock) where 대표코드 = '00032' and 상세코드 = a.법규위반횟수) as 법규위반횟수명
            ,a.현재주행거리,a.갱신구분,a.자사갱신여부,a.등록자
            ,b.사원명 as 등록자명
            ,a.시스템일자
	from	자동차비교견적 (nolock) as a
	left outer join
        사원마스터V as b (nolock)
    on  a.수금사원코드 = b.사원코드
	left outer join
        사원마스터 as c (nolock)
    on  a.등록자 = c.사원코드
    left outer join
        SY_HRCODE as e (nolock)
    on  a.이전보험사 = e.CD_CODE
    and e.CL_CODE = 'IS01' -- 손보사
    left outer join
        SY_HRCODE as f (nolock)
    on  a.선택회사 = f.CD_CODE
    and f.CL_CODE = 'IS01' -- 손보사
    left outer join
        SY_HRCODE as g (nolock)
    on  a.동의회사 = g.CD_CODE
    and g.CL_CODE = 'IS01' -- 손보사

