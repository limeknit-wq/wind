
CREATE procedure [dbo].[P_리스크_현장점검_채번](
	@구분	    varchar(10) = '현장점검',
	@등록구분   varchar(4) = '2022',
	@rtnNum     varchar(10) output
)
as	

set NoCount on

begin

	declare @No int
	
	select @No = isnull(번호,0)+1 from 채번마스터
	 where 업무구분 = @구분 
	   and 시작문자 =  @등록구분
	  
	
	select @No = ISNULL(@No,0)  
	
	if @No = 0 begin
	   insert into 채번마스터 values(@구분,@등록구분,'1')
	end
	else
       update 채번마스터 set 번호 = @No where 업무구분 = @구분 and 시작문자 = @등록구분
   
    
end
   -- 리턴되는 일련번호  
   select @rtnNum = 번호 from 채번마스터 where 업무구분 = @구분 and 시작문자 = @등록구분
