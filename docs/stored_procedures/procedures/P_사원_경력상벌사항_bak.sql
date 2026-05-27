

-- ==================================================
-- Author:		임준용
-- Create date: 2017-01-04
-- Description:	사원별 상벌사항 등록/수정/삭제/조회

-- exec P_사원_경력상벌사항 'U','130001','00001','20170101','20170116','20160106','TE','130001'
-- exec P_사원_경력상벌사항 'S','160512'

-- select * from 사원_경력상벌사항
-- select * from 공용코드 where 대표코드 = '80500'
-- ==================================================
CREATe PROCEDURE [dbo].[P_사원_경력상벌사항_bak]
    @구분          varchar(20) = '' -- U:[등록,수정], D:삭제, S:조회
    ,@사원코드     varchar(15) = ''
    ,@상벌코드     varchar(10) = ''
    ,@사고시작일자 varchar(10) = ''
    ,@사고종료일자 varchar(10) = ''
    ,@제재일자     varchar(10) = ''
    ,@제재사항     varchar(100) = ''
    ,@등록자       varchar(15) = ''
AS
BEGIN
    SET NOCOUNT ON;

    declare
        @n시작일자 varchar(10) = '', @n종료일자 varchar(10) = ''

    if @구분 = 'S' -- 조화
    begin
        select  a.사원코드,a.상벌코드
                ,a.사고시작일자,a.사고종료일자,a.제재일자,a.제재사항, a.등록사원코드
        from    사원_경력상벌사항 a
        where   a.사원코드 = @사원코드
    end -- End of if

    if @구분 = 'U' -- 등록,수정
    begin
        update  a
        set     a.제재일자 = @제재일자
                ,a.제재사항 = @제재사항
				,수정사원코드 = @등록자
				,수정일자 = getdate()
        from    사원_경력상벌사항 a
        where   사원코드 = @사원코드
        and     상벌코드 = @상벌코드
        and     사고시작일자 = @사고시작일자
        and     사고종료일자 = @사고종료일자

        if @@ROWCOUNT = 0
        begin
            if '' in (@상벌코드,@사고시작일자,@사고종료일자)
            begin
                Raiserror('사고사항, 사고기간은 필수입력사항입니다.',16, 1, '', '', '')
			    RETURN
            end

            insert into 사원_경력상벌사항(
                사원코드,상벌코드,사고시작일자,사고종료일자,제재일자,제재사항,등록사원코드, 수정사원코드
            )
            values(
                @사원코드,@상벌코드,@사고시작일자,@사고종료일자,@제재일자,@제재사항,@등록자,@등록자
            )
        end -- End of if
    end -- End of if

    if @구분 = 'D' -- 삭제
    begin
        delete  a
        from    사원_경력상벌사항 a
        where   사원코드 = @사원코드
        and     상벌코드 = @상벌코드
        and     사고시작일자 = @사고시작일자
        and     사고종료일자 = @사고종료일자
    end -- End of if
END
 

