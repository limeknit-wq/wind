-- =============================================
-- Author:		오종민
-- Create date: 2016.09.20
-- Description:	현재 비밀번호 조회 및 비밀번호 변경 처리

-- exec P_ChangePassword_p01_비밀번호 'u3','M820513','','','M820513'
-- =============================================
CREATE PROCEDURE [dbo].[P_ChangePassword_p01_비밀번호](
	@구분				varchar(2)		= 's'
	, @ID_USER			varchar(10)		= ''
	, @NO_BFPASSWORD	varchar(100)	= ''
	, @NO_PASSWORD		varchar(100)	= ''
	, @등록사원코드     varchar(10)     = ''
	, @USER_IP			varchar(30)		= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare @접속시도횟수 int

	select @접속시도횟수 = NO_LOGINERROR from SY_SYSUSER where ID_USER = @ID_USER

	if @구분 = 's'
	begin
		select	'Y' AS 현재비번등록여부  --dbo.UFN_복호화함수(NO_PASSWORD,5897601) NO_PASSWORD -- 복호화
		from	SY_SYSUSER
		where	ID_USER = @ID_USER AND NO_PASSWORD = HASHBYTES('SHA2_512',@NO_PASSWORD)
	end -- end of if @구분 : 's'
	
	if @구분 = 'u'	--비밀번호 변경(만료 또는 초기비밀번호 갱신)
	begin

		update	a
		set		  NO_BFPASSWORD = HASHBYTES('SHA2_512',@NO_BFPASSWORD) -- dbo.UFN_암호화함수(@NO_BFPASSWORD,5897601)  -- 이전비밀번호
				, NO_PASSWORD 	= HASHBYTES('SHA2_512',@NO_PASSWORD) -- dbo.UFN_암호화함수(@NO_PASSWORD,5897601)    -- 바꿀비빌번호
				, DT_PASSWORD	= convert(nvarchar(8), getdate(), 112)
				, NO_MODIST		= @ID_USER
				, DT_MODIFY		= getdate()
				, YN_IMSI		= 'F'
				, IMSI_PWD		= @NO_PASSWORD
		from	SY_SYSUSER$$ as a
		where	ID_USER			= @ID_USER

		insert into SY_LOGIN_PASS_CHANGE_LOG (	사원코드, 사원명, 사업단, 사업단명, 본부, 본부명,
												지점, 지점명, 센터, 센터명, 팀, 팀명, 직책코드, 직책명, 
												직급코드_new, 직급명_new, 직책코드_new, 직책명_new,
												권한코드, 권한명, 조직권한코드, 조직권한명, 조직권한레벨, 
												변경일시, IP, 변경구분, 접속시도횟수
											  )
		select	a.사원코드, a.사원명, a.사업단, a.사업단명, a.본부, a.본부명,
				a.지점, a.지점명, a.센터, a.센터명, a.팀, a.팀명, a.직책코드, a.직책, 
				a.직급코드_new, a.직급명_new, a.직책코드_new, a.직책명_new,
				a.권한코드, a.권한명, a.조직권한코드, a.조직권한명, a.조직권한레벨, 
				CONVERT(VARCHAR(20), GETDATE(), 120) as 변경일시, 
				@USER_IP as IP, '직접변경' as 변경구분, @접속시도횟수 as 접속시도횟수
		from	사원마스터v a
		where 사원코드 = @ID_USER
	end -- end of if @구분 : 'u'

	--select * from SY_SYSUSER$$ where id_user = '130003'

	if @구분 = 'u2'	--임시비밀번호 발급시 비밀번호 초기화
	begin

		update	a
		set		  NO_BFPASSWORD = (select top 1 NO_PASSWORD from SY_SYSUSER$$ where	ID_USER = @ID_USER) -- dbo.UFN_암호화함수(@NO_BFPASSWORD,5897601)  -- 이전비밀번호
				, NO_PASSWORD 	= HASHBYTES('SHA2_512',@NO_PASSWORD) -- dbo.UFN_암호화함수(@NO_PASSWORD,5897601)    -- 바꿀비빌번호
				, DT_PASSWORD	= convert(nvarchar(8), getdate(), 112)
				, NO_MODIST		= @ID_USER
				, DT_MODIFY		= getdate()
				, YN_IMSI		= 'F'
				, IMSI_PWD		= @NO_PASSWORD
		from	SY_SYSUSER$$ as a
		where	ID_USER			= @ID_USER
		
	end -- end of if @구분 : 'u2' 

	if @구분 = 'u3'	--임시비밀번호 발급시 비밀번호 초기화   ==> 초기화 처리....공통모듈...  초기화는 사원마스터에서 생년월일 가져와서 처리
	begin
	    
		declare @생년월일 varchar(6)

		select @생년월일 = left(주민번호,6) from 사원마스터v where 사원코드 = @ID_USER
		set @NO_PASSWORD = @생년월일

		update	a
		set		  NO_BFPASSWORD = (select top 1 NO_PASSWORD from SY_SYSUSER$$ where	ID_USER = @ID_USER) -- dbo.UFN_암호화함수(@NO_BFPASSWORD,5897601)  -- 이전비밀번호
				, NO_PASSWORD 	= HASHBYTES('SHA2_512',@NO_PASSWORD) -- dbo.UFN_암호화함수(@NO_PASSWORD,5897601)    -- 바꿀비빌번호
				, DT_PASSWORD	= convert(nvarchar(8), getdate(), 112)
				, NO_MODIST		= @등록사원코드
				, DT_MODIFY		= getdate()
				, YN_IMSI		= 'F'
				, IMSI_PWD		= @NO_PASSWORD
				, NO_LOGINERROR = 0
		from	SY_SYSUSER$$ as a
		where	ID_USER			= @ID_USER
		
		insert into SY_LOGIN_PASS_CHANGE_LOG (	사원코드, 사원명, 사업단, 사업단명, 본부, 본부명,
												지점, 지점명, 센터, 센터명, 팀, 팀명, 직책코드, 직책명, 
												직급코드_new, 직급명_new, 직책코드_new, 직책명_new,
												권한코드, 권한명, 조직권한코드, 조직권한명, 조직권한레벨, 
												변경일시, IP, 변경구분, 접속시도횟수
											  )
		select	a.사원코드, a.사원명, a.사업단, a.사업단명, a.본부, a.본부명,
				a.지점, a.지점명, a.센터, a.센터명, a.팀, a.팀명, a.직책코드, a.직책, 
				a.직급코드_new, a.직급명_new, a.직책코드_new, a.직책명_new,
				a.권한코드, a.권한명, a.조직권한코드, a.조직권한명, a.조직권한레벨, 
				CONVERT(VARCHAR(20), GETDATE(), 120) as 변경일시, 
				@USER_IP as IP, '실패변경' as 변경구분, @접속시도횟수 as 접속시도횟수
		from	사원마스터v a
		where 사원코드 = @ID_USER
	end -- end of if @구분 : 'u3'

END

