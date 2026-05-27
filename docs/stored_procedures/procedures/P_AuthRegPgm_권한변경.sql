
/*
  DESC : 메뉴별 사원리스트 - 권한 변경처리하는 부분... 
  2016.07.19
  IC,kim
*/
-- drop proc P_AuthRegPgm_권한변경 
-- P_AuthRegPgm_권한변경 
create proc [dbo].[P_AuthRegPgm_권한변경]
@사원코드     nvarchar(10) = '', 
@권한코드     nvarchar(10) = '',
@조직권한코드 nvarchar(10) = '',
@등록사원코드 nvarchar(10) =''
as
 set nocount on
     	 
   update SY_SYSUSER 
      set CD_AUTHORITY     = @권한코드,
	      CD_ORG_AUTHORITY = @조직권한코드,
		  DT_MODIFY = getdate(),
		  NO_MODIST = @등록사원코드
    where ID_USER = @사원코드 		 
