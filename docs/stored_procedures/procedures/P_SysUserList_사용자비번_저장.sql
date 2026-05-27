-- =============================================
-- Author:		S.H.J
-- Create date: 2016.06.03
-- Description:	사용자비밀번호_저장

-- select * from SY_SYSUSER
-- =============================================
CREATE PROCEDURE [dbo].[P_SysUserList_사용자비번_저장] 
 @NO_EMP          		AS     VARCHAR(10)
,@NO_PASSWORD     		AS     VARCHAR(30)   -- 암호화비번. 

,@NO_REGIST       		AS     VARCHAR(10)

AS
BEGIN
 
    
	SET NOCOUNT ON;

	declare @PRE_PWD varbinary(64) -- 이전비번	 
	select @PRE_PWD = NO_PASSWORD from SY_SYSUSER where NO_EMP=@NO_EMP
	--select @PRE_PWD = dbo.UFN_복호화함수(NO_PASSWORD,5897601) from SY_SYSUSER where NO_EMP=@NO_EMP


	IF EXISTS	(	SELECT	NO_EMP
					FROM	SY_SYSUSER
					WHERE	NO_EMP = @NO_EMP
				)
		BEGIN
			UPDATE	SY_SYSUSER$$ 
			SET		 
                    NO_PASSWORD			= HASHBYTES('SHA2_512',@NO_PASSWORD) -- dbo.UFN_암호화함수(@NO_PASSWORD,5897601)   -- 암호화 비번.
            ,       NO_BFPASSWORD		= @PRE_PWD -- dbo.UFN_암호화함수(@PRE_PWD,5897601)  -- 이전비번
			,       DT_PASSWORD			= Convert(varchar(8),Getdate(),112)
			,		NO_MODIST			= @NO_REGIST
			,		DT_MODIFY			= GETDATE()
			,       IMSI_PWD			= @NO_PASSWORD
			,		NO_LOGINERROR		= 0	--로그인에러실패 카운트
			,		NO_LOGINERROR_DATE	= NULL --로그인에러실패 일자
			WHERE	NO_EMP = @NO_EMP
			;
		END 
END

