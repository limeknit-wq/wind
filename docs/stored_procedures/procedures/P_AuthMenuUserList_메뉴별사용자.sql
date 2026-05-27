/*
  DESC : 메뉴별 사원리스트 
  2016.07.19
  IC,kim
*/
-- P_AuthMenuUserList_메뉴별사용자 'MN03010103', '','','0000000001'
CREATE proc [dbo].[P_AuthMenuUserList_메뉴별사용자]
@메뉴코드     nvarchar(10) = '', 
@메뉴명       nvarchar(100) = '',
@메뉴사용여부 nvarchar(1) = '',
@점포코드     nvarchar(10) =''
as
 set nocount on

  SELECT
                SA.사원코드,SA.사원명,SA.지사명, SA.지점명, SA.직책,SA.권한명
	,   	    SP.CD_PROGRAM
	,			SP.NM_PROGRAM
	,			SP.NO_LEVEL
	,			SP.CD_PARENT
	,			ISNULL(AG.YN_USE, '0')		AS YN_USE
	,			ISNULL(AG.BTN_SAVE, '0')		AS BTN_SAVE
	,			ISNULL(AG.BTN_NEW, '0')	AS BTN_NEW
	,			ISNULL(AG.BTN_DEL, '0')	AS BTN_DEL
	,			ISNULL(AG.BTN_VIEW, '0')	AS BTN_VIEW
	,			ISNULL(AG.BTN_PRT, '0')	AS BTN_PRT
	,			ISNULL(AG.BTN_EXCEL, '0')	AS BTN_EXCEL
	,			ISNULL(AG.BTN_YN_01, '0')	AS BTN_YN_01
	,			ISNULL(AG.BTN_YN_02, '0')	AS BTN_YN_02
	,			ISNULL(AG.BTN_YN_03, '0')	AS BTN_YN_03
	,			ISNULL(AG.BTN_YN_04, '0')	AS BTN_YN_04
	,			ISNULL(AG.BTN_YN_05, '0')	AS BTN_YN_05
	,			ISNULL(AG.BTN_YN_06, '0')	AS BTN_YN_06
	,			ISNULL(AG.BTN_YN_07, '0')	AS BTN_YN_07
	,			ISNULL(AG.BTN_YN_08, '0')	AS BTN_YN_08
	,			ISNULL(AG.BTN_YN_09, '0')	AS BTN_YN_09
	,			ISNULL(AG.BTN_YN_10, '0')	AS BTN_YN_10
	,			ISNULL(AG.BTN_YN_11, '0')	AS BTN_YN_11
	,			ISNULL(AG.BTN_YN_12, '0')	AS BTN_YN_12
	,			ISNULL(AG.BTN_YN_13, '0')	AS BTN_YN_13
	,			ISNULL(AG.BTN_YN_14, '0')	AS BTN_YN_14
	,			ISNULL(AG.BTN_YN_15, '0')	AS BTN_YN_15
	,			ISNULL(AG.BTN_YN_16, '0')	AS BTN_YN_16
	,			ISNULL(AG.BTN_YN_17, '0')	AS BTN_YN_17
	,			ISNULL(AG.BTN_YN_18, '0')	AS BTN_YN_18
	,			ISNULL(AG.BTN_YN_19, '0')	AS BTN_YN_19
	,			ISNULL(AG.BTN_YN_20, '0')	AS BTN_YN_20	
	FROM		사원마스터v SA	
	            inner join F_ORG_TopDown_현시점(@점포코드) OA on OA.점포코드 = SA.팀 and OA.회사코드 is not null    
				left outer join SY_MENU_MST SP  ON  SP.YN_USE ='1'  -- 현재 살아있는 메뉴만..
											   and  SP.CD_PROGRAM =  @메뉴코드       
				LEFT OUTER JOIN SY_USER_MNU AG	ON  SP.CD_PROGRAM = AG.CD_PROGRAM  
				                               and  AG.NO_EMP = SA.사원코드 and AG.YN_USE like '%'+@메뉴사용여부+'%'   
	ORDER BY	OA.순서3,SP.NO_DISPLAY
	 

