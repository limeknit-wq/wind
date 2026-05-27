

CREATE PROC [dbo].[P_FPInComeCalcDataPgm_일반화재일시납_저장]
/*========================================================*/
-- 작성일	:	2016.10.06
-- 작성자	:	BSPARK
-- 설명		:	FP 정산자료 불러오기 - 저장 (일반화재)
-- 변경이력	:	
-- (KTAMS)	USP_FAPremiumLongShortInsDataV5_Save06
-- EXEC P_FPInComeCalcDataPgm_일반화재일시납_저장 '201605','0000000243','ISR101','교보생명','S01','C01','26608487','216057002220','1','0','203149','김영숙','20160503','박*수','1','C1','일시납','무배당교보바로받는웰스연금보험','일시','30000000','0','0','0','77777','0','0','0','0','70','54443','0','0','54443','','','','','1','강북지역본부','서부지사','서부지사 서부일산지점','0','T','PAY','T','120006'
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
,@계약상태				AS	NVARCHAR(10)
,@납입방법				AS	NVARCHAR(10)
,@상품명				AS	NVARCHAR(100)
,@보종코드				AS	NVARCHAR(10)
,@보험료				AS	NUMERIC(18, 0)
,@환산보험료			AS	NUMERIC(18, 0)
,@환수보험료			AS	NUMERIC(18, 0)
,@부활환산보험료		AS	NUMERIC(18, 0)
,@보험사지급액			AS	NUMERIC(18, 0)
,@보험사환수액			AS	NUMERIC(18, 0)
,@기지급수수료총액		AS	NUMERIC(18, 0)
,@보험사부활액			AS	NUMERIC(18, 0)
,@마지막환수금액		AS	NUMERIC(18, 0)
,@공통지급율_일반일시납		AS	NUMERIC(10, 4)
,@공통지급액_일반일시납		AS	NUMERIC(18, 0)
,@추가지급율_일반일시납		AS	NUMERIC(10, 4)
,@추가지급액_일반일시납		AS	NUMERIC(18, 0)
,@총지급액_일반일시납		AS	NUMERIC(18, 0)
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
,@TABLE_TYPE			AS	NVARCHAR(3)
,@YN_REMOVEOPT			AS	NVARCHAR(1)
,@NO_REGIST				AS	NVARCHAR(10)

AS

DECLARE	@MESSAGE	AS	NVARCHAR(100)
;

BEGIN
--활성화시 저장시 느려짐
--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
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
	ELSE

		
		--IF @MOD = 'U'
		--BEGIN
			IF @TABLE_TYPE = 'PAY'
			BEGIN
				--정산대상
				UPDATE	FAV5_PREMIUM_PAYDATA_LONGSHORT
				SET		ADT_PREMIUM		= @환산보험료
				,		PAY_METHOD		= @납입방법
				,		BOJONG_CODE		= @보종코드

				,		ISR_CHARGE		= @보험사지급액
				,		CMMPAY_RATE		= @공통지급율_일반일시납 / 100
				,		CMMPAY_AMOUNT	= @공통지급액_일반일시납
				,		ADDPAY_RATE		= @추가지급율_일반일시납 / 100
				,		ADDPAY_AMOUNT	= @추가지급액_일반일시납
				
				,		INSUR_NAME		= @상품명
				,		CD_PAYTYPE		= @정산지급타입
				,		CD_PAYTYPEV4		= @정산지급타입V4
				,		YN_TARGET		= @정산대상여부
				,		YN_TARGETV4		= @정산대상여부V4
				
				,		NO_MODIFY		= @NO_REGIST
				,		DT_MODIFY		= GETDATE()

				WHERE	ACCYYMM = @마감년월
				AND		CD_BRANCH = @점포코드
				AND		NO_EMP = @사원코드
				AND		ISRCORPCD = @보험사코드
				AND		CONTACTNO = @증권번호
				AND		PAIDTIMES = @회차
				--AND		LONGSHORT_GB = @LONGSHORT_GB
				--AND		CONTRACT_GB = @CONTRACT_GB
				AND		SEQNO = @일련번호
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
								AND		(
										CD_PAYTYPE <> @정산지급타입
									OR	YN_ACCOUNT <> @정산대상여부
										)
								)
					BEGIN
						UPDATE	PT
						SET		PT.CD_PAYTYPE	= @정산지급타입	--화면에서 수정한 타입으로 처리
						,		PT.YN_ACCOUNT	= @정산대상여부
		
						,		PT.NO_MODIFY	= @NO_REGIST
						,		PT.DT_MODIFY	= GETDATE()

						FROM	FAV5_CONTRACT_PAYTYPE						PT
								--INNER JOIN	FAV5_PREMIUM_PAYDATA_LONGSHORT	PL	ON	PT.ISRCORPCD = PL.ISRCORPCD AND PT.CONTACTNO = PL.CONTACTNO
						WHERE	PT.ISRCORPCD = @보험사코드
						AND		PT.CONTACTNO = @증권번호
						--2015.03.23
						AND		(
								PT.CD_PAYTYPE <> @정산지급타입
							OR	PT.YN_ACCOUNT <> @정산대상여부
								)
						;
					END


					IF EXISTS	(
								SELECT	1
								FROM	FAV4_CONTRACT_PAYTYPE
								WHERE	ISRCORPCD = @보험사코드
								AND		CONTACTNO = @증권번호
								AND		(
										CD_PAYTYPE <> @정산지급타입V4
									OR	YN_ACCOUNT <> @정산대상여부V4
										)
								)
					BEGIN
						UPDATE	PT
						SET		PT.CD_PAYTYPE	= @정산지급타입V4	--화면에서 수정한 타입으로 처리
						,		PT.YN_ACCOUNT	= @정산대상여부V4
		
						,		PT.NO_MODIFY	= @NO_REGIST
						,		PT.DT_MODIFY	= GETDATE()

						FROM	FAV4_CONTRACT_PAYTYPE						PT
								--INNER JOIN	FAV5_PREMIUM_PAYDATA_LONGSHORT	PL	ON	PT.ISRCORPCD = PL.ISRCORPCD AND PT.CONTACTNO = PL.CONTACTNO
						WHERE	PT.ISRCORPCD = @보험사코드
						AND		PT.CONTACTNO = @증권번호
						--2015.03.23
						AND		(
								PT.CD_PAYTYPE <> @정산지급타입V4
							OR	PT.YN_ACCOUNT <> @정산대상여부V4
								)
						;
					END
					/*********************************************************************************/
				END				
				
				/*********************************************************************************/
				--보유계약 납방 업데이트(다른경우만 처리)
				IF EXISTS	(
							SELECT	1
							FROM	계약마스터
							WHERE	보험사코드 = @보험사코드
							AND		증권번호 = @증권번호
							AND		납입주기 <> @납입방법
							)
				BEGIN
					UPDATE	OC
					--SET		OC.PAIDMETHOD	= PL.PAY_METHOD
					--2015.03.23
					SET		OC.납입주기	= @납입방법
		
					,		OC.수정사원코드	= @NO_REGIST
					,		OC.수정일자	= GETDATE()

					FROM	계약마스터							OC
							--INNER JOIN	FAV5_PREMIUM_PAYDATA_LONGSHORT	PL	WITH(NOLOCK)
							--	ON	PL.ACCYYMM = @마감년월 AND OC.ISRCORPCD = PL.ISRCORPCD AND OC.CONTACTNO = PL.CONTACTNO AND	OC.PAIDMETHOD <> PL.PAY_METHOD

					--WHERE	PL.SEQNO = @일련번호
					--AND		PL.ACCYYMM = @마감년월
					--AND		PL.ISRCORPCD = @보험사코드
					--AND		PL.CONTACTNO = @증권번호

					--AND		OC.ISRCORPCD = @보험사코드
					--AND		OC.CONTACTNO = @증권번호
					----2015.03.20
					----AND		OC.PAIDMETHOD <> PL.PAY_METHOD
					--2015.03.23
					WHERE	OC.보험사코드 = @보험사코드
					AND		OC.증권번호 = @증권번호
					AND		OC.납입주기 <> @납입방법
					;
				END
				
				--보유계약 보종 업데이트(다른경우만 처리)
				IF EXISTS	(
							SELECT	1
							FROM	계약마스터
							WHERE	보험사코드 = @보험사코드
							AND		증권번호 = @증권번호
							AND		ISNULL(보종코드, '') <> @보종코드
							)
				BEGIN
					UPDATE	OC
					--SET		OC.BOJONG_CODE	= PL.BOJONG_CODE
					SET		OC.보종코드	= @보종코드
		
					,		OC.수정사원코드	= @NO_REGIST
					,		OC.수정일자	= GETDATE()

					FROM	계약마스터							OC
							--INNER JOIN	FAV5_PREMIUM_PAYDATA_LONGSHORT	PL	WITH(NOLOCK)
							--	ON	PL.ACCYYMM = @마감년월 AND OC.ISRCORPCD = PL.ISRCORPCD AND OC.CONTACTNO = PL.CONTACTNO AND	OC.BOJONG_CODE <> PL.BOJONG_CODE

					--WHERE	PL.SEQNO = @일련번호
					--AND		PL.ACCYYMM = @마감년월
					--AND		PL.ISRCORPCD = @보험사코드
					--AND		PL.CONTACTNO = @증권번호

					--AND		OC.ISRCORPCD = @보험사코드
					--AND		OC.CONTACTNO = @증권번호
					----2015.03.20
					----AND		OC.BOJONG_CODE <> PL.BOJONG_CODE
					--2015.03.23
					WHERE	OC.보험사코드 = @보험사코드
					AND		OC.증권번호 = @증권번호
					AND		ISNULL(OC.보종코드, '') <> @보종코드
					;
				END
				
				--보유계약 상품명 업데이트(다른경우만 처리)
				--UPDATE	IS_ORIGINCONTACT
				--SET		INSURANCENM = PL.INSUR_NAME
				--FROM	IS_ORIGINCONTACT	OC
				--		INNER JOIN	FAV5_PREMIUM_PAYDATA_LONGSHORT	PL
				--			ON	OC.ISRCORPCD = PL.ISRCORPCD AND OC.CONTACTNO = PL.CONTACTNO AND	OC.INSURANCENM <> PL.INSUR_NAME
				--WHERE	PL.SEQNO = @일련번호
				--;
				
				--보유계약 환산(수정)P 업데이트(다른경우만 처리)
				IF EXISTS	(
							SELECT	1
							FROM	계약마스터
							WHERE	보험사코드 = @보험사코드
							AND		증권번호 = @증권번호
							AND		총환산P <> @환산보험료
							AND		보험사코드 <> 'ISR114'
							)
				BEGIN
					UPDATE	OC
					--SET		OC.CONVERTFEE	= PL.ADT_PREMIUM
					--2015.03.23
					SET		OC.총환산P	= @환산보험료
		
					,		OC.수정사원코드	= @NO_REGIST
					,		OC.수정일자	= GETDATE()

					FROM	계약마스터							OC
							--INNER JOIN	FAV5_PREMIUM_PAYDATA_LONGSHORT	PL	WITH(NOLOCK)
							--	ON	PL.ACCYYMM = @마감년월 AND OC.ISRCORPCD = PL.ISRCORPCD AND OC.CONTACTNO = PL.CONTACTNO AND	OC.CONVERTFEE <> PL.ADT_PREMIUM

					--WHERE	PL.SEQNO = @일련번호
					--AND		PL.ACCYYMM = @마감년월
					--AND		PL.ISRCORPCD = @보험사코드
					--AND		PL.CONTACTNO = @증권번호

					--AND		OC.ISRCORPCD = @보험사코드
					--AND		OC.CONTACTNO = @증권번호
					----2015.03.20
					----AND		OC.CONVERTFEE <> PL.ADT_PREMIUM
					----2015.03.18 라이나 제외
					--AND		PL.ISRCORPCD <> 'ISR114'
					--2015.03.23
					WHERE	OC.보험사코드 = @보험사코드
					AND		OC.증권번호 = @증권번호
					--2015.03.18 라이나 제외
					AND		OC.보험사코드 <> 'ISR114'
					AND		OC.총환산P <> @환산보험료
					;
				END
				/*********************************************************************************/
			END
			
			IF @TABLE_TYPE = 'RET'
			BEGIN
				UPDATE	FAV5_PREMIUM_RETURNDATA_LONGSHORT
				SET		BOJONG_CODE		= @보종코드
				,		PAY_METHOD		= @납입방법
				,		PAIDTIMES		= @회차
				,		CD_PAYTYPE		= @정산지급타입
				,		CD_PAYTYPEV4		= @정산지급타입V4
				,		YN_TARGET		= @정산대상여부
				,		YN_TARGETV4		= @정산대상여부V4
				
				,		NO_MODIFY		= @NO_REGIST
				,		DT_MODIFY		= GETDATE()
				WHERE	ACCYYMM = @마감년월
				--AND		LONGSHORT_GB = @LONGSHORT_GB
				AND		ISRCORPCD = @보험사코드
				AND		CD_BRANCH = @점포코드
				AND		NO_EMP = @사원코드
				AND		CONTACTNO = @증권번호
				AND		PAIDTIMES = @회차
				AND		SEQNO = @일련번호
				;
			END

			IF @TABLE_TYPE = 'REP'
			BEGIN
				UPDATE	FAV5_PREMIUM_REPAYDATA_LONGSHORT
				SET		YN_TARGET		= @정산대상여부
				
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
			
		--END
		
END

