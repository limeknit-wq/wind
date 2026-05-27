-- =============================================
-- Author:		S.H.J
-- Create date: 2016.11.17
-- Description:	팝업관리 저장

-- EXEC P_PopupManagePgm_팝업관리_저장 'I',NULL,N'테스트',N'20161118',N'20161118',150,150,0,0,NULL,N'0',N'01',N'01',NULL,N'<IMG title=%EC%84%A4%EB%AC%B8%EC%A1%B0%EC%82%AC.png src="http://211.115.110.167:8080/fsp/editor/upload/cf771f44-e6ec-48e3-84ba-daf97273f734.png"><BR style="CLEAR: both"><P></P>',1,N'T',N'ADMIN'
-- =============================================
CREATE PROCEDURE [dbo].[P_PopupManagePgm_팝업관리_저장]
  @MOD				AS NVARCHAR(1)		= ''
, @NSEQNO			AS BIGINT			= 0
, @TITLE			AS NVARCHAR(100)	= ''
, @EXPIRY_DT_FROM	AS NVARCHAR(8)		= ''
, @EXPIRY_DT_TO		AS NVARCHAR(8)		= ''
, @OPEN_WIDTH		AS INT				= 0
, @OPEN_HEIGHT		AS INT				= 0
, @OPEN_TOP			AS INT				= 0
, @OPEN_LEFT		AS INT				= 0
, @BBS_NO			AS NVARCHAR(10)		= ''
, @LINK_NO			AS BIGINT			= 0
, @OPEN_TYPE		AS NVARCHAR(10)		= ''
, @POPUP_TYPE		AS NVARCHAR(10)		= ''
, @POPUP_PATH		AS NVARCHAR(200)	= ''
, @CON				AS NVARCHAR(MAX)	= ''
, @NO_SORT			AS INT				= 0
, @USEYN			AS NVARCHAR(2)		= ''
, @CD_DEPT			AS VARCHAR(300)		= ''
, @REG_CD_DEPT		AS VARCHAR(10)		= ''
, @NO_REGIST		AS NVARCHAR(10)		= ''
, @X_COOR			AS INT				= 0
, @Y_COOR			AS INT				= 0
, @X_COOR2			AS INT				= 0
, @Y_COOR2			AS INT				= 0
 
AS
BEGIN
 
	SET NOCOUNT ON;

	IF @MOD ='I'
	BEGIN
			INSERT INTO	SY_POPUP
						( CD_DEPT
						, REG_CD_DEPT
						, TITLE
						, EXPIRY_DT_FROM
						, EXPIRY_DT_TO
						, OPEN_WIDTH
						, OPEN_HEIGHT
						, OPEN_TOP
						, OPEN_LEFT
						, BBS_NO
						, LINK_NO
						, OPEN_TYPE
						, POPUP_TYPE
						, POPUP_PATH
						, CON
						, NO_SORT
						, USEYN
						, X_COOR	
						, Y_COOR	
						, X_COOR2
						, Y_COOR2
						, NO_REGIST
						, DT_REGIST
						, NO_MODIFY
						, DT_MODIFY

						)
			VALUES		( @CD_DEPT
						, @REG_CD_DEPT
						, @TITLE
						, @EXPIRY_DT_FROM
						, @EXPIRY_DT_TO
						, @OPEN_WIDTH
						, @OPEN_HEIGHT
						, @OPEN_TOP
						, @OPEN_LEFT
						, @BBS_NO
						, @LINK_NO
						, @OPEN_TYPE
						, @POPUP_TYPE
						, @POPUP_PATH
						, @CON
						, @NO_SORT
						, @USEYN
						, @X_COOR	
						, @Y_COOR	
						, @X_COOR2
						, @Y_COOR2
						, @NO_REGIST
						, GETDATE()
						, @NO_REGIST
						, GETDATE()
						)
	END

	ELSE IF @MOD ='U'
	BEGIN
			UPDATE	A

			SET		TITLE = @TITLE
			,		EXPIRY_DT_FROM	= @EXPIRY_DT_FROM
			,		EXPIRY_DT_TO	= @EXPIRY_DT_TO
			,		OPEN_WIDTH		= @OPEN_WIDTH
			,		OPEN_HEIGHT		= @OPEN_HEIGHT
			,		OPEN_TOP		= @OPEN_TOP
			,		OPEN_LEFT		= @OPEN_LEFT
			,		BBS_NO			= @BBS_NO
			,		LINK_NO			= @LINK_NO
			,		OPEN_TYPE		= @OPEN_TYPE
			,		POPUP_TYPE		= @POPUP_TYPE
			,		POPUP_PATH		= @POPUP_PATH
			,		CON				= @CON
			,		NO_SORT			= @NO_SORT
			,		USEYN			= @USEYN
			,		X_COOR			= @X_COOR	
			,		Y_COOR			= @Y_COOR	
			,		X_COOR2			= @X_COOR2
			,		Y_COOR2			= @Y_COOR2
			,		NO_MODIFY		= @NO_REGIST
			,		CD_DEPT			= @CD_DEPT
			,		DT_MODIFY		= GETDATE()
			FROM	SY_POPUP A (NOLOCK)
			WHERE	NSEQNO			= @NSEQNO

 
	END

	ELSE IF @MOD ='D'
	BEGIN
		 DELETE FROM	SY_POPUP
		 WHERE	NSEQNO	= @NSEQNO
	END
END

