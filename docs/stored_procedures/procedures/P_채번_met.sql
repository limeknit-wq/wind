
/* 채번 ... 사원코드 채번...
 -- 1.사번 조회
 select *  from SY_채번마스터 

 -- 2.초기작업.. -- max사번 초기 등록...
 update SY_채번마스터 set 번호 = (select max(사원코드) from 사원마스터 where 사원코드 <> 'ADMIN')
  where 업무구분 = '사번'

 
-- 3.사번생성...
 declare @rtnNum varchar(10)
 exec P_채번 '사번' ,@rtnNum out
 select @rtnNum

*/
create procedure [dbo].[P_채번_met](
	 @업무구분	 varchar(20) = 'S' 
	,@rtnNum  varchar(10) output
)
as
begin
	set nocount on;

	declare @No int
	declare @년월 varchar(4)
	select @년월 = '0000'  -- right(convert(varchar(6),getdate(),112),4)	 

	-- 6자리..사번 serial 하게...
	-- 2000번부터 시작되게.,  002001
	--  select max(사원코드) from 사원마스터 where 사원코드 not in ('Test12','admin')


	select	@No = isnull(번호,0)+1 
	--select * 
	 from	SY_채번마스터
	 where	업무구분 = @업무구분  and 년월 = @년월   
	
	select @No = ISNULL(@No,0);
	
	if @No = 0 
	begin
	   insert into SY_채번마스터(업무구분,년월, 번호) values(@업무구분,@년월, '1');
	   set  @No = 1 
	end
	else 
	begin
       update SY_채번마스터 set 번호 = @No, 수정일자=getdate() where 업무구분 = @업무구분 and 년월=@년월;
	end;   

	select @rtnNum = replicate('0',6-len(@No))+convert(varchar(6),@No);
	--select 번호 from 채번마스터 where 업무구분 = @구분 and 시작문자 = @년도;
	 
end
