/*
 모바일 게시판 조회용 SP

*/
-- EXEC P_Mobile_게시판 '','', 'M_MAIN','99','admin'   -- 메인 공지사항
-- EXEC P_Mobile_게시판 '2','20', 'M_GONGI','99','admin','',''   -- 메인 공지사항

-- =============================================
CREATE PROCEDURE [dbo].[P_Mobile_게시판]
    @페이지번호     INT -- 현재 페이지번호PAGE
    ,@레코드수      INT -- 페이지당 출력할 레코드 갯수 LIMIT
    ,@MOD           NVARCHAR(10) = ''
    ,@조직권한      NVARCHAR(10) = ''
    ,@사원코드      NVARCHAR(10) = ''
    ,@검색어        VARCHAR(100) = ''
    ,@리스트타입    VARCHAR(10) = ''  -- QNA 에서 MY 는 나의질문   OFTEN은 자주하는 질문
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @권한코드     VARCHAR(10)
        ,@N시작번호   INT
        ,@N끝번호     INT

    SET @N시작번호 = ((@페이지번호 - 1) * @레코드수) + 1
    SET @N끝번호 = @레코드수 * (@페이지번호)

    SELECT @권한코드 = 권한코드 FROM 사원마스터V (NOLOCK) WHERE 사원코드 = @사원코드 

    IF @MOD = 'M_MAIN' -- 모바일, 메인 <공지사항>  -----------------------------------------------------
    BEGIN
        SELECT  TOP 4
                A.PARENTIDX
                ,A.PARENTSEQ
                ,A.IDX
                ,A.NO_EMP 
                ,B.사원명 AS NM_KORNAME
                ,LEFT(A.TITLE,15)+'...' AS TITLE
                ,A.MOVEGBN
                ,CONVERT(VARCHAR(5),A.REGDATE,101) AS YYMM
                ,A.REGDATE 
                ,'GULIM,9,BOLD' AS BFONT
                ,(SELECT COUNT(*) FROM MEGA2014_BBS.DBO.BO_BOARD_FILE (NOLOCK) WHERE BOARD_ID = '07010301' AND IDX = A.IDX)  AS FILECOUNT
        FROM    MEGA2014_BBS.DBO.BO_BOARD_07010301 AS A (NOLOCK)
        INNER JOIN
                사원마스터V AS B (NOLOCK)
        ON      A.NO_EMP = B.사원코드
        WHERE   ISNULL(A.DELYN,0) = 0   
        AND     ( ISNULL(A.READLEVEL,'') ='' OR A.READLEVEL LIKE '%'+@권한코드+'%' )
        ORDER BY  REGDATE DESC 

        RETURN
    END -- END OF IF : 모바일 메인 공지사항

    -- 모바일, 공지상세 리스트 ---------------------------------------------
    IF @MOD = 'M_GONGI'
    BEGIN
        SELECT  P.IDX,P.PARENTIDX, P.PARENTSEQ, P.PARENTLVL
                ,MAX(P.CATEGORY) AS CATEGORY
                ,MAX(P.USENOTICE) AS USENOTICE
                ,MIN(P.GSEQ) AS GSEQ
                ,MAX(P.NOTICEFROM) AS NOTICEFROM
                ,MAX(P.NOTICETO) AS NOTICETO
                ,MAX(P.USEIMPORTANT) AS USEIMPORTANT
                ,MAX(P.NO_EMP) AS NO_EMP
                ,MAX(P.NM_KORNAME) AS NM_KORNAME
                ,MAX(' '+P.TITLE) + + CASE WHEN MAX(P.REPLYCOUNT) > 0 THEN ' ('+CONVERT(VARCHAR(10),MAX(P.REPLYCOUNT))+')' ELSE '' END AS TITLE 
                ,MAX(P.NCNT) AS NCNT
                ,MAX(P.REPLYCOUNT) AS REPLYCOUNT
                ,MAX(P.READCOUNT) AS READCOUNT
                ,MAX(P.FILECOUNT) AS FILECOUNT
                ,MAX(P.MOVEGBN) AS MOVEGBN
                ,MAX(P.VOTE) AS VOTE
                ,MAX(P.REGDATE) AS REGDATE 

                ,MAX(P.BO_NEW_TYPE) AS BO_NEW_TYPE
                ,MAX(P.BO_IMP_TYPE) AS BO_IMP_TYPE
                ,MAX(P.BO_NOTICE_TYPE) AS BO_NOTICE_TYPE

                ,MAX(P.MOVIEURL) AS MOVIEURL
                ,MAX(P.BFONT) AS BFONT
                ,MAX(P.BPADDING) AS BPADDING
                ,MAX(P.BBGROUND) AS BBGROUND 
        INTO    #TMP_GONGI
        FROM (
            SELECT TOP 10 A.IDX, A.PARENTIDX, A.PARENTSEQ , A.PARENTLVL, A.CATEGORY ,A.USENOTICE 
                    ,(CASE WHEN A.PARENTLVL > 0 THEN (SELECT GSEQ FROM MEGA2014_BBS.DBO.BO_BOARD_07010301 (NOLOCK) WHERE PARENTIDX = A.PARENTIDX AND PARENTLVL=0) ELSE ISNULL(A.GSEQ,99) END) AS GSEQ 
                    --,ISNULL(A.GSEQ,99) AS GSEQ 

                    ,A.NOTICEFROM ,A.NOTICETO ,A.USEIMPORTANT
                    ,A.NO_EMP ,B.사원명 NM_KORNAME, A.TITLE, A.MOVIEURL, 1 AS NCNT
                    ,(SELECT COUNT(*) FROM MEGA2014_BBS.DBO.BO_REPLY_COMMENT (NOLOCK) WHERE BOARD_ID = '07010301' AND IDX = A.IDX) AS REPLYCOUNT
                    ,(SELECT COUNT(*) FROM MEGA2014_BBS.DBO.BO_BOARD_IS_READ (NOLOCK) WHERE BOARD_ID = '07010301' AND BOARD_IDX = A.IDX) AS READCOUNT 
                    ,CASE WHEN (SELECT COUNT(*) FROM MEGA2014_BBS.DBO.BO_BOARD_FILE (NOLOCK) WHERE BOARD_ID = '07010301' AND IDX = A.IDX) > 0 THEN 'THEME://IMAGES/ICO_WF_ADDFILE.PNG' ELSE '' END AS FILECOUNT
                    ,A.MOVEGBN
                    ,A.VOTE, A.REGDATE
                    ,CASE WHEN (DATEDIFF ( DAY , A.REGDATE , GETDATE())) < 8 THEN 'THEME://IMAGES/ICO_WF_NEW.PNG'   ELSE ''  END AS BO_NEW_TYPE

                    ,CASE WHEN ((CONVERT(VARCHAR(8),A.NOTICEFROM,112) <=  CONVERT(VARCHAR(8),GETDATE(),112)) AND (CONVERT(VARCHAR(8),A.NOTICETO,112) >=  CONVERT(VARCHAR(8),GETDATE(),112))) THEN
                            CASE WHEN A.USEIMPORTANT = '1' THEN 'THEME://IMAGES/ICO_WF_IMPORTANT.PNG' ELSE '' END
                        ELSE ''
                    END AS BO_IMP_TYPE
                    ,'THEME://IMAGES/ICO_WF_NOTICE.PNG' AS BO_NOTICE_TYPE
                    ,'GULIM,9,BOLD' AS BFONT
                    ,'' BPADDING
                    ,'' BBGROUND
            FROM    MEGA2014_BBS.DBO.BO_BOARD_07010301 AS A (NOLOCK)
                    ,사원마스터 AS B (NOLOCK)
            WHERE   A.NO_EMP = B.사원코드
            AND     A.USENOTICE = 1
            AND     ISNULL(DELYN,0) = 0
            AND     (CONVERT(VARCHAR(8),A.NOTICEFROM,112) <=  CONVERT(VARCHAR(8),GETDATE(),112))
            AND     (CONVERT(VARCHAR(8),A.NOTICETO,112) >=  CONVERT(VARCHAR(8),GETDATE(),112))
            AND     (('' = ISNULL(A.READLEVEL,'')) OR A.READLEVEL LIKE '%'+@권한코드+'%' OR A.NO_EMP = @사원코드)
            AND     ISNULL(DELYN,0) = 0
            AND     '07010301' IN (
                                    SELECT  BOARD_ID
                                    FROM    MEGA2014_BBS.DBO.BO_BOARD_ADMIN B (NOLOCK)
                                    WHERE   BOARD_ID= '07010301'
                                    -- AND     (ISNULL(VIEWLEVEL,'') ='' OR VIEWLEVEL LIKE '%'+@권한코드+'%' OR ADMIN_ID IN (@사원코드))
                               )
            AND     (TITLE LIKE '%'+@검색어+'%' OR CONTENTS LIKE '%'+@검색어+'%')
            --AND (TITLE LIKE '%'+#SEARCH_TEXT#+'%' OR CONTENTS LIKE '%'+#SEARCH_TEXT#+'%' OR 사원명 LIKE '%'+#SEARCH_TEXT#+'%' OR IDX LIKE '%'+#SEARCH_TEXT#+'%')
            ORDER BY PARENTIDX,GSEQ  ,PARENTSEQ,PARENTLVL  --GSEQ,PARENTIDX
            UNION
            SELECT  A.IDX, A.PARENTIDX, A.PARENTSEQ , A.PARENTLVL,  A.CATEGORY ,A.USENOTICE ,99 AS GSEQ ,A.NOTICEFROM ,A.NOTICETO ,A.USEIMPORTANT
                    ,A.NO_EMP ,B.사원명 NM_KORNAME, A.TITLE, A.MOVIEURL, 0 AS NCNT
                    ,(SELECT COUNT(*) FROM MEGA2014_BBS.DBO.BO_REPLY_COMMENT (NOLOCK) WHERE BOARD_ID = '07010301' AND IDX = A.IDX) AS REPLYCOUNT
                    ,(SELECT COUNT(*) FROM MEGA2014_BBS.DBO.BO_BOARD_IS_READ (NOLOCK) WHERE BOARD_ID = '07010301' AND BOARD_IDX = A.IDX) AS READCOUNT 
                    , CASE WHEN (SELECT COUNT(*) FROM MEGA2014_BBS.DBO.BO_BOARD_FILE (NOLOCK) WHERE BOARD_ID = '07010301' AND IDX = A.IDX) > 0 THEN 'THEME://IMAGES/ICO_WF_ADDFILE.PNG' ELSE '' END AS FILECOUNT
                    ,A.MOVEGBN
                    ,A.VOTE, A.REGDATE
                    ,CASE WHEN (DATEDIFF ( DAY , A.REGDATE , GETDATE())) < 8 THEN 'THEME://IMAGES/ICO_WF_NEW.PNG'  ELSE '' END AS BO_NEW_TYPE
                    ,CASE WHEN ((CONVERT(VARCHAR(8),A.NOTICEFROM,112) <=  CONVERT(VARCHAR(8),GETDATE(),112)) AND (CONVERT(VARCHAR(8),A.NOTICETO,112) >=  CONVERT(VARCHAR(8),GETDATE(),112))) THEN
                            CASE WHEN A.USEIMPORTANT = '1' THEN 'THEME://IMAGES/ICO_WF_IMPORTANT.PNG' ELSE '' END
                        ELSE ''
                    END AS BO_IMP_TYPE
                    ,'' BO_NOTICE_TYPE
                    ,'' AS BFONT
                    ,('0 0 0 '
                        +CASE ISNULL(A.PARENTLVL,0) 
                            WHEN 1 THEN '26'
                            WHEN 2 THEN CONVERT(VARCHAR(4),A.PARENTLVL * 23)
                            ELSE CONVERT(VARCHAR(4),A.PARENTLVL * 20) 
                        END
                    ) AS BPADDING
                    ,CASE ISNULL(A.PARENTLVL,0)
                        WHEN 0 THEN ''
                        WHEN 1 THEN 'URL(THEME://IMAGES/IMG_WF_REPLY_1.PNG) 1% MIDDLE'
                        ELSE 'URL(THEME://IMAGES/IMG_WF_REPLY_1.PNG) '+CONVERT(VARCHAR(10),2.3*A.PARENTLVL)+'% MIDDLE'
                    END AS BBGROUND
            FROM    MEGA2014_BBS.DBO.BO_BOARD_07010301 AS A (NOLOCK)
                    ,사원마스터 AS B (NOLOCK)
            WHERE   A.NO_EMP = B.사원코드
            AND     (('' = ISNULL(A.READLEVEL,'')) OR A.READLEVEL LIKE '%'+@권한코드+'%' OR A.NO_EMP = @사원코드)
            AND     ISNULL(DELYN,0) = 0
            AND     '07010301' IN (
                                    SELECT  BOARD_ID
                                    FROM    MEGA2014_BBS.DBO.BO_BOARD_ADMIN AS B (NOLOCK)
                                    WHERE   BOARD_ID='07010301'
                                    -- AND     (ISNULL(VIEWLEVEL,'') ='' OR VIEWLEVEL LIKE '%'+@권한코드+'%' OR ADMIN_ID IN (@사원코드))
                               )
            AND     (TITLE LIKE '%'+@검색어+'%' OR CONTENTS LIKE '%'+@검색어+'%')
            --  AND (TITLE LIKE '%'+#SEARCH_TEXT#+'%' OR CONTENTS LIKE '%'+#SEARCH_TEXT#+'%' OR 사원명 LIKE '%'+#SEARCH_TEXT#+'%' OR IDX LIKE '%'+#SEARCH_TEXT#+'%')
        ) AS P
        GROUP BY P.IDX, P.PARENTIDX, P.PARENTSEQ,P.PARENTLVL, P.REGDATE
        ORDER BY GSEQ ASC, NCNT DESC, P.PARENTIDX DESC,P.PARENTSEQ, REGDATE DESC	

        -- 전체 불러오기  EXEC P_MOBILE_게시판  1,20, 'M_GONGI','99','130840' 
        --SELECT * FROM #TMP_GONGI 

        DECLARE
            @TOTAL_NOTICE INT
            ,@TOP_CNT INT
            , @PAGE INT
            , @ROW_COUNT INT
        
        SET @TOTAL_NOTICE = (SELECT COUNT(*) FROM #TMP_GONGI)
        SET @PAGE = @페이지번호
        SET @ROW_COUNT = @레코드수
        SET @TOP_CNT = @TOTAL_NOTICE - (@PAGE - 1) * @ROW_COUNT 
        
        IF @TOP_CNT < 0  BEGIN  SET @TOP_CNT = 0 END 

        SELECT  TOP (@ROW_COUNT) idx, title, filecount, readcount, regdate, @total_notice as total_cnt
        FROM (
            SELECT TOP (@TOP_CNT) IDX, TITLE, FILECOUNT, READCOUNT, REGDATE
            FROM (
                SELECT  IDX, TITLE, FILECOUNT, READCOUNT,  CONVERT(CHAR(10), REGDATE, 23) AS REGDATE
                FROM    #TMP_GONGI
            ) AS AAA
            ORDER BY AAA.REGDATE  ASC  
        ) AS BBB
        ORDER BY BBB.REGDATE DESC  -- WHERE BETWEEN 

        RETURN
    END -- END OF IF: 모바일, 공지상세 리스트

   IF @MOD = 'M_QNA' -- 모바일, QnA  ---------------------------------------------------------------------------------------------------------------
	BEGIN
		
		declare @total_cnt int, @no_emp_type varchar(10) , @faq_type int 
			set @no_emp_type = ''
			set @faq_type = 0
			if @리스트타입 = 'my'
				begin set @no_emp_type = @사원코드 end
			else if  @리스트타입 = 'often' 
				begin set @faq_type = 1 end
			set @total_cnt = (  select count(*) from BO_BOARD_00005 a  INNER JOIN  사원마스터v b ON a.NO_EMP = b.사원코드
				where 	(  a.title like '%' + @검색어 + '%' or a.contents like '%' + @검색어 + '%' ) and ISNULL(a.DELYN,0) = 0  and  ( isNull(a.READLEVEL,'')='' OR a.READLEVEL like '%'+@권한코드+'%' ) and  a.no_emp  like '%' + @no_emp_type  + '%' and  isnull(a.faq,0) >=  @faq_type  )


				
		select	 top 20	
				a.ParentIDX
		,		a.ParentSEQ
		,		a.IDX  
		,		a.NO_EMP 
		,		case when len(a.rep_noemp  ) > 0 then '답변완료' else '답변전' end as answer --답변내용
		,		b.사원명 NM_KORNAME
		,		left(a.TITLE,200)+'...' as TITLE
		,		a.MOVEGBN
		,		convert(varchar(5),a.REGDATE,101) yymm
		,		(select count(*) from mega2014_bbs.dbo.BO_BOARD_is_read where BOARD_ID = '00005' and BOARD_IDX = a.idx) AS READCOUNT 
		,		a.REGDATE 
		,		convert(varchar(5),a.reqend_date,101) as reqend_date
		,		'Gulim,9,bold' as Bfont
		,		(select count(*) from mega2014_bbs.dbo.BO_BOARD_FILE where BOARD_ID = '00005' and idx = a.idx)  AS FILECOUNT
		,		@total_cnt as total_cnt
		 
		from	mega2014_bbs.dbo.BO_BOARD_00005 a 
				 INNER JOIN  사원마스터v b ON a.NO_EMP = b.사원코드 
				  
		where	--a.USENOTICE = 1
		   ISNULL(a.DELYN,0) = 0 
		-- and	(convert(varchar(8),a.NOTICEFROM,112) <=  convert(varchar(8),getdate(),112))
		-- and	(convert(varchar(8),a.NOTICETO,112) >=  convert(varchar(8),getdate(),112))
 
		  and    ( isNull(a.READLEVEL,'')='' OR a.READLEVEL like '%'+@권한코드+'%' )
        
        -- AND #BOARD_ID# IN (	SELECT BOARD_ID FROM BO_BOARD_ADMIN B WHERE BOARD_ID=#BOARD_ID# 
         --                      AND (ISNULL(VIEWLEVEL,'') ='' OR VIEWLEVEL like '%'+#gds_userInfo.CD_AUTHORITY#+'%' OR ADMIN_ID IN (#gds_userInfo.NO_EMP#)))

				and a.IDX between @n시작번호 and @n끝번호
				--and ( a.no_emp like '%' + @리스트타입 + '%' or a.faq = @리스트타입 ) 
				and  a.no_emp  like '%' + @no_emp_type  + '%'
				and  isnull(a.faq,0) >=  @faq_type 
				 and  ( a.title like '%' + @검색어 + '%'  or  a.contents like '%' + @검색어 + '%' )

-- EXEC P_Mobile_게시판 '1','20', 'M_QNA','99','130221' , '수수료', 'my'   -- QnA 상세리스트 ofen
-- EXEC P_Mobile_게시판 '1','20', 'M_QNA','99','1803127' , '', 'my'  
-- select * from BO_BOARD_00005 
		 
		 ORDER BY  REGDATE DESC
		-- ORDER BY isNull(a.GSEQ,99), ParentIDX desc,ParentSEQ, REGDATE DESC
	END

	
  IF @MOD = 'M_market' -- 모바일, 마케팅 정보  ---------------------------------------------------------------------------------------------------------------
	BEGIN
	
		   
		   declare @total_notice_m int, @TOP_CNT_m int, @PAGE_m int, @ROW_COUNT_m int  
		   set @total_notice_m = (  select count(*) from BO_BOARD_00013 a
				where 	(  a.title like '%' + @검색어 + '%' or a.contents like '%' + @검색어 + '%' ) 
					and ISNULL(a.DELYN,0) = 0  
					and  ( isNull(a.READLEVEL,'')='' OR a.READLEVEL like '%'+@권한코드+'%' ))

		   SET @PAGE_m = @페이지번호
		   SET @ROW_COUNT_m = @레코드수
		   SET @TOP_CNT_m = @total_notice_m - (@PAGE_m - 1) * @ROW_COUNT_m 
		   IF @TOP_CNT_m < 0  BEGIN  SET @TOP_CNT_m = 0 END 

		   select top (@ROW_COUNT_m) idx, title, filecount, readcount, regdate, @total_notice_m as total_cnt  from 
			 (select top  (@TOP_CNT_m) idx, title, filecount, readcount, regdate from 
				( 
							
					select	 top 20	
							a.ParentIDX
					,		a.ParentSEQ
					,		a.IDX as idx 
					,		a.NO_EMP 
					,		left(a.TITLE,200)+'...' as title
					,		a.MOVEGBN
					,		convert(varchar(5),a.REGDATE,101) yymm
					,		(select count(*) from BO_BOARD_is_read where BOARD_ID = '00013' and BOARD_IDX = a.idx) AS readcount 
					,		CONVERT(CHAR(10), a.regdate, 23)  as regdate
					,		'Gulim,9,bold' as Bfont
					,		(select count(*) from BO_BOARD_FILE where BOARD_ID = '00013' and idx = a.idx)  AS FILECOUNT
		 
					from	BO_BOARD_00013 a 
					where	
					   ISNULL(a.DELYN,0) = 0 
					
					  and    ( isNull(a.READLEVEL,'')='' OR a.READLEVEL like '%'+@권한코드+'%' )
        
							 and  ( a.title like '%' + @검색어 + '%'  or  a.contents like '%' + @검색어 + '%' )

		 
					 ORDER BY  REGDATE DESC		
				
				
				
				) AAA order by AAA.regdate  asc  
			) BBB order by BBB.regdate desc  -- where between 


	
			-- EXEC P_Mobile_게시판 '1','20', 'M_market','99','' , '신문', ''  
			-- select top 100 * from BO_BOARD_00013 where IDX  between 100  and 200
	END

END