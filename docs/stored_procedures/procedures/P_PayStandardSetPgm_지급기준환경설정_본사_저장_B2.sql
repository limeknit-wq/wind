-- =============================================
-- Author:		
-- Create date: 
-- Description:	지급기준 환경 설정(본사) 저장 _ 성과수수료
-- =============================================
CREATE PROCEDURE [dbo].[P_PayStandardSetPgm_지급기준환경설정_본사_저장_B2] 
@grd				AS	NVARCHAR(2)
,@KAPPLY_YYMM		AS	NVARCHAR(6)
,@CD_DEPT			AS	NVARCHAR(10)
,@YN_USE			AS	NVARCHAR(1)

,@SEQNO				AS	BIGINT

,@S_AMOUNT			AS	NUMERIC(18, 0)
,@E_AMOUNT			AS	NUMERIC(18, 0)

,@OPER_FIELD1		AS	NVARCHAR(1)
,@OPER_VALUE1		AS	NUMERIC(18, 4)
,@OPER_FIELD2		AS	NVARCHAR(1)
,@OPER_VALUE2		AS	NUMERIC(18, 4)

,@NO_REGIST			AS	NVARCHAR(10)
AS
BEGIN

	SET NOCOUNT ON;

	IF @grd = 'M'
		BEGIN
			IF NOT EXISTS ( 
							SELECT	1
							FROM	FAV5_STANDARD_APPLY
							WHERE	KAPPLY_YYMM	=	@KAPPLY_YYMM
							AND		CD_DEPT = @CD_DEPT )

				INSERT INTO FAV5_STANDARD_APPLY(
							KAPPLY_YYMM, CD_DEPT, YN_USE, NO_REGIST, DT_REGIST, NO_MODIFY, DT_MODIFY)
				VALUES		(@KAPPLY_YYMM, @CD_DEPT, @YN_USE, @NO_REGIST, GETDATE(), @NO_REGIST, GETDATE())
					
			ELSE
				UPDATE	FAV5_STANDARD_APPLY
				SET		YN_USE		= @YN_USE
						,NO_MODIFY	= @NO_REGIST
						,DT_MODIFY	= GETDATE()

				WHERE	KAPPLY_YYMM = @KAPPLY_YYMM
				AND		CD_DEPT		= @CD_DEPT
		END

	IF @grd = 'DT'
		BEGIN
			IF NOT EXISTS ( 
							SELECT	1
							FROM	FAV5_STANDARD_PAYRATE
							WHERE	SEQNO		=	@SEQNO
							AND		KAPPLY_YYMM =	@KAPPLY_YYMM
							AND		CD_DEPT		=	@CD_DEPT )

				INSERT INTO FAV5_STANDARD_PAYRATE
							(	KAPPLY_YYMM
							,	CD_DEPT

							,	S_AMOUNT
							,	E_AMOUNT

							,	OPER_FIELD1
							,	OPER_VALUE1
							,	OPER_FIELD2
							,	OPER_VALUE2

							,	NO_REGIST
							,	DT_REGIST
							,	NO_MODIFY
							,	DT_MODIFY
							)
				VALUES	(	@KAPPLY_YYMM
							,	@CD_DEPT
							,	@S_AMOUNT
							,	@E_AMOUNT

							,	@OPER_FIELD1
							,	CASE WHEN @OPER_FIELD1 IN ('+','-') THEN @OPER_VALUE1 ELSE @OPER_VALUE1 / 100 END
							,	@OPER_FIELD2
							,	CASE WHEN @OPER_FIELD2 IN ('+','-') THEN @OPER_VALUE2 ELSE @OPER_VALUE2 / 100 END
							
							,	@NO_REGIST
							,	GETDATE()
							,	@NO_REGIST
							,	GETDATE()
							)
					
			ELSE
				UPDATE	FAV5_STANDARD_PAYRATE
				SET		S_AMOUNT		= @S_AMOUNT
						, E_AMOUNT		= @E_AMOUNT

						, OPER_FIELD1	= @OPER_FIELD1
						, OPER_VALUE1	= CASE WHEN @OPER_FIELD1 IN ('+','-') THEN @OPER_VALUE1 ELSE @OPER_VALUE1 / 100 END
						, OPER_FIELD2	= @OPER_FIELD2
						, OPER_VALUE2	= CASE WHEN @OPER_FIELD2 IN ('+','-') THEN @OPER_VALUE2 ELSE @OPER_VALUE2 / 100 END

						, NO_MODIFY		= @NO_REGIST
						, DT_MODIFY		= GETDATE()

				WHERE	SEQNO			= @SEQNO
				AND		KAPPLY_YYMM		= @KAPPLY_YYMM
				AND		CD_DEPT			= @CD_DEPT
		END
	


END

