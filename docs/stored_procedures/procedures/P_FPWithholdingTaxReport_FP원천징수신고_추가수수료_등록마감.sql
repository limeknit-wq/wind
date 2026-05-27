 

CREATE PROC [dbo].[P_FPWithholdingTaxReport_FP원천징수신고_추가수수료_등록마감]
/*========================================================*/
-- 작성일	:	2014.02.04
-- 작성자	:	OH.J.S
-- 설명		:	원천징수용 추가수수료 등록 마감.
-- 변경이력	:	
/*========================================================*/
 @ACCYYMM			AS	NVARCHAR(10)
,@CD_BRANCH			AS	NVARCHAR(10)

,@NO_REGIST			AS	NVARCHAR(10)			
AS

DECLARE @MESSAGE	AS  NVARCHAR(200);

BEGIN

SET NOCOUNT ON;


	--마감 여부 체크
	IF EXISTS	(
				SELECT	1
				FROM	FI_WITHHOLDING_CLOSE
				WHERE	ACCYYMM = @ACCYYMM
				AND		CD_BRANCH = @CD_BRANCH
				AND		YN_CLOSE = 'T'
				)
		BEGIN
			SET @MESSAGE = '이미 마감되어 처리할 수 없습니다.';
			RAISERROR(@MESSAGE, 16, -1);
			RETURN;
		END

	--마감처리
	IF EXISTS	(	
				SELECT	1
				FROM	FI_WITHHOLDING_CLOSE
				WHERE	ACCYYMM		= @ACCYYMM		
				AND		CD_BRANCH	= @CD_BRANCH
				)
		BEGIN
			UPDATE	FI_WITHHOLDING_CLOSE
			SET		YN_CLOSE	= 'T'

			,		NO_MODIFY	= @NO_REGIST
			,		DT_MODIFY	= GETDATE()
			WHERE	ACCYYMM		= @ACCYYMM		
			AND		CD_BRANCH	= @CD_BRANCH
			;
		END
	ELSE
	BEGIN
		INSERT INTO FI_WITHHOLDING_CLOSE
				(	ACCYYMM
				,	CD_BRANCH
				,	YN_CLOSE

				,	NO_REGIST
				,	DT_REGIST
				,	NO_MODIFY
				,	DT_MODIFY
				)
		VALUES	(	@ACCYYMM
				,	@CD_BRANCH
				,	'T'

				,	@NO_REGIST
				,	GETDATE()
				,	@NO_REGIST
				,	GETDATE()
				)
		;
	END

	--원천징수 자료 삭제 후 등록
	DELETE	WH
	FROM	IS_WITHHOLDINGFILE					WH
			INNER JOIN FAV5_PREMIUM_SECOND_PAY	SP
				ON	WH.ACCYYMM = SP.ACCYYMM AND WH.CD_BRANCH = SP.CD_BRANCH AND WH.NO_EMP = SP.NO_EMP

	WHERE	WH.ACCYYMM = @ACCYYMM
	AND		WH.CD_BRANCH = @CD_BRANCH
	;

	INSERT INTO IS_WITHHOLDINGFILE
	(	ACCYYMM
	,	CD_COMPANY
	,	NM_REGISTER
	,	CD_BRANCH
	,	NM_BRANCH
	,	NO_EMP
	,	NM_EMP
	,	NO_RES
	,	[ADDRESS]

	,	TOTALAMT
	,	FIX_AMOUNT

	,	ETC_MEMO

	,	NO_REGIST
	,	DT_REGIST
	,	NO_MODIFY
	,	DT_MODIFY
	)
	SELECT	SP.ACCYYMM
	,		AC.점포코드
	,		AC.점포명
	,		SP.CD_BRANCH
	,		AC.점포명
	,		SP.NO_EMP
	,		SP.NM_KORNAME
	,		SP.NO_RES
	,		HU.현주소1 + ' ' + HU.현주소2

	,		SP.TOT_AMOUNT
	,		SP.TOT_AMOUNT

	,		SP.BIGODESC

	,		@NO_REGIST
	,		GETDATE()
	,		@NO_REGIST
	,		GETDATE()

	FROM	FAV5_PREMIUM_SECOND_PAY			SP
			LEFT OUTER JOIN 점포마스터	AC	ON	SP.CD_BRANCH = AC.점포코드
			LEFT OUTER JOIN OG_DEPT			BR	ON	SP.CD_BRANCH = BR.CD_DEPT
			LEFT OUTER JOIN 사원마스터		HU	ON	SP.NO_EMP = HU.사원코드

	WHERE	SP.ACCYYMM = @ACCYYMM
	AND		SP.CD_BRANCH = @CD_BRANCH
	;

END
  

