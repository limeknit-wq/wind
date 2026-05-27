
/***********************************************************************
                         GA규정 자료 저장

 1.내용 : 지급기준 환경 설정(본사) - 저장(미유지회차별 환수율)
 2.기준 테이블 : 
 3.타켓 테이블 : 

 9.작업일자/자 : 2019.02.12 백성흠

 10.기타 참고사항
 -- select *  from FAV5_RETURNRATE_TABLE_F30
 
************************************************************************/
CREATE PROCEDURE [dbo].[P_PayStandardSetPgm_지급기준환경설정_본사_저장_B3_MFS]
 @CD_DEPT			AS	NVARCHAR(10)
,@CD_PAYTYPE		AS	NVARCHAR(20)   --보종타입 MFS GA : 사용 X
,@GB_FILTER			AS	NVARCHAR(20)   --필터 MFS GA : 사용 X
,@ISRCORPCD			AS  NVARCHAR(10)
,@KAPPLY_YYMM		AS  NVARCHAR(10)   --적용년월 MFS GA : 사용 X

,@적용년월시작		AS  NVARCHAR(6)
,@적용년월종료		AS  NVARCHAR(6)
,@보종코드		    AS  NVARCHAR(20)

,@RATE01			AS	NUMERIC(10, 4)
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

,@NO_REGIST			AS	NVARCHAR(10)
AS
BEGIN
	
	SET NOCOUNT ON;

   IF NOT EXISTS ( 
					SELECT	1
					FROM	FAV5_RETURNRATE_TABLE_F30
					WHERE	CD_DEPT = @CD_DEPT
					AND		ISNULL(CD_PAYTYPE,'') = @CD_PAYTYPE
					AND		ISNULL(KAPPLY_YYMM,'') = @KAPPLY_YYMM
					AND		ISRCORPCD = @ISRCORPCD )

				INSERT INTO FAV5_RETURNRATE_TABLE_F30
					(	CD_DEPT
					,	ISRCORPCD
					,	CD_PAYTYPE
					,	KAPPLY_YYMM
					,	GB_FILTER

					,	RATE01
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
					,	@ISRCORPCD
					,	@CD_PAYTYPE
					,	@KAPPLY_YYMM
					,	@GB_FILTER

					,	@RATE01 / 100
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
		UPDATE	FAV5_RETURNRATE_TABLE_F30
			SET		GB_FILTER = @GB_FILTER
			
			,		RATE01 = @RATE01 / 100
			,		RATE02 = @RATE02 / 100
			,		RATE03 = @RATE03 / 100
			,		RATE04 = @RATE04 / 100
			,		RATE05 = @RATE05 / 100
			,		RATE06 = @RATE06 / 100
			,		RATE07 = @RATE07 / 100
			,		RATE08 = @RATE08 / 100
			,		RATE09 = @RATE09 / 100
			,		RATE10 = @RATE10 / 100
			,		RATE11 = @RATE11 / 100
			,		RATE12 = @RATE12 / 100
			,		RATE13 = @RATE13 / 100
			,		RATE14 = @RATE14 / 100
			,		RATE15 = @RATE15 / 100
			,		RATE16 = @RATE16 / 100
			,		RATE17 = @RATE17 / 100
			,		RATE18 = @RATE18 / 100
			,		RATE19 = @RATE19 / 100
			,		RATE20 = @RATE20 / 100
			,		RATE21 = @RATE21 / 100
			,		RATE22 = @RATE22 / 100
			,		RATE23 = @RATE23 / 100
			,		RATE24 = @RATE24 / 100
			,		RATE25 = @RATE25 / 100
			,		RATE26 = @RATE26 / 100
			,		RATE27 = @RATE27 / 100
			,		RATE28 = @RATE28 / 100
			,		RATE29 = @RATE29 / 100
			,		RATE30 = @RATE30 / 100
			,		RATE31 = @RATE31 / 100
			,		RATE32 = @RATE32 / 100
			,		RATE33 = @RATE33 / 100
			,		RATE34 = @RATE34 / 100
			,		RATE35 = @RATE35 / 100
			,		RATE36 = @RATE36 / 100
			
			,		NO_MODIFY	= @NO_REGIST
			,		DT_MODIFY	= GETDATE()
			WHERE	CD_DEPT = @CD_DEPT
			AND		ISNULL(CD_PAYTYPE,'')	= @CD_PAYTYPE
			AND		ISNULL(KAPPLY_YYMM,'')	= @KAPPLY_YYMM
			AND		ISRCORPCD				= @ISRCORPCD

	
	
		
END



