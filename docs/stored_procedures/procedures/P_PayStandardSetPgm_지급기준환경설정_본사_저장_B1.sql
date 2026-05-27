-- =============================================
-- Author:		S.H.J
-- Create date: 2016.04.26
-- Description:	지급기준 환경 설정(본사) 저장 _모집/성과/계약관리 지급율
-- EXEC P_PayStandardSetPgm_지급기준환경설정_본사_저장_B1 '0000000001','TEST','2016년','TEST','ISR101','기타','201609',0,0,0,0,0,'A','T',0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,'ADMIN'
-- =============================================
CREATE PROCEDURE [dbo].[P_PayStandardSetPgm_지급기준환경설정_본사_저장_B1]
@CD_DEPT			AS	NVARCHAR(10)
,@CD_PAYTYPE		AS	NVARCHAR(20)
,@GB_FILTER			AS	NVARCHAR(20)
,@NM_PAYTYPE		AS	NVARCHAR(100)

,@ISRCORPCD			AS	NVARCHAR(10)
,@BOJONG_CODE		AS	NVARCHAR(10)
,@KAPPLY_YYMM		AS	NVARCHAR(6)
,@K_RATE			AS	NUMERIC(10, 4)
,@A_RATE			AS	NUMERIC(10, 4)
,@DELAY_RATE		AS	NUMERIC(10, 4)
,@REPAY_RATE		AS	NUMERIC(10, 4)
,@ISRCVT_RATE		AS	NUMERIC(10, 4)
,@CVT_GUBUN			AS	NVARCHAR(10)
,@YN_OVERPREMIUM	AS	NVARCHAR(1)

,@RATE01			AS	NUMERIC(10, 4)
,@RATE01_SUNGGA		AS	NUMERIC(10, 4)
,@RATE01_PREPAY		AS	NUMERIC(10, 4)

,@RATE02			AS	NUMERIC(10, 4)
,@RATE03			AS	NUMERIC(10, 4)
,@RATE04			AS	NUMERIC(10, 4)
,@RATE05			AS	NUMERIC(10, 4)
,@RATE06			AS	NUMERIC(10, 4)
,@RATE07			AS	NUMERIC(10, 4)
,@RATE08			AS	NUMERIC(10, 4)
,@RATE09			AS	NUMERIC(10, 4)
,@RATE10			AS	NUMERIC(10, 4)
,@RATE11			AS	NUMERIC(10, 4)
,@RATE12			AS	NUMERIC(10, 4)
,@RATE13			AS	NUMERIC(10, 4)
,@RATE14			AS	NUMERIC(10, 4)
,@RATE15			AS	NUMERIC(10, 4)
,@RATE16			AS	NUMERIC(10, 4)
,@RATE17			AS	NUMERIC(10, 4)
,@RATE18			AS	NUMERIC(10, 4)
,@RATE19			AS	NUMERIC(10, 4)
,@RATE20			AS	NUMERIC(10, 4)
,@RATE21			AS	NUMERIC(10, 4)
,@RATE22			AS	NUMERIC(10, 4)
,@RATE23			AS	NUMERIC(10, 4)
,@RATE24			AS	NUMERIC(10, 4)
,@RATE25			AS	NUMERIC(10, 4)
,@RATE26			AS	NUMERIC(10, 4)
,@RATE27			AS	NUMERIC(10, 4)
,@RATE28			AS	NUMERIC(10, 4)
,@RATE29			AS	NUMERIC(10, 4)
,@RATE30			AS	NUMERIC(10, 4)
,@RATE31			AS	NUMERIC(10, 4)
,@RATE32			AS	NUMERIC(10, 4)
,@RATE33			AS	NUMERIC(10, 4)
,@RATE34			AS	NUMERIC(10, 4)
,@RATE35			AS	NUMERIC(10, 4)
,@RATE36			AS	NUMERIC(10, 4)
,@RATETOTAL			AS	NVARCHAR(10)	=	''

,@NO_REGIST			AS	NVARCHAR(10)
AS
BEGIN
	
	SET NOCOUNT ON;

    IF NOT EXISTS ( 
					SELECT	1
					FROM	FAV5_PAYRATE_TABLE_F01
					WHERE	CD_DEPT		= @CD_DEPT
					AND		ISRCORPCD	= @ISRCORPCD
					AND		CD_PAYTYPE	= @CD_PAYTYPE
					AND		BOJONG_CODE = @BOJONG_CODE
					)

		INSERT INTO FAV5_PAYRATE_TABLE_F01
					(	CD_DEPT
					,	CD_PAYTYPE
					,	GB_FILTER
					,	NM_PAYTYPE

					,	ISRCORPCD
					,	BOJONG_CODE
					,	KAPPLY_YYMM
					,	K_RATE
					,	A_RATE
					,	DELAY_RATE
					,	REPAY_RATE
					,	ISRCVT_RATE
					,	CVT_GUBUN
					,	YN_OVERPREMIUM

					,	RATE01
					,	RATE01_SUNGGA
					,	RATE01_PREPAY
					
					,	RATE02
					,	RATE03
					,	RATE04
					,	RATE05
					,	RATE06
					,	RATE07
					,	RATE08
					,	RATE09
					,	RATE10
					,	RATE11
					,	RATE12
					,	RATE13
					,	RATE14
					,	RATE15
					,	RATE16
					,	RATE17
					,	RATE18
					,	RATE19
					,	RATE20
					,	RATE21
					,	RATE22
					,	RATE23
					,	RATE24
					,	RATE25
					,	RATE26
					,	RATE27
					,	RATE28
					,	RATE29
					,	RATE30
					,	RATE31
					,	RATE32
					,	RATE33
					,	RATE34
					,	RATE35
					,	RATE36

					,	NO_REGIST
					,	DT_REGIST
					,	NO_MODIFY
					,	DT_MODIFY
					)
			VALUES	(	@CD_DEPT
					,	@CD_PAYTYPE
					,	@GB_FILTER
					,	@NM_PAYTYPE

					,	@ISRCORPCD
					,	@BOJONG_CODE
					,	@KAPPLY_YYMM
					,	@K_RATE / 100
					,	@A_RATE / 100
					,	@DELAY_RATE / 100
					,	@REPAY_RATE / 100
					,	@ISRCVT_RATE / 100
					,	@CVT_GUBUN
					,	@YN_OVERPREMIUM

					,	@RATE01 / 100
					,	@RATE01_SUNGGA / 100
					,	@RATE01_PREPAY / 100
					
					,	@RATE02 / 100
					,	@RATE03 / 100
					,	@RATE04 / 100
					,	@RATE05 / 100
					,	@RATE06 / 100
					,	@RATE07 / 100
					,	@RATE08 / 100
					,	@RATE09 / 100
					,	@RATE10 / 100
					,	@RATE11 / 100
					,	@RATE12 / 100
					,	@RATE13 / 100
					,	@RATE14 / 100
					,	@RATE15 / 100
					,	@RATE16 / 100
					,	@RATE17 / 100
					,	@RATE18 / 100
					,	@RATE19 / 100
					,	@RATE20 / 100
					,	@RATE21 / 100
					,	@RATE22 / 100
					,	@RATE23 / 100
					,	@RATE24 / 100
					,	@RATE25 / 100
					,	@RATE26 / 100
					,	@RATE27 / 100
					,	@RATE28 / 100
					,	@RATE29 / 100
					,	@RATE30 / 100
					,	@RATE31 / 100
					,	@RATE32 / 100
					,	@RATE33 / 100
					,	@RATE34 / 100
					,	@RATE35 / 100
					,	@RATE36 / 100
					
					,	@NO_REGIST
					,	GETDATE()
					,	@NO_REGIST
					,	GETDATE()
					)
	ELSE
		UPDATE	FAV5_PAYRATE_TABLE_F01
			SET		GB_FILTER		= @GB_FILTER
			,		NM_PAYTYPE		= @NM_PAYTYPE

			,		ISRCORPCD		= @ISRCORPCD
			,		BOJONG_CODE		= @BOJONG_CODE
			,		KAPPLY_YYMM		= @KAPPLY_YYMM
			,		K_RATE			= @K_RATE / 100
			,		A_RATE			= @A_RATE / 100
			,		DELAY_RATE		= @DELAY_RATE / 100
			,		REPAY_RATE		= @REPAY_RATE / 100
			,		ISRCVT_RATE		= @ISRCVT_RATE / 100
			,		CVT_GUBUN		= @CVT_GUBUN
			,		YN_OVERPREMIUM	= @YN_OVERPREMIUM

			,		RATE01			= @RATE01 / 100
			,		RATE01_SUNGGA	= @RATE01_SUNGGA / 100
			,		RATE01_PREPAY	= @RATE01_PREPAY / 100
			
			,		RATE02		= @RATE02 / 100
			,		RATE03		= @RATE03 / 100
			,		RATE04		= @RATE04 / 100
			,		RATE05		= @RATE05 / 100
			,		RATE06		= @RATE06 / 100
			,		RATE07		= @RATE07 / 100
			,		RATE08		= @RATE08 / 100
			,		RATE09		= @RATE09 / 100
			,		RATE10		= @RATE10 / 100
			,		RATE11		= @RATE11 / 100
			,		RATE12		= @RATE12 / 100
			,		RATE13		= @RATE13 / 100
			,		RATE14		= @RATE14 / 100
			,		RATE15		= @RATE15 / 100
			,		RATE16		= @RATE16 / 100
			,		RATE17		= @RATE17 / 100
			,		RATE18		= @RATE18 / 100
			,		RATE19		= @RATE19 / 100
			,		RATE20		= @RATE20 / 100
			,		RATE21		= @RATE21 / 100
			,		RATE22		= @RATE22 / 100
			,		RATE23		= @RATE23 / 100
			,		RATE24		= @RATE24 / 100
			,		RATE25		= @RATE25 / 100
			,		RATE26		= @RATE26 / 100
			,		RATE27		= @RATE27 / 100
			,		RATE28		= @RATE28 / 100
			,		RATE29		= @RATE29 / 100
			,		RATE30		= @RATE30 / 100
			,		RATE31		= @RATE31 / 100
			,		RATE32		= @RATE32 / 100
			,		RATE33		= @RATE33 / 100
			,		RATE34		= @RATE34 / 100
			,		RATE35		= @RATE35 / 100
			,		RATE36		= @RATE36 / 100

			,		NO_MODIFY	= @NO_REGIST
			,		DT_MODIFY	= GETDATE()
			WHERE	CD_DEPT = @CD_DEPT
			AND		CD_PAYTYPE = @CD_PAYTYPE

END

