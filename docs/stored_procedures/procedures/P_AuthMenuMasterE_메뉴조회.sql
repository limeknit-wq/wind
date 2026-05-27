/*
  - 메뉴 조회
  P_AuthMenuMasterE_메뉴조회 NULL,'','',NULL
*/

CREATE PROC [dbo].[P_AuthMenuMasterE_메뉴조회]
 @cdProgramGbn     varchar(50)='' , 
 @nmProgram        varchar(100)='',
 @url              varchar(300)='',
 @ynUse            varchar(1)=''
as
  set nocount on;


  select * , (select max(idx) from BO_BOARD_MENU where ORG_IDX = a.MENU_IDX AND DELYN=0) as MENU_BO_IDX
    from SY_MENU_MST a
  where CD_PROGRAM like ISNULL(@cdProgramGbn,'')+'%' 
    and NM_PROGRAM like '%'+ISNULL(@nmProgram,'')+'%' 
    and isnull(URL,'') like '%'+ISNULL(@url,'')+'%'
    and YN_USE = ( case when isnull(@ynUse,'')='' then YN_USE else @ynUse end )
  order by NO_DISPLAY asc

   
