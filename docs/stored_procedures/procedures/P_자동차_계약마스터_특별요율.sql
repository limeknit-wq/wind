

-- ==================================================
-- Author:		임준용
-- Create date: 2016-11-21
-- Description:	자동차 계약의 특별요율

-- sp_help 자동차_특별요율
-- select * from 자동차_특별요율
-- ==================================================
CREATE PROCEDURE [dbo].[P_자동차_계약마스터_특별요율]
	@구분          varchar(5) = '' -- U:[등록,수정], S:조회
    ,@계약번호     varchar(15) = ''
    ,@특별요율코드 Varchar(12) = ''
    ,@등록자       Varchar(15) = ''
AS
BEGIN
    SET NOCOUNT ON;

    declare
        @n계약번호 numeric(18, 0)

    if @계약번호 = '' set @n계약번호 = -1 else set @n계약번호 = CONVERT(numeric(18,0),@계약번호)

    if @구분 = 'S' -- 조회
    begin
        select  a.계약번호,a.특별요율코드 as 상세코드
                ,(select 상세명칭 from gasys.dbo.자동차_공용코드 where 대표코드 = '00004' and 상세코드 = a.특별요율코드) as 상세명칭
        from    자동차_특별요율 a
        where   a.계약번호 = @계약번호
    end

    if @구분 = 'U' -- 등록
    begin
        if @특별요율코드 = ''
            return

        if not exists(select 'X' from 자동차_계약마스터 where 계약번호 = @계약번호)
        begin
            Raiserror('자동차계약이 잘못되었습니다.',16, 1, '', '', '')
            return
        end

        insert into 자동차_특별요율(
            계약번호,특별요율코드,등록자
        )values(
            @n계약번호,@특별요율코드,@등록자
        )
    end

    if @구분 = 'D' -- 삭제
    begin
        delete from 자동차_특별요율 where 계약번호 = @n계약번호
    end
END
