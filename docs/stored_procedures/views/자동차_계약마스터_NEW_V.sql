


-- select * from 자동차_계약마스터_NEW_V

CREATE view [dbo].[자동차_계약마스터_NEW_V]
as
    select  a.구분
            ,a.보험종목 ,(select 상세명칭 from gasys.dbo.자동차_공용코드 where 대표코드 = '00019' and 상세코드 = a.보험종목) as 보험종목명
            ,a.보험시작일자,a.보험종료일자,a.피보험자번호,a.피보험자명,a.차량번호
            ,a.계약자명,a.계약자휴대폰,a.계약일자
            ,case when isdate(a.보험종료일자) = 1 then datediff(mm,convert(varchar(8),getdate(),112),a.보험종료일자) else -9999 end as 만기차월
            ,a.증권번호
            ,a.보험사코드 ,e.NM_CODE AS 보험사명
            ,a.계약상태 ,(select 상세명칭 from gasys.dbo.자동차_공용코드 (nolock) where 대표코드 = '00023' and 상세코드 = a.계약상태) as 계약상태명
            ,a.보험료,a.초회보험료,a.최종보험료,a.차명코드,a.연식
            ,a.납입방법 ,(select 상세명칭 from gasys.dbo.자동차_공용코드 (nolock) where 대표코드 = '00025' and 상세코드 = a.납입방법) as 납입방법명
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
            ,a.현재주행거리,a.계약코드,a.비고
            
            -- 수금사원 ---------------------------------------------
            ,a.수금사원코드 ,b.사원명 as 수금사원명
            ,b.직상점포코드 as 수금사원점포코드
            ,b.사업단,b.사업단명,b.본부,b.본부명,b.지점,b.지점명
            ,b.센터,b.센터명,b.팀,b.팀명
            ,(b.사업단명
                +case when isnull(b.본부,'') = '' then '' else '>'+b.본부명 end
                +case when isnull(b.지점,'') = '' then '' else '>'+b.지점명 end
                +case when isnull(b.센터,'') = '' then '' else '>'+b.센터명 end
                +case when isnull(b.팀,'') = '' then '' else '>'+b.팀명 end
            ) as 영업조직

            ,a.모집사원코드 ,c.사원명 as 모집사원명
            ,a.설계사원코드 ,d.사원명 as 설계사원명

            ,a.등록자,a.시스템일자
    from (
        select  보험종목,보험시작일자,보험종료일자,피보험자번호,피보험자명
                ,차량번호,계약자명,계약일자,증권번호,보험사코드
                ,계약자HP as 계약자휴대폰
                ,수금사원코드 as 모집사원코드
                ,수금사원코드
                ,등록자 as 설계사원코드
                ,계약상태,보험료,초회보험료,최종보험료
                ,차량코드 as 차명코드
                ,연식,납입방법,연령한정,운전자한정,대인2
                ,대물배상,자손자상,무보험차,자차손해,물적할증
                ,긴급출동,마일리지할인,연간주행거리,현재주행거리
                ,'신계약' as 구분
                ,계약번호 as 계약코드
                ,기타사항 as 비고
                ,등록자,시스템일자
        from    자동차_계약마스터 (nolock)
    ) as a
    left outer join
        사원마스터V as b (nolock)
    on  a.수금사원코드 = b.사원코드
    left outer join
        사원마스터 as c (nolock)
    on  a.모집사원코드 = c.사원코드
    left outer join
        사원마스터 as d (nolock)
    on  a.설계사원코드 = d.사원코드
    inner join
        SY_HRCODE as e (nolock)
    on  a.보험사코드 = e.CD_CODE
    and e.CL_CODE = 'IS01'
