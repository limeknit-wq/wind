


-- ==================================================
-- Author:		임준용
-- Create date: 2016-10-21
-- Description:	자동차_수납 - 등록,수정,삭제,조회

-- sp_help 자동차_수납
-- select * from 자동차_수납
-- ==================================================
CREATE PROCEDURE [dbo].[P_자동차_계약마스터_수납]
	@구분       varchar(5) = '' -- U:[등록,수정], S:조회, D:삭제
    ,@계약번호  Varchar(18) = ''
    ,@회차	    Varchar(18) = ''
    ,@수납구분	Varchar(20) = ''
    ,@보험료	Varchar(18) = ''
    ,@영수일자	Varchar(10) = ''
    ,@분납일자	Varchar(10) = ''
    ,@최고일자	Varchar(10) = ''
    ,@등록자	Varchar(15) = ''
AS
BEGIN
    SET NOCOUNT ON;

    declare
        @n계약번호  numeric(18,0)
        ,@n회차     int   
        ,@n보험료   numeric(18,0)

    -- 형변환
    begin try
        if @계약번호 = '' set @n계약번호 = -1 else set @n계약번호 = CONVERT(numeric(18,0),@계약번호)
        if @회차     = '' set @n회차     = 0  else set @n회차     = CONVERT(int,@회차)
        if @보험료   = '' set @n보험료   = 0  else set @n보험료   = CONVERT(numeric(18,0),@보험료)
    end try
    begin catch
        Raiserror('"회차, 보험료" 은 숫자만 입력가능합니다.',16, 1, '', '', '')
        return
    end catch
    
    -- 조히
    if @구분 = 'S' begin
        select  계약번호 ,회차 ,수납구분 ,보험료 ,영수일자 ,분납일자 ,최고일자
        from    자동차_수납 (nolock)
        where   계약번호 = @n계약번호
        order by 영수일자 desc
    end

    -- 등록, 수정
    if @구분 = 'U' begin
        -- 계약등록 검사
        if not exists(select 'X' from 자동차_계약마스터 where 계약번호 = @n계약번호) begin
            Raiserror('"계약등록 후 수납저장이 가능합니다.',16, 1, '', '', '')
            return
        end

        update  자동차_수납
        set     수납구분 = @수납구분
                ,보험료 = @n보험료
                ,영수일자 = @영수일자
                ,분납일자 = @분납일자
                ,최고일자 = @최고일자
        where   계약번호 = @n계약번호
        and     회차 = @n회차
        
        if @@ROWCOUNT = 0 begin
            insert into 자동차_수납(
                계약번호 ,회차 ,수납구분 ,보험료 ,영수일자 ,분납일자 ,최고일자 ,등록자
            )values(
                @n계약번호 ,@n회차 ,@수납구분 ,@n보험료 ,@영수일자 ,@분납일자 ,@최고일자 ,@등록자
            )
        end -- End of if : insert
    end -- End of if : 등록, 수정

    -- 삭제
    if @구분 = 'D' begin
        delete from 자동차_수납 where 계약번호 = @n계약번호 and 회차 = @n회차
    end
END

