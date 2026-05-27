
-- P_급여명세서_로그인 '000365','6702212'

CREATE proc [dbo].[P_급여명세서_로그인]
@사원코드    varchar(10) ,
@비밀번호    varchar(10)
as

 set nocount on;

 -- select left(주민번호,7),* from 사원마스터 where 사원코드 ='admin'
  -- 6702212

	declare
		@ERR_MSG as varchar(50)
 
	IF @사원코드 in ('000365', '000357','ADMIN') --이인숙팀장,최유지주임만 가능...
	BEGIN
		if	not exists ( select 'x' from SY_SYSUSER where ID_USER = @사원코드 and IMSI_PWD = @비밀번호) 
		begin
			set @ERR_MSG = '[비밀번호 오류]입니다. ' 
			Raiserror(@ERR_MSG,16, -1, '', '', '')
			return -1  
		end	else
		BEGIN
			select @사원코드 as 사원코드
		END
	END ELSE
	BEGIN
		Raiserror('접근불가능 사원입니다.',16, -1, '', '', '')
		return -1  
	END




