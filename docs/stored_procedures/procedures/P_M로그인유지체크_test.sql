


-- =============================================
-- Author:	옐로우윈 방철
-- Create date: 2018-04-16
-- Description:	모바일 - 다른 로그인이 있는지 체크
-- =============================================
CREATE PROCEDURE [dbo].[P_M로그인유지체크_test]
-- ALTER PROCEDURE [dbo].[P_M로그인체크]
(
	@authval   varchar(15) = ''   -- userid
	,@device_uuid_org  varchar(64) = ''   -- device information
)   
AS
BEGIN
	SET NOCOUNT ON;

	--declare @device_uuid varchar(64)
		
		--set 
			 if EXISTS  ( select * from m_userinfo_device (nolock) where userid = @authval and login_info = 1 and device_uuid != @device_uuid_org ) 
				begin  

					 select @device_uuid_org as success, 'y' as return_logininfo
				end
			else
				begin
					select @device_uuid_org as success, 'n' as return_logininfo 
				end
	

END
