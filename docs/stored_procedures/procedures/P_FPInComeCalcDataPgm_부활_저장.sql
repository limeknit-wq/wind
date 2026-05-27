

CREATE PROC [dbo].[P_FPInComeCalcDataPgm_부활_저장]
/*========================================================*/
-- 작성일	:	2016.10.05
-- 작성자	:	BSPARK
-- 설명		:	FP 정산자료 불러오기 - 저장 (부활)
-- 변경이력	:
-- (KTAMS) USP_FAPremiumLongShortInsDataV5_Save03	
/*========================================================*/
@마감년월				AS	NVARCHAR(6)
,@점포코드				AS	NVARCHAR(10)
,@보험사코드			AS	NVARCHAR(10)
,@보험사명				AS	NVARCHAR(20)
,@장단구분				AS	NVARCHAR(10)
,@증권번호				AS	NVARCHAR(20)
,@회차					AS	SMALLINT
,@입금회차				AS	SMALLINT
,@사원코드				AS	NVARCHAR(10)
,@사원명				AS	NVARCHAR(30)
,@계약일자				AS	NVARCHAR(8)
,@계약자				AS	NVARCHAR(100)
,@도래회차				AS	SMALLINT
,@납입방법				AS	NVARCHAR(10)
,@상품명				AS	NVARCHAR(100)
,@보종코드				AS	NVARCHAR(10)
,@보험료				AS	NUMERIC(18, 0)
,@환산보험료			AS	NUMERIC(18, 0)	=	0
,@환수보험료			AS	NUMERIC(18, 0)	=	0
,@부활환산보험료		AS	NUMERIC(18, 0)
,@보험사지급액			AS	NUMERIC(18, 0)	=	0
,@보험사환수액			AS	NUMERIC(18, 0)	=	0
,@기지급수수료총액		AS	NUMERIC(18, 0)	=	0
,@보험사부활액			AS	NUMERIC(18, 0)
,@마지막환수금액		AS	NUMERIC(18, 0)
,@공통지급율_일반일시납 AS	NUMERIC(18, 0)	=	0
,@공통지급액_일반일시납 AS	NUMERIC(18, 0)	=	0
,@추가지급율_일반일시납 AS	NUMERIC(18, 0)	=	0
,@추가지급액_일반일시납 AS	NUMERIC(18, 0)	=	0
,@총지급액_일반일시납	AS	NUMERIC(18, 0)	=	0
,@정산지급타입			AS	NVARCHAR(10)	=   ''
,@정산지급타입V4		AS	NVARCHAR(10)	=   ''
,@정산환수타입			AS	NVARCHAR(10)	=   ''
,@정산환수타입V4		AS	NVARCHAR(10)	=   ''
,@정산대상여부			AS	NVARCHAR(1)
,@본부명				AS	NVARCHAR(10)
,@지사명				AS	NVARCHAR(10)
,@지점명				AS	NVARCHAR(10)
,@K성적					AS	NUMERIC(18, 0)	=	0
,@변경여부				AS	NVARCHAR(1)		=   ''
,@YN_REMOVEOPT			AS	NVARCHAR(1)
,@NO_REGIST				AS	NVARCHAR(10)
AS

DECLARE	@MESSAGE	AS	NVARCHAR(100)
;

BEGIN
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON

	IF @정산대상여부 = '1'
		BEGIN
			SET @정산대상여부 = 'T'
		END
	ELSE IF @정산대상여부 = '0'
		BEGIN
			SET @정산대상여부 = 'F'
		END
	ELSE
		BEGIN
			SET @MESSAGE = '오류가 발생하였습니다. 관리자에게 문의하세요.';
			RAISERROR(@MESSAGE, 16, -1);
			RETURN;
		END

	--마감 여부 체크
	IF EXISTS	(
				SELECT	1
				FROM	FAV5_ACCOUNT_CLOSE
				WHERE	ACCYYMM = @마감년월
				AND		CD_BRANCH = @점포코드
				AND		YN_CLOSE = 'T'
				)
		BEGIN
			SET @MESSAGE = '이미 마감되어 자료를 생성할 수 없습니다.';
			RAISERROR(@MESSAGE, 16, -1);
			RETURN;
		END


	IF NOT EXISTS	(
					SELECT	1
					FROM	FAV5_PREMIUM_REPAYDATA_LONGSHORT
					WHERE	ACCYYMM = @마감년월
					AND		CD_BRANCH = @점포코드
					AND		NO_EMP = @사원코드
					AND		ISRCORPCD = @보험사코드
					AND		CONTACTNO = @증권번호
					AND		PAIDTIMES = @회차
				)
	BEGIN
		INSERT INTO FAV5_PREMIUM_REPAYDATA_LONGSHORT
				(	ACCYYMM
				,	CD_BRANCH
				,	NO_EMP
				,	ISRCORPCD
				,	CONTACTNO
				,	PAIDTIMES
				,	LONGSHORT_GB
				,	NM_KORNAME
				,	DT_CONTRACT
				,	PAY_METHOD
				,	INSUR_NAME
				,	BOJONG_CODE
				,	MON_PREMIUM
				,	REPAY_CVTP
				,	ISR_REPAY
				,	LAST_RETURN
				,	YN_TARGET

				,	NO_REGIST
				,	DT_REGIST
				,	NO_MODIFY
				,	DT_MODIFY
				)
		VALUES(	@마감년월
		,		@점포코드
		,		@사원코드
		,		@보험사코드
		,		@증권번호
		,		@회차
		,		@장단구분
		,		@사원명
		,		@계약일자
		,		@납입방법
		,		@상품명
		,		@보종코드
		,		@보험료
		,		@부활환산보험료
		,		@보험사부활액
		,		ISNULL((
				SELECT	SUM(A.PAY_CHARGE)
				FROM	FAV5_PREMIUM_EACHDATA_RESULT A
						INNER JOIN (
									SELECT	CONTACTNO
									,		ISRCORPCD
									,		MAX(ACCYYMM)	AS ACCYYMM
									FROM	FAV5_PREMIUM_EACHDATA_RESULT
									WHERE	ACCYYMM < @마감년월
									AND		CONTACTNO = @증권번호
									AND		ACCITEMCODE = 'F3001'
									AND		YN_TARGET = 'T'
									GROUP BY ISRCORPCD, CONTACTNO
									) B	ON	A.ISRCORPCD = B.ISRCORPCD AND A.CONTACTNO = B.CONTACTNO AND A.ACCYYMM = B.ACCYYMM
				WHERE	A.ACCYYMM < @마감년월
				AND		A.CONTACTNO = @증권번호
				AND		A.ACCITEMCODE = 'F3001'
				AND		A.YN_TARGET = 'T'
				GROUP BY A.CONTACTNO
				), 0)
		,		@정산대상여부

		,		@NO_REGIST
		,		GETDATE()
		,		@NO_REGIST
		,		GETDATE()
		)
		;
	END
	
	ELSE
	BEGIN
		UPDATE	FAV5_PREMIUM_REPAYDATA_LONGSHORT
		SET		YN_TARGET		= @정산대상여부
		--2016.10.06 추가 오팀장 요청건 >>>>>>>>>>>>>>>>>>>>>
		,		MON_PREMIUM		= @보험료
		,		REPAY_CVTP		= @부활환산보험료
		,		ISR_REPAY		= @보험사부활액
		,		PAIDTIMES		= @회차	--?
		--<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<
		,		NO_MODIFY		= @NO_REGIST
		,		DT_MODIFY		= GETDATE()
		WHERE	ACCYYMM = @마감년월
		AND		CD_BRANCH = @점포코드
		AND		NO_EMP = @사원코드
		AND		ISRCORPCD = @보험사코드
		AND		CONTACTNO = @증권번호
		AND		PAIDTIMES = @회차
		;
	END
	

	IF @정산대상여부 = 'F'
	BEGIN
		DELETE
		FROM	FAV5_PREMIUM_REPAYDATA_LONGSHORT
		WHERE	ACCYYMM = @마감년월
		AND		CD_BRANCH = @점포코드
		AND		NO_EMP = @사원코드
		AND		ISRCORPCD = @보험사코드
		AND		CONTACTNO = @증권번호
		AND		PAIDTIMES = @회차
		;
	END

END

