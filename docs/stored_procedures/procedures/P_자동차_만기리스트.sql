
-- =============================================
-- Author:	임준용
-- Create date: 2017-09-11
-- Description:	자동차만기리스트

-- select * from 자동차_계약마스터V 

-- exec P_자동차_만기리스트 '1','0000000001','','',''
-- =============================================
CREATE PROCEDURE [dbo].[P_자동차_만기리스트]
(
	 @만기차월     varchar(4) = ''
	,@점포코드     varchar(10) = ''
	,@수금사원코드 Varchar(9) = ''
    ,@검색구분     varchar(30) = ''
	,@검색조건	   Varchar(100) = ''
)
AS
BEGIN
	SET NOCOUNT ON;
	
    -- 1.기초데이터 생성
	select	a.계약코드,a.구분 ,a.계약일자 ,a.보험종료일자 ,a.피보험자명
            ,case when isnull(a.피보험자번호,'') = ''
                then ''
                else
                    case when a.보험종목 in('3', '업무용법인')
                        then left(a.피보험자번호, 3)+'-**-*****'
                        else left(a.피보험자번호, 6)+'-'+substring(a.피보험자번호, 7 ,1)+'******'
                    end
            end as 피보험자번호
            ,a.차량번호 ,a.차명코드 ,a.연식 ,a.보험사명
            ,case isnull(a.납입방법,'')
                when ''
                    then '일시납'
                else isnull((select 상세명칭 from gasys.dbo.자동차_공용코드 where 대표코드 = '00025' and 상세코드 = a.납입방법),a.납입방법)
            end as 납입방법
            ,a.최종보험료
            ,(select isnull(상세명칭,'') from gasys.dbo.자동차_공용코드 where 대표코드 = '00017' and 상세코드 = a.운전자한정) as 연령한정
            ,(select isnull(상세명칭,'') from gasys.dbo.자동차_공용코드 where 대표코드 = '00018' and 상세코드 = a.운전자한정) as 운전자한정

            ,case when isnull(a.대인2,'') = '0' then '"대인2"' else '' end
                +case when isnull(a.대물배상,'') <> '' then ' "대물"' else '' end
                +case when isnull(a.자손자상,'') = '00' then ' "자손"' else '' end
                +case when isnull(a.무보험차,'') = '0' then ' "무보험"' else '' end
                +case when isnull(a.자차손해,'') = '0' then ' "자차"' else '' end
                +case when isnull(a.물적할증,'') <> '' then ' "물적"' else '' end
            as 담보사항

            ,a.계약자명,a.만기차월 ,a.증권번호 ,a.계약자휴대폰 as 휴대폰 ,a.모집사원명 ,a.수금사원명
            ,a.사업단명,a.본부명,a.지점명,a.센터명,a.팀명,a.시스템일자
	into    #기초데이터
    from	자동차_계약마스터_NEW_V as a (nolock)
    inner join
            F_ORG_TopDown(@점포코드) as b
    on      a.수금사원점포코드 = b.점포코드
	where	만기차월 = @만기차월
    and     isnull(a.수금사원코드,'') like @수금사원코드 +'%'

    -- 2. @검색구분에 따른 조회 ----------------------------------------------
    if @검색구분 = '' begin
        select  계약코드,구분 ,계약일자 ,보험종료일자 ,피보험자명
                ,피보험자번호
                ,차량번호 ,차명코드 ,연식 ,보험사명
                ,납입방법
                ,최종보험료
                ,연령한정
                ,운전자한정
                ,담보사항
                ,계약자명,만기차월 ,증권번호 ,휴대폰 ,모집사원명 ,수금사원명
                ,사업단명,본부명,지점명,센터명,팀명
        from    #기초데이터
        order by 시스템일자 desc
    end -- End of if

    if @검색구분 = '증권번호' begin
        select  계약코드,구분 ,계약일자 ,보험종료일자 ,피보험자명
                ,피보험자번호
                ,차량번호 ,차명코드 ,연식 ,보험사명
                ,납입방법
                ,최종보험료
                ,연령한정
                ,운전자한정
                ,담보사항
                ,계약자명,만기차월 ,증권번호 ,휴대폰 ,모집사원명 ,수금사원명
                ,사업단명,본부명,지점명,센터명,팀명
        from    #기초데이터
        where   증권번호 = @검색조건
        order by 시스템일자 desc
    end -- End of if

    if @검색구분 = '피보험자번호' begin
        select  계약코드,구분 ,계약일자 ,보험종료일자 ,피보험자명
                ,피보험자번호
                ,차량번호 ,차명코드 ,연식 ,보험사명
                ,납입방법
                ,최종보험료
                ,연령한정
                ,운전자한정
                ,담보사항
                ,계약자명,만기차월 ,증권번호 ,휴대폰 ,모집사원명 ,수금사원명
                ,사업단명,본부명,지점명,센터명,팀명
        from    #기초데이터
        where   피보험자번호 = @검색조건
        order by 시스템일자 desc
    end -- End of if

    if @검색구분 = '피보험자명' begin
        select  계약코드,구분 ,계약일자 ,보험종료일자 ,피보험자명
                ,피보험자번호
                ,차량번호 ,차명코드 ,연식 ,보험사명
                ,납입방법
                ,최종보험료
                ,연령한정
                ,운전자한정
                ,담보사항
                ,계약자명,만기차월 ,증권번호 ,휴대폰 ,모집사원명 ,수금사원명
                ,사업단명,본부명,지점명,센터명,팀명
        from    #기초데이터
        where 피보험자명 like '%'+ @검색조건 +'%'
        order by 시스템일자 desc
    end -- End of if

    if @검색구분 = '차량번호' begin
        select  계약코드,구분 ,계약일자 ,보험종료일자 ,피보험자명
                ,피보험자번호
                ,차량번호 ,차명코드 ,연식 ,보험사명
                ,납입방법
                ,최종보험료
                ,연령한정
                ,운전자한정
                ,담보사항
                ,계약자명,만기차월 ,증권번호 ,휴대폰 ,모집사원명 ,수금사원명
                ,사업단명,본부명,지점명,센터명,팀명
        from    #기초데이터
        where   차량번호 like '%'+ @검색조건 +'%'
        order by 시스템일자 desc
    end -- End of if
END




