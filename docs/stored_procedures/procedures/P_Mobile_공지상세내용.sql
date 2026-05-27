/*
 모바일 공지사항 내용 조회용 SP

1. readcount 에 더해서 넣고
2. 파일존재유무 체크후
3. 셀렉트

*/
-- EXEC P_Mobile_공지상세내용  1157, 'ADMIN'    "    -- 공지사항조회

-- =============================================
CREATE PROCEDURE [dbo].[P_Mobile_공지상세내용]
	@번호			int
	,@사원번호    varchar(64) -- 현재 페이지번호page
 
AS
BEGIN
	 
	SET NOCOUNT ON;

	-- count insert
    /*
	declare @유무 int set @유무 = (select count(*) from BO_BOARD_is_read where board_idx = @번호 and no_emp = @사원번호 and board_id = '00001')
	if @유무 = 0 
		begin 
				insert into BO_BOARD_is_read  (board_id, board_idx, no_emp, read_date) values ('00001', @번호, @사원번호,getdate())
		end
        */
	select (select count(*) from  MEGA2014_BBS.DBO.BO_BOARD_is_read  where BOARD_ID = '07010301' and BOARD_IDX = @번호 ) as read_count, title, contents, CONVERT(CHAR(10), regdate, 23)  as editdate from MEGA2014_BBS.DBO.BO_BOARD_07010301 where idx = @번호
	--select * from BO_BOARD_00001 where idx = @번호
			

END