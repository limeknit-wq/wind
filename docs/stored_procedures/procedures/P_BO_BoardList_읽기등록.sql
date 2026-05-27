/*

/********************************************************************************
* PROCEDURE Name:  P_BO_BoardList_읽기등록
* author        :  IC,KIM
* version       :  1.0
* Created       :  2016.08.26
* Modify        :  
* Overview      :  게시판글 읽은 사용자 정보 등록
* INPUT         :  
* USED          :  
* Ex)           :  
* COMMENTS		:
*******************************************************************************/

*/

CREATE PROC [dbo].[P_BO_BoardList_읽기등록]
 @BOARD_ID   VARCHAR(5) = '',
 @BOARD_IDX  bigint = 0,
 @NO_EMP     nvarchar(10) = ''

as
 set nocount on;

IF NOT EXISTS	(
	SELECT	1
	FROM	BO_BOARD_IS_READ (nolock)
	WHERE   BOARD_ID = @BOARD_ID
	AND	 BOARD_IDX = @BOARD_IDX
	AND	 NO_EMP    = @NO_EMP
)
insert into BO_BOARD_IS_READ (
	BOARD_ID,
	BOARD_IDX,
	NO_EMP
)
VALUES (
	@BOARD_ID,
	@BOARD_IDX,
	@NO_EMP
)
	
ELSE 

UPDATE  BO_BOARD_IS_READ 
SET
	READ_DATE = GETDATE(),
	READ_COUNT += 1
WHERE   BOARD_ID = @BOARD_ID
AND	 BOARD_IDX = @BOARD_IDX
AND	 NO_EMP    = @NO_EMP

