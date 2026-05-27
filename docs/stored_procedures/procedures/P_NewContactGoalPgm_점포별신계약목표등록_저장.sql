-- =============================================
-- Author:		S.H.J
-- Create date: 2016.10.21
-- Description:	점포별신계약목표등록
-- =============================================
CREATE PROCEDURE [dbo].[P_NewContactGoalPgm_점포별신계약목표등록_저장]
@업적년월			AS	NVARCHAR(6)
,@점포코드			AS	NVARCHAR(10)

,@교보생명			AS	NUMERIC(18, 0)
,@동부생명			AS	NUMERIC(18, 0)
,@동양생명			AS	NUMERIC(18, 0)
,@흥국생명			AS	NUMERIC(18, 0)
,@KDB생명			AS	NUMERIC(18, 0)
,@미래에셋			AS	NUMERIC(18, 0)
,@한화생명			AS	NUMERIC(18, 0)
,@삼성생명			AS	NUMERIC(18, 0)
,@AIA생명			AS	NUMERIC(18, 0)
,@알리안츠생명		AS	NUMERIC(18, 0)
,@신한생명			AS	NUMERIC(18, 0)
,@메트라이프생명	AS	NUMERIC(18, 0)
,@DGB생명			AS	NUMERIC(18, 0)
,@라이나생명		AS	NUMERIC(18, 0)
,@PCA생명			AS	NUMERIC(18, 0)
,@농협생명			AS	NUMERIC(18, 0)
,@현대라이프		AS	NUMERIC(18, 0)
,@ING생명			AS	NUMERIC(18, 0)
,@KB생명			AS	NUMERIC(18, 0)

,@KB손보			AS	NUMERIC(18, 0)
,@동부화재			AS	NUMERIC(18, 0)
,@MG손보			AS	NUMERIC(18, 0)
,@AIG손보			AS	NUMERIC(18, 0)
,@메리츠화재		AS	NUMERIC(18, 0)
,@한화손보			AS	NUMERIC(18, 0)
,@현대해상			AS	NUMERIC(18, 0)
,@흥국화재			AS	NUMERIC(18, 0)
,@롯데손보			AS	NUMERIC(18, 0)
,@삼성화재			AS	NUMERIC(18, 0)
,@농협손보			AS	NUMERIC(18, 0)
 
,@NO_REGIST			AS	NVARCHAR(10)
 
AS
BEGIN
	 
	SET NOCOUNT ON;
	
	--ISR101
	IF EXISTS	(
				SELECT	CD_DEPT
				FROM	통계_점포별신계약목표
				WHERE	ACCYYMM = @업적년월
				AND		CD_DEPT = @점포코드
				AND		ISRCORPCD = 'ISR101'
				)
		UPDATE	통계_점포별신계약목표
		SET		MONTHP	= @교보생명

		,		NO_MODIFY = @NO_REGIST
		,		DT_MODIFY = GETDATE()
		WHERE	ACCYYMM = @업적년월
		AND		CD_DEPT = @점포코드
		AND		ISRCORPCD = 'ISR101'
	ELSE
		--신규 추가
		INSERT INTO 통계_점포별신계약목표	(	ACCYYMM
										,	CD_DEPT
										,	ISRCORPCD
										,	MONTHP

										,	NO_REGIST
										,	DT_REGIST
										,	NO_MODIFY
										,	DT_MODIFY  
										)
								VALUES	(	@업적년월
										,	@점포코드
										,	'ISR101'
										,	@교보생명

										,	@NO_REGIST
										,	GETDATE()   
										,	@NO_REGIST
										,	GETDATE()  
										)
		;

	--ISR102
	IF EXISTS	(
				SELECT	CD_DEPT
				FROM	통계_점포별신계약목표
				WHERE	ACCYYMM = @업적년월
				AND		CD_DEPT = @점포코드
				AND		ISRCORPCD = 'ISR102'
				)
		UPDATE	통계_점포별신계약목표
		SET		MONTHP	= @동부생명

		,		NO_MODIFY = @NO_REGIST
		,		DT_MODIFY = GETDATE()
		WHERE	ACCYYMM = @업적년월
		AND		CD_DEPT = @점포코드
		AND		ISRCORPCD = 'ISR102'
	ELSE
		--신규 추가
		INSERT INTO 통계_점포별신계약목표	(	ACCYYMM
										,	CD_DEPT
										,	ISRCORPCD
										,	MONTHP

										,	NO_REGIST
										,	DT_REGIST
										,	NO_MODIFY
										,	DT_MODIFY  
										)
								VALUES	(	@업적년월
										,	@점포코드
										,	'ISR102'
										,	@동부생명

										,	@NO_REGIST
										,	GETDATE()   
										,	@NO_REGIST
										,	GETDATE()  
										)
		;

	--ISR103
	IF EXISTS	(
				SELECT	CD_DEPT
				FROM	통계_점포별신계약목표
				WHERE	ACCYYMM = @업적년월
				AND		CD_DEPT = @점포코드
				AND		ISRCORPCD = 'ISR103'
				)
		UPDATE	통계_점포별신계약목표
		SET		MONTHP	= @동양생명

		,		NO_MODIFY = @NO_REGIST
		,		DT_MODIFY = GETDATE()
		WHERE	ACCYYMM = @업적년월
		AND		CD_DEPT = @점포코드
		AND		ISRCORPCD = 'ISR103'
	ELSE
		--신규 추가
		INSERT INTO 통계_점포별신계약목표	(	ACCYYMM
										,	CD_DEPT
										,	ISRCORPCD
										,	MONTHP

										,	NO_REGIST
										,	DT_REGIST
										,	NO_MODIFY
										,	DT_MODIFY  
										)
								VALUES	(	@업적년월
										,	@점포코드
										,	'ISR103'
										,	@동양생명

										,	@NO_REGIST
										,	GETDATE()   
										,	@NO_REGIST
										,	GETDATE()  
										)
		;

	--ISR104
	IF EXISTS	(
				SELECT	CD_DEPT
				FROM	통계_점포별신계약목표
				WHERE	ACCYYMM = @업적년월
				AND		CD_DEPT = @점포코드
				AND		ISRCORPCD = 'ISR104'
				)
		UPDATE	통계_점포별신계약목표
		SET		MONTHP	= @흥국생명

		,		NO_MODIFY = @NO_REGIST
		,		DT_MODIFY = GETDATE()
		WHERE	ACCYYMM = @업적년월
		AND		CD_DEPT = @점포코드
		AND		ISRCORPCD = 'ISR104'
	ELSE
		--신규 추가
		INSERT INTO 통계_점포별신계약목표	(	ACCYYMM
										,	CD_DEPT
										,	ISRCORPCD
										,	MONTHP

										,	NO_REGIST
										,	DT_REGIST
										,	NO_MODIFY
										,	DT_MODIFY  
										)
								VALUES	(	@업적년월
										,	@점포코드
										,	'ISR104'
										,	@흥국생명

										,	@NO_REGIST
										,	GETDATE()   
										,	@NO_REGIST
										,	GETDATE()  
										)
		;

	--ISR105
	IF EXISTS	(
				SELECT	CD_DEPT
				FROM	통계_점포별신계약목표
				WHERE	ACCYYMM = @업적년월
				AND		CD_DEPT = @점포코드
				AND		ISRCORPCD = 'ISR105'
				)
		UPDATE	통계_점포별신계약목표
		SET		MONTHP	= @KDB생명

		,		NO_MODIFY = @NO_REGIST
		,		DT_MODIFY = GETDATE()
		WHERE	ACCYYMM = @업적년월
		AND		CD_DEPT = @점포코드
		AND		ISRCORPCD = 'ISR105'
	ELSE
		--신규 추가
		INSERT INTO 통계_점포별신계약목표	(	ACCYYMM
										,	CD_DEPT
										,	ISRCORPCD
										,	MONTHP

										,	NO_REGIST
										,	DT_REGIST
										,	NO_MODIFY
										,	DT_MODIFY  
										)
								VALUES	(	@업적년월
										,	@점포코드
										,	'ISR105'
										,	@KDB생명

										,	@NO_REGIST
										,	GETDATE()   
										,	@NO_REGIST
										,	GETDATE()  
										)
		;

	--ISR106
	IF EXISTS	(
				SELECT	CD_DEPT
				FROM	통계_점포별신계약목표
				WHERE	ACCYYMM = @업적년월
				AND		CD_DEPT = @점포코드
				AND		ISRCORPCD = 'ISR106'
				)
		UPDATE	통계_점포별신계약목표
		SET		MONTHP	= @미래에셋

		,		NO_MODIFY = @NO_REGIST
		,		DT_MODIFY = GETDATE()
		WHERE	ACCYYMM = @업적년월
		AND		CD_DEPT = @점포코드
		AND		ISRCORPCD = 'ISR106'
	ELSE
		--신규 추가
		INSERT INTO 통계_점포별신계약목표	(	ACCYYMM
										,	CD_DEPT
										,	ISRCORPCD
										,	MONTHP

										,	NO_REGIST
										,	DT_REGIST
										,	NO_MODIFY
										,	DT_MODIFY  
										)
								VALUES	(	@업적년월
										,	@점포코드
										,	'ISR106'
										,	@미래에셋

										,	@NO_REGIST
										,	GETDATE()   
										,	@NO_REGIST
										,	GETDATE()  
										)
		;

	--ISR107
	IF EXISTS	(
				SELECT	CD_DEPT
				FROM	통계_점포별신계약목표
				WHERE	ACCYYMM = @업적년월
				AND		CD_DEPT = @점포코드
				AND		ISRCORPCD = 'ISR107'
				)
		UPDATE	통계_점포별신계약목표
		SET		MONTHP	= @한화생명

		,		NO_MODIFY = @NO_REGIST
		,		DT_MODIFY = GETDATE()
		WHERE	ACCYYMM = @업적년월
		AND		CD_DEPT = @점포코드
		AND		ISRCORPCD = 'ISR107'
	ELSE
		--신규 추가
		INSERT INTO 통계_점포별신계약목표	(	ACCYYMM
										,	CD_DEPT
										,	ISRCORPCD
										,	MONTHP

										,	NO_REGIST
										,	DT_REGIST
										,	NO_MODIFY
										,	DT_MODIFY  
										)
								VALUES	(	@업적년월
										,	@점포코드
										,	'ISR107'
										,	@한화생명

										,	@NO_REGIST
										,	GETDATE()   
										,	@NO_REGIST
										,	GETDATE()  
										)
		;

	--ISR108
	IF EXISTS	(
				SELECT	CD_DEPT
				FROM	통계_점포별신계약목표
				WHERE	ACCYYMM = @업적년월
				AND		CD_DEPT = @점포코드
				AND		ISRCORPCD = 'ISR108'
				)
		UPDATE	통계_점포별신계약목표
		SET		MONTHP	= @삼성생명

		,		NO_MODIFY = @NO_REGIST
		,		DT_MODIFY = GETDATE()
		WHERE	ACCYYMM = @업적년월
		AND		CD_DEPT = @점포코드
		AND		ISRCORPCD = 'ISR108'
	ELSE
		--신규 추가
		INSERT INTO 통계_점포별신계약목표	(	ACCYYMM
										,	CD_DEPT
										,	ISRCORPCD
										,	MONTHP

										,	NO_REGIST
										,	DT_REGIST
										,	NO_MODIFY
										,	DT_MODIFY  
										)
								VALUES	(	@업적년월
										,	@점포코드
										,	'ISR108'
										,	@삼성생명

										,	@NO_REGIST
										,	GETDATE()   
										,	@NO_REGIST
										,	GETDATE()  
										)
		;

	--ISR109
	IF EXISTS	(
				SELECT	CD_DEPT
				FROM	통계_점포별신계약목표
				WHERE	ACCYYMM = @업적년월
				AND		CD_DEPT = @점포코드
				AND		ISRCORPCD = 'ISR109'
				)
		UPDATE	통계_점포별신계약목표
		SET		MONTHP	= @AIA생명

		,		NO_MODIFY = @NO_REGIST
		,		DT_MODIFY = GETDATE()
		WHERE	ACCYYMM = @업적년월
		AND		CD_DEPT = @점포코드
		AND		ISRCORPCD = 'ISR109'
	ELSE
		--신규 추가
		INSERT INTO 통계_점포별신계약목표	(	ACCYYMM
										,	CD_DEPT
										,	ISRCORPCD
										,	MONTHP

										,	NO_REGIST
										,	DT_REGIST
										,	NO_MODIFY
										,	DT_MODIFY  
										)
								VALUES	(	@업적년월
										,	@점포코드
										,	'ISR109'
										,	@AIA생명

										,	@NO_REGIST
										,	GETDATE()   
										,	@NO_REGIST
										,	GETDATE()  
										)
		;

	--ISR110
	IF EXISTS	(
				SELECT	CD_DEPT
				FROM	통계_점포별신계약목표
				WHERE	ACCYYMM = @업적년월
				AND		CD_DEPT = @점포코드
				AND		ISRCORPCD = 'ISR110'
				)
		UPDATE	통계_점포별신계약목표
		SET		MONTHP	= @알리안츠생명

		,		NO_MODIFY = @NO_REGIST
		,		DT_MODIFY = GETDATE()
		WHERE	ACCYYMM = @업적년월
		AND		CD_DEPT = @점포코드
		AND		ISRCORPCD = 'ISR110'
	ELSE
		--신규 추가
		INSERT INTO 통계_점포별신계약목표	(	ACCYYMM
										,	CD_DEPT
										,	ISRCORPCD
										,	MONTHP

										,	NO_REGIST
										,	DT_REGIST
										,	NO_MODIFY
										,	DT_MODIFY  
										)
								VALUES	(	@업적년월
										,	@점포코드
										,	'ISR110'
										,	@알리안츠생명

										,	@NO_REGIST
										,	GETDATE()   
										,	@NO_REGIST
										,	GETDATE()  
										)
		;

	--ISR111
	IF EXISTS	(
				SELECT	CD_DEPT
				FROM	통계_점포별신계약목표
				WHERE	ACCYYMM = @업적년월
				AND		CD_DEPT = @점포코드
				AND		ISRCORPCD = 'ISR111'
				)
		UPDATE	통계_점포별신계약목표
		SET		MONTHP	= @신한생명

		,		NO_MODIFY = @NO_REGIST
		,		DT_MODIFY = GETDATE()
		WHERE	ACCYYMM = @업적년월
		AND		CD_DEPT = @점포코드
		AND		ISRCORPCD = 'ISR111'
	ELSE
		--신규 추가
		INSERT INTO 통계_점포별신계약목표	(	ACCYYMM
										,	CD_DEPT
										,	ISRCORPCD
										,	MONTHP

										,	NO_REGIST
										,	DT_REGIST
										,	NO_MODIFY
										,	DT_MODIFY  
										)
								VALUES	(	@업적년월
										,	@점포코드
										,	'ISR111'
										,	@신한생명

										,	@NO_REGIST
										,	GETDATE()   
										,	@NO_REGIST
										,	GETDATE()  
										)
		;

	--ISR112
	IF EXISTS	(
				SELECT	CD_DEPT
				FROM	통계_점포별신계약목표
				WHERE	ACCYYMM = @업적년월
				AND		CD_DEPT = @점포코드
				AND		ISRCORPCD = 'ISR112'
				)
		UPDATE	통계_점포별신계약목표
		SET		MONTHP	= @메트라이프생명

		,		NO_MODIFY = @NO_REGIST
		,		DT_MODIFY = GETDATE()
		WHERE	ACCYYMM = @업적년월
		AND		CD_DEPT = @점포코드
		AND		ISRCORPCD = 'ISR112'
	ELSE
		--신규 추가
		INSERT INTO 통계_점포별신계약목표	(	ACCYYMM
										,	CD_DEPT
										,	ISRCORPCD
										,	MONTHP

										,	NO_REGIST
										,	DT_REGIST
										,	NO_MODIFY
										,	DT_MODIFY  
										)
								VALUES	(	@업적년월
										,	@점포코드
										,	'ISR112'
										,	@메트라이프생명

										,	@NO_REGIST
										,	GETDATE()   
										,	@NO_REGIST
										,	GETDATE()  
										)
		;

	--ISR113
	IF EXISTS	(
				SELECT	CD_DEPT
				FROM	통계_점포별신계약목표
				WHERE	ACCYYMM = @업적년월
				AND		CD_DEPT = @점포코드
				AND		ISRCORPCD = 'ISR113'
				)
		UPDATE	통계_점포별신계약목표
		SET		MONTHP	= @DGB생명

		,		NO_MODIFY = @NO_REGIST
		,		DT_MODIFY = GETDATE()
		WHERE	ACCYYMM = @업적년월
		AND		CD_DEPT = @점포코드
		AND		ISRCORPCD = 'ISR113'
	ELSE
		--신규 추가
		INSERT INTO 통계_점포별신계약목표	(	ACCYYMM
										,	CD_DEPT
										,	ISRCORPCD
										,	MONTHP

										,	NO_REGIST
										,	DT_REGIST
										,	NO_MODIFY
										,	DT_MODIFY  
										)
								VALUES	(	@업적년월
										,	@점포코드
										,	'ISR113'
										,	@DGB생명

										,	@NO_REGIST
										,	GETDATE()   
										,	@NO_REGIST
										,	GETDATE()  
										)
		;

	--ISR114
	IF EXISTS	(
				SELECT	CD_DEPT
				FROM	통계_점포별신계약목표
				WHERE	ACCYYMM = @업적년월
				AND		CD_DEPT = @점포코드
				AND		ISRCORPCD = 'ISR114'
				)
		UPDATE	통계_점포별신계약목표
		SET		MONTHP	= @라이나생명

		,		NO_MODIFY = @NO_REGIST
		,		DT_MODIFY = GETDATE()
		WHERE	ACCYYMM = @업적년월
		AND		CD_DEPT = @점포코드
		AND		ISRCORPCD = 'ISR114'
	ELSE
		--신규 추가
		INSERT INTO 통계_점포별신계약목표	(	ACCYYMM
										,	CD_DEPT
										,	ISRCORPCD
										,	MONTHP

										,	NO_REGIST
										,	DT_REGIST
										,	NO_MODIFY
										,	DT_MODIFY  
										)
								VALUES	(	@업적년월
										,	@점포코드
										,	'ISR114'
										,	@라이나생명

										,	@NO_REGIST
										,	GETDATE()   
										,	@NO_REGIST
										,	GETDATE()  
										)
		;

	--ISR115
	IF EXISTS	(
				SELECT	CD_DEPT
				FROM	통계_점포별신계약목표
				WHERE	ACCYYMM = @업적년월
				AND		CD_DEPT = @점포코드
				AND		ISRCORPCD = 'ISR115'
				)
		UPDATE	통계_점포별신계약목표
		SET		MONTHP	= @PCA생명

		,		NO_MODIFY = @NO_REGIST
		,		DT_MODIFY = GETDATE()
		WHERE	ACCYYMM = @업적년월
		AND		CD_DEPT = @점포코드
		AND		ISRCORPCD = 'ISR115'
	ELSE
		--신규 추가
		INSERT INTO 통계_점포별신계약목표	(	ACCYYMM
										,	CD_DEPT
										,	ISRCORPCD
										,	MONTHP

										,	NO_REGIST
										,	DT_REGIST
										,	NO_MODIFY
										,	DT_MODIFY  
										)
								VALUES	(	@업적년월
										,	@점포코드
										,	'ISR115'
										,	@PCA생명

										,	@NO_REGIST
										,	GETDATE()   
										,	@NO_REGIST
										,	GETDATE()  
										)
		;

	--ISR116
	IF EXISTS	(
				SELECT	CD_DEPT
				FROM	통계_점포별신계약목표
				WHERE	ACCYYMM = @업적년월
				AND		CD_DEPT = @점포코드
				AND		ISRCORPCD = 'ISR116'
				)
		UPDATE	통계_점포별신계약목표
		SET		MONTHP	= @농협생명

		,		NO_MODIFY = @NO_REGIST
		,		DT_MODIFY = GETDATE()
		WHERE	ACCYYMM = @업적년월
		AND		CD_DEPT = @점포코드
		AND		ISRCORPCD = 'ISR116'
	ELSE
		--신규 추가
		INSERT INTO 통계_점포별신계약목표	(	ACCYYMM
										,	CD_DEPT
										,	ISRCORPCD
										,	MONTHP

										,	NO_REGIST
										,	DT_REGIST
										,	NO_MODIFY
										,	DT_MODIFY  
										)
								VALUES	(	@업적년월
										,	@점포코드
										,	'ISR116'
										,	@농협생명

										,	@NO_REGIST
										,	GETDATE()   
										,	@NO_REGIST
										,	GETDATE()  
										)
		;

	--ISR117
	IF EXISTS	(
				SELECT	CD_DEPT
				FROM	통계_점포별신계약목표
				WHERE	ACCYYMM = @업적년월
				AND		CD_DEPT = @점포코드
				AND		ISRCORPCD = 'ISR117'
				)
		UPDATE	통계_점포별신계약목표
		SET		MONTHP	= @현대라이프

		,		NO_MODIFY = @NO_REGIST
		,		DT_MODIFY = GETDATE()
		WHERE	ACCYYMM = @업적년월
		AND		CD_DEPT = @점포코드
		AND		ISRCORPCD = 'ISR117'
	ELSE
		--신규 추가
		INSERT INTO 통계_점포별신계약목표	(	ACCYYMM
										,	CD_DEPT
										,	ISRCORPCD
										,	MONTHP

										,	NO_REGIST
										,	DT_REGIST
										,	NO_MODIFY
										,	DT_MODIFY  
										)
								VALUES	(	@업적년월
										,	@점포코드
										,	'ISR117'
										,	@현대라이프

										,	@NO_REGIST
										,	GETDATE()   
										,	@NO_REGIST
										,	GETDATE()  
										)
		;

	--ISR118
	IF EXISTS	(
				SELECT	CD_DEPT
				FROM	통계_점포별신계약목표
				WHERE	ACCYYMM = @업적년월
				AND		CD_DEPT = @점포코드
				AND		ISRCORPCD = 'ISR118'
				)
		UPDATE	통계_점포별신계약목표
		SET		MONTHP	= @ING생명

		,		NO_MODIFY = @NO_REGIST
		,		DT_MODIFY = GETDATE()
		WHERE	ACCYYMM = @업적년월
		AND		CD_DEPT = @점포코드
		AND		ISRCORPCD = 'ISR118'
	ELSE
		--신규 추가
		INSERT INTO 통계_점포별신계약목표	(	ACCYYMM
										,	CD_DEPT
										,	ISRCORPCD
										,	MONTHP

										,	NO_REGIST
										,	DT_REGIST
										,	NO_MODIFY
										,	DT_MODIFY  
										)
								VALUES	(	@업적년월
										,	@점포코드
										,	'ISR118'
										,	@ING생명

										,	@NO_REGIST
										,	GETDATE()   
										,	@NO_REGIST
										,	GETDATE()  
										)
		;

	--ISR119
	IF EXISTS	(
				SELECT	CD_DEPT
				FROM	통계_점포별신계약목표
				WHERE	ACCYYMM = @업적년월
				AND		CD_DEPT = @점포코드
				AND		ISRCORPCD = 'ISR119'
				)
		UPDATE	통계_점포별신계약목표
		SET		MONTHP	= @KB생명

		,		NO_MODIFY = @NO_REGIST
		,		DT_MODIFY = GETDATE()
		WHERE	ACCYYMM = @업적년월
		AND		CD_DEPT = @점포코드
		AND		ISRCORPCD = 'ISR119'
	ELSE
		--신규 추가
		INSERT INTO 통계_점포별신계약목표	(	ACCYYMM
										,	CD_DEPT
										,	ISRCORPCD
										,	MONTHP

										,	NO_REGIST
										,	DT_REGIST
										,	NO_MODIFY
										,	DT_MODIFY  
										)
								VALUES	(	@업적년월
										,	@점포코드
										,	'ISR119'
										,	@KB생명

										,	@NO_REGIST
										,	GETDATE()   
										,	@NO_REGIST
										,	GETDATE()  
										)
		;

	--ISR201
	IF EXISTS	(
				SELECT	CD_DEPT
				FROM	통계_점포별신계약목표
				WHERE	ACCYYMM = @업적년월
				AND		CD_DEPT = @점포코드
				AND		ISRCORPCD = 'ISR201'
				)
		UPDATE	통계_점포별신계약목표
		SET		MONTHP	= @KB손보

		,		NO_MODIFY = @NO_REGIST
		,		DT_MODIFY = GETDATE()
		WHERE	ACCYYMM = @업적년월
		AND		CD_DEPT = @점포코드
		AND		ISRCORPCD = 'ISR201'
	ELSE
		--신규 추가
		INSERT INTO 통계_점포별신계약목표	(	ACCYYMM
										,	CD_DEPT
										,	ISRCORPCD
										,	MONTHP

										,	NO_REGIST
										,	DT_REGIST
										,	NO_MODIFY
										,	DT_MODIFY  
										)
								VALUES	(	@업적년월
										,	@점포코드
										,	'ISR201'
										,	@KB손보

										,	@NO_REGIST
										,	GETDATE()   
										,	@NO_REGIST
										,	GETDATE()  
										)
		;

	--ISR202
	IF EXISTS	(
				SELECT	CD_DEPT
				FROM	통계_점포별신계약목표
				WHERE	ACCYYMM = @업적년월
				AND		CD_DEPT = @점포코드
				AND		ISRCORPCD = 'ISR202'
				)
		UPDATE	통계_점포별신계약목표
		SET		MONTHP	= @동부화재

		,		NO_MODIFY = @NO_REGIST
		,		DT_MODIFY = GETDATE()
		WHERE	ACCYYMM = @업적년월
		AND		CD_DEPT = @점포코드
		AND		ISRCORPCD = 'ISR202'
	ELSE
		--신규 추가
		INSERT INTO 통계_점포별신계약목표	(	ACCYYMM
										,	CD_DEPT
										,	ISRCORPCD
										,	MONTHP

										,	NO_REGIST
										,	DT_REGIST
										,	NO_MODIFY
										,	DT_MODIFY  
										)
								VALUES	(	@업적년월
										,	@점포코드
										,	'ISR202'
										,	@동부화재

										,	@NO_REGIST
										,	GETDATE()   
										,	@NO_REGIST
										,	GETDATE()  
										)
		;

	--ISR203
	IF EXISTS	(
				SELECT	CD_DEPT
				FROM	통계_점포별신계약목표
				WHERE	ACCYYMM = @업적년월
				AND		CD_DEPT = @점포코드
				AND		ISRCORPCD = 'ISR203'
				)
		UPDATE	통계_점포별신계약목표
		SET		MONTHP	= @MG손보

		,		NO_MODIFY = @NO_REGIST
		,		DT_MODIFY = GETDATE()
		WHERE	ACCYYMM = @업적년월
		AND		CD_DEPT = @점포코드
		AND		ISRCORPCD = 'ISR203'
	ELSE
		--신규 추가
		INSERT INTO 통계_점포별신계약목표	(	ACCYYMM
										,	CD_DEPT
										,	ISRCORPCD
										,	MONTHP

										,	NO_REGIST
										,	DT_REGIST
										,	NO_MODIFY
										,	DT_MODIFY  
										)
								VALUES	(	@업적년월
										,	@점포코드
										,	'ISR203'
										,	@MG손보

										,	@NO_REGIST
										,	GETDATE()   
										,	@NO_REGIST
										,	GETDATE()  
										)
		;

	--ISR204
	IF EXISTS	(
				SELECT	CD_DEPT
				FROM	통계_점포별신계약목표
				WHERE	ACCYYMM = @업적년월
				AND		CD_DEPT = @점포코드
				AND		ISRCORPCD = 'ISR204'
				)
		UPDATE	통계_점포별신계약목표
		SET		MONTHP	= @AIG손보

		,		NO_MODIFY = @NO_REGIST
		,		DT_MODIFY = GETDATE()
		WHERE	ACCYYMM = @업적년월
		AND		CD_DEPT = @점포코드
		AND		ISRCORPCD = 'ISR204'
	ELSE
		--신규 추가
		INSERT INTO 통계_점포별신계약목표	(	ACCYYMM
										,	CD_DEPT
										,	ISRCORPCD
										,	MONTHP

										,	NO_REGIST
										,	DT_REGIST
										,	NO_MODIFY
										,	DT_MODIFY  
										)
								VALUES	(	@업적년월
										,	@점포코드
										,	'ISR204'
										,	@AIG손보

										,	@NO_REGIST
										,	GETDATE()   
										,	@NO_REGIST
										,	GETDATE()  
										)
		;

	--ISR205
	IF EXISTS	(
				SELECT	CD_DEPT
				FROM	통계_점포별신계약목표
				WHERE	ACCYYMM = @업적년월
				AND		CD_DEPT = @점포코드
				AND		ISRCORPCD = 'ISR205'
				)
		UPDATE	통계_점포별신계약목표
		SET		MONTHP	= @메리츠화재

		,		NO_MODIFY = @NO_REGIST
		,		DT_MODIFY = GETDATE()
		WHERE	ACCYYMM = @업적년월
		AND		CD_DEPT = @점포코드
		AND		ISRCORPCD = 'ISR205'
	ELSE
		--신규 추가
		INSERT INTO 통계_점포별신계약목표	(	ACCYYMM
										,	CD_DEPT
										,	ISRCORPCD
										,	MONTHP

										,	NO_REGIST
										,	DT_REGIST
										,	NO_MODIFY
										,	DT_MODIFY  
										)
								VALUES	(	@업적년월
										,	@점포코드
										,	'ISR205'
										,	@메리츠화재

										,	@NO_REGIST
										,	GETDATE()   
										,	@NO_REGIST
										,	GETDATE()  
										)
		;

	--ISR206
	IF EXISTS	(
				SELECT	CD_DEPT
				FROM	통계_점포별신계약목표
				WHERE	ACCYYMM = @업적년월
				AND		CD_DEPT = @점포코드
				AND		ISRCORPCD = 'ISR206'
				)
		UPDATE	통계_점포별신계약목표
		SET		MONTHP	= @한화손보

		,		NO_MODIFY = @NO_REGIST
		,		DT_MODIFY = GETDATE()
		WHERE	ACCYYMM = @업적년월
		AND		CD_DEPT = @점포코드
		AND		ISRCORPCD = 'ISR206'
	ELSE
		--신규 추가
		INSERT INTO 통계_점포별신계약목표	(	ACCYYMM
										,	CD_DEPT
										,	ISRCORPCD
										,	MONTHP

										,	NO_REGIST
										,	DT_REGIST
										,	NO_MODIFY
										,	DT_MODIFY  
										)
								VALUES	(	@업적년월
										,	@점포코드
										,	'ISR206'
										,	@한화손보

										,	@NO_REGIST
										,	GETDATE()   
										,	@NO_REGIST
										,	GETDATE()  
										)
		;

	--ISR207
	IF EXISTS	(
				SELECT	CD_DEPT
				FROM	통계_점포별신계약목표
				WHERE	ACCYYMM = @업적년월
				AND		CD_DEPT = @점포코드
				AND		ISRCORPCD = 'ISR207'
				)
		UPDATE	통계_점포별신계약목표
		SET		MONTHP	= @현대해상

		,		NO_MODIFY = @NO_REGIST
		,		DT_MODIFY = GETDATE()
		WHERE	ACCYYMM = @업적년월
		AND		CD_DEPT = @점포코드
		AND		ISRCORPCD = 'ISR207'
	ELSE
		--신규 추가
		INSERT INTO 통계_점포별신계약목표	(	ACCYYMM
										,	CD_DEPT
										,	ISRCORPCD
										,	MONTHP

										,	NO_REGIST
										,	DT_REGIST
										,	NO_MODIFY
										,	DT_MODIFY  
										)
								VALUES	(	@업적년월
										,	@점포코드
										,	'ISR207'
										,	@현대해상

										,	@NO_REGIST
										,	GETDATE()   
										,	@NO_REGIST
										,	GETDATE()  
										)
		;

	--ISR208
	IF EXISTS	(
				SELECT	CD_DEPT
				FROM	통계_점포별신계약목표
				WHERE	ACCYYMM = @업적년월
				AND		CD_DEPT = @점포코드
				AND		ISRCORPCD = 'ISR208'
				)
		UPDATE	통계_점포별신계약목표
		SET		MONTHP	= @흥국화재

		,		NO_MODIFY = @NO_REGIST
		,		DT_MODIFY = GETDATE()
		WHERE	ACCYYMM = @업적년월
		AND		CD_DEPT = @점포코드
		AND		ISRCORPCD = 'ISR208'
	ELSE
		--신규 추가
		INSERT INTO 통계_점포별신계약목표	(	ACCYYMM
										,	CD_DEPT
										,	ISRCORPCD
										,	MONTHP

										,	NO_REGIST
										,	DT_REGIST
										,	NO_MODIFY
										,	DT_MODIFY  
										)
								VALUES	(	@업적년월
										,	@점포코드
										,	'ISR208'
										,	@흥국화재

										,	@NO_REGIST
										,	GETDATE()   
										,	@NO_REGIST
										,	GETDATE()  
										)
		;

	--ISR209
	IF EXISTS	(
				SELECT	CD_DEPT
				FROM	통계_점포별신계약목표
				WHERE	ACCYYMM = @업적년월
				AND		CD_DEPT = @점포코드
				AND		ISRCORPCD = 'ISR209'
				)
		UPDATE	통계_점포별신계약목표
		SET		MONTHP	= @롯데손보

		,		NO_MODIFY = @NO_REGIST
		,		DT_MODIFY = GETDATE()
		WHERE	ACCYYMM = @업적년월
		AND		CD_DEPT = @점포코드
		AND		ISRCORPCD = 'ISR209'
	ELSE
		--신규 추가
		INSERT INTO 통계_점포별신계약목표	(	ACCYYMM
										,	CD_DEPT
										,	ISRCORPCD
										,	MONTHP

										,	NO_REGIST
										,	DT_REGIST
										,	NO_MODIFY
										,	DT_MODIFY  
										)
								VALUES	(	@업적년월
										,	@점포코드
										,	'ISR209'
										,	@롯데손보

										,	@NO_REGIST
										,	GETDATE()   
										,	@NO_REGIST
										,	GETDATE()  
										)
		;

	--ISR210
	IF EXISTS	(
				SELECT	CD_DEPT
				FROM	통계_점포별신계약목표
				WHERE	ACCYYMM = @업적년월
				AND		CD_DEPT = @점포코드
				AND		ISRCORPCD = 'ISR210'
				)
		UPDATE	통계_점포별신계약목표
		SET		MONTHP	= @삼성화재

		,		NO_MODIFY = @NO_REGIST
		,		DT_MODIFY = GETDATE()
		WHERE	ACCYYMM = @업적년월
		AND		CD_DEPT = @점포코드
		AND		ISRCORPCD = 'ISR210'
	ELSE
		--신규 추가
		INSERT INTO 통계_점포별신계약목표	(	ACCYYMM
										,	CD_DEPT
										,	ISRCORPCD
										,	MONTHP

										,	NO_REGIST
										,	DT_REGIST
										,	NO_MODIFY
										,	DT_MODIFY  
										)
								VALUES	(	@업적년월
										,	@점포코드
										,	'ISR210'
										,	@삼성화재

										,	@NO_REGIST
										,	GETDATE()   
										,	@NO_REGIST
										,	GETDATE()  
										)
		;

	--ISR212
	IF EXISTS	(
				SELECT	CD_DEPT
				FROM	통계_점포별신계약목표
				WHERE	ACCYYMM = @업적년월
				AND		CD_DEPT = @점포코드
				AND		ISRCORPCD = 'ISR212'
				)
		UPDATE	통계_점포별신계약목표
		SET		MONTHP	= @농협손보

		,		NO_MODIFY = @NO_REGIST
		,		DT_MODIFY = GETDATE()
		WHERE	ACCYYMM = @업적년월
		AND		CD_DEPT = @점포코드
		AND		ISRCORPCD = 'ISR212'
	ELSE
		--신규 추가
		INSERT INTO 통계_점포별신계약목표	(	ACCYYMM
										,	CD_DEPT
										,	ISRCORPCD
										,	MONTHP

										,	NO_REGIST
										,	DT_REGIST
										,	NO_MODIFY
										,	DT_MODIFY  
										)
								VALUES	(	@업적년월
										,	@점포코드
										,	'ISR212'
										,	@농협손보

										,	@NO_REGIST
										,	GETDATE()   
										,	@NO_REGIST
										,	GETDATE()  
										)
		;
	 
END

