/*
   기능 : 사원권한 복사 / 삭제 기능
   작업자 : IC,KIM
   작업일 : 2016.09.21

*/
-- DROP PROC P_AuthGroupMenuList_그룹권한복사
create proc [dbo].[P_AuthEmpPgm_사원권한복사삭제]
 @구분             nvarchar(1)='',
 @복사할권한코드   nvarchar(10)='',
 @복사될권한코드   nvarchar(10)='',
 @작업사원코드     nvarchar(10)=''
as
   set nocount on;

   if @구분 = 'D' begin  -- 삭제
      delete from SY_USER_MNU where NO_EMP =@복사할권한코드
   end
   else
    begin
       if Exists(select 'x' from SY_USER_MNU where NO_EMP =@복사할권한코드) begin
	    
		  delete from SY_USER_MNU where NO_EMP =@복사될권한코드
		     

		  insert into SY_USER_MNU
		  select @복사될권한코드
				,CD_PROGRAM
				,YN_USE
				,YN_MNU
				,BTN_SAVE
				,BTN_NEW
				,BTN_DEL
				,BTN_VIEW
				,BTN_PRT
				,BTN_EXCEL
				,BTN_YN_01
				,BTN_YN_02
				,BTN_YN_03
				,BTN_YN_04
				,BTN_YN_05
				,BTN_YN_06
				,BTN_YN_07
				,BTN_YN_08
				,BTN_YN_09
				,BTN_YN_10
				,BTN_YN_11
				,BTN_YN_12
				,BTN_YN_13
				,BTN_YN_14
				,BTN_YN_15
				,BTN_YN_16
				,BTN_YN_17
				,BTN_YN_18
				,BTN_YN_19
				,BTN_YN_20
				,MNU_MEMO
				,@작업사원코드
				,getdate()
				,@작업사원코드
				,getdate()		
		 from SY_USER_MNU
	    where NO_EMP = @복사할권한코드
   end
 end
