
/*
   SY_SYSUSER 에서 ID_USER 중복체크 
*/
-- P_SysUserList_유저아이디중복체크 '120006'
CREATE proc [dbo].[P_SysUserList_유저아이디중복체크]
 @ID_USER    NVARCHAR(10)=''
AS
 SET NOCOUNT ON;

IF EXISTS	(	SELECT	NO_EMP
					FROM	SY_SYSUSER
					WHERE	ID_USER = @ID_USER 
				)
   SELECT 'Y' AS RTNVAL
ELSE 
   SELECT 'N' AS RTNVAL

