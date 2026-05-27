

-- =============================================
-- Author:		임준용
-- Create date: 2018-06-02
-- Description: 홈페이지 게시판

-- exec P_HOMEP_게시판 1,20,'BO_BOARD_00001','metlife',''
-- =============================================
CREATE PROCEDURE [dbo].[P_HOMEP_게시판]
	@PAGE_NUMBER int -- 페이지번호
    ,@VIEW_COUNT int -- 화면에 보여질 데이터 행 수
    ,@BD_ID      varchar(50) = '' -- 게시판 테이블명
    ,@DB_NAME    varchar(50) = '' -- toLowerCase()
    ,@IDX        varchar(50) = ''
    ,@GONG       varchar(30) = ''
AS
BEGIN
    SET NOCOUNT ON;

    declare
        @STR_SQL        varchar(600) = ''
        ,@STR_TABLE     varchar(100) = ''
        ,@BOARD_FLAG    varchar(100) = ''
        ,@STR_TO_DAY    varchar(8) = ''
        ,@STR_3TH_DAY   varchar(8) = ''
        ,@STR_BD_TYPE   varchar(5) = '' -- 게시판 종류 - WEB : WEB방식, XP : 엑스플랫폼, XP2 : 엑스플랫폼v2, FS_BD : ASP외부 게시판

        ,@N_START_CNT   int -- 시작행 번호
        ,@N_END_CNT     int -- 끝행 번호
        ,@N_RES_CNT     int -- 전체건수

    -- 페이징용 변수설정
    set @N_START_CNT = ((@PAGE_NUMBER - 1) * @VIEW_COUNT) + 1
    set @N_END_CNT = @VIEW_COUNT * (@PAGE_NUMBER)

    set @STR_3TH_DAY = convert(varchar(12), dateadd(dd ,-3, getDate()), 112)
    set @STR_TO_DAY = convert(varchar(12), getDate(), 112)
    set @STR_BD_TYPE = 'WEB'

    if @BD_ID = ''
    begin
        return
    end
    
    create table #tmp_board(
        idx          int
        ,subject     varchar(255)
        ,reg_date    varchar(10)
        ,contents    text
        ,user_name   varchar(50)
        ,new         varchar(5)
        ,gong        varchar(20)
    );

    -- GASYS 2 ------------------------------------------------------------
    
    -- 메트라이프금융서비스 / 2019-06-02 추가
    if @DB_NAME = 'metlife'
    begin
        set @STR_BD_TYPE = 'XP2'
        set @STR_TABLE = 'metlife.dbo.'+@BD_ID
    end

    -- 게시판별 데이터 생성 시작 ------------------------------------------------------------

     -- XP 게시판v2 인 경우
    if @STR_BD_TYPE = 'XP2'
    begin 
        set @STR_SQL = ''
        set @STR_SQL = @STR_SQL + ' insert into #tmp_board'
        set @STR_SQL = @STR_SQL + ' select a.idx'
        set @STR_SQL = @STR_SQL + '        ,a.TITLE as subject'
        set @STR_SQL = @STR_SQL + '        ,convert(varchar(8),a.REGDATE,112) as reg_date'
        set @STR_SQL = @STR_SQL + '        ,a.CONTENTS as contents'
        set @STR_SQL = @STR_SQL + '        ,b.사원명 as user_name'
        set @STR_SQL = @STR_SQL + '        ,case when convert(varchar(8), a.REGDATE, 112)'
        set @STR_SQL = @STR_SQL + '             between '''+@STR_3TH_DAY+''' and '''+@STR_TO_DAY+''''
        set @STR_SQL = @STR_SQL + '             then ''NEW'' else '''''
        set @STR_SQL = @STR_SQL + '         end as new'
        set @STR_SQL = @STR_SQL + '         ,case when a.USENOTICE = ''1'''
        set @STR_SQL = @STR_SQL + '             then ''[공지]'''
        set @STR_SQL = @STR_SQL + '             else '''''
        set @STR_SQL = @STR_SQL + '         end as gong'
        set @STR_SQL = @STR_SQL + ' from    '+@STR_TABLE+' as a (nolock)'
        set @STR_SQL = @STR_SQL + ' inner join'
        set @STR_SQL = @STR_SQL + '         '+@DB_NAME+'.dbo.사원마스터v as b (nolock)'
        set @STR_SQL = @STR_SQL + ' on      a.NO_EMP = b.사원코드'
        -- set @STR_SQL = @STR_SQL + ' order by gong desc, reg_date desc,subject desc'
        exec(@STR_SQL)
    end
    
    -- 게시판별 데이터 생성 끝 ------------------------------------------------------------

    if @IDX <> ''
    begin
        select  idx,subject
                ,isnull(left(reg_date, 4)+'-'+substring(reg_date ,5 ,2)+'-'+right(reg_date, 2), '') as reg_date
                ,isnull(contents, '') as contents
                ,isnull(user_name, '') as user_name
                ,'' as new
                ,gong
        from    #tmp_board
        where   idx = @IDX
    end
	else
    begin
        -- 공지사항 글 생성
        select  idx,subject,reg_date,contents,user_name
                ,new,gong,top_view
        into    #tmp_gong
        from (
            /*
            select  idx,subject,reg_date,contents,user_name
                    ,'' as new
                    ,'[시스템 공지]' as gong
                    ,0 as top_view
            from    gasys.dbo.모바일게시판
            union all
            */
            select  top 5
                    idx,subject,reg_date,contents,user_name
                    ,new,gong
                    ,1 as top_view
            from    #tmp_board
            where   gong = '[공지]'
            order by reg_date desc
        ) as a

        -- 결과생성
        select  row_number() over(order by a.top_view,a.reg_date desc,a.subject desc) as rownum
                ,a.idx,a.subject,a.reg_date,a.contents,a.user_name
                ,a.new,a.gong,a.top_view
        into    #tmp_res
		from (
            /*
            select  idx,subject,reg_date,contents,user_name
                    ,new,gong,top_view
            from    #tmp_gong
            union all
            */
            -- 공지사항에 등록된 글은 일반리스트에서는 안보이게
            select  idx,subject,reg_date,contents,user_name
                    ,new,gong
                    ,2 as top_view
            from    #tmp_board
            where   idx not in(select #tmp_gong.idx from #tmp_gong where top_view = 1)
        ) as a

         set @N_RES_CNT = @@ROWCOUNT

        create index Idx2 ON #tmp_res(rownum)

		-- 결과 
        select  idx ,subject
                ,isnull(left(reg_date, 4)+'-'+substring(reg_date ,5 ,2)+'-'+right(reg_date, 2), '') as reg_date
                ,isnull(contents, '') as contents
                ,isnull(user_name, '') as user_name
                ,new,gong,top_view
                ,@N_RES_CNT as res_cnt
        from    #tmp_res
        where   rownum between @N_START_CNT and @N_END_CNT
	end -- End of if-else
END


