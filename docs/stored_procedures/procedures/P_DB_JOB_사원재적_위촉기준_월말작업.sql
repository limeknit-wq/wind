/*
   작업 : 사원위촉기준(fp사용인코드등록여부) : 매달 말일자로 마감처리, 말일자 기준 재적저장처리.(월별로...)
   일정 : 매달 말일.
   작성일 : 2016.12.20
   작업위치 : DB JOB
*/
CREATE proc [dbo].[P_DB_JOB_사원재적_위촉기준_월말작업]
as
declare @Today varchar(8),
        @Lastday  varchar(8),
		@yymm     varchar(6)

 set nocount on;

set @Today   = convert(varchar(8),getdate(),112)
set @Lastday = convert(varchar(8),dateadd(d,-day(dateadd(m,1,getdate())), dateadd(m,1,getdate())),112)
set @yymm    = convert(varchar(6), getdate(), 112) 

if @Today = @Lastday begin  -- 말일자이면...새로생성... 

	delete 사원_재적_위촉기준_월별집계 where 기준년월 = convert(varchar(6), getdate(), 112)

	insert into 사원_재적_위촉기준_월별집계
	select @yymm 기준년월,getdate() 등록일자,*  
	from F_재적기준_사용인코드_전체기준(@Lastday)

end
