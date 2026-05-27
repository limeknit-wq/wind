

-- ==================================================
-- Author:		임준용
-- Create date: 2016-10-21
-- Description:	자동차 계약 조회

-- select * from 자동차_계약마스터_NEW_V

-- exec P_자동차_계약마스터_조회 '만기일자','20180101','20180115','','0000000000','조직'
-- ==================================================
CREATE PROCEDURE [dbo].[P_자동차_계약마스터_조회]
    @기준일자   	Varchar(20) = '' -- 계약일자, 보험기간, 만기일자
    ,@시작일자	    Varchar(10) = ''
    ,@종료일자	    Varchar(10) = ''
    ,@보험사코드    Varchar(7) = ''
    ,@점포코드	    Varchar(10) = ''
    ,@사원구분	    Varchar(15) = '' -- 전체,수금사원,설계사원,조직
    ,@사원코드	    Varchar(15) = ''
    ,@검색구분      varchar(30) = ''
    ,@검색조건	    Varchar(100) = ''
AS
BEGIN
    SET NOCOUNT ON;

    set @사원코드 = isnull(@사원코드,'')

    select  a.계약코드, a.계약일자 ,a.차량번호 ,a.보험종목 
            ,case when a.구분 = '신계약'
                then (select 상세명칭 from gasys.dbo.자동차_공용코드(nolock) where 대표코드 = '00019' and 상세코드 = a.보험종목)
                else a.보험종목
            end as 보험종목명
            ,a.보험사코드 ,a.보험사명 ,a.보험시작일자 ,a.보험종료일자
            ,case when isnull(피보험자번호,'') = ''
                then ''
                else
                    case when 보험종목 in('3', '업무용법인')
                            then left(피보험자번호, 3)+'-**-*****'
                            else left(피보험자번호, 6)+'-'+substring(피보험자번호, 7 ,1)+'******'
                    end
            end as 피보험자번호
            ,a.피보험자명 ,a.계약자명
            ,a.보험료 ,a.초회보험료 ,a.최종보험료
            ,a.증권번호 ,a.수금사원코드 ,a.수금사원명, a.수금사원점포코드
            ,a.등록자 as 설계사원코드 ,설계사원명
            --,a.물건구분 ,(select 상세명칭 from gasys.dbo.자동차_공용코드 where 대표코드 = '00024' and 상세코드 = a.물건구분) as 물건구분명
            ,a.사업단명, a.본부명 ,a.지점명 ,a.센터명 ,a.팀명
            ,isnull(a.비고,'') as 비고
            ,a.구분 ,a.시스템일자
    into    #TMP_계약
    from    자동차_계약마스터_NEW_V as a (nolock)
    where   (case @기준일자
                when '계약일자' then 계약일자
                when '보험기간' then a.보험시작일자
                when '만기일자' then a.보험종료일자
                else '0'
            end) between @시작일자 and @종료일자
    and     a.보험사코드 like @보험사코드 +'%'
    and     a.증권번호 like (case when @검색구분 = '증권번호' then @검색조건 else '%' end)
    and     a.피보험자번호 like (case when @검색구분 = '피보험자번호' then @검색조건 else '%' end)
    and     a.피보험자명 like (case when @검색구분 = '피보험자명' then '%'+@검색조건+'%' else '%' end)
    and     a.차량번호 like (case when @검색구분 = '차량번호' then '%'+@검색조건+'%' else '%' end)
    and     isnull(a.계약자명,'') like (case when @검색구분 = '계약자명' then '%'+@검색조건+'%' else '%' end)

    if @사원구분 = '전체' and @사원코드 <> ''
    begin
        delete  a
        from    #TMP_계약 as a
        where   @사원코드 not in(수금사원코드,설계사원코드)
    end -- End of if : 전체

    if @사원구분 = '수금사원' and @사원코드 <> ''
    begin
        delete  a
        from    #TMP_계약 as a
        where   @사원코드 <> 수금사원코드
    end -- End of if : 수금사원

    if @사원구분 = '설계사원' and @사원코드 <> ''
    begin
        delete  a
        from    #TMP_계약 as a
        where   @사원코드 <> 설계사원코드
    end -- End of if : 설계사원

    select  a.*
    from    #TMP_계약 as a
    inner join
            dbo.F_ORG_TopDown(@점포코드) as b
    on      a.수금사원점포코드 = b.점포코드
    order by 시스템일자 desc
end