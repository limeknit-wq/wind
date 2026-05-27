
/*
   업로드한 수수료건 전체 일괄삭제, 해당월거..

   P_PayUpload_RAW_테이블삭제 'RAW_현대해상_비례','201605'

   drop proc P_PayUpload_RAW_테이블삭제
*/
CREATE proc [dbo].[P_PayUpload_RAW_업로드삭제]
@테이블명    varchar(50) = '',
@업적년월    varchar(6)=''
as
 set nocount on;

 declare @쿼리  varchar(500)=''

 set @쿼리 =  ' delete from '+@테이블명+ ' where 업적년월 = '+@업적년월

 exec(@쿼리);
  

