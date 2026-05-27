


CREATE PROC [dbo].[P_SY_AuthGroupMenuList_Save01]
/********************************************************************************
* PROCEDURE Name:  P_SY_AuthGroupMenuList_Save01
* author        :  OH.J.S
* version       :  1.0
* Created       :  2012.03.15
* Modify        :  
* Overview      :  권한그룹별 메뉴 - 저장
* INPUT         :  
* USED          :  
* Ex)           :  
* COMMENTS		:
*******************************************************************************/
 @CD_AUTHORITY		AS	NVARCHAR(10)
,@CD_PROGRAM  		AS	NVARCHAR(15)

,@YN_USE      		AS	NVARCHAR(1)
,@BTN_SAVE      		AS	NVARCHAR(1)
,@BTN_NEW      		AS	NVARCHAR(1)
,@BTN_DEL      		AS	NVARCHAR(1)
,@BTN_VIEW      		AS	NVARCHAR(1)
,@BTN_PRT      		AS	NVARCHAR(1)
,@BTN_EXCEL      		AS	NVARCHAR(1)
,@BTN_YN_01      		AS	NVARCHAR(1)
,@BTN_YN_02      		AS	NVARCHAR(1)
,@BTN_YN_03      		AS	NVARCHAR(1)
,@BTN_YN_04      		AS	NVARCHAR(1)
,@BTN_YN_05      		AS	NVARCHAR(1)
,@BTN_YN_06      		AS	NVARCHAR(1)
,@BTN_YN_07      		AS	NVARCHAR(1)
,@BTN_YN_08      		AS	NVARCHAR(1)
,@BTN_YN_09      		AS	NVARCHAR(1)
,@BTN_YN_10      		AS	NVARCHAR(1)
,@BTN_YN_11      		AS	NVARCHAR(1)
,@BTN_YN_12      		AS	NVARCHAR(1)
,@BTN_YN_13      		AS	NVARCHAR(1)
,@BTN_YN_14      		AS	NVARCHAR(1)
,@BTN_YN_15      		AS	NVARCHAR(1)
,@BTN_YN_16      		AS	NVARCHAR(1)
,@BTN_YN_17      		AS	NVARCHAR(1)
,@BTN_YN_18      		AS	NVARCHAR(1)
,@BTN_YN_19      		AS	NVARCHAR(1)
,@BTN_YN_20      		AS	NVARCHAR(1)

,@REG_NOEMP   	 	AS	NVARCHAR(10)
AS


BEGIN
SET QUOTED_IDENTIFIER ON
Set NOCOUNT on
	

    IF NOT EXISTS	(
					SELECT	1
					FROM	SY_GROUP_MNU
					WHERE	CD_AUTHORITY = @CD_AUTHORITY
					AND		CD_PROGRAM = @CD_PROGRAM
					)
        INSERT INTO SY_GROUP_MNU
				(	CD_AUTHORITY
				,	CD_PROGRAM
				
				,	YN_USE
				,   BTN_SAVE
				,   BTN_NEW
				,   BTN_DEL
				,   BTN_VIEW
				,   BTN_PRT
				,   BTN_EXCEL
				,   BTN_YN_01
				,   BTN_YN_02
				,   BTN_YN_03
				,   BTN_YN_04
				,   BTN_YN_05
				,   BTN_YN_06
				,   BTN_YN_07
				,   BTN_YN_08
				,   BTN_YN_09
				,   BTN_YN_10
				,   BTN_YN_11
				,   BTN_YN_12
				,   BTN_YN_13
				,   BTN_YN_14
				,   BTN_YN_15
				,   BTN_YN_16
				,   BTN_YN_17
				,   BTN_YN_18
				,   BTN_YN_19
				,   BTN_YN_20
				,	REG_NOEMP
				,	REG_DATE
				,	EDT_NOEMP
				,	EDT_DATE
				)
		VALUES	(	@CD_AUTHORITY
				,	@CD_PROGRAM
				
				,	UPPER(@YN_USE)
				,	UPPER(@BTN_SAVE)
				,	UPPER(@BTN_NEW)
				,	UPPER(@BTN_DEL)
				,	UPPER(@BTN_VIEW)
				,	UPPER(@BTN_PRT)
				,	UPPER(@BTN_EXCEL)
				,	UPPER(@BTN_YN_01)
				,	UPPER(@BTN_YN_02)
				,	UPPER(@BTN_YN_03)
				,	UPPER(@BTN_YN_04)
				,	UPPER(@BTN_YN_05)
				,	UPPER(@BTN_YN_06)
				,	UPPER(@BTN_YN_07)
				,	UPPER(@BTN_YN_08)
				,	UPPER(@BTN_YN_09)
				,	UPPER(@BTN_YN_10)
				,	UPPER(@BTN_YN_11)
				,	UPPER(@BTN_YN_12)
				,	UPPER(@BTN_YN_13)
				,	UPPER(@BTN_YN_14)
				,	UPPER(@BTN_YN_15)
				,	UPPER(@BTN_YN_16)
				,	UPPER(@BTN_YN_17)
				,	UPPER(@BTN_YN_18)
				,	UPPER(@BTN_YN_19)
				,	UPPER(@BTN_YN_20)

				,	@REG_NOEMP
				,	GETDATE()
				,	@REG_NOEMP
				,	GETDATE()
				)
		;
    ELSE
		UPDATE	SY_GROUP_MNU  
		SET		YN_USE			= UPPER(@YN_USE)
		,		BTN_SAVE		= UPPER(@BTN_SAVE)
		,		BTN_NEW		    = UPPER(@BTN_NEW)
		,		BTN_DEL		    = UPPER(@BTN_DEL)
		,		BTN_VIEW		= UPPER(@BTN_VIEW)
		,		BTN_PRT		    = UPPER(@BTN_PRT)
		,		BTN_EXCEL		= UPPER(@BTN_EXCEL)
		,		BTN_YN_01		= UPPER(@BTN_YN_01)
		,		BTN_YN_02		= UPPER(@BTN_YN_02)
		,		BTN_YN_03		= UPPER(@BTN_YN_03)
		,		BTN_YN_04		= UPPER(@BTN_YN_04)
		,		BTN_YN_05		= UPPER(@BTN_YN_05)
		,		BTN_YN_06		= UPPER(@BTN_YN_06)
		,		BTN_YN_07		= UPPER(@BTN_YN_07)
		,		BTN_YN_08		= UPPER(@BTN_YN_08)
		,		BTN_YN_09		= UPPER(@BTN_YN_09)
		,		BTN_YN_10		= UPPER(@BTN_YN_10)
		,		BTN_YN_11		= UPPER(@BTN_YN_11)
		,		BTN_YN_12		= UPPER(@BTN_YN_12)
		,		BTN_YN_13		= UPPER(@BTN_YN_13)
		,		BTN_YN_14		= UPPER(@BTN_YN_14)
		,		BTN_YN_15		= UPPER(@BTN_YN_15)
		,		BTN_YN_16		= UPPER(@BTN_YN_16)
		,		BTN_YN_17		= UPPER(@BTN_YN_17)
		,		BTN_YN_18		= UPPER(@BTN_YN_18)
		,		BTN_YN_19		= UPPER(@BTN_YN_19)
		,		BTN_YN_20		= UPPER(@BTN_YN_20)
				
		,		EDT_NOEMP		= @REG_NOEMP
		,		EDT_DATE		= GETDATE()
		
		WHERE	CD_AUTHORITY = @CD_AUTHORITY
		AND		CD_PROGRAM = @CD_PROGRAM
		;
		-- 사용안하는거 삭제...처리..
		DELETE  FROM SY_GROUP_MNU WHERE CD_AUTHORITY = @CD_AUTHORITY AND YN_USE ='0';

END


