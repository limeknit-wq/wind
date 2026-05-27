

-- 신전산 MegaNet 반영 완료

-- =============================================
-- Author:	임준용
-- Create date: 2018.01.24
-- Description: 

-- select * from 메가에프_수수료등급반영 order by 등록일자 desc
-- =============================================
create PROCEDURE [dbo].[P_메가에프_수수료등급반영]
(
    @구분           varchar(1) = '' -- i:등록,d:삭제
    ,@업적년월      varchar(10) = ''
    ,@사원코드      varchar(20) = ''
    ,@반영직급      varchar(5) = ''
    ,@반영직급_손보 varchar(5) = '' -- 2021.02.03 추가
    ,@가동여부      varchar(5) = ''
    ,@관리자확인    varchar(5) = ''
    ,@비고          varchar(200) = ''
    ,@등록자        varchar(20) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

    declare
        @MSG varchar(150)

    set @업적년월 = left(@업적년월,6)

    if exists(select 'X' from 메가에프_마감마스터 where 업적년월 = @업적년월 and 수수료등급마감 = 'T')
    begin
        set @MSG = '해당 업적년월['+@업적년월+']은 이미 마감되었습니다.'
        Raiserror(@MSG,16, 1, '', '', '')
        return
    end

    if exists(select 'X' from 메가에프_수수료등급반영 (nolock) where 업적년월 = @업적년월 and 사원코드 = @사원코드)
    begin
        delete  a
        from    메가에프_수수료등급반영 as a
        where   업적년월 = @업적년월
        and     사원코드 = @사원코드

        -- 삭제인 경우에는 삭제만
        if @구분 = 'd'
        begin
            return
        end -- End of if
    end -- End of if

    insert into 메가에프_수수료등급반영(
        업적년월,사원코드,반영직급,반영직급_손보,가동여부,관리자확인
        ,비고,등록여부,등록사원코드
    )values(
        @업적년월,@사원코드,@반영직급,@반영직급_손보,@가동여부,@관리자확인
        ,@비고,'T',@등록자
    )
END

