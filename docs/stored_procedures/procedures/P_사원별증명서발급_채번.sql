


CREATE procedure [dbo].[P_사원별증명서발급_채번](
	@구분	 varchar(10) = 'S',
	@년월    varchar(6) = '',
	@rtnNum  varchar(10) output
)
as	

set NoCount on

begin

	declare @No int
	
	select @No = isnull(번호,0)+1 from 사원별증명서발급_채번마스터
	 where 구분 = @구분 and 년월 = @년월
	  
	
	select @No = ISNULL(@No,0)  
	
	if @No = 0 begin
	   insert into 사원별증명서발급_채번마스터 values(@구분,@년월,'1')
	end
	else
       update 사원별증명서발급_채번마스터 set 번호 = @No where 구분 = @구분 and 년월 = @년월
   
    
end

select @rtnNum = 번호 from 사원별증명서발급_채번마스터 where 구분 = @구분 and 년월 = @년월