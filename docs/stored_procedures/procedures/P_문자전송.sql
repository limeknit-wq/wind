
-- exec P_문자전송 '01087876872','01087876872','제목','본문3','a0120010','','a0120010'
-- exec P_문자전송 'ㄷㅈㄹ', '01044156625', '홍지희', '01028798204', '', 'ㅎㄱㄷㅈㅎㄱㄷ\ㅎㄱㄷㅎㄱㄷ', '110120043', '130001' 
CREATE PROCEDURE [dbo].[P_문자전송]
	@송신자명		varchar(20)		= ''
    , @송신번호		varchar(15)		= ''
	, @수신자명		varchar(20)		= ''
	, @수신번호		varchar(15)		= ''
	, @제목			varchar(60)		= ''
    , @본문			varchar(2000)	= ''
	, @발송업무구분	varchar(50)		= ''
    , @사원코드		varchar(15)		= ''
    , @등록자		varchar(15)		= ''
as
BEGIN
	SET NOCOUNT ON;

	declare
		@No varchar(15)

    exec P_문자전송채번

	select	@No = substring('000000000000000',1,15-len(번호))+번호
	from	채번마스터
	where	업무구분 = '문자전송'

	if DATALENGTH(@본문) < 80
	begin
		-- SMS
		insert into ums_data(cmid, msg_type, status, request_time, dest_name, dest_phone, send_name, send_phone, msg_body, etc1, etc2, etc3)
        -- insert into mega.mega.dbo.ums_data(cmid, msg_type, status, request_time, dest_name, dest_phone, send_name, send_phone, msg_body, etc1, etc2, etc3)
		values(@No, 0, 0, getdate(), @수신자명, @수신번호, @송신자명, @송신번호, @본문, @발송업무구분, @사원코드, @등록자)
	end
	else
	begin
		-- MMS
		Insert into ums_data(cmid, msg_type, status, request_time, dest_name, dest_phone, send_name, send_phone, subject, msg_body, etc1, etc2, etc3) 
        -- Insert into mega.mega.dbo.ums_data(cmid, msg_type, status, request_time, dest_name, dest_phone, send_name, send_phone, subject, msg_body, etc1, etc2, etc3) 
		values (@No, 5, 0, getdate(), @수신자명, @수신번호, @송신자명, @송신번호, @제목, @본문, @발송업무구분, @사원코드, @등록자)
	end
END
