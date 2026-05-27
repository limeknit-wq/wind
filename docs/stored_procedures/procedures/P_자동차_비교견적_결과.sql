

-- ==================================================
-- Author:		임준용
-- Create date: 2016-07-03
-- Description:	자동차 비교견적 결과

-- select * from 자동차비교견적_결과
-- ==================================================
CREATE PROCEDURE [dbo].[P_자동차_비교견적_결과]
	@구분           varchar(5) = '' -- I:등록, D:삭제, S:조회, P:출력형식으로 조히
    ,@차량번호	    Varchar(20) = ''
    ,@비교견적일자	Varchar(10) = ''
    ,@비교견적번호	Varchar(5) = ''
    ,@보험사코드	Varchar(7) = ''
    ,@총보험료	    varchar(20) = ''
    ,@대인1	        varchar(20) = ''
    ,@대인2	        varchar(20) = ''
    ,@대물배상	    varchar(20) = ''
    ,@자손	        varchar(20) = ''
    ,@무보험차	    varchar(20) = ''
    ,@자차손해	    varchar(20) = ''
    ,@긴급출동	    varchar(20) = ''
    ,@메세지	    Varchar(200) = ''
    ,@선택여부	    Varchar(1) = '' -- Y : 선택, N : 미선택
    ,@등록자	    Varchar(15) = ''
AS
BEGIN
    SET NOCOUNT ON;

    declare
        @n총보험료	numeric(18, 0)
        ,@n대인1	numeric(18, 0)
        ,@n대인2	numeric(18, 0)
        ,@n대물배상 numeric(18, 0)
        ,@n자손	    numeric(18, 0)
        ,@n무보험차	numeric(18, 0)
        ,@n자차손해	numeric(18, 0)
        ,@n긴급출동 numeric(18, 0)

    if @구분 = 'S' -- 조회
    begin
        select  a.차량번호 ,a.비교견적일자 ,a.비교견적번호
                ,a.보험사코드
                ,b.NM_CODE as 보험사명
                ,a.총보험료 ,a.대인1 ,a.대인2 ,a.대물배상 ,a.자손
                ,a.무보험차 ,a.자차손해 ,a.긴급출동 ,a.메세지
                ,case when a.선택여부 in('Y','1') then '1' else '0' end as 선택여부
        from    자동차비교견적_결과 as a (nolock)
        inner join
                SY_HRCODE as b (nolock)
        on      a.보험사코드 = b.CD_CODE
        and     b.CL_CODE = 'IS01' -- 생보사
        -- and     STR_RELATION1 = 'T' -- 사용중
        where   a.차량번호 = @차량번호
        and     a.비교견적일자 = @비교견적일자
        and     a.비교견적번호 = @비교견적번호
        order by a.총보험료
    end
    
    if @구분 = 'I' -- 등록
    begin
        begin try
            if @총보험료 = '' set @n총보험료 = 0 else set @n총보험료 = CONVERT(numeric(18,0),@총보험료)
            if @대인1 = '' set @n대인1 = 0 else set @n대인1 = CONVERT(numeric(18,0),@대인1)
            if @대인2 = '' set @n대인2 = 0 else set @n대인2 = CONVERT(numeric(18,0),@대인2)
            if @대물배상 = '' set @n대물배상 = 0 else set @n대물배상 = CONVERT(numeric(18,0),@대물배상)
            if @자손 = '' set @n자손 = 0 else set @n자손 = CONVERT(numeric(18,0),@자손)
            if @무보험차 = '' set @n무보험차 = 0 else set @n무보험차 = CONVERT(numeric(18,0),@무보험차)
            if @자차손해 = '' set @n자차손해 = 0 else set @n자차손해 = CONVERT(numeric(18,0),@자차손해)
            if @긴급출동 = '' set @n긴급출동 = 0 else set @n긴급출동 = CONVERT(numeric(18,0),@긴급출동)
        end try
        begin catch
            Raiserror('총보험료, 대인1, 대인2, 대물배상, 자손, 무보험차, 자차손해, 긴급출동은 숫자만 입력가능합니다.',16, 1, '', '', '')
            return
        end catch

        if not exists(select 'X' from 자동차비교견적 where 차량번호 = @차량번호 and 비교견적일자 = @비교견적일자 and 비교견적번호 = @비교견적번호)
        begin
            Raiserror('비교견적이 잘못되었습니다.',16, 1, '', '', '')
            return
        end

        insert into 자동차비교견적_결과(
            차량번호 ,비교견적일자 ,비교견적번호
            ,보험사코드 ,총보험료 ,대인1 ,대인2 ,대물배상 ,자손
            ,무보험차 ,자차손해 ,긴급출동 ,메세지 ,선택여부 ,등록자
        )values(
            @차량번호 ,@비교견적일자 ,@비교견적번호
            ,@보험사코드 ,@n총보험료 ,@n대인1 ,@n대인2 ,@n대물배상 ,@n자손
            ,@n무보험차 ,@n자차손해 ,@n긴급출동 ,@메세지
            ,case when @선택여부 in('Y','1') then 'Y' else 'N' end
            ,@등록자
        )
    end

    if @구분 = 'D' -- 삭제
    begin
        delete  자동차비교견적_결과
        where   차량번호 = @차량번호
        and     비교견적일자 = @비교견적일자
        and     비교견적번호 = @비교견적번호
    end
END
