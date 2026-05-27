-- =============================================
-- Author:		S.H.J
-- Create date: 2016.04.27
-- Description:	지급기준환경설정_자료생성
-- drop PROCEDURE P_PayStandardSetPgm_지급기준환경설정_본사_자료생성

-- exec P_PayStandardSetPgm_지급기준환경설정_본사_자료생성 'A4',null,'0000001884',null,ull
-- =============================================
CREATE PROCEDURE [dbo].[P_PayStandardSetPgm_지급기준환경설정_본사_자료생성]
@MOD				AS	NVARCHAR(2)
,@ACCYYMM			AS	NVARCHAR(6)
,@DT_REORG			AS	NVARCHAR(6)
,@CD_DEPT			AS	NVARCHAR(10)

,@NO_REGIST			AS	NVARCHAR(10)

AS
BEGIN
	--기본정보 변수
DECLARE	@FA_DEPTCD			AS	NVARCHAR(10)	--OOGA 소속코드
,		@LAST_REORG			AS	NVARCHAR(6)
;


SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON

	--소속정보
	SET	@FA_DEPTCD = '0000000001';

--탭별 자료생성
	IF @MOD = 'A1'
	BEGIN
		--마감자료
		INSERT INTO FAV5_ACCOUNT_CLOSE
		(	ACCYYMM
		,	CD_BRANCH
		,	YN_DISPLAY
		,	YN_ROWDATA
		,	YN_CLOSE

		,	NO_REGIST
		,	DT_REGIST
		,	NO_MODIFY
		,	DT_MODIFY
		)
		SELECT	@ACCYYMM
		,		점포코드
		,		'F'
		,		'F'
		,		'F'
		
		,		@NO_REGIST
		,		GETDATE()
		,		@NO_REGIST
		,		GETDATE()
		FROM	점포마스터 (NOLOCK)
		WHERE	점포레벨 = '5'
		AND		점포코드 NOT IN (SELECT 점포코드 FROM F_ORG_TopDown_과거시점조직연동('0000000019',@ACCYYMM))		--사업단 과거조직코드 'A90'
		;
	END
	--IF @TABINDEX = 'B1'
	--BEGIN
	--	--모집커미션
	--	INSERT INTO FAV5_PAYRATE_TABLE_F01
	--	(		CD_DEPT
	--	,		CD_PAYTYPE
	--	,		NM_PAYTYPE
	--	,		KAPPLY_YYMM
		
	--	,		A_RATE
	--	,		RATE01
	--	,		RATE01_SUNGGA
	--	,		RATE01_PREPAY
		
	--	,		RATE02
	--	,		RATE03
	--	,		RATE04
	--	,		RATE05
	--	,		RATE06
	--	,		RATE07
	--	,		RATE08
	--	,		RATE09
	--	,		RATE10
	--	,		RATE11
	--	,		RATE12
	--	,		RATE13
	--	,		RATE14
	--	,		RATE15
	--	,		RATE16
	--	,		RATE17
	--	,		RATE18
	--	,		RATE19
	--	,		RATE20
	--	,		RATE21
	--	,		RATE22
	--	,		RATE23
	--	,		RATE24
	--	,		RATE25
	--	,		RATE26
	--	,		RATE27
	--	,		RATE28
	--	,		RATE29
	--	,		RATE30
	--	,		RATE31
	--	,		RATE32
	--	,		RATE33
	--	,		RATE34
	--	,		RATE35
	--	,		RATE36

	--	,		NO_REGIST
	--	,		DT_REGIST
	--	,		NO_MODIFY
	--	,		DT_MODIFY
	--	)
	--	SELECT	@FA_DEPTCD
	--	,		CD_PAYTYPE
	--	,		NM_PAYTYPE
	--	,		@DT_REORG
		
	--	,		A_RATE
	--	,		RATE01
	--	,		RATE01_SUNGGA
	--	,		RATE01_PREPAY
		
	--	,		RATE02
	--	,		RATE03
	--	,		RATE04
	--	,		RATE05
	--	,		RATE06
	--	,		RATE07
	--	,		RATE08
	--	,		RATE09
	--	,		RATE10
	--	,		RATE11
	--	,		RATE12
	--	,		RATE13
	--	,		RATE14
	--	,		RATE15
	--	,		RATE16
	--	,		RATE17
	--	,		RATE18
	--	,		RATE19
	--	,		RATE20
	--	,		RATE21
	--	,		RATE22
	--	,		RATE23
	--	,		RATE24
	--	,		RATE25
	--	,		RATE26
	--	,		RATE27
	--	,		RATE28
	--	,		RATE29
	--	,		RATE30
	--	,		RATE31
	--	,		RATE32
	--	,		RATE33
	--	,		RATE34
	--	,		RATE35
	--	,		RATE36
		
	--	,		@NO_REGIST
	--	,		GETDATE()
	--	,		@NO_REGIST
	--	,		GETDATE()
	--	FROM	FAV5_PAYRATE_TABLE_F01
	--	WHERE	CD_DEPT = @FA_DEPTCD
	--	;
	--END

	--IF @TABINDEX = '4'
	--BEGIN
	--	--부활/연체/화재/일시납
	--	INSERT INTO FAV5_REPAY_DELAY_RATE
	--	(		CD_DEPT
	--	,		GNR_RATE
	--	,		GNR_RETURN_RATE
	--	,		ONETIME_RATE

	--	,		NO_REGIST
	--	,		DT_REGIST
	--	,		NO_MODIFY
	--	,		DT_MODIFY
	--	)
	--	SELECT	@FA_DEPTCD
	--	,		GNR_RATE
	--	,		GNR_RETURN_RATE
	--	,		ONETIME_RATE
		
	--	,		@NO_REGIST
	--	,		GETDATE()
	--	,		@NO_REGIST
	--	,		GETDATE()
	--	FROM	FAV5_REPAY_DELAY_RATE
	--	WHERE	CD_DEPT = @FA_DEPTCD
	--	;
	--END

	--IF @MOD = 'B3'
	--BEGIN
	--	--계약무효환수율
	--	INSERT INTO FAV5_RETURNRATE_TABLE_F30
	--	(		CD_DEPT
	--	,		CD_PAYTYPE
		
	--	,		RATE01
	--	,		RATE02
	--	,		RATE03
	--	,		RATE04
	--	,		RATE05
	--	,		RATE06
	--	,		RATE07
	--	,		RATE08
	--	,		RATE09
	--	,		RATE10
	--	,		RATE11
	--	,		RATE12
	--	,		RATE13
	--	,		RATE14
	--	,		RATE15
	--	,		RATE16
	--	,		RATE17
	--	,		RATE18
	--	,		RATE19
	--	,		RATE20
	--	,		RATE21
	--	,		RATE22
	--	,		RATE23
	--	,		RATE24
	--	,		RATE25
	--	,		RATE26
	--	,		RATE27
	--	,		RATE28
	--	,		RATE29
	--	,		RATE30
	--	,		RATE31
	--	,		RATE32
	--	,		RATE33
	--	,		RATE34
	--	,		RATE35
	--	,		RATE36

	--	,		NO_REGIST
	--	,		DT_REGIST
	--	,		NO_MODIFY
	--	,		DT_MODIFY
	--	)
	--	SELECT	@FA_DEPTCD
	--	,		CD_PAYTYPE
		
	--	,		RATE01
	--	,		RATE02
	--	,		RATE03
	--	,		RATE04
	--	,		RATE05
	--	,		RATE06
	--	,		RATE07
	--	,		RATE08
	--	,		RATE09
	--	,		RATE10
	--	,		RATE11
	--	,		RATE12
	--	,		RATE13
	--	,		RATE14
	--	,		RATE15
	--	,		RATE16
	--	,		RATE17
	--	,		RATE18
	--	,		RATE19
	--	,		RATE20
	--	,		RATE21
	--	,		RATE22
	--	,		RATE23
	--	,		RATE24
	--	,		RATE25
	--	,		RATE26
	--	,		RATE27
	--	,		RATE28
	--	,		RATE29
	--	,		RATE30
	--	,		RATE31
	--	,		RATE32
	--	,		RATE33
	--	,		RATE34
	--	,		RATE35
	--	,		RATE36
		
	--	,		@NO_REGIST
	--	,		GETDATE()
	--	,		@NO_REGIST
	--	,		GETDATE()
	--	FROM	FAV5_RETURNRATE_TABLE_F30
	--	WHERE	CD_DEPT = @FA_DEPTCD
	--	;
	--END

	--ELSE IF @TABINDEX = '6'
	--BEGIN
	--	--이전 최근 등록된 개편년월
	--	SELECT	@LAST_REORG = ISNULL(MAX(DT_REORG), @ACCYYMM)
	--	FROM	FAV5_CONFIG_PER_ISRBOJONG
	--	WHERE	CD_DEPT = @FA_DEPTCD
	--	;
		
	--	--K율, 지급타입, 환산P구분, 연체율, 부활율
	--	INSERT INTO FAV5_CONFIG_PER_ISRBOJONG
	--	(		DT_REORG
	--	,		CD_DEPT
	--	,		ISRCORPCD
	--	,		BOJONG_CODE
	--	,		CD_PAYTYPE
	--	,		CVT_GUBUN
	--	,		K_RATE
	--	,		DELAY_RATE
	--	,		REPAY_RATE
	--	,		ISRCVT_RATE
	--	,		YN_OVERPREMIUM
	--	,		YN_PERFORMANCE
		
	--	,		NO_REGIST
	--	,		DT_REGIST
	--	,		NO_MODIFY
	--	,		DT_MODIFY
	--	)
	--	SELECT	@DT_REORG
	--	,		@FA_DEPTCD
	--	,		ISRCORPCD
	--	,		BOJONG_CODE
	--	,		CD_PAYTYPE
	--	,		CVT_GUBUN
	--	,		K_RATE
	--	,		DELAY_RATE
	--	,		REPAY_RATE
	--	,		ISRCVT_RATE
	--	,		YN_OVERPREMIUM
	--	,		YN_PERFORMANCE
		
	--	,		@NO_REGIST
	--	,		GETDATE()
	--	,		@NO_REGIST
	--	,		GETDATE()
	--	FROM	FAV5_CONFIG_PER_ISRBOJONG
	--	WHERE	DT_REORG = @LAST_REORG
	--	AND		CD_DEPT = @FA_DEPTCD
	--	;
	--END

	ELSE IF @MOD = 'A4'
	BEGIN
		--수수료종류
		INSERT INTO FAV5_ACCOUNT_ITEM_DEFINE
		(		CD_DEPT
		,		ACCITEMCODE
		,		APPLY_YN

		,		NO_REGIST
		,		DT_REGIST
		,		NO_MODIFY
		,		DT_MODIFY
		)
		SELECT	@CD_DEPT		--선택한 지사, 지점
		,		ACCITEMCODE
		,		APPLY_YN
		
		,		@NO_REGIST
		,		GETDATE()
		,		@NO_REGIST
		,		GETDATE()
		FROM	FAV5_ACCOUNT_ITEM_DEFINE
		WHERE	CD_DEPT = @FA_DEPTCD
		;
	END

	-- select * from FAV5_ACCOUNT_ITEM_DEFINE order by DT_REGIST desc

	ELSE IF @MOD = 'D3'
	BEGIN
		--이전 최근 등록된 공지년월
		SELECT	@LAST_REORG = ISNULL(MAX(DT_REORG), @DT_REORG)
		FROM	FAV5_ISRBOJONG_KRATE
		;
		
		--K율
		INSERT INTO FAV5_ISRBOJONG_KRATE
		(		DT_REORG
		,		ISRCORPCD
		,		BOJONG_CODE
		,		K_RATE
		,		ISRCVT_RATE
		,		CD_DEPT
		,		본부코드
		,		지사코드
		
		,		NO_REGIST
		,		DT_REGIST
		,		NO_MODIFY
		,		DT_MODIFY
		)
		SELECT	@DT_REORG
		,		ISRCORPCD
		,		BOJONG_CODE
		,		K_RATE
		,		ISRCVT_RATE
		,		CD_DEPT
		,		본부코드
		,		지사코드
		
		,		@NO_REGIST
		,		GETDATE()
		,		@NO_REGIST
		,		GETDATE()

		FROM	FAV5_ISRBOJONG_KRATE
		WHERE	DT_REORG = @LAST_REORG
		;
	END

	ELSE IF @MOD = 'A6'
	BEGIN
		--정산대상 점포
		INSERT INTO FAV5_ACCOUNT_BRANCH_CONFIG
		(	CD_DEPT
		,	YN_ACCOUNT
		,	YN_ACCOUNT_V4

		,	NO_REGIST
		,	DT_REGIST
		,	NO_MODIFY
		,	DT_MODIFY
		)
		SELECT	점포코드
		,		수수료대상유무		AS 본사버전정산대상
		,		지사버전정산대상
		
		,		@NO_REGIST
		,		GETDATE()
		,		@NO_REGIST
		,		GETDATE()
		
		FROM	점포마스터
		WHERE	수수료대상유무 = 'T' or 지사버전정산대상 = 'T'

		--WHERE	점포레벨 = '5'
		--AND 지역코드 NOT IN ('AA','EC')

		--AND		LEFT(과거조직코드, 3) NOT IN ('A00','A90') 
		--AND		LEFT(CD_DEPT, 3) NOT IN ('A90')
		;
	END

	ELSE IF @MOD = 'B5'
	BEGIN
		INSERT INTO FAV5_CAR_PAY_RATE_VER2
		SELECT	@CD_DEPT
		,		ISRCORPCD
		,		CD_MULGUN
		,		CD_MULGUN_DTL
		,		PAY_RATE1
		,		PAY_RATE2
		,		BIGO
		,		@NO_REGIST
		,		GETDATE()
		,		@NO_REGIST
		,		GETDATE()
		FROM	FAV5_CAR_PAY_RATE_VER2 A
		WHERE	CD_DEPT = '0000000001'
		  AND NOT EXISTS( SELECT 'X' FROM FAV5_CAR_PAY_RATE_VER2 WHERE ISRCORPCD= A.ISRCORPCD AND CD_DEPT = @CD_DEPT )
		 

	END
END	

