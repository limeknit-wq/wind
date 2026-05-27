





-- select * from 자동차_계약마스터V

CREATE view [dbo].[자동차_계약마스터V]
as
    select  x.계약자 ,x.차량번호 ,x.만기일자 ,x.계약일자 ,x.증권번호 ,x.계약자휴대폰 ,x.모집사원코드 ,x.수금사원코드 ,x.설계사원코드 ,x.보험종목
            ,x.제휴사 ,x.상품종류 ,x.계약상태 ,x.만기차월,x.계약코드
            ,x.보험시작일자 ,x.보험종료일자 ,x.피보험자번호 ,x.피보험자명, x.계약자명
            ,x.보험료, x.초회보험료, x.최종보험료
            ,x.차명코드 ,x.연식 ,x.납입방법
            ,x.연령한정 ,x.운전자한정 ,x.대인2 ,x.대물배상 ,x.자손자상 ,x.무보험차 ,x.자차손해 ,x.물적할증

            -- 수금사원 ----------------------------------------
            ,y.사원명 as 수금사원
            ,y.직상점포코드 as 수금사원점포코드
            ,y.사업단,y.본부,y.지점,y.센터,y.팀
            ,y.사업단명,y.본부명,y.지점명,y.센터명,y.팀명
            ,(y.사업단명
                +case when isnull(y.본부,'') = '' then '' else '>'+y.본부명 end
                +case when isnull(y.지점,'') = '' then '' else '>'+y.지점명 end
                +case when isnull(y.센터,'') = '' then '' else '>'+y.센터명 end
                +case when isnull(y.팀,'') = '' then '' else '>'+y.팀명 end
            ) as 영업조직

            ,t.사원명 as 모집사원
            ,w.사원명 as 설계사원명
            
            ,z.CD_CODE AS 보험사코드
            ,z.NM_CODE AS 보험사명
            ,x.구분 ,x.비고 ,x.등록자 ,x.시스템일자
    from (
        select  a.계약자명 as 계약자 ,a.차량번호 ,보험종료일자 as 만기일자 ,a.계약일자 ,isnull(a.증권번호,'') as 증권번호,a.보험종목
                ,a.계약자HP as 계약자휴대폰 ,a.수금사원코드 as 모집사원코드 ,a.수금사원코드 ,a.등록자 as 설계사원코드 ,a.보험사코드 as 제휴사
                ,isnull((select 상세명칭 from gasys.dbo.자동차_공용코드 where 대표코드 = '00019' and 상세코드 = a.보험종목), '') as 상품종류
                ,isnull((select 상세명칭 from gasys.dbo.자동차_공용코드 where 대표코드 = '00023' and 상세코드 = a.계약상태), '') as 계약상태
                -- ,case when a.보험종료일자 between '20000101' and '99991231' then datediff(mm,convert(varchar(8),getdate(),112),a.보험종료일자) else -9999 end as 만기차월
                ,case when isdate(a.보험종료일자) = 1 then datediff(mm,convert(varchar(8),getdate(),112),a.보험종료일자) else -9999 end as 만기차월
                ,a.보험시작일자 ,a.보험종료일자 ,a.피보험자번호 ,a.피보험자명, a.계약자명
                ,a.보험료 ,a.초회보험료 ,a.최종보험료
                ,a.차량코드 as 차명코드 ,a.연식 ,a.납입방법
                ,a.연령한정 ,a.운전자한정 ,a.대인2 ,a.대물배상 ,a.자손자상 ,a.무보험차 ,a.자차손해 ,a.물적할증
                ,'신계약' as 구분, 계약번호 as 계약코드, a.기타사항 as 비고
                ,a.등록자 ,a.시스템일자
        from    자동차_계약마스터 as a (nolock)
    ) as x
    left outer join
            사원마스터V as y (nolock)
    on      x.수금사원코드 = y.사원코드
    left outer join
            사원마스터 as t (nolock)
    on      x.모집사원코드 = t.사원코드
    left outer join
            사원마스터 as w (nolock)
    on      x.설계사원코드 = w.사원코드
    inner join
            SY_HRCODE as z (nolock)
    on      x.제휴사 = z.CD_CODE
    and     z.CL_CODE = 'IS01'
