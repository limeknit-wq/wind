

CREATE PROC [dbo].[P_FAPremiumConfigurationV5_신규지사지점_수수료자동생성]
 /*========================================================*/
-- 작성일	:	2016.10.25
-- 작성자	:	BSPARK
-- 설명		:	신규지사, 지점 수수료 종류 자동 생성
-- 변경이력	:	
-- EXEC USP_FAPremiumConfigurationV5_Batch05 'ADMIN'
-- EXEC P_FAPremiumConfigurationV5_신규지사지점_수수료자동생성 '201610', '20161215', 'ADMIN';
/*========================================================*/
 @업적년월			AS	NVARCHAR(6)
,@DT_SCHEDULE		AS	NVARCHAR(8)
,@작업자			AS	NVARCHAR(10)
AS

BEGIN

	BEGIN
		--신규점포 수수료항목 생성
		INSERT INTO FAV5_ACCOUNT_ITEM_DEFINE
		SELECT	B.점포코드
		,		A.ACCITEMCODE
		,		A.APPLY_YN
		
		,		@작업자
		,		GETDATE()
		,		@작업자
		,		GETDATE()

		FROM	FAV5_ACCOUNT_ITEM_DEFINE	A,
				(
				SELECT	점포코드
				FROM	점포마스터
				WHERE	점포레벨 = '5'
				AND		점포코드 NOT IN	(
										SELECT	CD_DEPT
										FROM	FAV5_ACCOUNT_ITEM_DEFINE
										GROUP BY CD_DEPT
										)
				)	B

		WHERE	A.CD_DEPT = '0000000001'			--A000001
		;

		--기타설정(일반화재 지급환수. 일시납 지급환수, 적용대상계약시작일자)
		INSERT INTO FAV5_BRANCH_ETC_CONFIG
		SELECT	점포코드
		,		0.7
		,		1
		,		0.7
		,		1
		,		CONVERT(NVARCHAR(6), GETDATE() , 112) + '01'	--생성날짜의 1일짜로 셋팅
		--,		'F'

		,		@작업자
		,		GETDATE()
		,		@작업자
		,		GETDATE()

		FROM	점포마스터
		WHERE	점포레벨 = '5'		--지사
		AND		점포코드 NOT IN	(
								SELECT	CD_DEPT
								FROM	FAV5_BRANCH_ETC_CONFIG
								)
		;

		--정산대상점포 2015.02.10
		INSERT INTO FAV5_ACCOUNT_BRANCH_CONFIG
		SELECT	점포코드
		,		'T'
		,		지사버전정산대상
		,		'T'
		,		'F'

		,		@작업자
		,		GETDATE()
		,		@작업자
		,		GETDATE()

		FROM	점포마스터
		WHERE	점포레벨 = '5'
		--2015.03.24 루나지사 때문 주석처리
		--AND		LEFT(CD_DEPT, 3) NOT IN ('A00','A90')
		AND		점포코드 NOT IN	(
								SELECT	CD_DEPT
								FROM	FAV5_ACCOUNT_BRANCH_CONFIG
								)
		;

		--신규점포 신입도입 지급율 생성(도입)
		INSERT INTO FAV5_INTRO_NEWCOMER_PAY_TABLE
		SELECT	B.점포코드
		,		A.CD_PAYTYPE
		,		A.RATE01
		,		A.RATE02
		,		A.RATE03
		,		A.RATE04
		,		A.RATE05
		,		A.RATE06
		,		A.RATE07
		,		A.RATE08
		,		A.RATE09
		,		A.RATE10
		,		A.RATE11
		,		A.RATE12
		,		A.NM_PAYTYPE
		
		,		@작업자
		,		GETDATE()
		,		@작업자
		,		GETDATE()
		
		FROM	FAV5_INTRO_NEWCOMER_PAY_TABLE	A,
				(
				SELECT	점포코드
				FROM	점포마스터
				WHERE	점포레벨 = '5'
				AND		점포코드 NOT IN	(
										SELECT	CD_DEPT
										FROM	FAV5_INTRO_NEWCOMER_PAY_TABLE
										WHERE	CD_PAYTYPE = '1502도입'
										GROUP BY CD_DEPT
										)
				)	B

		WHERE	A.CD_DEPT = '0000000001'			--A000001
		AND		A.CD_PAYTYPE = '1502도입'
		;

		--신규점포 신입도입 지급율 생성(정착)
		INSERT INTO FAV5_INTRO_NEWCOMER_PAY_TABLE
		SELECT	B.점포코드
		,		A.CD_PAYTYPE
		,		A.RATE01
		,		A.RATE02
		,		A.RATE03
		,		A.RATE04
		,		A.RATE05
		,		A.RATE06
		,		A.RATE07
		,		A.RATE08
		,		A.RATE09
		,		A.RATE10
		,		A.RATE11
		,		A.RATE12
		,		A.NM_PAYTYPE
		
		,		@작업자
		,		GETDATE()
		,		@작업자
		,		GETDATE()
		
		FROM	FAV5_INTRO_NEWCOMER_PAY_TABLE	A,
				(
				SELECT	점포코드
				FROM	점포마스터
				WHERE	점포레벨 = '5'
				AND		점포코드 NOT IN	(
										SELECT	CD_DEPT
										FROM	FAV5_INTRO_NEWCOMER_PAY_TABLE
										WHERE	CD_PAYTYPE = '1502정착'
										GROUP BY CD_DEPT
										)
				)	B

		WHERE	A.CD_DEPT = '0000000001'		--A000001
		AND		A.CD_PAYTYPE = '1502정착'
		;

		--신규점포 자동차지급율 생성
		--제외. 자동차 자료 생성시 생성함
		--INSERT INTO FAV5_CAR_PAY_RATE
		--SELECT	B.점포코드
		--,		A.ISRCORPCD
		--,		A.CD_MULGUN
		--,		A.PAY_RATE1
		--,		A.PAY_RATE2
		--
		--,		@작업자
		--,		GETDATE()
		--,		@작업자
		--,		GETDATE()
		--
		--FROM	FAV5_CAR_PAY_RATE	A,
		--		(
		--		SELECT	점포코드
		--		FROM	점포마스터
		--		WHERE	점포레벨 = '5'
		--		AND		점포코드 NOT IN	(
		--								SELECT	CD_DEPT
		--								FROM	FAV5_CAR_PAY_RATE
		--								GROUP BY CD_DEPT
		--								)
		--		)	B
		--
		--WHERE	A.CD_DEPT = '0000000001'		--A000001
		--;
	END

	--V5정산 가능 예정일자인 경우 정산버튼 활성화 처리
	BEGIN
		--마감자료
		IF NOT EXISTS	(
						SELECT	1
						FROM	FAV5_ACCOUNT_CLOSE
						WHERE	ACCYYMM = @업적년월
						)
		BEGIN
			--마감자료 생성
			INSERT INTO FAV5_ACCOUNT_CLOSE
			(	ACCYYMM
			,	CD_BRANCH
			,	YN_DISPLAY
			,	YN_ROWDATA
			,	YN_CLOSEBTN
			,	YN_CLOSE

			,	NO_REGIST
			,	DT_REGIST
			,	NO_MODIFY
			,	DT_MODIFY
			)
			SELECT	@업적년월
			,		점포코드
			,		'F'
			,		'F'
			,		'F'
			,		'F'
		
			,		@작업자
			,		GETDATE()
			,		@작업자
			,		GETDATE()
			FROM	점포마스터
			WHERE	점포레벨 = '5'
			--AND		LEFT(CD_DEPT, 3) NOT IN ('A00','A90')
			--2015.03.24 루나지사 때문 주석처리
			--AND		LEFT(CD_DEPT, 3) NOT IN ('A90')
			;
		END

		--정산가능 예정일
		IF EXISTS	(
					SELECT	1
					FROM	FAV5_ACCFINISH_STATUS
					WHERE	ACCYYMM = @업적년월
					AND		ACC_SCHEDULE = @DT_SCHEDULE
					)
		BEGIN
			UPDATE	FAV5_ACCOUNT_CLOSE
			SET		YN_DISPLAY	= 'T'

			,		NO_MODIFY	= @작업자
			,		DT_MODIFY	= GETDATE()

			WHERE	ACCYYMM = @업적년월
			;
		END

	END

	--K율 자동생성
	BEGIN
		IF NOT EXISTS	(
						SELECT	1
						FROM	FAV5_ISRBOJONG_KRATE
						WHERE	DT_REORG = LEFT(@DT_SCHEDULE, 6)
						)
		BEGIN
			--K율
			INSERT INTO FAV5_ISRBOJONG_KRATE
			(		DT_REORG
			,		ISRCORPCD
			,		BOJONG_CODE
			,		K_RATE
			,		ISRCVT_RATE
		
			,		NO_REGIST
			,		DT_REGIST
			,		NO_MODIFY
			,		DT_MODIFY
			)
			SELECT	LEFT(@DT_SCHEDULE, 6)
			,		ISRCORPCD
			,		BOJONG_CODE
			,		K_RATE
			,		ISRCVT_RATE
		
			,		@작업자
			,		GETDATE()
			,		@작업자
			,		GETDATE()

			FROM	FAV5_ISRBOJONG_KRATE
			WHERE	DT_REORG =	(
								SELECT	ISNULL(MAX(DT_REORG), LEFT(@DT_SCHEDULE, 6))
								FROM	FAV5_ISRBOJONG_KRATE
								)
			;
		END
	END


END

