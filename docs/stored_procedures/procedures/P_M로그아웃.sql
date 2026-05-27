
-- =============================================
-- Author:	옐로우윈 방철
-- Create date: 2018-04-16
-- Description:	모바일 - 로그인체크
-- =============================================
CREATE PROCEDURE [dbo].[P_M로그아웃]
-- ALTER PROCEDURE [dbo].[P_M로그인체크]
(
	@userid   varchar(15) = ''
)   
AS
BEGIN
	SET NOCOUNT ON;
	declare @device_uuid varchar(64)
	begin
		
		-- update m_userinfo_device set auto_login = @auto_login, login_info = 1  where device_uuid = @device_uuid_var 

		set @device_uuid = ( select top 1 device_uuid from m_userinfo_device (nolock) where userid = @userid)  
			if  len(@device_uuid) > 0   
				begin  
					update m_userinfo_device set login_info = '0', auto_login = '0' where userid = @userid  
					 select 'logout' as success, 'logout success' as return_msg, 'y' as return_device
				end
			else
				begin
					select 'logout' as success,  'logout fail' as return_msg, 'n' as return_device 
				end
	end

END