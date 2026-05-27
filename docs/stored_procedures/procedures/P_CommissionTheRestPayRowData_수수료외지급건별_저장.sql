-- =============================================
-- Author:		S.H.J
-- Create date: 2016.06.24
-- Description:	수수료외 지급(건별) 저장
-- =============================================
CREATE PROCEDURE [dbo].[P_CommissionTheRestPayRowData_수수료외지급건별_저장]
@TABINDEX		AS NVARCHAR(1)
, @MOD			AS NVARCHAR(1)			-- 1: 지점 , 2: 사용인
, @ACCYYMM		AS	NVARCHAR(6)
, @CD_REGION	AS	NVARCHAR(10)
, @CD_DIVISION	AS	NVARCHAR(10)
, @CD_BRANCH	AS	NVARCHAR(10)
, @ISRCORPCD	AS	NVARCHAR(10)
, @SEQNO		AS	BIGINT
  
, @AGENCY_CODE	AS	NVARCHAR(20)
, @AGENCY_NAME	AS	NVARCHAR(50)
, @PAY_AMOUNT	AS	NUMERIC(18, 0)
, @ETC_BIGO		AS	NVARCHAR(50)

, @NO_EMP		AS	NVARCHAR(10)
, @JOIN_CODE	AS	NVARCHAR(20)
, @JOIN_NAME	AS	NVARCHAR(30)

,@NO_REGIST		AS	NVARCHAR(10)
AS
BEGIN
	
	SET NOCOUNT ON;

	SET @ACCYYMM = REPLACE(REPLACE(REPLACE(@ACCYYMM,'.',''),'/',''),'-','')			--2016.12 > 201612

    IF @TABINDEX = '0'
	BEGIN
		
		IF @MOD = 'I'
		BEGIN
			INSERT INTO IS_BR_ETC_PREMIUME
				(	ACCYYMM
				,	CD_REGION
				,	CD_DIVISION
				,	CD_BRANCH
				,	ISRCORPCD
				,	AGENCY_CODE
				,	AGENCY_NAME
				,	PAY_AMOUNT
				,	ETC_BIGO
				
				,	NO_REGIST
				,	DT_REGIST
				,	NO_MODIFY
				,	DT_MODIFY
				)
		VALUES	(	@ACCYYMM
				,	@CD_REGION
				,	@CD_DIVISION
				,	@CD_BRANCH
				,	@ISRCORPCD
				,	@AGENCY_CODE
				,	@AGENCY_NAME
				,	@PAY_AMOUNT
				,	@ETC_BIGO

				,	@NO_REGIST
				,	GETDATE()
				,	@NO_REGIST
				,	GETDATE()
				)
		END

		ELSE IF @MOD = 'D'
		BEGIN
			DELETE
			FROM	IS_BR_ETC_PREMIUME
			WHERE	ACCYYMM = @ACCYYMM
			AND		CD_REGION = @CD_REGION
			AND		CD_DIVISION = @CD_DIVISION
			AND		CD_BRANCH = @CD_BRANCH
			AND		ISRCORPCD = @ISRCORPCD
			AND		SEQNO = @SEQNO
		END	
	END

	IF @TABINDEX = '1'
	BEGIN
		IF @MOD = 'I'
		 BEGIN
			INSERT INTO IS_FP_ETC_PREMIUME
				(	ACCYYMM
				,	CD_REGION
				,	CD_DIVISION
				,	CD_BRANCH
				,	NO_EMP
				,	ISRCORPCD
				,	JOIN_CODE
				,	JOIN_NAME
				,	PAY_AMOUNT
				,	ETC_BIGO
				
				,	NO_REGIST
				,	DT_REGIST
				,	NO_MODIFY
				,	DT_MODIFY
				)
		VALUES	(	@ACCYYMM
				,	@CD_REGION
				,	@CD_DIVISION
				,	@CD_BRANCH
				,	@NO_EMP
				,	@ISRCORPCD
				,	@JOIN_CODE
				,	@JOIN_NAME
				,	@PAY_AMOUNT
				,	@ETC_BIGO

				,	@NO_REGIST
				,	GETDATE()
				,	@NO_REGIST
				,	GETDATE()
				)
		END

		ELSE IF @MOD ='D'
		BEGIN
			DELETE
			FROM	IS_FP_ETC_PREMIUME
			WHERE	ACCYYMM = @ACCYYMM
			AND		CD_REGION = @CD_REGION
			AND		CD_DIVISION = @CD_DIVISION
			AND		CD_BRANCH = @CD_BRANCH
			AND		NO_EMP = @NO_EMP
			AND		ISRCORPCD = @ISRCORPCD
			AND		SEQNO = @SEQNO
		END
	END
END

