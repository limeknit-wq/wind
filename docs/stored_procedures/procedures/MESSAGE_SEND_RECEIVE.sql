CREATE proc [dbo].[MESSAGE_SEND_RECEIVE]
	@SENDER_NO_EMP nvarchar(50) = '',
	@RECEIVE_NO_EMP nvarchar(50) = '',
	@MESSAGE text = '',
	@MODE int = 0,
	@RECEIVE_NM_KORNAME nvarchar(50) ='',
	@SEND_NM_KORNAME nvarchar(50) =''
as
	set @RECEIVE_NM_KORNAME = (select 사원명 from  사원마스터 where 사원코드 = @RECEIVE_NO_EMP)
	set @SEND_NM_KORNAME = (select 사원명  from  사원마스터 where 사원코드 = @SENDER_NO_EMP)

if (@MODE = 0) BEGIN
	insert into MESSAGE_SEND (NM_KORNAME, MESSAGE, RECEIVE_NO_EMP, NO_EMP, RECEIVE_KORNAME) values (@SEND_NM_KORNAME, @MESSAGE, @SENDER_NO_EMP, @RECEIVE_NO_EMP, @RECEIVE_NM_KORNAME)
	declare @ID bigint
	set @ID = @@IDENTITY
	insert into MESSAGE_RECEIVE (SEND_ID, NM_KORNAME, MESSAGE, SEND_NO_EMP, NO_EMP, SEND_NM_KORNAME) values (@ID,@RECEIVE_NM_KORNAME, @MESSAGE, @SENDER_NO_EMP, @RECEIVE_NO_EMP, @SEND_NM_KORNAME)
end
else begin
	-- select MESSAGE 메시지, * from KGA_ONL..MESSAGE_RECEIVE where NO_EMP = @SENDER_NO_EMP
	select NM_KORNAME 보낸사람,MESSAGE 메시지,  DATE 보낸날짜 from MESSAGE_RECEIVE where SEND_NO_EMP = @SENDER_NO_EMP
end



--select NM_KORNAME 보낸사람,MESSAGE 메시지,  DATE 보낸날짜 from KGA_ONL..MESSAGE_RECEIVE
--select * from KGA_ONL..MESSAGE_RECEIVE
--select * from KGA_ONL..MESSAGE_SEND

