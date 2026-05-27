

CREATE PROC [dbo].[P_FPInComeCalcDataPgm_환수_저장]
/*========================================================*/
-- 작성일	:	2016.10.05
-- 작성자	:	BSPARK
-- 설명		:	FP 정산자료 불러오기 - 저장 (환수)
-- 변경이력	:	2015.01.12
--				환수건 제외시 표준FP 대상건 정상처리(당월처리한 건만)
-- (KTAMS) USP_FAPremiumLongShortInsDataV5_Save02
/*========================================================*/

@마감년월				AS	NVARCHAR(6)
,@점포코드				AS	NVARCHAR(10)
,@보험사코드			AS	NVARCHAR(10)
,@보험사명				AS	NVARCHAR(20)
,@장단구분				AS	NVARCHAR(10)
,@계약구분				AS	NVARCHAR(10)
,@일련번호				AS	BIGINT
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
,@환수보험료			AS	NUMERIC(18, 0)
,@부활환산보험료		AS	NUMERIC(18, 0)	=	0
,@보험사지급액			AS	NUMERIC(18, 0)	=	0
,@보험사환수액			AS	NUMERIC(18, 0)
,@기지급수수료총액		AS	NUMERIC(18, 0)
,@보험사부활액			AS	NUMERIC(18, 0)	=	0
,@마지막환수금액		AS	NUMERIC(18, 0)	=	0
,@공통지급율_일반일시납 AS	NUMERIC(18, 0)	=	0
,@공통지급액_일반일시납 AS	NUMERIC(18, 0)	=	0
,@추가지급율_일반일시납 AS	NUMERIC(18, 0)	=	0
,@추가지급액_일반일시납 AS	NUMERIC(18, 0)	=	0
,@총지급액_일반일시납	AS	NUMERIC(18, 0)	=	0
,@정산지급타입			AS	NVARCHAR(10)
,@정산지급타입V4		AS	NVARCHAR(10)
,@정산환수타입			AS	NVARCHAR(10)
,@정산환수타입V4		AS	NVARCHAR(10)
,@정산대상여부			AS	NVARCHAR(1)
,@정산대상여부V4		AS	NVARCHAR(1)
,@본부명				AS	NVARCHAR(10)
,@지사명				AS	NVARCHAR(10)
,@지점명				AS	NVARCHAR(10)
,@K성적					AS	NUMERIC(18, 0)
,@변경여부				AS	NVARCHAR(1)
,@YN_REMOVEOPT			AS	NVARCHAR(1)
,@NO_REGIST				AS	NVARCHAR(10)
AS

DECLARE	@MESSAGE	AS	NVARCHAR(100)
;

BEGIN
SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON;
	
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

	IF @정산대상여부V4 = '1'
		BEGIN
			SET @정산대상여부V4 = 'T'
		END
	ELSE IF @정산대상여부V4 = '0'
		BEGIN
			SET @정산대상여부V4 = 'F'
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
			SET @MESSAGE = '이미 마감되어 자료를 저장할 수 없습니다.';
			RAISERROR(@MESSAGE, 16, -1);
			RETURN;
		END


	IF NOT EXISTS	(
						SELECT	1
						FROM	FAV5_PREMIUM_RETURNDATA_LONGSHORT
						WHERE	ACCYYMM = @마감년월
						AND		LONGSHORT_GB = @장단구분
						AND		PAIDTIMES = @회차
						AND		SEQNO = @일련번호

						AND		ISRCORPCD = @보험사코드
						AND		CD_BRANCH = @점포코드
						AND		NO_EMP = @사원코드
						AND		CONTACTNO = @증권번호
					)
	BEGIN
		INSERT INTO FAV5_PREMIUM_RETURNDATA_LONGSHORT
				(	ACCYYMM
				,	CD_BRANCH
				,	NO_EMP
				,	ISRCORPCD
				,	CONTACTNO
				,	PAIDTIMES
				,	LONGSHORT_GB
				,	CONTRACT_GB

				,	NM_KORNAME
				,	DT_CONTRACT
				,	PAY_METHOD
				,	INSUR_NAME
				,	BOJONG_CODE

				,	MON_PREMIUM
				,	RETURN_CVTP
				,	ISR_RETURN
				,	BEFORPAY_TOTAL
				,	CD_PAYTYPE
				,	CD_PAYTYPEV4
				,	YN_TARGET
				,	YN_TARGETV4
				
				,	NO_REGIST
				,	DT_REGIST
				,	NO_MODIFY
				,	DT_MODIFY
				)
	VALUES	(	@마감년월
		,		@점포코드
		,		@사원코드
		,		@보험사코드
		,		@증권번호
		,		@회차
		,		@장단구분
		,		@계약구분

		,		@사원명
		,		@계약일자
		,		@납입방법
		,		@상품명
		,		@보종코드
		
		,		@보험료
		,		@환수보험료
		,		@보험사환수액
		,		ISNULL((
				SELECT	SUM(PAY_CHARGE)
				FROM	FAV5_PREMIUM_EACHDATA_RESULT
				WHERE	ACCYYMM < @마감년월
				AND		CONTACTNO = @증권번호
				AND		LEFT(ACCITEMCODE, 3) = 'F01'	--모집,유지 수수료
				AND		YN_TARGET = 'T'
				GROUP BY CONTACTNO
				), 0)								-- ??=@기지급수수료총액		
		
		,		@정산환수타입
		,		@정산환수타입V4
		,		@정산대상여부
		,		@정산대상여부V4
		
		,		@NO_REGIST
		,		GETDATE()
		,		@NO_REGIST
		,		GETDATE()
		)
		;
		
		--2016.06.22
		--정산대상 영구제거 옵션(T인경우만 업데이트한다.)
		IF @YN_REMOVEOPT = 'F'
		BEGIN
			/*********************************************************************************/
			IF EXISTS	(
						SELECT	1
						FROM	FAV5_CONTRACT_PAYTYPE
						WHERE	ISRCORPCD = @보험사코드
						AND		CONTACTNO = @증권번호
						--AND		(
						--		CD_PAYTYPE <> @정산환수타입
						--	OR	YN_ACCOUNT <> @정산대상여부
						--		)
						)
				BEGIN		
					--보유계약 지급타입 업데이트
					UPDATE	FAV5_CONTRACT_PAYTYPE
					SET		CD_PAYTYPE	= @정산환수타입	--화면에서 수정한 타입으로 처리
					,		YN_ACCOUNT	= @정산대상여부
		
					,		NO_MODIFY	= @NO_REGIST
					,		DT_MODIFY	= GETDATE()
					FROM	FAV5_CONTRACT_PAYTYPE
					WHERE	ISRCORPCD = @보험사코드
					AND		CONTACTNO = @증권번호
					--AND		(
					--		CD_PAYTYPE <> @정산환수타입
					--	OR	YN_ACCOUNT <> @정산대상여부
					--		)
					;
				END
			ELSE
				BEGIN
					INSERT INTO FAV5_CONTRACT_PAYTYPE
							(	ISRCORPCD
							,	CONTACTNO
							,	CD_PAYTYPE

							,	NO_REGIST
							,	DT_REGIST
							,	NO_MODIFY
							,	DT_MODIFY
							)
					VALUES	(	@보험사코드
							,	@증권번호
							,	@정산환수타입

							,	@NO_REGIST
							,	GETDATE()
							,	@NO_REGIST
							,	GETDATE()
							)
					;
				END

			IF EXISTS	(
						SELECT	1
						FROM	FAV4_CONTRACT_PAYTYPE
						WHERE	ISRCORPCD = @보험사코드
						AND		CONTACTNO = @증권번호
						)
				BEGIN		
					--보유계약 지급타입 업데이트
					UPDATE	FAV4_CONTRACT_PAYTYPE
					SET		CD_PAYTYPE	= @정산환수타입V4	--화면에서 수정한 타입으로 처리
					,		YN_ACCOUNT	= @정산대상여부V4
		
					,		NO_MODIFY	= @NO_REGIST
					,		DT_MODIFY	= GETDATE()
					FROM	FAV4_CONTRACT_PAYTYPE
					WHERE	ISRCORPCD = @보험사코드
					AND		CONTACTNO = @증권번호
					;
				END
			ELSE
				BEGIN
					INSERT INTO FAV4_CONTRACT_PAYTYPE
							(	ISRCORPCD
							,	CONTACTNO
							,	CD_PAYTYPE

							,	NO_REGIST
							,	DT_REGIST
							,	NO_MODIFY
							,	DT_MODIFY
							)
					VALUES	(	@보험사코드
							,	@증권번호
							,	@정산환수타입V4

							,	@NO_REGIST
							,	GETDATE()
							,	@NO_REGIST
							,	GETDATE()
							)
					;
				END
		END
		/*********************************************************************************/
		--표준FP수수료 대상건 이력
		IF @정산대상여부 = 'F'
		BEGIN
			UPDATE	FAV5_STANDARD_PAYHIS
			SET		CONTRACT_ST = '유지'
			WHERE	CD_BRANCH = @점포코드
			AND		NO_EMP = @사원코드
			AND		ISRCORPCD = @보험사코드
			AND		CONTACTNO = @증권번호
			AND		ACCYYMM = @마감년월
			AND		CONTRACT_ST = '환수'
			;
		END
	END
	
	ELSE
	BEGIN
		UPDATE	FAV5_PREMIUM_RETURNDATA_LONGSHORT
		SET		CONTRACT_GB		= @계약구분
		,		BOJONG_CODE		= @보종코드
		,		PAIDTIMES		= @회차
		,		CD_PAYTYPE		= @정산환수타입
		,		CD_PAYTYPEV4		= @정산환수타입V4
		,		YN_TARGET		= @정산대상여부
		,		YN_TARGETV4		= @정산대상여부V4
		--추가 2016.10.06 오팀장 요청사항>>>>>>>>>
		,		MON_PREMIUM		= @보험료
		,		RETURN_CVTP		= @환수보험료
		,		ISR_RETURN		= @보험사환수액
		,		PAY_METHOD		= @납입방법
		--<<<<<<<<<<<<<<<<<<<<<<<<
		,		NO_MODIFY		= @NO_REGIST
		,		DT_MODIFY		= GETDATE()
		
		WHERE	ACCYYMM = @마감년월
		AND		LONGSHORT_GB = @장단구분
		AND		PAIDTIMES = @회차
		AND		SEQNO = @일련번호

		AND		ISRCORPCD = @보험사코드
		AND		CD_BRANCH = @점포코드
		AND		NO_EMP = @사원코드
		AND		CONTACTNO = @증권번호
		;
		;
		
		--2016.06.22
		--정산대상 영구제거 옵션(T인경우만 업데이트한다.)
		IF @YN_REMOVEOPT = 'F'
		BEGIN
			/*********************************************************************************/
			--보유계약 지급타입 업데이트
			IF EXISTS	(
						SELECT	1
						FROM	FAV5_CONTRACT_PAYTYPE
						WHERE	ISRCORPCD = @보험사코드
						AND		CONTACTNO = @증권번호
						--AND		(
						--		CD_PAYTYPE <> @정산환수타입
						--	OR	YN_ACCOUNT <> @정산대상여부
						--		)
						)
			BEGIN
				UPDATE	FAV5_CONTRACT_PAYTYPE
				SET		CD_PAYTYPE	= @정산환수타입	--화면에서 수정한 타입으로 처리
				,		YN_ACCOUNT	= @정산대상여부
		
				,		NO_MODIFY	= @NO_REGIST
				,		DT_MODIFY	= GETDATE()
				FROM	FAV5_CONTRACT_PAYTYPE
				WHERE	ISRCORPCD = @보험사코드
				AND		CONTACTNO = @증권번호
				----2015.03.23
				--AND		(
				--		CD_PAYTYPE <> @정산환수타입
				--	OR	YN_ACCOUNT <> @정산대상여부
				--		)
				;
			END

			--보유계약 지급타입 업데이트
			IF EXISTS	(
						SELECT	1
						FROM	FAV4_CONTRACT_PAYTYPE
						WHERE	ISRCORPCD = @보험사코드
						AND		CONTACTNO = @증권번호
						--AND		(
						--		CD_PAYTYPE <> @정산환수타입
						--	OR	YN_ACCOUNT <> @정산대상여부
						--		)
						)
			BEGIN
				UPDATE	FAV4_CONTRACT_PAYTYPE
				SET		YN_ACCOUNT	= @정산대상여부V4
		
				,		NO_MODIFY	= @NO_REGIST
				,		DT_MODIFY	= GETDATE()
				FROM	FAV4_CONTRACT_PAYTYPE
				WHERE	ISRCORPCD = @보험사코드
				AND		CONTACTNO = @증권번호
				;
			END
		END
		/*********************************************************************************/
		--표준FP수수료 대상건 이력
		IF @정산대상여부 = 'F'
		BEGIN
			UPDATE	FAV5_STANDARD_PAYHIS
			SET		CONTRACT_ST = '유지'
			WHERE	CD_BRANCH = @점포코드
			AND		NO_EMP = @사원코드
			AND		ISRCORPCD = @보험사코드
			AND		CONTACTNO = @증권번호
			AND		ACCYYMM = @마감년월
			AND		CONTRACT_ST = '환수'
			;
		END
	END
	

	--IF @정산대상여부 = 'F'
	--BEGIN
	--	DELETE
	--	FROM	FAV5_PREMIUM_RETURNDATA_LONGSHORT
	--	WHERE	ACCYYMM = @마감년월
	--	AND		LONGSHORT_GB = @장단구분
	--	AND		PAIDTIMES = @회차
	--	AND		SEQNO = @일련번호
	--
	--	AND		ISRCORPCD = @보험사코드
	--	AND		CD_BRANCH = @점포코드
	--	AND		NO_EMP = @사원코드
	--	AND		CONTACTNO = @증권번호
	--	;
	--
	--	/*********************************************************************************/
	--	--표준FP수수료 대상건 이력
	--	IF @정산대상여부 = 'F'
	--	BEGIN
	--		UPDATE	FAV5_STANDARD_PAYHIS
	--		SET		CONTRACT_ST = '유지'
	--		WHERE	CD_BRANCH = @점포코드
	--		AND		NO_EMP = @사원코드
	--		AND		ISRCORPCD = @보험사코드
	--		AND		CONTACTNO = @증권번호
	--		AND		ACCYYMM = @마감년월
	--		AND		CONTRACT_ST = '환수'
	--		;
	--	END
	--END
	--


END

