

-- ==================================================
-- Author:		임준용
-- Create date: 2017-09-06
-- Description:	자동차 공용코드 조회

-- exec P_자동차_공용코드_조회 '00013', 'Y'
-- exec P_자동차_공용코드_조회 '00022', ''

-- select * from gasys.dbo.자동차_공용코드 where 대표명칭 like '%3%'
-- ==================================================
CREATE PROCEDURE [dbo].[P_자동차_공용코드_조회]
	@대표코드   varchar(10)
    ,@코드포함  varchar(2) = '' -- Y:상세코드+상세명칭 as 상세명칭, N:상세명칭
AS
BEGIN
    SET NOCOUNT ON;
    
    -- 할인할증
    if @대표코드 = '00002'
    begin
        select  대표코드, 대표명칭, 상세코드, 상세명칭
        from    gasys.dbo.자동차_공용코드 (nolock)
        where   대표코드 = @대표코드
        order by convert(int, left(상세코드, len(상세코드)-1))

        return
    end

    -- 특별요율
    if @대표코드 = '00004'
    begin
        select  대표코드, 대표명칭, 상세코드, 상세명칭, 구분1, 구분2, 구분3
        from    gasys.dbo.자동차_공용코드 (nolock)
        where   대표코드 = @대표코드
        and     GA사용구분 = 'Y' -- 2025.02.18 추가
        order by 상세명칭

        return
    end

    -- 추가부속품
    if @대표코드 = '00005'
    begin
        select  대표코드, 대표명칭, 상세코드, 상세명칭
        from    gasys.dbo.자동차_공용코드 (nolock)
        where   대표코드 = @대표코드
        order by 상세명칭

        return
    end

    -- 교통법규
    if @대표코드 = '00006'
    begin
        select  대표코드, 대표명칭, 상세코드, 상세명칭, 상세코드+' ('+구분1+')' as 구분1
        from    gasys.dbo.자동차_공용코드 (nolock)
        where   대표코드 = @대표코드
        order by 상세코드 desc

        return
    end

    -- 자손자상
    if @대표코드 = '00013'
    begin
        select  0 AS ROWNUM
                ,대표코드, 대표명칭 ,상세코드, 상세명칭 ,구분1
        from    gasys.dbo.자동차_공용코드 (nolock)
        where   대표코드 = @대표코드
        and     상세코드 = '00'
        union all 
        select  0 AS ROWNUM
                ,대표코드, 대표명칭 ,상세코드, 상세명칭 ,구분1
        from    gasys.dbo.자동차_공용코드 (nolock)
        where   대표코드 = @대표코드
        and     구분1 = '자손'
        union all
        select  ROW_NUMBER() OVER( ORDER BY 상세명칭) AS ROWNUM
                ,대표코드, 대표명칭 ,상세코드, 상세명칭 ,구분1
        from    gasys.dbo.자동차_공용코드 (nolock)
        where   대표코드 = @대표코드
        and     구분1 = '자상'

        return
    end

    if @대표코드 = '00025'
    begin
        select  대표코드, 대표명칭, 상세코드, 상세명칭, 구분1 ,구분2 ,구분3 ,구분4
        from    gasys.dbo.자동차_공용코드 as a (nolock)
        where   대표코드 = @대표코드
        and     상세코드 not in('7' ,'8')
        order by 상세코드

        return
    end

    -- 보험사, 2017-09-08 추가
    if @대표코드 = '00022'
    begin
        -- 기존 GA시스템의 보험사코드를 이용하여 메칭
        select  a.대표코드, a.대표명칭
                ,a.상세코드, a.상세명칭
                --,a.구분1,a.구분2
                ,b.CD_CODE as 구분1 -- 메칭 보험사코드
                ,b.NM_CODE as 구분2 -- 메칭 보험사명
                ,a.구분3,a.구분4
        from    gasys.dbo.자동차_공용코드 as a (nolock)
        inner join
                SY_HRCODE as b (nolock)
        on      a.구분1 = b.STR_RELATION9
        where   a.대표코드 = @대표코드
        and     b.CL_CODE = 'IS01' -- 생보사
        and     b.STR_RELATION1 = 'T' -- 사용중인 보험사

        return
    end

    if @대표코드 = '00033' -- 자녀할인특약, 2023-10-31 추가, 코드추가로 정렬순서 처리 필요로 추가
    begin
        select  대표코드, 대표명칭, 상세코드, 상세명칭, 구분1 ,구분2,구분3,구분4
                ,(case 
                    when 상세코드 = '0' then 0 -- 미가입
                    when 상세코드 = '1' then 1 -- 태아
                    when 상세코드 not in('6','11') then 2 -- 만11세이하 자녀,만12세이하 자녀 아닌것
                    else 99
                end) as 가상순서
        from    gasys.dbo.자동차_공용코드 as a (nolock)
        where   대표코드 = @대표코드
        order by 가상순서,상세명칭

        return
    end

    -- 상세코드+상세명칭
    if(@코드포함 = 'Y')
    begin
        -- 보험사코드인 경우 콜센터번호 조회
        select  대표코드, 대표명칭, 상세코드
                ,상세코드+' ('+상세명칭+')' as 상세명칭
                ,구분1 ,구분2,구분3,구분4
        from    gasys.dbo.자동차_공용코드 as a (nolock)
        where   대표코드 = @대표코드
        order by 상세코드
    end
    else
    begin
        -- 보험사코드인 경우 콜센터번호 조회
        select  대표코드, 대표명칭, 상세코드, 상세명칭, 구분1 ,구분2,구분3,구분4
        from    gasys.dbo.자동차_공용코드 as a (nolock)
        where   대표코드 = @대표코드
        order by 상세코드
    end
END

