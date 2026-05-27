

create PROC [dbo].[P_SY_신계약이관이력_등록]
/*========================================================*/
-- 작성일	:	2014.01.14
-- 작성자	:	OH.J.S
-- 설명		:	신계약 이관 이력
-- 변경이력	:	
/*========================================================*/
 @MODIFY_YYMM			AS	NVARCHAR(6)
,@CONTACTNO				AS	NVARCHAR(20)

,@BF_CD_BRANCH			AS	NVARCHAR(10)
,@BF_NM_BRANCH			AS	NVARCHAR(50)
,@BF_CD_TEAM			AS	NVARCHAR(10)
,@BF_NM_TEAM			AS	NVARCHAR(50)
,@BF_CD_COMPANY			AS	NVARCHAR(10)
,@BF_NM_COMPANY			AS	NVARCHAR(50)

,@AF_CD_BRANCH			AS	NVARCHAR(10)
,@AF_NM_BRANCH			AS	NVARCHAR(50)
,@AF_CD_TEAM			AS	NVARCHAR(10)
,@AF_NM_TEAM			AS	NVARCHAR(50)
,@AF_CD_COMPANY			AS	NVARCHAR(10)
,@AF_NM_COMPANY			AS	NVARCHAR(50)

,@NO_REGIST				AS	NVARCHAR(10)
AS

BEGIN
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON


	--변경 이력
	INSERT INTO CR_NEWCONTRACT_TRANS_HIS
			(	MODIFY_YYMM
			,	CONTACTNO
				
			,	BF_CD_BRANCH
			,	BF_NM_BRANCH
			,	BF_CD_TEAM
			,	BF_NM_TEAM
			,	BF_CD_COMPANY
			,	BF_NM_COMPANY

			,	AF_CD_BRANCH
			,	AF_NM_BRANCH
			,	AF_CD_TEAM
			,	AF_NM_TEAM
			,	AF_CD_COMPANY
			,	AF_NM_COMPANY
				
			,	NO_REGIST
			,	DT_REGIST
			,	NO_MODIFY
			,	DT_MODIFY
			)
	VALUES	(	@MODIFY_YYMM
			,	@CONTACTNO

			,	@BF_CD_BRANCH
			,	@BF_NM_BRANCH
			,	@BF_CD_TEAM
			,	@BF_NM_TEAM
			,	@BF_CD_COMPANY
			,	@BF_NM_COMPANY

			,	@AF_CD_BRANCH
			,	@AF_NM_BRANCH
			,	@AF_CD_TEAM
			,	@AF_NM_TEAM
			,	@AF_CD_COMPANY
			,	@AF_NM_COMPANY
				
			,	@NO_REGIST
			,	GETDATE()
			,	@NO_REGIST
			,	GETDATE()
			)
	;

END

