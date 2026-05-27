-- =============================================
-- Author:		S.H.J
-- Create date: 2016.05.13
-- Description:	원천징수 일괄생성
-- =============================================
CREATE PROCEDURE [dbo].[P_FPWithholdingTaxPgm_FP원천징수용수수료_일괄생성]
@ACCYYMM			AS	NVARCHAR(6)
,@NO_REGIST			AS	NVARCHAR(20)

AS
BEGIN
SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON;

--DECLARE @MSG		AS  NVARCHAR(200);


	--IF EXISTS	(
	--			SELECT	1
	--			FROM	IS_PAYINGOUT
	--			WHERE	ACCYYMM	= @ACCYYMM
	--			AND		CD_COMPANY	<> 'AAAA'
	--			GROUP BY ACCYYMM, CD_COMPANY, ISRCORPCD, PAYCHASU
	--			HAVING COUNT(*) > 1
	--			)
	--BEGIN
	--	SET @MSG = '중복 데이터가 존재해 생성할 수 없습니다.';

	--	RAISERROR(@MSG,16,-1)             
	--	RETURN       
	--END
	
	--기존데이터 DELETE
	DELETE	
	FROM	IS_WITHHOLDINGTAX_VER2 
	WHERE	ACCYYMM	= @ACCYYMM
	;

	INSERT INTO	IS_WITHHOLDINGTAX_VER2
			(	ACCYYMM
			,	CD_COMPANY
				
			,	WTHOLD_AMOUNT
			,	TAX_AMOUNT

			,	NO_REGIST
			,	DT_REGIST
			,	NO_MODIFY
			,	DT_MODIFY

			) 
	SELECT	ACCYYMM
	,		CD_COMPANY
				
	,		FLOOR(SUM(TAXAMOUNT) / 0.033)	--신고금액 역산
	,		SUM(TAXAMOUNT)

	,		@NO_REGIST
	,		GETDATE()
	,		@NO_REGIST
	,		GETDATE()

	FROM	IS_PAYINGOUT
	WHERE	ACCYYMM = @ACCYYMM
	AND		CD_COMPANY	<> '0000000001'
	GROUP BY ACCYYMM, CD_COMPANY
	;

END

