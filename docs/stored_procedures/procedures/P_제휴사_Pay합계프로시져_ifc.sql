
-- exec P_제휴사_Pay합계프로시져 '교보생명','202201'   
-- select * from pay_abl생명 where 업적년월 = '201912'
CREATE procedure [dbo].[P_제휴사_Pay합계프로시져_ifc]
	@테이블명	varchar(100)='',
	@마감일자   varchar(10) =''
as

EXEC mega_ifc..P_제휴사_Pay합계프로시져_ifc @테이블명, @마감일자;