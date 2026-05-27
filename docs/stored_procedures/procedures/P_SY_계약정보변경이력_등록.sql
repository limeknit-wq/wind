

create PROC [dbo].[P_SY_계약정보변경이력_등록]
/*========================================================*/
-- 작성일	:	2012.11.23
-- 작성자	:	OH.J.S
-- 설명		:	계약정보 계약관리자 변경 이력
-- 변경이력	:	SY_계약정보변경이력

 -- select * from SY_계약정보변경이력
/*========================================================*/
 @MOD					AS	NVARCHAR(1)
,@MODIFY_YYMM			AS	NVARCHAR(6)
,@CONTACTNO				AS	NVARCHAR(20)
,@ISRCORPCD				AS	NVARCHAR(10)

,@BF_NO_EMP_M			AS	NVARCHAR(10)
,@BF_NM_KORNAME_M		AS	NVARCHAR(30)
,@BF_NO_EMP_S			AS	NVARCHAR(10)
,@BF_NM_KORNAME_S		AS	NVARCHAR(30)
,@BF_NO_EMP_O			AS	NVARCHAR(10)
,@BF_NM_KORNAME_O		AS	NVARCHAR(30)

,@AF_NO_EMP_M			AS	NVARCHAR(10)
,@AF_NM_KORNAME_M		AS	NVARCHAR(30)
,@AF_NO_EMP_S			AS	NVARCHAR(10)
,@AF_NM_KORNAME_S		AS	NVARCHAR(30)
,@AF_NO_EMP_O			AS	NVARCHAR(10)
,@AF_NM_KORNAME_O		AS	NVARCHAR(30)

,@NO_REGIST				AS	NVARCHAR(10)
AS

BEGIN
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON


	IF @MOD = 'I' 
	BEGIN
		--계약정보 변경 이력
		INSERT INTO CR_CONTRACT_HISTORY
				(	MODIFY_YYMM
				,	CONTACTNO
				,	ISRCORPCD
				
				,	BF_NO_EMP_M
				,	BF_NM_KORNAME_M
				,	BF_NO_EMP_S
				,	BF_NM_KORNAME_S
				,	BF_NO_EMP_O
				,	BF_NM_KORNAME_O

				,	AF_NO_EMP_M
				,	AF_NM_KORNAME_M
				,	AF_NO_EMP_S
				,	AF_NM_KORNAME_S
				,	AF_NO_EMP_O
				,	AF_NM_KORNAME_O
				,	MODIFY_MEMO
				
				,	NO_REGIST
				,	DT_REGIST
				,	NO_MODIFY
				,	DT_MODIFY
				)
		VALUES	(	@MODIFY_YYMM
				,	@CONTACTNO
				,	@ISRCORPCD

				,	@BF_NO_EMP_M
				,	@BF_NM_KORNAME_M
				,	@BF_NO_EMP_S
				,	@BF_NM_KORNAME_S
				,	@BF_NO_EMP_O
				,	@BF_NM_KORNAME_O

				,	@AF_NO_EMP_M
				,	@AF_NM_KORNAME_M
				,	@AF_NO_EMP_S
				,	@AF_NM_KORNAME_S
				,	@AF_NO_EMP_O
				,	@AF_NM_KORNAME_O
				,	'신규'
				
				,	@NO_REGIST
				,	GETDATE()
				,	@NO_REGIST
				,	GETDATE()
				)
		;
	END

	ELSE IF @MOD = 'U'
	BEGIN
		/****************************************************************************************/
		--계약정보 변경 이력
		IF	@BF_NO_EMP_M <> @AF_NO_EMP_M	OR
			@BF_NO_EMP_S <> @AF_NO_EMP_S	OR
			@BF_NO_EMP_O <> @AF_NO_EMP_O
		BEGIN
		INSERT INTO CR_CONTRACT_HISTORY
				(	MODIFY_YYMM
				,	CONTACTNO
				,	ISRCORPCD
				
				,	BF_NO_EMP_M
				,	BF_NM_KORNAME_M
				,	BF_NO_EMP_S
				,	BF_NM_KORNAME_S
				,	BF_NO_EMP_O
				,	BF_NM_KORNAME_O

				,	AF_NO_EMP_M
				,	AF_NM_KORNAME_M
				,	AF_NO_EMP_S
				,	AF_NM_KORNAME_S
				,	AF_NO_EMP_O
				,	AF_NM_KORNAME_O
				,	MODIFY_MEMO
				
				,	NO_REGIST
				,	DT_REGIST
				,	NO_MODIFY
				,	DT_MODIFY
				)
		VALUES	(	@MODIFY_YYMM
				,	@CONTACTNO
				,	@ISRCORPCD

				,	@BF_NO_EMP_M
				,	@BF_NM_KORNAME_M
				,	@BF_NO_EMP_S
				,	@BF_NM_KORNAME_S
				,	@BF_NO_EMP_O
				,	@BF_NM_KORNAME_O

				,	@AF_NO_EMP_M
				,	@AF_NM_KORNAME_M
				,	@AF_NO_EMP_S
				,	@AF_NM_KORNAME_S
				,	@AF_NO_EMP_O
				,	@AF_NM_KORNAME_O
				,	'변경'
				
				,	@NO_REGIST
				,	GETDATE()
				,	@NO_REGIST
				,	GETDATE()
				)
		;
		END
	END

	ELSE IF @MOD = 'D'
	BEGIN
		/****************************************************************************************/
		--계약정보 변경 이력
		INSERT INTO CR_CONTRACT_HISTORY
				(	MODIFY_YYMM
				,	CONTACTNO
				,	ISRCORPCD
				
				,	BF_NO_EMP_M
				,	BF_NM_KORNAME_M
				,	BF_NO_EMP_S
				,	BF_NM_KORNAME_S
				,	BF_NO_EMP_O
				,	BF_NM_KORNAME_O

				,	AF_NO_EMP_M
				,	AF_NM_KORNAME_M
				,	AF_NO_EMP_S
				,	AF_NM_KORNAME_S
				,	AF_NO_EMP_O
				,	AF_NM_KORNAME_O
				,	MODIFY_MEMO
				
				,	NO_REGIST
				,	DT_REGIST
				,	NO_MODIFY
				,	DT_MODIFY
				)
		VALUES	(	@MODIFY_YYMM
				,	@CONTACTNO
				,	@ISRCORPCD

				,	@BF_NO_EMP_M
				,	@BF_NM_KORNAME_M
				,	@BF_NO_EMP_S
				,	@BF_NM_KORNAME_S
				,	@BF_NO_EMP_O
				,	@BF_NM_KORNAME_O

				,	@AF_NO_EMP_M
				,	@AF_NM_KORNAME_M
				,	@AF_NO_EMP_S
				,	@AF_NM_KORNAME_S
				,	@AF_NO_EMP_O
				,	@AF_NM_KORNAME_O
				,	'삭제'
				
				,	@NO_REGIST
				,	GETDATE()
				,	@NO_REGIST
				,	GETDATE()
				)
		;
	END

END

