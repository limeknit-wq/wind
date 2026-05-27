


CREATE PROC [dbo].[P_FPInComeCalcDataPgm_지급타입연결_KGA]
/*========================================================*/
-- 작성일	:	2016.09.30
-- 작성자	:	BSPARK
-- 설명		:	FP 정산자료 불러오기 - 정산대상 자료 지급타입 연결
-- 변경이력	:	
-- EXEC USP_FAPremiumLongShortInsDataV5_Batch02 '201502', '','','','ISR202'	,'ADMIN'
-- EXEC P_FPInComeCalcDataPgm_지급타입연결 '201605','0000000230','ISR101','120006'
/*========================================================*/
 @업적년월			AS	NVARCHAR(6)
,@점포코드			AS	NVARCHAR(10)
,@보험사코드		AS	NVARCHAR(10)

,@NO_REGIST			AS	NVARCHAR(10)
AS

DECLARE @MESSAGE		AS  NVARCHAR(200)
,		@FA_DEPTCD		AS	NVARCHAR(10)
;

BEGIN
--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON;

	----마감 여부 체크
	--IF EXISTS	(
	--			SELECT	1
	--			FROM	FAV5_ACCOUNT_CLOSE
	--			WHERE	ACCYYMM = @ACCYYMM
	--			AND		CD_BRANCH = @CD_BRANCH
	--			AND		YN_CLOSE = 'T'
	--			AND		YN_ROWDATA = 'F'
	--			)
	--	BEGIN
	--		SET @MESSAGE = '이미 마감되었거나 자료생성 기능이 활성화되지 않아 자료를 생성할 수 없습니다.';
	--		RAISERROR(@MESSAGE, 16, -1);
	--		RETURN;
	--	END
			
	--지사별 지급타입 검색
	/*-------------------------------------------------------------------------*/
	--소속지점규정
	IF EXISTS	(
				SELECT	1
				FROM	FAV5_DEFAULT_PAYTYPE
				WHERE	CD_DEPT = @점포코드
				)
		SET @FA_DEPTCD = @점포코드;
	ELSE

	--ELSE
	--	--지속지사규정
	--	IF EXISTS	(
	--				SELECT	1
	--				FROM	FAV5_CONFIG_PER_ISRBOJONG
	--				WHERE	CD_DEPT = @CD_DIVISION
	--				)
	--		SET @FA_DEPTCD = @CD_DIVISION;
	--	ELSE
	--		IF EXISTS	(
	--					SELECT	1
	--					FROM	FAV5_CONFIG_PER_ISRBOJONG
	--					WHERE	CD_DEPT = @CD_REGION
	--					)
	--			SET @FA_DEPTCD = @CD_REGION;
	--		ELSE
	--			SET @FA_DEPTCD = 'A000001';

	--본사 단일 규정
	SET @FA_DEPTCD = '0000000001';			--A000001
	
	/*-------------------------------------------------------------------------*/
	--규정 적용 년월 검색
	--SELECT	@DT_REORG = APPLY_REORG
	--FROM	FAV5_REPAY_DELAY_RATE
	--WHERE	CD_DEPT = @FA_DEPTCD
	--;
	
	--IF ISNULL(@DT_REORG, '') = ''
	--BEGIN
	--	SELECT	@DT_REORG = MAX(DT_REORG)
	--	FROM	FAV5_CONFIG_PER_ISRBOJONG
	--	;
	--END
	
/****************************************************************************************************************************/
--미 지정된 지급타입 자동 생성

	--FP정산용 지급타입 연결
	--보유계약을 삭제하는 경우가 발생해 타입을 테이블을 따로 관리한다.
	UPDATE	FAV5_CONTRACT_PAYTYPE
	--2016.07.21
	SET		CD_PAYTYPE	=	CASE WHEN ISNULL(DP.CONTACTNO, '') = ''
							THEN
									CASE WHEN ISNULL(HU.분급대상여부, 'F') = 'T'
									THEN CASE WHEN ISNULL(IB.CD_DIVTYPE, '') IN ('','없음') THEN PT.CD_PAYTYPE ELSE IB.CD_DIVTYPE END	--분급
									ELSE CASE WHEN ISNULL(IB.CD_PAYTYPE, '') IN ('','없음') THEN PT.CD_PAYTYPE ELSE IB.CD_PAYTYPE END	--
									END
							ELSE 
									CASE WHEN ISNULL(IB.CD_DIVTYPE, '') IN ('','없음') THEN PT.CD_PAYTYPE ELSE IB.CD_DIVTYPE END
							END
															
	,		NO_MODIFY	= @NO_REGIST
	,		DT_MODIFY	= GETDATE()
	FROM	FAV5_CONTRACT_PAYTYPE						PT	
			INNER JOIN 계약마스터						OC	WITH(NOLOCK)	ON	PT.ISRCORPCD = OC.보험사코드 AND PT.CONTACTNO = OC.증권번호
			
			LEFT OUTER JOIN 사원마스터					HU	WITH(NOLOCK)	ON	OC.모집사원코드 = HU.사원코드			

			INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드, @업적년월) BR	ON HU.점포코드 = BR.점포코드

			--2014.12.22
			LEFT OUTER JOIN FAV5_DEFAULT_PAYTYPE		IB	ON	OC.보험사코드 = IB.ISRCORPCD
															AND OC.보종코드 = IB.BOJONG_CODE
															AND IB.CD_DEPT = @FA_DEPTCD				--오메가지사 추가
			--2016.07.21
			--지사수수료 분급건인 경우
			LEFT OUTER JOIN BR_DIVIEDPAY_TARGET_ROWDATA	DP	ON	DP.S_PAYYYMM = @업적년월 AND PT.ISRCORPCD = DP.ISRCORPCD AND PT.CONTACTNO = DP.CONTACTNO

	WHERE	CASE @보험사코드
				WHEN 'ISR000' THEN LEFT(PT.ISRCORPCD, 3) 
				WHEN 'ISR100' THEN LEFT(PT.ISRCORPCD, 4) 
				WHEN 'ISR200' THEN LEFT(PT.ISRCORPCD, 4) 
				ELSE PT.ISRCORPCD
				END
			= 
				CASE @보험사코드
				WHEN 'ISR000' THEN 'ISR'
				WHEN 'ISR100' THEN 'ISR1'
				WHEN 'ISR200' THEN 'ISR2'
				ELSE @보험사코드
				END
	
	AND		ISNULL(PT.CD_PAYTYPE, '') = ''		--절대 주석처리하면 안됨(타입이 없는것만 처리할것)
	;

	--정산 지급 대상자료 지급타입 연결
	--UPDATE	FAV5_PREMIUM_PAYDATA_LONGSHORT
	UPDATE	PD
	SET		PD.CD_PAYTYPE	= PT.CD_PAYTYPE
	
	,		PD.NO_MODIFY	= @NO_REGIST
	,		PD.DT_MODIFY	= GETDATE()

	FROM	FAV5_PREMIUM_PAYDATA_LONGSHORT			PD	
			--FP정산용 지급타입에서 연결
			INNER JOIN FAV5_CONTRACT_PAYTYPE		PT	WITH(NOLOCK)	ON	PD.ISRCORPCD = PT.ISRCORPCD AND PD.CONTACTNO = PT.CONTACTNO

			INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드, @업적년월) BR	ON PD.CD_BRANCH = BR.점포코드

	WHERE	PD.ACCYYMM = @업적년월

	AND		CASE @보험사코드
				WHEN 'ISR000' THEN LEFT(PT.ISRCORPCD, 3) 
				WHEN 'ISR100' THEN LEFT(PT.ISRCORPCD, 4) 
				WHEN 'ISR200' THEN LEFT(PT.ISRCORPCD, 4) 
				ELSE PT.ISRCORPCD
				END
			= 
				CASE @보험사코드
				WHEN 'ISR000' THEN 'ISR'
				WHEN 'ISR100' THEN 'ISR1'
				WHEN 'ISR200' THEN 'ISR2'
				ELSE @보험사코드
				END

	AND		ISNULL(PD.CD_PAYTYPE, '') = ''
	;

	--정산 환수 대상자료 지급타입 연결
	--UPDATE	FAV5_PREMIUM_RETURNDATA_LONGSHORT
	UPDATE	PD
	SET		PD.CD_PAYTYPE	= ISNULL(PT.CD_PAYTYPE, '')
	
	,		PD.NO_MODIFY	= @NO_REGIST
	,		PD.DT_MODIFY	= GETDATE()

	FROM	FAV5_PREMIUM_RETURNDATA_LONGSHORT		PD	
			--FP정산용 지급타입에서 연결
			INNER JOIN FAV5_CONTRACT_PAYTYPE		PT	WITH(NOLOCK)	ON	PD.ISRCORPCD = PT.ISRCORPCD AND PD.CONTACTNO = PT.CONTACTNO

			INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드, @업적년월) BR	ON PD.CD_BRANCH = BR.점포코드

	WHERE	PD.ACCYYMM = @업적년월

	AND		CASE @보험사코드
				WHEN 'ISR000' THEN LEFT(PT.ISRCORPCD, 3) 
				WHEN 'ISR100' THEN LEFT(PT.ISRCORPCD, 4) 
				WHEN 'ISR200' THEN LEFT(PT.ISRCORPCD, 4) 
				ELSE PT.ISRCORPCD
				END
			= 
				CASE @보험사코드
				WHEN 'ISR000' THEN 'ISR'
				WHEN 'ISR100' THEN 'ISR1'
				WHEN 'ISR200' THEN 'ISR2'
				ELSE @보험사코드
				END

	AND		ISNULL(PD.CD_PAYTYPE, '') = ''
	;

END


