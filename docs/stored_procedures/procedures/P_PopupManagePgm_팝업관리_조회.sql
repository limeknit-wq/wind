-- =============================================
-- Author:		S.H.J
-- Create date: 2016.11.17
-- Description:	팝업관리 조회

-- EXEC P_PopupManagePgm_팝업관리_조회 'S','20161117','20161217','','','0000000000'
-- EXEC P_PopupManagePgm_팝업관리_조회 'C'
-- SELECT * FROM SY_POPUP
-- 점포코드 추가
-- =============================================
CREATE PROCEDURE [dbo].[P_PopupManagePgm_팝업관리_조회](
	@MOD			AS NVARCHAR(1)		= ''
	, @시작일자		AS NVARCHAR(8)		= ''
	, @종료일자		AS NVARCHAR(8)		= ''
	, @제목			AS NVARCHAR(100)	= ''
	, @사용유무		AS NVARCHAR(2)		= ''
	, @점포코드		AS VARCHAR(10)		= ''
)
AS
BEGIN
 
	SET NOCOUNT ON;

	IF @MOD ='S'
	BEGIN

		SELECT	NSEQNO								-- 일련번호
		,		REG_CD_DEPT							-- 등록점포코드
		,		CD_DEPT								-- 점포코드
		,		TITLE								-- 제목
		,		EXPIRY_DT_FROM	AS EXPIRY_DT_FROM	-- 게시기간(FROM)
		,		EXPIRY_DT_TO	AS EXPIRY_DT_TO		-- 게시기간(TO)
		,		OPEN_WIDTH							-- 오픈정보(가로)
		,		OPEN_HEIGHT							-- 오픈정보(세로)
		,		OPEN_TOP							-- 오픈정보(위쪽)
		,		OPEN_LEFT							-- 오픈정보(왼쪽)
		,		BBS_NO								-- 등록된 게시판
		,		LINK_NO								-- 게시물링크번호
		,		OPEN_TYPE 							-- 오픈종류(01:하루동안열지않기, 02:계속열지않기 03: 강제로계속열기)
		,		POPUP_TYPE 							-- 팝업타입(01내용입력02경로입력)
		,		POPUP_PATH 							-- 팝업경로
		,		USEYN								-- 사용유무
		,		NO_SORT								-- 표시순서
		,		X_COOR								-- 버튼좌표
		,		Y_COOR								-- 버튼좌표
		,		X_COOR2								-- 버튼좌표
		,		Y_COOR2								-- 버튼좌표
		,		BTNADDR								-- 메뉴주소
		,		CON				AS CON1				-- 내용
		FROM	SY_POPUP
		WHERE	TITLE	LIKE	'%' + @제목 + '%'
		AND		(EXPIRY_DT_FROM  BETWEEN @시작일자 AND @종료일자
				 OR EXPIRY_DT_TO  BETWEEN @시작일자 AND @종료일자
				)
		AND		USEYN LIKE @사용유무 +'%'
		AND		REG_CD_DEPT = @점포코드
		ORDER BY NSEQNO DESC
	END
	ELSE IF @MOD ='C'
	BEGIN
		select	CD_PROGRAM 
		,		NM_PROGRAM
		,		a.BOARD_ID
		,		YN_USE
		--,(select max(idx) from GaSys_BBS..BO_BOARD_MENU where ORG_IDX = a.MENU_IDX AND DELYN=0) as MENU_BO_IDX
		from	SY_MENU_MST a
		INNER JOIN
				mega2014_bbs..BO_BOARD_ADMIN b
		ON		a.BOARD_ID = b.BOARD_ID
		AND		b.DEPTCODE = (CASE WHEN @점포코드 = '0000000000' THEN b.DEPTCODE ELSE @점포코드 END)
		WHERE	CD_PARENT	LIKE 'MN02%'
		AND		ISNULL(URL,'') <> ''
		AND		ISNULL(a.BOARD_ID,'') <> ''
	END
END

