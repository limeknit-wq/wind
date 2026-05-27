-- =============================================
-- Author:		S.H.J
-- Create date: 2016.12.21
-- Description:	지급기준 환경 설정(본사) 저장 _자동차 지급율2
-- =============================================
CREATE PROCEDURE [dbo].[P_PayStandardSetPgm_지급기준환경설정_본사_저장_B5]
@CD_DEPT		AS NVARCHAR(10)
,@ISRCORPCD		AS NVARCHAR(10)
,@CD_MULGUN		AS NVARCHAR(10)   -- 물건구분 _IS1012
,@CD_MULGUN_DTL	AS NVARCHAR(10)   -- 물건구분상세 _IS1013
,@PAY_RATE1		AS NUMERIC(10, 4)
,@PAY_RATE2		AS NUMERIC(10, 4)
,@BIGO          AS NVARCHAR(300)  -- 비고

,@NO_REGIST		AS NVARCHAR(10)

/*
-- 회사자료 기본생성해놓음 
SELECT * FROM FAV5_CAR_PAY_RATE_VER2
 
INSERT INTO FAV5_CAR_PAY_RATE2(CD_DEPT,ISRCORPCD,CD_MULGUN,CD_MULGUN_DTL,NO_REGIST,NO_MODIFY)
-- SELECT '0000000001',A.CD_CODE,A.NM_CODE,B.CD_CODE,B.NM_CODE,C.CD_CODE,C.NM_CODE FROM SY_HRCODE A 
SELECT '0000000001',A.CD_CODE 보험사코드,B.CD_CODE 물건구분,C.CD_CODE 물건구분상세,'ADMIN','ADMIN' FROM SY_HRCODE A 
LEFT OUTER JOIN SY_HRCODE B ON B.CL_CODE = 'IS1012' AND B.YN_USE='T' AND B.CD_CODE <> '*'
LEFT OUTER JOIN SY_HRCODE C ON C.CL_CODE = 'IS1013' AND C.YN_USE='T' AND C.CD_CODE <> '*'
WHERE A.CL_CODE = 'IS01' AND A.CD_CODE LIKE 'ISR2%' AND A.YN_USE='T'
 

회사기본자료 등록함.
조회시 없는 생성된 자료가 없는 지사는 자동생성되게, 회사자료를 가지고 기본생성되게 처리
*/
 
AS
BEGIN
	
	SET NOCOUNT ON;

	IF NOT EXISTS ( 
					SELECT	1
					FROM	FAV5_CAR_PAY_RATE_VER2
					WHERE	CD_DEPT		= @CD_DEPT
					AND		ISRCORPCD	= @ISRCORPCD
					AND		CD_MULGUN	= @CD_MULGUN
					AND		CD_MULGUN_DTL	= @CD_MULGUN_DTL
					 )

		INSERT INTO FAV5_CAR_PAY_RATE_VER2
				(	CD_DEPT
				,	ISRCORPCD
				,	CD_MULGUN
				,	CD_MULGUN_DTL
		
				,	PAY_RATE1
				,	PAY_RATE2
		        ,   BIGO

				,	NO_REGIST
				,	DT_REGIST
				,	NO_MODIFY
				,	DT_MODIFY
				)
		VALUES	(	@CD_DEPT
				,	@ISRCORPCD
				,	@CD_MULGUN
		        ,   @CD_MULGUN_DTL

				,	@PAY_RATE1 / 100
				,	@PAY_RATE2 / 100
				,   @BIGO
				
				,	@NO_REGIST
				,	GETDATE()
				,	@NO_REGIST
				,	GETDATE()
				)
	ELSE
		UPDATE	FAV5_CAR_PAY_RATE_VER2
		SET		PAY_RATE1	= @PAY_RATE1 / 100
		,		PAY_RATE2	= @PAY_RATE2 / 100
		,       BIGO        = @BIGO

		,		NO_MODIFY	= @NO_REGIST
		,		DT_MODIFY	= GETDATE()
		
		WHERE	CD_DEPT = @CD_DEPT
		AND		ISRCORPCD = @ISRCORPCD
		AND		CD_MULGUN = @CD_MULGUN
		AND		CD_MULGUN_DTL = @CD_MULGUN_DTL

END

