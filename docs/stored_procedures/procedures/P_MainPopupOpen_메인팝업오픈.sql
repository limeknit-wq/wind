-- =============================================
-- Author:		S.H.J
-- Create date: 2016.11.18
-- Description:	메인 팝업 오픈
-- =============================================
CREATE PROCEDURE [dbo].[P_MainPopupOpen_메인팝업오픈]
@점포코드	varchar(10)
AS
BEGIN
	 
	SET NOCOUNT ON;

	SELECT	NSEQNO				-- 일련번호
	,		TITLE				-- 제목
	,		OPEN_WIDTH			-- 
	,		OPEN_HEIGHT			-- 
	,		BBS_NO				-- 등록된 게시판
	,		LINK_NO				-- 게시물링크번호
	,		OPEN_TYPE			-- 오픈종류
	,		POPUP_TYPE			-- 팝업타입
	,		POPUP_PATH			-- 팝업경로
	,		CON					-- 내용
	,		NO_SORT				-- 표시순서
	,		X_COOR				-- 좌표
	,		Y_COOR				-- 좌표
	,		X_COOR2				-- 좌표
	,		Y_COOR2				-- 좌표
	FROM	SY_POPUP
	WHERE	CONVERT(NVARCHAR(8),GETDATE(),112) BETWEEN EXPIRY_DT_FROM AND EXPIRY_DT_TO
	AND		USEYN = 'T'
	AND		CD_DEPT like '%'+@점포코드+'%'
	
	UNION ALL

	SELECT	NSEQNO				-- 일련번호
	,		TITLE				-- 제목
	,		OPEN_WIDTH			-- 
	,		OPEN_HEIGHT			-- 
	,		BBS_NO				-- 등록된 게시판
	,		LINK_NO				-- 게시물링크번호
	,		OPEN_TYPE			-- 오픈종류
	,		POPUP_TYPE			-- 팝업타입
	,		POPUP_PATH			-- 팝업경로
	,		CON					-- 내용
	,		NO_SORT				-- 표시순서
	,		X_COOR				-- 좌표
	,		Y_COOR				-- 좌표
	,		X_COOR2				-- 좌표
	,		Y_COOR2				-- 좌표

	FROM	SY_POPUP
	WHERE	CONVERT(NVARCHAR(8),GETDATE(),112) BETWEEN EXPIRY_DT_FROM AND EXPIRY_DT_TO
	AND		USEYN = 'T'
	AND		CD_DEPT = '0000000000'
	ORDER BY NO_SORT



END

