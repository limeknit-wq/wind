

-- ==================================================
-- Author:		임준용
-- Create date: 2017-01-04
-- Description:	사원별 상벌사항 등록/수정/삭제/조회

-- exec P_사원_경력상벌사항 'U','130001','00001','20170101','20170116','20160106','TE','130001'
-- exec P_사원_경력상벌사항 'S',null,'M216443'

-- select * from 사원_상벌
-- truncate table 사원_상벌
-- select * from 공용코드 where 대표코드 = '80500'
-- ==================================================
CREATE PROCEDURE [dbo].[P_사원_경력상벌사항]
    @구분			varchar(2) = '' -- IU:[등록,수정], D:삭제
    ,@일련번호		INT
    ,@사원코드		varchar(15) = ''
    ,@사고명		varchar(10) = ''
    ,@사고시작일	varchar(8) = ''
    ,@사고종료일	varchar(8) = ''
    ,@제재일자		varchar(10) = ''
    ,@제재사항		varchar(10) = ''
    ,@비고			varchar(200) = ''
    ,@등록수정사번	varchar(15) = ''
AS
BEGIN
    SET NOCOUNT ON;
	IF ISNULL(@일련번호,'')=''
	BEGIN
		SET @일련번호 = 0
	END

    declare
        @n시작일자 varchar(10) = '', @n종료일자 varchar(10) = ''

    if @구분 = 'S' -- 조화
    begin
    --	select  a.사원코드,a.상벌코드
    --	        ,a.사고시작일자,a.사고종료일자,a.제재일자,a.제재사항, a.등록사원코드
    --	from    사원_경력상벌사항 a
    --	where   a.사원코드 = @사원코드
		SELECT	A.사원코드
		,		A.비고
		,		A.사고명
		,		A.사고시작일
		,		A.사고종료일
		,		A.일련번호
		,		A.제재사항
		,		A.제재일자
		FROM 사원_상벌 A
		where a.사원코드 = @사원코드

    end -- End of if

    if @구분 = 'IU' -- 등록,수정
    begin
        update  a
        set     a.제재일자 = @제재일자
                ,a.제재사항 = @제재사항
                ,a.사고명 = @사고명
				,사고시작일 = @사고시작일
				,사고종료일 = @사고종료일
				,비고 = @비고
				,수정사원코드 = @등록수정사번
				,수정일자 = getdate()
        from    사원_상벌 a
        where   일련번호 = @일련번호

        if @@ROWCOUNT = 0
        begin
         --   if '' in (@상벌코드,@사고시작일자,@사고종료일자)
         --   begin
         --       Raiserror('사고사항, 사고기간은 필수입력사항입니다.',16, 1, '', '', '')
		--	    RETURN
         --   end

            insert into 사원_상벌(
                사원코드,사고명,사고시작일,사고종료일,제재일자,제재사항,비고,등록사원코드, 수정사원코드, 등록일자, 수정일자
            )
            values(
                @사원코드,@사고명,@사고시작일,@사고종료일,@제재일자,@제재사항,@비고,@등록수정사번,@등록수정사번, getdate(), getdate()
            )
        end -- End of if
    end -- End of if

    if @구분 = 'D' -- 삭제
    begin
        delete  a
        from    사원_상벌 a
        where   일련번호= @일련번호
    end -- End of if
END
 

