

CREATE PROC [dbo].[USP_FREEBOARD_LIST_MOBILE_FP자료실]
/*========================================================
-- 작성일	:	2013.06.24
-- 작성자	:	OH.J.S
-- 설명		:	지사대표방, FP자료실 등 - 모바일용
-- 변경이력	:	
--	exec USP_FREEBOARD_LIST_MOBILE_지사대표 @NSEQNO=1,@BBS_KEY=N'INSURANCE',@KEYFIELD=N'',@KEYWORD=N'',@ID_USER=N'',@PAGE=1,@DISPLAYROW=20,@NO_LOGINID=N'205257',@CAT=N''
==================================================== */ 
 @NSEQNO			AS	BIGINT			--SEQ
,@BBS_KEY			AS	NVARCHAR(20)	--게시판KEY
,@KEYFIELD			AS	NVARCHAR(1)		--검색필드
,@KEYWORD			AS	NVARCHAR(100)	--검색어
,@ID_USER			AS	NVARCHAR(10)	

--페이징		
,@PAGE				AS	INT				--CURRENT PAGE
,@DISPLAYROW		AS	INT				--페이지당리스트건수	
,@NO_LOGINID		AS	NVARCHAR(10)
,@CAT				AS	NVARCHAR(50)
AS

BEGIN

SET NOCOUNT ON

DECLARE   @intIDFrom	INT 
		, @intIDTo		INT 
		, @CD_DEPT		NVARCHAR(10)

SET @intIDFrom = (@DISPLAYROW * (@PAGE-1)) + 1;
SET @intIDTo = ( @intIDFrom +  @DISPLAYROW ) -1;


SELECT	@CD_DEPT = B.점포코드
FROM	사원마스터 AS A
		INNER JOIN 점포마스터 B ON A.점포코드 = B.점포코드
WHERE	A.사원코드 = @NO_LOGINID
;

			SELECT	D.ROWNUM
			,		D.NSEQNO
			,		D.PAGE
			,		D.PARENTNO
			,		D.REPLYORD
			,		D.REPLYLVL
			,		D.BLANK
			,		D.TITLELIST
			,		D.TITLE
			,		D.REGNM
		--	,		D.EMAIL
			,		D.VISITCNT
			,		D.REGDT
			,		D.FILECNT
			,		D.ISNEW
			,		D.ID_USER
			FROM	(
					SELECT  ROW_NUMBER() OVER(ORDER BY GSEQ DESC, ParentSEQ ASC) AS ROWNUM
					,		IDX											AS NSEQNO
					,		@PAGE										AS PAGE
					,		ParentIDX									AS PARENTNO
					,		ParentSEQ									AS REPLYORD
					,		ParentLVL									AS REPLYLVL
					,		(ParentLVL * 10)							AS BLANK
					,		CASE WHEN LEN(TITLE) > 40 
							THEN SUBSTRING(TITLE, 1, 40) + '...' 
							ELSE TITLE 
							END											AS TITLELIST
					,		TITLE
					,		사원명										AS REGNM
	 
					,		(select count(*) from GaSys_BBS..BO_BOARD_is_read where BOARD_ID = 00021 and BOARD_IDX = A.idx) AS VISITCNT 
					,		SUBSTRING(CONVERT(NVARCHAR, REGDATE, 120), 1, 10) AS REGDT
					,		ISNULL(FILECOUNT, 0)								AS FILECNT
							--등록된 글이 일주일 이내일 경우 'NEW' 아이콘 보여주기
					,		(SELECT CASE WHEN DATEDIFF(DAY, CONVERT(DATETIME, REGDATE, 120), GETDATE()) < 3 THEN 'NEW' ELSE '' END) ISNEW
					,		NO_EMP									AS ID_USER
					FROM	GaSys_BBS..BO_BOARD_00021		A
							LEFT OUTER JOIN 사원마스터	B ON A.NO_EMP = B.사원코드
					WHERE	1=1
					--2015.03.12
					AND		ISNULL(A.DELYN, 0) = 0
				--	AND		BBS_KEY = @BBS_KEY
					AND		(
									(CASE WHEN @KEYFIELD = '1' AND @KEYWORD <> '' THEN A.TITLE ELSE '1' END
								LIKE CASE WHEN @KEYFIELD = '1' AND @KEYWORD <> '' THEN '%'+@KEYWORD+'%' ELSE '1' END)

							AND		(CASE WHEN @KEYFIELD = '2' AND @KEYWORD <> '' THEN CONTENTS ELSE '1' END
								LIKE CASE WHEN @KEYFIELD = '2' AND @KEYWORD <> '' THEN '%'+@KEYWORD+'%' ELSE '1' END)

							AND		(CASE WHEN @KEYFIELD = '3' AND @KEYWORD <> '' THEN B.사원명 ELSE '1' END
								LIKE CASE WHEN @KEYFIELD = '3' AND @KEYWORD <> '' THEN '%'+@KEYWORD+'%' ELSE '1' END)

							AND		(CASE WHEN @KEYFIELD = '4' AND @KEYWORD <> '' THEN A.IDX ELSE '1' END
								=	 CASE WHEN @KEYFIELD = '4' AND @KEYWORD <> '' THEN @KEYWORD ELSE '1' END)
							)
					AND		(
									(CASE WHEN @KEYFIELD = '' AND @KEYWORD <> '' THEN TITLE ELSE '1' END
								LIKE CASE WHEN @KEYFIELD = '' AND @KEYWORD <> '' THEN '%'+@KEYWORD+'%' ELSE '1' END)

							OR		(CASE WHEN @KEYFIELD = '' AND @KEYWORD <> '' THEN CONTENTS ELSE '1' END
								LIKE CASE WHEN @KEYFIELD = '' AND @KEYWORD <> '' THEN '%'+@KEYWORD+'%' ELSE '1' END)

							OR		(CASE WHEN @KEYFIELD = '' AND @KEYWORD <> '' THEN B.사원명 ELSE '1' END
								LIKE CASE WHEN @KEYFIELD = '' AND @KEYWORD <> '' THEN '%'+@KEYWORD+'%' ELSE '1' END)
							)
					
				/*	AND		(@ID_USER = '' OR NO_EMP LIKE '%'+@ID_USER+'%')
						AND		(@BBS_KEY <> 'INSURANCE' OR ISNULL(@CD_DEPT, '') <> 'A904001' OR NO_EMP = @NO_LOGINID)
								-- 원수사전용방 조회일 경우 원수사지점에 속할 경우 본인것만 조회 가능하다.
					AND		(@BBS_KEY <> 'INSURANCE' OR NO_EMP LIKE '%'+@ID_USER+'%')
								-- 원수사전용방 조회일 경우 원수사선택 조회
				*/
					) AS D
			WHERE D.ROWNUM BETWEEN @intIDFrom AND @intIDTo
			 
			
			order by NSEQNO desc
			;

			--총갯수
			SELECT  COUNT(*)	AS TOTALCOUNT
			FROM	GaSys_BBS..BO_BOARD_00021	A
			LEFT OUTER JOIN 사원마스터		B ON A.NO_EMP = B.사원코드
			WHERE		--SBBS_KEY = @BBS_KEY	--BBS_KEY NOT IN ('JISA','JISA2','INSURANCE')
			--2015.03.12
					ISNULL(DELYN,0) = 0
			AND		(
							(CASE WHEN @KEYFIELD = '1' AND @KEYWORD <> '' THEN A.TITLE ELSE '1' END
						LIKE CASE WHEN @KEYFIELD = '1' AND @KEYWORD <> '' THEN '%'+@KEYWORD+'%' ELSE '1' END)

					AND		(CASE WHEN @KEYFIELD = '2' AND @KEYWORD <> '' THEN A.CONTENTS ELSE '1' END
						LIKE CASE WHEN @KEYFIELD = '2' AND @KEYWORD <> '' THEN '%'+@KEYWORD+'%' ELSE '1' END)

					AND		(CASE WHEN @KEYFIELD = '3' AND @KEYWORD <> '' THEN B.사원명 ELSE '1' END
						LIKE CASE WHEN @KEYFIELD = '3' AND @KEYWORD <> '' THEN '%'+@KEYWORD+'%' ELSE '1' END)

					AND		(CASE WHEN @KEYFIELD = '4' AND @KEYWORD <> '' THEN A.IDX ELSE '1' END
						=	 CASE WHEN @KEYFIELD = '4' AND @KEYWORD <> '' THEN @KEYWORD ELSE '1' END)
					)
			AND		(
							(CASE WHEN @KEYFIELD = '' AND @KEYWORD <> '' THEN TITLE ELSE '1' END
						LIKE CASE WHEN @KEYFIELD = '' AND @KEYWORD <> '' THEN '%'+@KEYWORD+'%' ELSE '1' END)

					OR		(CASE WHEN @KEYFIELD = '' AND @KEYWORD <> '' THEN A.CONTENTS ELSE '1' END
						LIKE CASE WHEN @KEYFIELD = '' AND @KEYWORD <> '' THEN '%'+@KEYWORD+'%' ELSE '1' END)

					OR		(CASE WHEN @KEYFIELD = '' AND @KEYWORD <> '' THEN B.사원명 ELSE '1' END
						LIKE CASE WHEN @KEYFIELD = '' AND @KEYWORD <> '' THEN '%'+@KEYWORD+'%' ELSE '1' END)
					)

			/*AND		(@ID_USER = '' OR NO_EMP LIKE '%'+@ID_USER+'%')
			AND		(@BBS_KEY <> 'INSURANCE' OR ISNULL(@CD_DEPT, '') <> 'A904001' OR ID_USER = @NO_LOGINID)
						-- 원수사전용방 조회일 경우 원수사지점에 속할 경우 본인것만 조회 가능하다.
			AND		(@BBS_KEY <> 'INSURANCE' OR ID_USER LIKE '%'+@ID_USER+'%')
						-- 원수사전용방 조회일 경우 원수사선택 조회*/
			;

END

