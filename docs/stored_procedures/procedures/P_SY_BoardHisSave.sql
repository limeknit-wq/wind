

CREATE PROC [dbo].[P_SY_BoardHisSave]
/********************************************************************************
* PROCEDURE Name:  [P_SY_BoardHisSave]
* author        :  OH.J.S
* version       :  1.0
* Created       :  
* Modify        :  
* Overview      :  권한그룹별 메뉴 - 저장
* INPUT         :  
* USED          :  
* Ex)           :  
* COMMENTS		:
*******************************************************************************/
 @BOARD_ID		AS	NVARCHAR(5)
,@IDX  		AS	bigint
,@NO_EMP      		AS	NVARCHAR(10)
AS


BEGIN
SET QUOTED_IDENTIFIER ON
Set NOCOUNT OFF
	
 exec P_BO_BoardList_읽기등록 @BOARD_ID,@IDX,@NO_EMP 

 /*
IF NOT EXISTS	(
				SELECT	1
				FROM	BO_BOARD_HIS
				WHERE	BOARD_ID = @BOARD_ID
				AND		IDX = @IDX
				AND		NO_EMP = @NO_EMP
				)
    INSERT INTO BO_BOARD_HIS
			(	BOARD_ID
			,	IDX
			,   NO_EMP
			,   READDATE
			)
	VALUES	(	@BOARD_ID
			,	@IDX
			,	@NO_EMP
			,	GETDATE()
			)
	;	
	*/
END


