

-- ==================================================
-- Author:		임준용
-- Create date: 2016-07-03
-- Description:	자동차 비교견적의 특별요율

-- select * from 자동차비교견적_특별요율
-- ==================================================
CREATE PROCEDURE [dbo].[P_자동차_비교견적_특별요율]
	@구분               varchar(5) = '' -- U:[등록,수정], S:조회
    ,@차량번호	        Varchar(20) = ''
    ,@비교견적일자	    Varchar(10) = ''
    ,@비교견적번호	    Varchar(5) = ''
    ,@특별요율코드	    Varchar(12) = ''
    ,@등록자            Varchar(15) = ''
AS
BEGIN
    SET NOCOUNT ON;

    if @구분 = 'S' -- 조회
    begin
        select  차량번호 ,비교견적일자 ,비교견적번호 ,특별요율코드 as 상세코드
                ,(
                    select 상세명칭
                    from    gasys.dbo.자동차_공용코드 (nolock)
                    where   대표코드 = '00004'
                    and     상세코드 = a.특별요율코드
                ) as 상세명칭
                ,속성01 ,속성02 ,속성03
        from    자동차비교견적_특별요율 a (nolock)
        where   차량번호 = @차량번호
        and     비교견적일자 = @비교견적일자
        and     비교견적번호 = @비교견적번호
        
    end

    if @구분 = 'U' -- 등록
    begin
        if @특별요율코드 = ''
            return

        if not exists(select 'X' from 자동차비교견적 (nolock) where 차량번호 = @차량번호 and 비교견적일자 = @비교견적일자 and 비교견적번호 = @비교견적번호)
        begin
            Raiserror('비교견적이 잘못되었습니다.',16, 1, '', '', '')
            return
        end

        insert into 자동차비교견적_특별요율(
            차량번호 ,비교견적일자 ,비교견적번호 ,특별요율코드 ,등록자
        )values(
            @차량번호 ,@비교견적일자 ,@비교견적번호 ,@특별요율코드 ,@등록자
        )
    end

    if @구분 = 'D' -- 삭제
    begin
        delete  자동차비교견적_특별요율
        where   차량번호 = @차량번호
        and     비교견적일자 = @비교견적일자
        and     비교견적번호 = @비교견적번호
    end
END
