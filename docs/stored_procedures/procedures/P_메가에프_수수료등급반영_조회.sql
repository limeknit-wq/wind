

-- 신전산 MegaNet 반영 완료

-- =============================================
-- Author:	임준용
-- Create date: 2018.01.23
-- Description: 

-- exec P_메가에프_수수료등급반영_조회 '202107','T','','','','','','',''
-- exec P_메가에프_수수료등급반영_조회 '201711','T','','','','','00000','00000','00000'
-- =============================================
CREATE PROCEDURE [dbo].[P_메가에프_수수료등급반영_조회]
(
    @업적년월      varchar(10) = ''
    ,@등록여부     varchar(2) = '' -- '':전체, 'T':등록된사원, 'F':등록되지않은사원
    ,@반영직급     varchar(5) = ''
    ,@가동여부     varchar(5) = ''
    ,@관리자확인   varchar(5) = ''
    ,@사원코드     varchar(20) = ''
    ,@본부코드     varchar(20) = ''
    ,@지사코드     varchar(20) = ''
    ,@지점코드     varchar(20) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

    declare
        @MSG        varchar(1500)
        ,@S마감여부 varchar(10)

    set @업적년월 = left(@업적년월,6)

    set @S마감여부 = case when exists(select 'X' from 메가에프_마감마스터 where 업적년월 = @업적년월 and 수수료등급마감 = 'T') then 'T' else 'F' end

    if not exists(select 'X' from 메가에프_수수료등급반영 (nolock) where 업적년월 = @업적년월)
    begin
        set @MSG = '해당 업적년월['+@업적년월+']에 등록된 데이터가 없습니다, 먼저 전월복사를 해주시기바랍니다.'
        Raiserror(@MSG,16, 1, '', '', '')
        return
    end

    if @사원코드 <> ''
    begin    
        select  업적년월,사원코드,사원명
                ,지사명 as 본부명
                ,지점명,위촉일자,등록여부
                ,@S마감여부 as 마감여부
                ,반영직급,반영직급_손보,업적지급율,가동여부,관리자확인,비고
                ,본부코드,지사코드,지점코드
        from    메가에프_수수료등급반영v (nolock)
        where   업적년월 = @업적년월
        and     사원코드 = @사원코드
        and     본부코드 = '0000004683' -- 메가에프 조직코드 (0000004683)
        and     반영직급 like @반영직급 +'%'
        and     가동여부 like @가동여부	+'%'
        and     등록여부 like @등록여부	+'%'
        and     관리자확인 like @관리자확인 +'%'

        return
    end
    
    select  업적년월,사원코드,사원명,입사일자
            ,지사명 as 본부명
            ,지점명,위촉일자,등록여부
            ,@S마감여부 as 마감여부
            ,반영직급,반영직급_손보,업적지급율,가동여부,관리자확인,비고
            ,본부코드,지사코드,지점코드
    from    메가에프_수수료등급반영v (nolock)
    where   업적년월 = @업적년월
    and     본부코드 = '0000004683' -- 메가에프 조직코드 (0000004683)
    and     isnull(지사코드,'') like @지사코드 +'%'
    and     isnull(지점코드,'') like @지점코드 +'%'
    and     반영직급 like @반영직급 +'%'
    and     가동여부 like @가동여부	+'%'
    and     관리자확인 like @관리자확인 +'%'
    and     등록여부 like @등록여부 +'%'
    order by 등록여부,사원코드
END

