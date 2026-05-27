/*
 모바일 게시판 조회용 SP

*/
-- EXEC P_Mobile_게시판 '','', 'M_MAIN','99','130840'   -- 메인 공지사항
-- EXEC P_Mobile_게시판  '','', 'M_GONGI','99','130840' -- 공지사항 상세리스트 
-- EXEC P_Mobile_게시판 '','', 'M_QNA','99','130840'    -- QnA 상세리스트 

-- EXEC P_Mobile_게시판 '','', 'M_MAIN','99','130840'

-- =============================================
create PROCEDURE [dbo].[P_Mobile_qna게시판]
	@페이지번호    int -- 현재 페이지번호page
   ,@레코드수     int -- 페이지당 출력할 레코드 갯수 limit
,  @MOD			AS NVARCHAR(10)
, @조직권한		AS NVARCHAR(10)
, @사원코드		AS NVARCHAR(10)
-- , @search_where AS NVARCHAR(100)
-- , @iTop      int 
-- , @iPage     int
-- , @검색어    as varchar(100)   ==> 여기에 where 절을 넣어서, 
 
AS
BEGIN
	 
	SET NOCOUNT ON;
	declare @권한코드 varchar(10)
        ,@n시작번호   int
        ,@n끝번호     int
		, @total_cnt int 
    set @n시작번호 = ((@페이지번호 - 1) * @레코드수) + 1
    set @n끝번호 = @레코드수 * (@페이지번호)

	select @권한코드 = 권한코드 from 사원마스터v where 사원코드 = @사원코드 

    IF @MOD = 'total' -- 전체 qna  -----------------------------------------------------
	BEGIN
	
			   set @total_cnt = (  select count(*) from BO_BOARD_00005 a  INNER JOIN  사원마스터v b ON a.NO_EMP = b.사원코드
				where 	  ISNULL(a.DELYN,0) = 0  and  ( isNull(a.READLEVEL,'')='' OR a.READLEVEL like '%'+@권한코드+'%' )  )
				
		select	 top 20	
				a.ParentIDX
		,		a.ParentSEQ
		,		a.IDX  
		,		a.NO_EMP 
		,		case when len(a.rep_noemp  ) > 0 then '답변완료' else '답변전' end as answer --답변내용
		,		b.사원명 NM_KORNAME
		,		left(a.TITLE,20)+'...' as TITLE
		,		a.MOVEGBN
		,		convert(varchar(5),a.REGDATE,101) yymm
		,		a.REGDATE 
		,		convert(varchar(5),a.reqend_date,101) as reqend_date
		,		'Gulim,9,bold' as Bfont
		,		(select count(*) from BO_BOARD_FILE where BOARD_ID = '00005' and idx = a.idx)  AS FILECOUNT
		,		@total_cnt as total_cnt
		 
		from	BO_BOARD_00005 a 
				 INNER JOIN  사원마스터v b ON a.NO_EMP = b.사원코드 
				  
		where	--a.USENOTICE = 1
		   ISNULL(a.DELYN,0) = 0 
		-- and	(convert(varchar(8),a.NOTICEFROM,112) <=  convert(varchar(8),getdate(),112))
		-- and	(convert(varchar(8),a.NOTICETO,112) >=  convert(varchar(8),getdate(),112))
 
		  and    ( isNull(a.READLEVEL,'')='' OR a.READLEVEL like '%'+@권한코드+'%' )
        
        -- AND #BOARD_ID# IN (	SELECT BOARD_ID FROM BO_BOARD_ADMIN B WHERE BOARD_ID=#BOARD_ID# 
         --                      AND (ISNULL(VIEWLEVEL,'') ='' OR VIEWLEVEL like '%'+#gds_userInfo.CD_AUTHORITY#+'%' OR ADMIN_ID IN (#gds_userInfo.NO_EMP#)))

				and a.IDX between @n시작번호 and @n끝번호
		 
		 ORDER BY  REGDATE DESC
		-- ORDER BY isNull(a.GSEQ,99), ParentIDX desc,ParentSEQ, REGDATE DESC



	END

	else if @MOD = 'many'  -- 자주하는 qna ---------------------------------------------
	BEGIN
		
			   set @total_cnt = (  select count(*) from BO_BOARD_00005 a  INNER JOIN  사원마스터v b ON a.NO_EMP = b.사원코드
				where 	  ISNULL(a.DELYN,0) = 0  and  ( isNull(a.READLEVEL,'')='' OR a.READLEVEL like '%'+@권한코드+'%' )  )
				
		select	 top 20	
				a.ParentIDX
		,		a.ParentSEQ
		,		a.IDX  
		,		a.NO_EMP 
		,		case when len(a.rep_noemp  ) > 0 then '답변완료' else '답변전' end as answer --답변내용
		,		b.사원명 NM_KORNAME
		,		left(a.TITLE,20)+'...' as TITLE
		,		a.MOVEGBN
		,		convert(varchar(5),a.REGDATE,101) yymm
		,		a.REGDATE 
		,		convert(varchar(5),a.reqend_date,101) as reqend_date
		,		'Gulim,9,bold' as Bfont
		,		(select count(*) from BO_BOARD_FILE where BOARD_ID = '00005' and idx = a.idx)  AS FILECOUNT
		,		@total_cnt as total_cnt
		 
		from	BO_BOARD_00005 a 
				 INNER JOIN  사원마스터v b ON a.NO_EMP = b.사원코드 
				  
		where	--a.USENOTICE = 1
		   ISNULL(a.DELYN,0) = 0 
		-- and	(convert(varchar(8),a.NOTICEFROM,112) <=  convert(varchar(8),getdate(),112))
		-- and	(convert(varchar(8),a.NOTICETO,112) >=  convert(varchar(8),getdate(),112))
 
		  and    ( isNull(a.READLEVEL,'')='' OR a.READLEVEL like '%'+@권한코드+'%' )
        
        -- AND #BOARD_ID# IN (	SELECT BOARD_ID FROM BO_BOARD_ADMIN B WHERE BOARD_ID=#BOARD_ID# 
         --                      AND (ISNULL(VIEWLEVEL,'') ='' OR VIEWLEVEL like '%'+#gds_userInfo.CD_AUTHORITY#+'%' OR ADMIN_ID IN (#gds_userInfo.NO_EMP#)))

				and a.IDX between @n시작번호 and @n끝번호
		 
		 ORDER BY  REGDATE DESC
		-- ORDER BY isNull(a.GSEQ,99), ParentIDX desc,ParentSEQ, REGDATE DESC
	end

   IF @MOD = 'my' -- 나의 qna  ---------------------------------------------------------------------------------------------------------------
	BEGIN

			   set @total_cnt = (  select count(*) from BO_BOARD_00005 a  INNER JOIN  사원마스터v b ON a.NO_EMP = b.사원코드
				where 	  ISNULL(a.DELYN,0) = 0  and  ( isNull(a.READLEVEL,'')='' OR a.READLEVEL like '%'+@권한코드+'%' )  )
				
		select	 top 20	
				a.ParentIDX
		,		a.ParentSEQ
		,		a.IDX  
		,		a.NO_EMP 
		,		case when len(a.rep_noemp  ) > 0 then '답변완료' else '답변전' end as answer --답변내용
		,		b.사원명 NM_KORNAME
		,		left(a.TITLE,20)+'...' as TITLE
		,		a.MOVEGBN
		,		convert(varchar(5),a.REGDATE,101) yymm
		,		a.REGDATE 
		,		convert(varchar(5),a.reqend_date,101) as reqend_date
		,		'Gulim,9,bold' as Bfont
		,		(select count(*) from BO_BOARD_FILE where BOARD_ID = '00005' and idx = a.idx)  AS FILECOUNT
		,		@total_cnt as total_cnt
		 
		from	BO_BOARD_00005 a 
				 INNER JOIN  사원마스터v b ON a.NO_EMP = b.사원코드 
				  
		where	--a.USENOTICE = 1
		   ISNULL(a.DELYN,0) = 0 
		-- and	(convert(varchar(8),a.NOTICEFROM,112) <=  convert(varchar(8),getdate(),112))
		-- and	(convert(varchar(8),a.NOTICETO,112) >=  convert(varchar(8),getdate(),112))
 
		  and    ( isNull(a.READLEVEL,'')='' OR a.READLEVEL like '%'+@권한코드+'%' )
        
        -- AND #BOARD_ID# IN (	SELECT BOARD_ID FROM BO_BOARD_ADMIN B WHERE BOARD_ID=#BOARD_ID# 
         --                      AND (ISNULL(VIEWLEVEL,'') ='' OR VIEWLEVEL like '%'+#gds_userInfo.CD_AUTHORITY#+'%' OR ADMIN_ID IN (#gds_userInfo.NO_EMP#)))

				and a.IDX between @n시작번호 and @n끝번호
		 
		 ORDER BY  REGDATE DESC
		-- ORDER BY isNull(a.GSEQ,99), ParentIDX desc,ParentSEQ, REGDATE DESC
	END

END