
CREATE PROCEDURE [dbo].[P_문자전송채번]
as
BEGIN
	SET NOCOUNT ON;

	declare @no varchar(15)

	update	a
	set		번호 = substring('000000000000000',1,15-len(번호+1))+convert(numeric(15),(번호+1))
	from	채번마스터 a
	where	업무구분 = '문자전송'

	if @@ROWCOUNT = 0
	begin
		insert 채번마스터(업무구분, 시작문자, 번호)
		values('문자전송', convert(varchar(4), getdate(), 112), 1)
	end

	select	@no = substring('000000000000000',1,15-len(번호))+번호
	from	채번마스터
	where	업무구분 = '문자전송'
END

