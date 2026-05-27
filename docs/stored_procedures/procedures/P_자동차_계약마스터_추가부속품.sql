


-- ==================================================
-- Author:		임준용
-- Create date: 2016-10-21
-- Description:	자동차_계약마스터의 추가부속품 - 등록,수정,삭제,조회

-- sp_help 자동차_추가부속품
-- select * from 자동차_추가부속품

-- exec P_자동차_계약마스터_추가부속품 'S' ,'8'
-- ==================================================
CREATE PROCEDURE [dbo].[P_자동차_계약마스터_추가부속품]
	@구분           varchar(5) = '' -- U:[등록,수정], S:조회
    ,@계약번호      varchar(18)
    ,@부속품코드	Varchar(12) = ''
    ,@부속품금액	Varchar(20) = ''
    ,@등록자        Varchar(15) = ''
AS
BEGIN
    SET NOCOUNT ON;

    declare
        @n계약번호    numeric(18, 0)
        ,@n부속품금액 numeric(18, 0)

    begin try
        if @계약번호 = '' set @n계약번호 = -1 else set @n계약번호 = CONVERT(numeric(18,0),@계약번호)
        if @부속품금액 = '' set @n부속품금액 = 0 else set @n부속품금액 = CONVERT(numeric(18,0),@부속품금액)
    end try
    begin catch
        Raiserror('부속품가액은 숫자만 입력가능합니다.',16, 1, '', '', '')
        return
    end catch

    -- 조회
    if @구분 = 'S' begin
        select  계약번호 ,a.부속품코드 as 상세코드
                ,(select 상세명칭 from gasys.dbo.자동차_공용코드 where 대표코드 = '00005' and 상세코드 = a.부속품코드) as 상세명칭
                ,부속품금액 as AMT
        from    자동차_추가부속품 a
        where   계약번호 = @계약번호
    end

    -- 등록
    if @구분 = 'U' begin
        if @부속품코드 = '' return
        
        if not exists(select 'X' from 자동차_계약마스터 where 계약번호 = @n계약번호)
        begin
            Raiserror('자동차계약이 잘못되었습니다.',16, 1, '', '', '')
            return
        end

        insert into 자동차_추가부속품(
            계약번호 ,부속품코드 ,부속품금액 ,등록자
        )values(
            @n계약번호 ,@부속품코드 ,@n부속품금액 ,@등록자
        )
    end 

    -- 삭제
    if @구분 = 'D' begin
        delete 자동차_추가부속품 where 계약번호 = @n계약번호
    end 
END

