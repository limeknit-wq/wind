
-- ==================================================
-- Author:		임준용
-- Create date: 2017-12-12
-- Description:	보종별지급율

-- select * from RMS_보험사보종별지급율 (nolock) order by 등록일자 desc
-- ==================================================
CREATE PROCEDURE [dbo].[P_RMS_보종별지급율]
    @구분        varchar(5) = 'i' -- i:등록,u:수정,d:삭제
    ,@보험사코드 varchar(15) = ''
    ,@보종코드   varchar(30) = ''
    ,@지급율     numeric(13,1) = 0.0
    ,@비고       varchar(300) = ''
    ,@등록자     varchar(20) = ''
AS
BEGIN
    SET NOCOUNT ON;

    -- 등록 시 데이터 존재여부 확인
    if @구분 = 'i' and exists(
                            select  'X'
                            from    RMS_보험사보종별지급율 (nolock)
                            where   보험사코드 = @보험사코드
                            and     보종코드 = @보종코드
                       )
    begin
        declare
            @str보험사명 varchar(50)
            ,@str보종명  varchar(50)
            ,@strMsg     varchar(300)

        select  @str보험사명 = nm_code
        from    sy_hrcode (nolock)
        where    cl_code ='IS01'
        and     cd_code = @보험사코드

        select  @str보종명 = nm_code
        from    sy_hrcode (nolock)
        where   cl_code ='IS22'
        and     cd_code = @보종코드

        set @strMsg = '['+@str보험사명+','+@str보종명+']은 이미 등록된 내용입니다.'

        raiserror(@strMsg,16, 1, '', '', '')
        return
    end -- End of if

    -- 등록
    if @구분 = 'i'
    begin
        insert into RMS_보험사보종별지급율(
            보험사코드
            ,보종코드
            ,지급율
            ,비고
            ,등록사원코드
            ,수정사원코드
        )values(
            @보험사코드
            ,@보종코드
            ,@지급율
            ,@비고
            ,@등록자
            ,@등록자
        )
    end -- End of if

    -- 수정
    if @구분 = 'u'
    begin
        update  a
        set     a.지급율 = @지급율
                ,a.비고 = @비고
                ,a.수정사원코드 = @등록자
                ,a.수정일자 = GETDATE()
        from    RMS_보험사보종별지급율 as a
        where   a.보험사코드 = @보험사코드
        and     a.보종코드 = @보종코드
    end -- End of if

    -- 삭제
    if @구분 = 'd'
    begin
        delete  a
        from    RMS_보험사보종별지급율 as a
        where   a.보험사코드 = @보험사코드
        and     a.보종코드 = @보종코드
    end -- End of if
END



