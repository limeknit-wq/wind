
-- ==================================================
-- Author:		임준용
-- Create date: 2016-09-06
-- Description:	자동차 채번

-- exec P_자동차채번 '자동차_비교견적','20160701' ,''

-- select * from 자동차_채번마스터
-- ==================================================
CREATE procedure [dbo].[P_자동차채번](
	@구분	    varchar(20) = 'S'
	,@등록일자  varchar(10) = ''
	,@rtnNum    varchar(10) output
)
as
begin
	set nocount on;

	declare @No int
	
	select	@No = isnull(번호,0)+1 
	from	자동차_채번마스터
	where	업무구분 = @구분 and 시작문자 = @등록일자;
	
	select @No = ISNULL(@No,0);
	
	if @No = 0 
	begin
	   insert into 자동차_채번마스터 values(@구분,@등록일자,'1');
	end
	else 
	begin
       update 자동차_채번마스터 set 번호 = @No where 업무구분 = @구분 and 시작문자 = @등록일자;
	end;   

	select @rtnNum = 번호 from 자동차_채번마스터 where 업무구분 = @구분 and 시작문자 = @등록일자;
end


