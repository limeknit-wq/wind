

-- 신전산 MegaNet 반영 완료

-- =============================================
-- Author:	임준용
-- Create date: 2018.01.24
-- Description: 

-- select * from 메가에프_마감마스터

-- exec P_메가에프_수수료등급반영_마감관리 's'
-- =============================================
create PROCEDURE [dbo].[P_메가에프_수수료등급반영_마감관리]
(
    @구분         varchar(1) = '' -- i:[등록,수정],d:삭제,s:조회
    ,@업적년월    varchar(10) = ''
    ,@마감여부    varchar(2) = '' -- T:마감, F:미마감
    ,@등록자      varchar(20) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

    declare
        @MSG varchar(150)

    set @업적년월 = left(@업적년월,6)
    set @마감여부 = case when @마감여부 = 'T' then 'T' else 'F' end

    -- 조회
    if @구분 = 's'
    begin
		select  업적년월,수수료등급마감,case when 수수료등급마감 = 'T' then '마감' else '' end 마감여부
				,등록사원코드,수정사원코드
        into	#마감
		from    메가에프_마감마스터 (nolock)

		if isnull(@업적년월,'') <> ''
		begin
			delete from #마감 where 업적년월 <> @업적년월
		end

        select  업적년월,수수료등급마감,case when 수수료등급마감 = 'T' then '마감' else '' end 마감여부
				,등록사원코드,수정사원코드
        from    #마감 (nolock)
        order by 업적년월 desc

        return
    end

    -- 삭제
    if @구분 = 'd'
    begin
        delete  a
        from    메가에프_마감마스터 as a
        where   업적년월 = @업적년월

        return
    end

    -- update, insert
    update  a
    set     수수료등급마감 = @마감여부
            ,수정사원코드 = @등록자
    from    메가에프_마감마스터 as a
    where   업적년월 = @업적년월

    if @@ROWCOUNT = 0
    begin
        insert into 메가에프_마감마스터(
            업적년월,수수료등급마감,등록사원코드
        )values(
            @업적년월,@마감여부,@등록자
        )
    end
END


