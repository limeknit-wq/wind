

create procedure [dbo].[P_사번채번](
	@구분	 varchar(10) = 'S',
	@사업단구분    char(4) = '',
	@rtnNum  varchar(10) output
)
as	

set NoCount on

begin

	declare @No int
	
	select @No = isnull(번호,0)+1 from 채번마스터
	 where 업무구분 = '사원코드' and 시작문자 = @사업단구분
	  
	
	select @No = ISNULL(@No,0)  
	
	if @No = 0 begin
	   insert into 채번마스터 values('사원코드',@사업단구분,'1')
	end
	else
       update 채번마스터 set 번호 = @No where 업무구분 = '사원코드' and 시작문자 = @사업단구분
   
    
end

select @rtnNum = 번호 from 채번마스터 where 업무구분 = '사원코드' and 시작문자 = @사업단구분
