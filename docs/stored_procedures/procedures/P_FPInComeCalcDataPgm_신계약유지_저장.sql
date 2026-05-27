

CREATE PROC [dbo].[P_FPInComeCalcDataPgm_신계약유지_저장]
/*========================================================*/
-- 작성일	:	2016.10.05
-- 작성자	:	BSPARK
-- 설명		:	FP 정산자료 불러오기 - 저장 (지급)
-- 변경이력	:	
-- (KTAMS) USP_FAPremiumLongShortInsDataV5_Save01
/*========================================================*/

@마감년월				AS	NVARCHAR(6)
,@점포코드				AS	NVARCHAR(10)
,@보험사코드			AS	NVARCHAR(10)
,@보험사명				AS	NVARCHAR(20)
,@장단구분				AS	NVARCHAR(10)
,@계약구분				AS	NVARCHAR(10)
,@일련번호				AS	BIGINT
,@분급대상				AS	NVARCHAR(1)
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
,@환수보험료			AS	NUMERIC(18, 0)	=	0
,@부활환산보험료		AS	NUMERIC(18, 0)	=	0
,@보험사지급액			AS	NUMERIC(18, 0)
,@보험사환수액			AS	NUMERIC(18, 0)	=	0
,@기지급수수료총액		AS	NUMERIC(18, 0)	=	0
,@보험사부활액			AS	NUMERIC(18, 0)	=	0
,@마지막환수금액		AS	NUMERIC(18, 0)	=	0
,@공통지급율_일반일시납 AS	NUMERIC(18, 0)	=	0
,@공통지급액_일반일시납 AS	NUMERIC(18, 0)	=	0
,@추가지급율_일반일시납 AS	NUMERIC(18, 0)	=	0
,@추가지급액_일반일시납 AS	NUMERIC(18, 0)	=	0
,@총지급액_일반일시납	AS	NUMERIC(18, 0)	=	0
,@지급타입				AS	NVARCHAR(10)
,@지급타입V4			AS	NVARCHAR(10)
,@환수타입				AS	NVARCHAR(10)
,@환수타입V4			AS	NVARCHAR(10)
,@정산대상				AS	NVARCHAR(1)
,@정산대상V4			AS	NVARCHAR(1)
,@본부명				AS	NVARCHAR(10)
,@지사명				AS	NVARCHAR(10)
,@지점명				AS	NVARCHAR(10)
,@지사수수료분급여부	AS	NVARCHAR(1)
,@K성적					AS	NUMERIC(18, 0)
,@변경여부				AS	NVARCHAR(1)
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

	IF @정산대상 = '1'
	 BEGIN
	  SET @정산대상 = 'T'
	 END
	ELSE IF @정산대상 = '0'
	 BEGIN
	  SET @정산대상 = 'F'
	 END
	ELSE
	 BEGIN
	    SET @MESSAGE = '오류가 발생하였습니다. 관리자에게 문의하세요.';
		RAISERROR(@MESSAGE, 16, -1);
		RETURN;
	 END

	IF @정산대상V4 = '1'
	 BEGIN
	  SET @정산대상V4 = 'T'
	 END
	ELSE IF @정산대상V4 = '0'
	 BEGIN
	  SET @정산대상V4 = 'F'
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
						FROM	FAV5_PREMIUM_PAYDATA_LONGSHORT
						WHERE	ACCYYMM = @마감년월
						AND		CD_BRANCH = @점포코드
						AND		NO_EMP = @사원코드
						AND		ISRCORPCD = @보험사코드
						AND		CONTACTNO = @증권번호
						--AND		PAIDTIMES = @회차
						AND		LONGSHORT_GB = @장단구분
						AND		CONTRACT_GB = @계약구분
						AND		SEQNO = @일련번호
					)

		--정산대상
		INSERT INTO FAV5_PREMIUM_PAYDATA_LONGSHORT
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
				,	NEXT_TIMES
				,	CONTRACT_ST
				,	PAY_METHOD
				,	INSUR_NAME
				,	BOJONG_CODE
				,	MON_PREMIUM
				,	ADT_PREMIUM
				,	ISR_CHARGE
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
				,	@점포코드
				,	@사원코드
				,	@보험사코드
				,	@증권번호
				,	@회차
				,	@장단구분
				,	@계약구분
				,	@사원명
				,	@계약일자
				,	CASE WHEN ISDATE(@계약일자) = 1 
					THEN DATEDIFF(mm, @계약일자, @마감년월 + '01') + 1
					ELSE 0
					END
				,	CASE WHEN
								CASE WHEN ISDATE(@계약일자) = 1 
								THEN DATEDIFF(mm, @계약일자, @마감년월 + '01') + 1
								ELSE ''
								END - CONVERT(SMALLINT, @회차) = 0
					THEN 'C1'
					ELSE 'D1'
					END
				,	@납입방법
				,	@상품명
				,	CASE WHEN @납입방법 = '일시납' AND @보종코드 <> '일시' THEN '일시' ELSE @보종코드 END
				,	@보험료
				,	@환산보험료
				,	@보험사지급액
				,	@지급타입
				,	@지급타입V4
				,	@정산대상
				,	@정산대상V4

				,	@NO_REGIST
				,	GETDATE()
				,	@NO_REGIST
				,	GETDATE()
				)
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
								CD_PAYTYPE <> @지급타입
							OR	YN_ACCOUNT <> @정산대상
								)
						)
			BEGIN
				UPDATE	FAV5_CONTRACT_PAYTYPE
				SET		CD_PAYTYPE	= @지급타입	--화면에서 수정한 타입으로 처리
				,		YN_ACCOUNT	= @정산대상
		
				,		NO_MODIFY	= @NO_REGIST
				,		DT_MODIFY	= GETDATE()
				FROM	FAV5_CONTRACT_PAYTYPE						PT
						--INNER JOIN	FAV5_PREMIUM_PAYDATA_LONGSHORT	PL	ON	PT.ISRCORPCD = PL.ISRCORPCD AND PT.CONTACTNO = PL.CONTACTNO
				--WHERE	PL.ISRCORPCD = @보험사코드
				--AND		PL.CONTACTNO = @증권번호
				--2015.03.23
				WHERE	PT.ISRCORPCD = @보험사코드
				AND		PT.CONTACTNO = @증권번호
				AND		(
						PT.CD_PAYTYPE <> @지급타입
					OR	PT.YN_ACCOUNT <> @정산대상
						)
				;
			END

			--보유계약 지급타입 업데이트
			IF EXISTS	(
						SELECT	1
						FROM	FAV4_CONTRACT_PAYTYPE
						WHERE	ISRCORPCD = @보험사코드
						AND		CONTACTNO = @증권번호
						AND		YN_ACCOUNT <> @정산대상V4
						)
			BEGIN
				UPDATE	FAV4_CONTRACT_PAYTYPE
				SET		YN_ACCOUNT	= @정산대상V4
		
				,		NO_MODIFY	= @NO_REGIST
				,		DT_MODIFY	= GETDATE()
				FROM	FAV4_CONTRACT_PAYTYPE						PT
				WHERE	PT.ISRCORPCD = @보험사코드
				AND		PT.CONTACTNO = @증권번호
				AND		PT.YN_ACCOUNT <> @정산대상V4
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
			--SET		PAIDMETHOD = PL.PAY_METHOD
			SET		OC.납입주기	= @납입방법

			,		OC.수정사원코드	= @NO_REGIST
			,		OC.수정일자	= GETDATE()

			FROM	계약마스터							OC
					--INNER JOIN	FAV5_PREMIUM_PAYDATA_LONGSHORT	PL
					--	ON	OC.ISRCORPCD = PL.ISRCORPCD AND OC.CONTACTNO = PL.CONTACTNO AND	OC.PAIDMETHOD <> PL.PAY_METHOD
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
			--SET		BOJONG_CODE = PL.BOJONG_CODE
			SET		OC.보종코드	= @보종코드

			,		OC.수정사원코드	= @NO_REGIST
			,		OC.수정일자	= GETDATE()

			FROM	계약마스터							OC
					--INNER JOIN	FAV5_PREMIUM_PAYDATA_LONGSHORT	PL
					--	ON	OC.ISRCORPCD = PL.ISRCORPCD AND OC.CONTACTNO = PL.CONTACTNO AND	OC.BOJONG_CODE <> PL.BOJONG_CODE
			--WHERE	PL.ISRCORPCD = @보험사코드
			--AND		PL.CONTACTNO = @증권번호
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
		--WHERE	PL.ISRCORPCD = @보험사코드
		--AND		PL.CONTACTNO = @증권번호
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
			--SET		CONVERTFEE = PL.ADT_PREMIUM
			SET		OC.총환산P	= @환산보험료

			,		OC.수정사원코드	= @NO_REGIST
			,		OC.수정일자	= GETDATE()

			FROM	계약마스터							OC
					--INNER JOIN	FAV5_PREMIUM_PAYDATA_LONGSHORT	PL
					--	ON	OC.ISRCORPCD = PL.ISRCORPCD AND OC.CONTACTNO = PL.CONTACTNO AND	OC.CONVERTFEE <> PL.ADT_PREMIUM
			--WHERE	PL.ISRCORPCD = @보험사코드
			--AND		PL.CONTACTNO = @증권번호
			----2015.03.18 라이나 제외
			--AND		PL.ISRCORPCD <> 'ISR114'
			WHERE	OC.보험사코드 = @보험사코드
			AND		OC.증권번호 = @증권번호
			AND		OC.총환산P <> @환산보험료
			--2015.03.18 라이나 제외
			AND		OC.보험사코드 <> 'ISR114'
			;
		END
				
		--보유계약 납방이 일시납인 경우 보종 '일시'로 업데이트
		IF EXISTS	(
					SELECT	1
					FROM	계약마스터
					WHERE	보험사코드 = @보험사코드
					AND		증권번호 = @증권번호
					AND		납입주기 = '일시납'
					AND		ISNULL(보종코드, '') <> '일시'
					)
		BEGIN
			UPDATE	OC
			SET		OC.보종코드 = '일시'
			FROM	계약마스터	OC
			WHERE	OC.보험사코드 = @보험사코드
			AND		OC.증권번호 = @증권번호
			AND		OC.납입주기 = '일시납'
			AND		ISNULL(OC.보종코드, '') <> '일시'
			;
		END
		/*********************************************************************************/
	
	--업데이트
	ELSE  
	BEGIN
		--정산대상
		UPDATE	FAV5_PREMIUM_PAYDATA_LONGSHORT
		SET		ADT_PREMIUM		= @환산보험료
		,		PAY_METHOD		= @납입방법
		,		BOJONG_CODE		= @보종코드
		--2015.12.23 수정가능하게
		,		PAIDTIMES		= @회차
		--2015.04.23
		--일시납인 경우 재계산
		--,		CMMPAY_RATE		=	
		,		CMMPAY_AMOUNT	=	CASE WHEN @보종코드 = '일시' OR @보종코드 = '일시납'
									THEN ISNULL(CMMPAY_RATE, 0) * ISNULL(ISR_CHARGE, 0)
									ELSE CMMPAY_AMOUNT
									END
		--,		ADDPAY_RATE		=
		,		ADDPAY_AMOUNT	=	CASE WHEN @보종코드 = '일시' OR @보종코드 = '일시납'
									THEN ISNULL(ADDPAY_RATE, 0) * ISNULL(ISR_CHARGE, 0)
									ELSE ADDPAY_AMOUNT
									END
		
		,		INSUR_NAME		= @상품명
		,		CD_PAYTYPE		= @지급타입
		,		CD_PAYTYPEV4	= @지급타입V4
		,		YN_TARGET		= @정산대상
		,		YN_TARGETV4		= @정산대상V4
		
		,		NO_MODIFY		= @NO_REGIST
		,		DT_MODIFY		= GETDATE()

		WHERE	ACCYYMM = @마감년월
		AND		CD_BRANCH = @점포코드
		AND		NO_EMP = @사원코드
		AND		ISRCORPCD = @보험사코드
		AND		CONTACTNO = @증권번호
		--AND		PAIDTIMES = @회차
		AND		LONGSHORT_GB = @장단구분
		AND		CONTRACT_GB = @계약구분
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
								CD_PAYTYPE <> @지급타입
							OR	YN_ACCOUNT <> @정산대상
								)
						)
			BEGIN
				UPDATE	PT
				SET		PT.CD_PAYTYPE	= @지급타입	--화면에서 수정한 타입으로 처리
				,		PT.YN_ACCOUNT	= @정산대상
		
				,		PT.NO_MODIFY	= @NO_REGIST
				,		PT.DT_MODIFY	= GETDATE()

				FROM	FAV5_CONTRACT_PAYTYPE						PT
						--INNER JOIN	FAV5_PREMIUM_PAYDATA_LONGSHORT	PL	WITH(NOLOCK)
						--	ON	PL.ACCYYMM = @마감년월 AND PT.ISRCORPCD = PL.ISRCORPCD AND PT.CONTACTNO = PL.CONTACTNO

				--WHERE	PL.SEQNO = @SEQNO
				--AND		PL.ACCYYMM = @마감년월
				--AND		PL.ISRCORPCD = @보험사코드
				--AND		PL.CONTACTNO = @증권번호

				--AND		PT.ISRCORPCD = @보험사코드
				--AND		PT.CONTACTNO = @증권번호
				----2015.03.20
				----AND		(
				----		PT.CD_PAYTYPE <> @지급타입
				----	OR	PT.YN_ACCOUNT <> @정산대상
				----		)
				WHERE	PT.ISRCORPCD = @보험사코드
				AND		PT.CONTACTNO = @증권번호
				--2015.03.23
				AND		(
						PT.CD_PAYTYPE <> @지급타입
					OR	PT.YN_ACCOUNT <> @정산대상
						)
				;
			END

			IF EXISTS	(
						SELECT	1
						FROM	FAV4_CONTRACT_PAYTYPE
						WHERE	ISRCORPCD = @보험사코드
						AND		CONTACTNO = @증권번호
						AND		YN_ACCOUNT <> @정산대상V4
						)
			BEGIN
				UPDATE	PT
				SET		PT.YN_ACCOUNT	= @정산대상V4
		
				,		PT.NO_MODIFY	= @NO_REGIST
				,		PT.DT_MODIFY	= GETDATE()

				FROM	FAV4_CONTRACT_PAYTYPE						PT

				WHERE	PT.ISRCORPCD = @보험사코드
				AND		PT.CONTACTNO = @증권번호
				--2015.03.23
				AND		PT.YN_ACCOUNT <> @정산대상V4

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

			--WHERE	PL.SEQNO = @SEQNO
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

			--WHERE	PL.SEQNO = @SEQNO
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
		--			ON	OC.CONTACTNO = PL.CONTACTNO AND	OC.INSURANCENM <> PL.INSUR_NAME
		--WHERE	PL.ACCYYMM = @마감년월
		--AND		PL.SEQNO = @SEQNO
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

			--WHERE	PL.SEQNO = @SEQNO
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
			AND		OC.총환산P <> @환산보험료
			--2015.03.18 라이나 제외
			AND		OC.보험사코드 <> 'ISR114'
			;
		END
				
		--보유계약 납방이 일시납인 경우 보종 '일시'로 업데이트
		IF EXISTS	(
					SELECT	1
					FROM	계약마스터
					WHERE	보험사코드 = @보험사코드
					AND		증권번호 = @증권번호
					AND		납입주기 = '일시납'
					AND		ISNULL(보종코드, '') <> '일시'
					)
		BEGIN
			UPDATE	OC
			SET		OC.보종코드 = '일시'
		
			,		OC.수정사원코드	= @NO_REGIST
			,		OC.수정일자	= GETDATE()

			FROM	계약마스터							OC
					--INNER JOIN	FAV5_PREMIUM_PAYDATA_LONGSHORT	PL	WITH(NOLOCK)
					--	ON	PL.ACCYYMM = @마감년월 AND OC.ISRCORPCD = PL.ISRCORPCD AND OC.CONTACTNO = PL.CONTACTNO

			--WHERE	PL.SEQNO = @SEQNO
			--AND		PL.ACCYYMM = @마감년월
			--AND		PL.ISRCORPCD = @보험사코드
			--AND		PL.CONTACTNO = @증권번호

			--AND		OC.ISRCORPCD = @보험사코드
			--AND		OC.CONTACTNO = @증권번호
			--AND		OC.PAIDMETHOD = '일시납'
			--AND		OC.BOJONG_CODE <> '일시'
			--2015.03.23
			WHERE	OC.보험사코드 = @보험사코드
			AND		OC.증권번호 = @증권번호
			AND		OC.납입주기 = '일시납'
			AND		ISNULL(OC.보종코드, '') <> '일시'
			;
		END
		/*********************************************************************************/

	END

	--지사버전 정산대상 업데이트
	IF @정산대상V4 IN ('T','F')
		BEGIN
			IF EXISTS	(
						SELECT	1
						FROM	FAV4_CONTRACT_PAYTYPE
						WHERE	CONTACTNO = @증권번호
						AND		ISRCORPCD = @보험사코드
						)
				BEGIN
					UPDATE	FAV4_CONTRACT_PAYTYPE
					SET		YN_ACCOUNT	= @정산대상V4
					,		NO_MODIFY	= @NO_REGIST
					,		DT_MODIFY	= GETDATE()
					WHERE	CONTACTNO	= @증권번호
					AND		ISRCORPCD	= @보험사코드
				END
			
			ELSE
				BEGIN
					--정산대상
					INSERT INTO FAV4_CONTRACT_PAYTYPE
							(	ISRCORPCD
							,	CONTACTNO
							,	CD_PAYTYPE
							,	YN_ACCOUNT
							,	NO_REGIST
							,	DT_REGIST
							,	NO_MODIFY
							,	DT_MODIFY
							)
					VALUES	(	@보험사코드
							,	@증권번호
							,	@지급타입V4
							,	@정산대상V4
							,	@NO_REGIST
							,	GETDATE()
							,	@NO_REGIST
							,	GETDATE()
							)
							;
				END
		END

	--IF @정산대상 = 'F'
	--BEGIN
	--	--정산대상
	--	DELETE
	--	FROM	FAV5_PREMIUM_PAYDATA_LONGSHORT
	--	WHERE	ACCYYMM = @마감년월
	--	AND		CD_BRANCH = @점포코드
	--	AND		NO_EMP = @사원코드
	--	AND		ISRCORPCD = @보험사코드
	--	AND		CONTACTNO = @증권번호
	--	AND		PAIDTIMES = @회차
	--	AND		LONGSHORT_GB = @장단구분
	--	AND		CONTRACT_GB = @계약구분
	--	AND		SEQNO = @일련번호
	--	;
	--END

			
END

