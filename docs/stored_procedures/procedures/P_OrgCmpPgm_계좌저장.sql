
CREATE PROCEDURE [dbo].[P_OrgCmpPgm_계좌저장]
/*========================================================*/
-- 작성일	:	2016.05.18
-- 작성자	:	
-- 설명		:	조직 등록 관리 - 계좌정보 리스트 저장
-- 변경이력	:	
/*========================================================*/
 @MOD					AS	NVARCHAR(1)		=	'i'

,@CD_COMPANY			AS	NVARCHAR(10)	=	''
,@ACC_ITEMCD			AS	NVARCHAR(10)	=	''
,@ACCOUNTNUM			AS	NVARCHAR(20)	=	''
,@YN_USE				AS	NVARCHAR(1)		=	''

,@NO_REGIST				AS	NVARCHAR(10)	=	''
AS


BEGIN
SET QUOTED_IDENTIFIER ON
Set NOCOUNT on

DECLARE @YN_RETIRE	AS	NVARCHAR(1);


	IF @MOD in ('i','u')
		BEGIN
			UPDATE 점포_계좌정보
			SET		ACCOUNTNUM		= @ACCOUNTNUM
			,		YN_USE			= @YN_USE

			,		NO_MODIFY		= @NO_REGIST
			,		DT_MODIFY		= GETDATE()
			WHERE	CD_COMPANY = @CD_COMPANY
			AND		ACC_ITEMCD = @ACC_ITEMCD
			;
		END
		

	IF @@ROWCOUNT = 0 -- 신규등록 ==============================================================================================================
		BEGIN
			--신규등록
			INSERT INTO 점포_계좌정보
						(	CD_COMPANY
						,	ACC_ITEMCD
						,	ACCOUNTNUM
						,	YN_USE

						,	NO_REGIST
						,	DT_REGIST
						,	NO_MODIFY
						,	DT_MODIFY
						)
				VALUES	(	@CD_COMPANY
						,	@ACC_ITEMCD
						,	@ACCOUNTNUM
						,	@YN_USE

						,	@NO_REGIST
						,	GETDATE()
						,	@NO_REGIST
						,	GETDATE()
						)
			;
		END
/*
	ELSE IF @MOD = 'D'
		BEGIN
			DELETE FROM 점포_계좌정보
			WHERE	CD_COMPANY = @CD_COMPANY
			AND		ACC_ITEMCD = @ACC_ITEMCD
			;
		END
*/

END


