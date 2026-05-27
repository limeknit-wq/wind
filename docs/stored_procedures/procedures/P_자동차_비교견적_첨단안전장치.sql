

-- ==================================================
-- Author:		김범진
-- Create date: 2025-12-17
-- Description:	자동차_비교견적_첨단안전장치

-- select * from 자동차_비교견적_첨단안전장치
-- ==================================================
CREATE PROCEDURE [dbo].[P_자동차_비교견적_첨단안전장치]
	@구분               varchar(5) = '' -- U:[등록,수정], S:조회
    ,@차량번호	        Varchar(20) = ''
    ,@비교견적일자	    Varchar(10) = ''
    ,@비교견적번호	    Varchar(5) = ''
    ,@특별요율코드	    Varchar(12) = ''
    ,@보험사목록	    Varchar(150) = ''
    ,@등록자            Varchar(15) = ''
AS
BEGIN
    SET NOCOUNT ON;

    if @구분 = 'U' -- 등록
    begin
        if @특별요율코드 = ''
            return

        if not exists(select 'X' from 자동차비교견적(NOLOCK) where 차량번호 = @차량번호 and 비교견적일자 = @비교견적일자 and 비교견적번호 = @비교견적번호)
        begin
            Raiserror('비교견적이 잘못되었습니다.',16, 1, '', '', '')
            return
        end

        insert into 자동차비교견적_특별요율(
            차량번호, 비교견적일자, 비교견적번호, 속성01, 속성02, 특별요율코드, 등록자
        )values(
            @차량번호 ,@비교견적일자 ,@비교견적번호 , '첨단안전장치', @보험사목록, @특별요율코드 ,@등록자
        )
    end

END
