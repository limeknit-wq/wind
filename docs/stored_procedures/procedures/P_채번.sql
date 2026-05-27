
-- exec P_채번 '자동차_0000001','2016'
CREATE procedure [dbo].[P_채번](
	 @구분	 varchar(20) = 'S'
	,@년도    varchar(6) = ''
	,@rtnNum  varchar(10) output
)
as
begin
	set nocount on;

	declare @No int
	
	select	@No = isnull(번호,0)+1 
	from	채번마스터
	where	업무구분 = @구분 and 시작문자 = @년도;
	
	select @No = ISNULL(@No,0);
	
	if @No = 0 
	begin
	   insert into 채번마스터 values(@구분,@년도,'1');
	end
	else 
	begin
       update 채번마스터 set 번호 = @No where 업무구분 = @구분 and 시작문자 = @년도;
	end;   

	select @rtnNum = 번호 from 채번마스터 where 업무구분 = @구분 and 시작문자 = @년도;
	--select 번호 from 채번마스터 where 업무구분 = @구분 and 시작문자 = @년도;

end

/*
CREATE TABLE [dbo].[채번마스터](
	[업무구분] [varchar](50) NOT NULL,
	[시작문자] [varchar](10) NOT NULL,
	[번호] [varchar](20) NULL,
 CONSTRAINT [PK__채번마스터] PRIMARY KEY CLUSTERED 
(
	[업무구분] ASC,
	[시작문자] ASC
)
)
*/
