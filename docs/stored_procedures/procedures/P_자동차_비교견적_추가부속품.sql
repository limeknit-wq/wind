

-- ==================================================
-- Author:		임준용
-- Create date: 2016-07-03
-- Description:	자동차 비교견적의 추가부속품

-- exec P_자동차_비교견적_추가부속품 'S', '22주4604' , '20160704' ,'17' 

-- select * from 자동차비교견적_추가부속품
-- ==================================================
CREATE PROCEDURE [dbo].[P_자동차_비교견적_추가부속품]
	@구분               varchar(5) = '' -- U:[등록,수정], S:조회
    ,@차량번호	        Varchar(20) = ''
    ,@비교견적일자	    Varchar(10) = ''
    ,@비교견적번호	    Varchar(5) = ''
    ,@부속품코드	    Varchar(12) = ''
    ,@부속품금액	    Varchar(20) = ''
    ,@등록자            Varchar(15) = ''
AS
BEGIN
    SET NOCOUNT ON;

    declare
        @n부속품금액 numeric(18, 0)

    if @구분 = 'S' -- 조회
    begin
        select  차량번호 ,비교견적일자 ,비교견적번호 ,부속품코드 as 상세코드
                ,(
                    select  상세명칭
                    from    gasys.dbo.자동차_공용코드
                    where   대표코드 = '00005'
                    and     상세코드 = a.부속품코드
                ) as 상세명칭
                ,부속품금액 as AMT
        from    자동차비교견적_추가부속품 a
        where   차량번호 = @차량번호
        and     비교견적일자 = @비교견적일자
        and     비교견적번호 = @비교견적번호
    end

    if @구분 = 'U' -- 등록
    begin
        if @부속품코드 = ''
            return

        begin try
            if @부속품금액 = '' set @n부속품금액 = 0 else set @n부속품금액 = CONVERT(numeric(18,0),@부속품금액)
        end try
        begin catch
            Raiserror('부속품가액은 숫자만 입력가능합니다.',16, 1, '', '', '')
            return
        end catch

        if not exists(select 'X' from 자동차비교견적 where 차량번호 = @차량번호 and 비교견적일자 = @비교견적일자 and 비교견적번호 = @비교견적번호)
        begin
            Raiserror('비교견적이 잘못되었습니다.',16, 1, '', '', '')
            return
        end

        insert into 자동차비교견적_추가부속품(
            차량번호 ,비교견적일자 ,비교견적번호 ,부속품코드 ,부속품금액 ,등록자
        )values(
            @차량번호 ,@비교견적일자 ,@비교견적번호 ,@부속품코드 ,@n부속품금액 ,@등록자
        )
    end 

    if @구분 = 'D' -- 삭제
    begin
        delete  자동차비교견적_추가부속품
        where   차량번호 = @차량번호
        and     비교견적일자 = @비교견적일자
        and     비교견적번호 = @비교견적번호
    end 
END
