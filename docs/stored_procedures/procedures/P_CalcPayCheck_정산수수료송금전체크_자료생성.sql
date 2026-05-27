

CREATE PROC [dbo].[P_CalcPayCheck_정산수수료송금전체크_자료생성]
/*========================================================*/
-- 작성일	:	2014.01.17
-- 작성자	:	OH.J.S
-- 설명		:	정산수수료 송금전 체크 - 자동생성
-- 변경이력	:	2014.01.17	OH.J.S
--				지사단위 및 지점단위 결과 등록 추가
--				2014.02.07	OH.J.S
--				수수료출금등록 화면에서 추가 호출하고 있음
--				2016.05.25
--					본사보류금액 수정
--				2016.11.30
--					BR_HOLDOFFAMT FP지급보류로 용도변경
--					BO_HOLDOFFAMT 본사지급보류 추가
-- EXEC P_CalcPayCheck_정산수수료송금전체크_자료생성 '201701', 'ADMIN'
/*========================================================*/
 @ACCYYMM			AS	NVARCHAR(6)
,@NO_REGIST			AS	NVARCHAR(10)
AS

BEGIN
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON


	--지사단위
	BEGIN
		--임시테이블 생성
		IF Not EXISTS (SELECT name FROM  sysobjects WHERE  name = '#temp_table1' AND type = 'U')
		CREATE TABLE #temp_table1 (
		 ACCYYMM			NVARCHAR(6)
		,CD_DIVISION		NVARCHAR(10)
		,BR_HOLDOFFAMT		NUMERIC(18, 0)
		,BO_HOLDOFFAMT		NUMERIC(18, 0)
		,FP_SENDDATE		NVARCHAR(8)
		,BR_SENDDATE		NVARCHAR(8)
		,ETC_REMARK			NVARCHAR(50)
		)
		--송금일 임시 저장
		INSERT INTO #temp_table1
		SELECT	ACCYYMM
		,		CD_DIVISION
		,		BR_HOLDOFFAMT
		,		BO_HOLDOFFAMT
		,		FP_SENDDATE
		,		BR_SENDDATE
		,		ETC_REMARK
		FROM	FI_PREMIUM_ACCOUNT_CHECK
		WHERE	ACCYYMM = @ACCYYMM
		;

		--기등록건 삭제
		DELETE
		FROM	FI_PREMIUM_ACCOUNT_CHECK
		WHERE	ACCYYMM = @ACCYYMM
		;
			
		INSERT INTO	FI_PREMIUM_ACCOUNT_CHECK
		(	ACCYYMM
		,	CD_DIVISION
	
		,	BR_PREPAY
		,	BR_LASTPAY
		,	BR_PAYTOTAL
		,	FP_PAYTOTAL
		,	FP_SENDTOTAL
		,	SD_PAYTOTAL
		,	BR_HOLDOFFAMT
		,	BO_HOLDOFFAMT

		,	BR_BALANCE
		,	SD_BALANCE

		,	FP_SENDDATE
		,	BR_SENDDATE
		,	BR_ACCOUNTNUM
		,	BR_DEPOSITOR
		,	BR_BANKNM
		,	ETC_REMARK
	
		,	NO_REGIST
		,	DT_REGIST
		,	NO_MODIFY
		,	DT_MODIFY
		)
		SELECT	AA.ACCYYMM
		,		AA.CD_DIVISION
	
		,		AA.BR_PREPAY
		,		AA.BR_LASTPAY
		,		AA.BR_PAYTOTAL
		,		AA.FP_PAYTOTAL
		,		AA.FP_SENDTOTAL
		,		AA.SD_PAYTOTAL
		--,		0					AS BR_HOLDOFFAMT
		,		AA.BONSAHOLD_AMT	AS BR_HOLDOFFAMT
		,		0					AS BO_HOLDOFFAMT
	
		,		ISNULL(AA.BR_PAYTOTAL, 0) - ISNULL(AA.FP_PAYTOTAL, 0)
		--,		ISNULL(AA.BR_PAYTOTAL, 0) - ISNULL(AA.SD_PAYTOTAL, 0)
		--2016.05.24
		,		ISNULL(AA.BR_PAYTOTAL, 0) - ISNULL(AA.SD_PAYTOTAL, 0) - ISNULL(AA.BONSAHOLD_AMT, 0)

		,		''
		,		''
	
		,		BB.BR_ACCOUNTNUM
		,		BB.BR_DEPOSITOR
		,		BB.BR_BANKNM
		,		''
	
		,		@NO_REGIST
		,		GETDATE()
		,		@NO_REGIST
		,		GETDATE()
		FROM	(
				SELECT	PT.ACCYYMM
				,		PT.CD_DIVISION
			
				,		BR_PREPAY		= ISNULL(SUM(PT.BR_PREPAY), 0)
				,		BR_LASTPAY		= ISNULL(SUM(PT.BR_LASTPAY), 0)
				,		BR_PAYTOTAL		= ISNULL(SUM(PT.BR_PAYTOTAL), 0)
				,		FP_PAYTOTAL		= ISNULL(SUM(PT.FP_PAYTOTAL), 0)
				,		FP_SENDTOTAL	= ISNULL(SUM(PT.FP_SENDTOTAL), 0)
				,		SD_PAYTOTAL		= ISNULL(SUM(PT.SD_PAYTOTAL), 0)
				,		BONSAHOLD_AMT	= ISNULL(SUM(PT.BONSAHOLD_AMT), 0)
				
				FROM	(
						--지사정산(총괄)선지급액(개별지급)
						SELECT	PO.ACCYYMM
						,		CM.지사        as CD_DIVISION
					
						,		BR_PREPAY	=	ISNULL(SUM(PO.WAS_PAYMENT), 0)
						,		BR_LASTPAY	=	0
						,		BR_PAYTOTAL	=	0
						,		FP_PAYTOTAL	=	0
						,		FP_SENDTOTAL=	0
						,		SD_PAYTOTAL =	0
						--2016.05.25
						,		BONSAHOLD_AMT	= 0
						
						FROM	IS_PAYINGOUT					PO (NOLOCK)
						        LEFT OUTER JOIN 점포마스터		CM (NOLOCK)	ON	PO.CD_COMPANY = CM.점포코드
								/*
								LEFT OUTER JOIN IS_ACCCOMPANY	AC	ON	PO.CD_COMPANY = AC.CD_COMPANY
								LEFT OUTER JOIN OG_DEPT			BR	ON	AC.CD_DEPT = BR.CD_DEPT			--지점
								LEFT OUTER JOIN OG_DEPT			DV	ON	BR.CD_DIVISION = DV.CD_DEPT		--지사
								LEFT OUTER JOIN OG_DEPT			RG	ON	DV.CD_DIVISION = RG.CD_DEPT		--지역
								*/
						WHERE	PO.ACCYYMM = @ACCYYMM
						AND     CM.점포코드 not in ('0000000001','0000000010') 
						AND		PO.YN_SEND = 'B'	--개별송금
						GROUP BY PO.ACCYYMM, CM.지사
					
					
						UNION ALL
						--지사정산(총괄)지급전
						SELECT	PO.ACCYYMM
						,		CM.지사        CD_DIVISION
					
						,		BR_PREPAY	=	0
						,		BR_LASTPAY	=	ISNULL(SUM(PO.WAS_PAYMENT), 0)
						,		BR_PAYTOTAL	=	0
						,		FP_PAYTOTAL	=	0
						,		FP_SENDTOTAL=	0
						,		SD_PAYTOTAL =	0
						--2016.05.25
						,		BONSAHOLD_AMT	= 0
						
						FROM	IS_PAYINGOUT			PO (NOLOCK)
						LEFT OUTER JOIN 점포마스터		CM (NOLOCK)	ON	PO.CD_COMPANY = CM.점포코드

						WHERE	PO.ACCYYMM = @ACCYYMM
						AND     CM.점포코드 not in ('0000000001','0000000010') 
						AND		PO.YN_SEND = 'A'	--지급전
						GROUP BY PO.ACCYYMM, CM.지사
					
						UNION ALL
						--지사정산(총괄)미지급액
						SELECT	PO.ACCYYMM
						,		CM.지사       AS CD_DIVISION
					
						,		BR_PREPAY	=	0
						,		BR_LASTPAY	=	0
						,		BR_PAYTOTAL	=	ISNULL(SUM(PO.WAS_PAYMENT), 0)
						,		FP_PAYTOTAL	=	0
						,		FP_SENDTOTAL=	0
						,		SD_PAYTOTAL =	0
						--2016.05.25
						,		BONSAHOLD_AMT	= 0
						
						FROM	IS_PAYINGOUT					PO (NOLOCK)
								LEFT OUTER JOIN 점포마스터		CM (NOLOCK)	ON	PO.CD_COMPANY = CM.점포코드

						WHERE	PO.ACCYYMM = @ACCYYMM
						AND     CM.점포코드 not in ('0000000001','0000000010') 
						AND		PO.YN_SEND = 'C'	--일괄송금
						GROUP BY PO.ACCYYMM, CM.지사
					
						UNION ALL
						--FP수수료정산
						SELECT	PT.ACCYYMM
						,		CM.지사        AS CD_DIVISION
					
						,		BR_PREPAY	=	0
						,		BR_LASTPAY	=	0
						,		BR_PAYTOTAL	=	0
						,		FP_PAYTOTAL	=	ISNULL(SUM(PT.REALPAY_AMOUNT), 0)
						,		FP_SENDTOTAL=	0
						,		SD_PAYTOTAL =	0
						--2016.05.25
						,		BONSAHOLD_AMT	= 0
					
						FROM	FAV5_PREMIUM_PERSON_TOTAL		PT (NOLOCK)
								LEFT OUTER JOIN 사원마스터		HU (NOLOCK)	ON	PT.NO_EMP = HU.사원코드
								LEFT OUTER JOIN 점포마스터		CM (NOLOCK)	ON	PT.CD_BRANCH = CM.점포코드
						WHERE	PT.ACCYYMM = @ACCYYMM
						AND		HU.정산대상 = 'T'
						GROUP BY PT.ACCYYMM, CM.지사	
						HAVING ISNULL(SUM(PT.REALPAY_AMOUNT), 0) <> 0 

						UNION ALL
						--FP수수료정산(부치, 보류 제외)
						SELECT	PT.ACCYYMM
						,		CM.지사        AS CD_DIVISION
					
						,		BR_PREPAY	=	0
						,		BR_LASTPAY	=	0
						,		BR_PAYTOTAL	=	0
						,		FP_PAYTOTAL	=	0
						,		FP_SENDTOTAL=	ISNULL(SUM(PT.REALPAY_AMOUNT), 0)
						,		SD_PAYTOTAL =	0
						--2016.05.25
						,		BONSAHOLD_AMT	= 0
					
						FROM	FAV5_PREMIUM_PERSON_TOTAL		PT (NOLOCK)
								LEFT OUTER JOIN 사원마스터		HU (NOLOCK)	ON	PT.NO_EMP = HU.사원코드
								LEFT OUTER JOIN 점포마스터		CM (NOLOCK)	ON	PT.CD_BRANCH = CM.점포코드
								LEFT OUTER JOIN (
												SELECT	NO_EMP
												FROM	FAV5_ACCOUNT_HOLDING (NOLOCK)
												WHERE	ACCYYMM = @ACCYYMM
												AND		CD_APPROVE = 'T'
												)	HD
									ON	PT.NO_EMP = HD.NO_EMP

						WHERE	PT.ACCYYMM = @ACCYYMM
						AND		HU.정산대상 = 'T'
						AND		HD.NO_EMP IS NULL
						AND		PT.REALPAY_AMOUNT >= 0
						GROUP BY PT.ACCYYMM, CM.지사
						HAVING ISNULL(SUM(PT.REALPAY_AMOUNT), 0) > 0						 

						UNION ALL
						--송금요청파일
						SELECT	TF.ACCYYMM
						,		CM.지사      AS CD_DIVISION
					
						,		BR_PREPAY	=	0
						,		BR_LASTPAY	=	0
						,		BR_PAYTOTAL	=	0
						,		FP_PAYTOTAL	=	0
						,		FP_SENDTOTAL=	0
						--,		SD_PAYTOTAL =	ISNULL(SUM(TF.TRANSFER_AMT), 0)
						--2015.09.23
						,		SD_PAYTOTAL =	ISNULL(SUM(TF.PAY_AMOUNT), 0)
						--2016.05.25
						,		BONSAHOLD_AMT	=	ISNULL(SUM(TF.BONSAHOLD_AMT), 0)

						FROM	FI_FPPREMIUM_TRANSFER			TF (NOLOCK)
								LEFT OUTER JOIN 점포마스터		CM (NOLOCK)	ON	TF.CD_DEPT = CM.점포코드
						WHERE	1=1
						AND		TF.ACCYYMM = @ACCYYMM
						GROUP BY TF.ACCYYMM, CM.지사
						--HAVING ISNULL(SUM(TF.TRANSFER_AMT), 0) <> 0
						  
						)	PT
				GROUP BY PT.ACCYYMM, PT.CD_DIVISION
				)	AA
				LEFT OUTER JOIN (
								SELECT	CM.지사			AS CD_DIVISION
								,		CM.지사명
								,		AM.ACCOUNTNUM		AS BR_ACCOUNTNUM
								,		MIN(AM.DEPOSITOR)	AS BR_DEPOSITOR
								,		MIN(AM.BANKNM)		AS BR_BANKNM
								FROM	점포마스터V							CM
										LEFT OUTER JOIN 점포_계좌정보		CA	(NOLOCK) ON	CM.점포코드 = CA.CD_COMPANY
										LEFT OUTER JOIN 점포_계좌마스터		AM	(NOLOCK) ON	CA.ACCOUNTNUM = AM.ACCOUNTNUM
							
								WHERE	CM.직할여부 = 'T'
								AND		CA.ACC_ITEMCD = 'A01'	--수수료계좌
								AND		CM.지사 IS NOT NULL
								GROUP BY CM.지사, CM.지사명, AM.ACCOUNTNUM
								)	BB
					ON	AA.CD_DIVISION = BB.CD_DIVISION
		  WHERE	1=1
		    AND		AA.CD_DIVISION IS NOT NULL  ;
			 
		----송금일 업데이트
		--UPDATE	A
		--SET		A.BR_HOLDOFFAMT	= B.BR_HOLDOFFAMT
		--,		A.SD_BALANCE	= A.BR_PAYTOTAL - A.SD_PAYTOTAL - B.BR_HOLDOFFAMT
		--,		A.FP_SENDDATE	= B.FP_SENDDATE
		--,		A.BR_SENDDATE	= B.BR_SENDDATE
		--,		A.ETC_REMARK	= B.ETC_REMARK

		--FROM	FI_PREMIUM_ACCOUNT_CHECK	A
		--		INNER JOIN #temp_table1		B	ON	A.ACCYYMM = B.ACCYYMM AND A.CD_DIVISION = B.CD_DIVISION
		--;
		--2016.05.25
		--송금일 업데이트
		UPDATE	A
		SET		A.FP_SENDDATE	= B.FP_SENDDATE
		,		A.BR_SENDDATE	= B.BR_SENDDATE
		,		A.ETC_REMARK	= B.ETC_REMARK
		--2016.12.23
		,		A.BO_HOLDOFFAMT	= B.BO_HOLDOFFAMT
		,		A.SD_BALANCE	= A.BR_PAYTOTAL - A.SD_PAYTOTAL - A.BR_HOLDOFFAMT - B.BO_HOLDOFFAMT

		FROM	FI_PREMIUM_ACCOUNT_CHECK	A
				INNER JOIN #temp_table1		B	ON	A.ACCYYMM = B.ACCYYMM AND A.CD_DIVISION = B.CD_DIVISION
		;
	END

	--지점단위
	BEGIN
		--임시테이블 생성
		IF Not EXISTS (SELECT name FROM  sysobjects WHERE  name = '#temp_table1' AND type = 'U')
		CREATE TABLE #temp_table2 (
		 ACCYYMM			NVARCHAR(6)
		,CD_BRANCH			NVARCHAR(10)
		,BR_HOLDOFFAMT		NUMERIC(18, 0)
		,BO_HOLDOFFAMT		NUMERIC(18, 0)
		,FP_SENDDATE		NVARCHAR(8)
		,BR_SENDDATE		NVARCHAR(8)
		,ETC_REMARK			NVARCHAR(50)
		)
		--송금일 임시 저장
		INSERT INTO #temp_table2
		SELECT	ACCYYMM
		,		CD_BRANCH
		,		BR_HOLDOFFAMT
		,		BO_HOLDOFFAMT
		,		FP_SENDDATE
		,		BR_SENDDATE
		,		ETC_REMARK
		FROM	FI_BR_PREMIUM_ACCOUNT_CHECK
		WHERE	ACCYYMM = @ACCYYMM
		;

		--기등록건 삭제
		DELETE
		FROM	FI_BR_PREMIUM_ACCOUNT_CHECK
		WHERE	ACCYYMM = @ACCYYMM
		;
			
		INSERT INTO	FI_BR_PREMIUM_ACCOUNT_CHECK
		(	ACCYYMM
		,	CD_BRANCH
	
		,	BR_PAYTOTAL
		,	FP_PAYTOTAL
		,	FP_SENDTOTAL
		,	SD_PAYTOTAL
		,	BR_HOLDOFFAMT
		,	BO_HOLDOFFAMT

		,	BR_BALANCE
		,	SD_BALANCE

		,	FP_SENDDATE
		,	BR_SENDDATE

		,	BR_ACCOUNTNUM
		,	BR_DEPOSITOR
		,	BR_BANKNM
		,	ETC_REMARK
	
		,	NO_REGIST
		,	DT_REGIST
		,	NO_MODIFY
		,	DT_MODIFY
		)
		SELECT	AA.ACCYYMM
		,		AA.CD_BRANCH
	
		,		CASE WHEN CC.YN_BS = 'T'
				THEN ISNULL(CC.BR_PAYTOTAL, 0)
				ELSE ISNULL(AA.BR_PAYTOTAL, 0)
				END
		,		ISNULL(AA.FP_PAYTOTAL, 0)
		,		ISNULL(AA.FP_SENDTOTAL, 0)
		,		ISNULL(AA.SD_PAYTOTAL, 0)
		--,		0					AS BR_HOLDOFFAMT
		,		AA.BONSAHOLD_AMT	AS BR_HOLDOFFAMT
		,		0					AS BO_HOLDOFFAMT

		,		CASE WHEN CC.YN_BS = 'T'
				THEN ISNULL(CC.BR_PAYTOTAL, 0)
				ELSE ISNULL(AA.BR_PAYTOTAL, 0)
				END
				- ISNULL(AA.FP_PAYTOTAL, 0)
		--,		CASE WHEN CC.YN_BS = 'T'
		--		THEN ISNULL(CC.BR_PAYTOTAL, 0)
		--		ELSE ISNULL(AA.BR_PAYTOTAL, 0)
		--		END
		--		- ISNULL(AA.SD_PAYTOTAL, 0)
		--2016.05.24
		,		CASE WHEN CC.YN_BS = 'T'
				THEN ISNULL(CC.BR_PAYTOTAL, 0)
				ELSE ISNULL(AA.BR_PAYTOTAL, 0)
				END
				- ISNULL(AA.SD_PAYTOTAL, 0)
				- ISNULL(AA.BONSAHOLD_AMT, 0)

		,		''
		,		''
	
		,		BB.BR_ACCOUNTNUM
		,		BB.BR_DEPOSITOR
		,		BB.BR_BANKNM
		,		''
	
		,		@NO_REGIST
		,		GETDATE()
		,		@NO_REGIST
		,		GETDATE()
		FROM	(
				SELECT	PT.ACCYYMM
				,		PT.CD_BRANCH
			
				,		BR_PAYTOTAL		= ISNULL(SUM(PT.BR_PAYTOTAL), 0)
				,		FP_PAYTOTAL		= ISNULL(SUM(PT.FP_PAYTOTAL), 0)
				,		FP_SENDTOTAL	= ISNULL(SUM(PT.FP_SENDTOTAL), 0)
				,		SD_PAYTOTAL		= ISNULL(SUM(PT.SD_PAYTOTAL), 0)
				,		BONSAHOLD_AMT	= ISNULL(SUM(PT.BONSAHOLD_AMT), 0)
				
				FROM	(
						--지점단위 정산(총액)
						SELECT	PO.ACCYYMM
						,		PO.CD_BRANCH
					
						,		BR_PAYTOTAL	=	ISNULL(SUM(PO.SEND_AMOUNT), 0)
						,		FP_PAYTOTAL	=	0
						,		FP_SENDTOTAL=	0
						,		SD_PAYTOTAL =	0
						--2016.05.25
						,		BONSAHOLD_AMT	= 0
						
						FROM	BR_DIVISION_PREMIUM_ACCOUNT		PO (NOLOCK)

						WHERE	PO.ACCYYMM = @ACCYYMM
						AND		PO.CD_COMPANY not in ('0000000001','0000000010') 
						--AND		PO.CD_COMPANY <> 'AAAA'
						--AND     PO.CD_REGION <> 'A000001'
						GROUP BY PO.ACCYYMM, PO.CD_BRANCH
																
						UNION ALL

						--지점단위 FP수수료정산
						SELECT	PT.ACCYYMM
						,		CM.지점		AS CD_BRANCH
					
						,		BR_PAYTOTAL	=	0
						,		FP_PAYTOTAL	=	ISNULL(SUM(PT.REALPAY_AMOUNT), 0)
						,		FP_SENDTOTAL=	0
						,		SD_PAYTOTAL =	0
						--2016.05.25
						,		BONSAHOLD_AMT	= 0
					
						FROM	FAV5_PREMIUM_PERSON_TOTAL		PT (NOLOCK)
								LEFT OUTER JOIN 사원마스터		HU (NOLOCK)	ON	PT.NO_EMP = HU.사원코드
								LEFT OUTER JOIN 점포마스터		CM (NOLOCK)	ON	PT.CD_BRANCH = CM.점포코드

						WHERE	PT.ACCYYMM = @ACCYYMM
						AND		HU.정산대상 = 'T'
						GROUP BY PT.ACCYYMM,  CM.지점
						HAVING ISNULL(SUM(PT.REALPAY_AMOUNT), 0) <> 0
					 
						UNION ALL
						--FP수수료정산(부치, 보류 제외)
						SELECT	PT.ACCYYMM
						,		CM.지점		AS CD_BRANCH
					
						,		BR_PAYTOTAL	=	0
						,		FP_PAYTOTAL	=	0
						,		FP_SENDTOTAL=	ISNULL(SUM(PT.REALPAY_AMOUNT), 0)
						,		SD_PAYTOTAL =	0
						--2016.05.25
						,		BONSAHOLD_AMT	= 0
					
						FROM	FAV5_PREMIUM_PERSON_TOTAL		PT (NOLOCK)
								LEFT OUTER JOIN 사원마스터		HU (NOLOCK)	ON	PT.NO_EMP = HU.사원코드
								LEFT OUTER JOIN 점포마스터		CM (NOLOCK)	ON	PT.CD_BRANCH = CM.점포코드
								LEFT OUTER JOIN (
												SELECT	NO_EMP
												FROM	FAV5_ACCOUNT_HOLDING
												WHERE	ACCYYMM = @ACCYYMM
												AND		CD_APPROVE = 'T'
												)	HD
									ON	PT.NO_EMP = HD.NO_EMP

						WHERE	PT.ACCYYMM = @ACCYYMM
						AND		HU.정산대상 = 'T'
						AND		HD.NO_EMP IS NULL
						AND		PT.REALPAY_AMOUNT >= 0
						GROUP BY PT.ACCYYMM, CM.지점
						HAVING ISNULL(SUM(PT.REALPAY_AMOUNT), 0) > 0
 
						UNION ALL
						--지점단위 송금요청파일
						SELECT	TF.ACCYYMM
						,		CM.지점		AS CD_BRANCH
					
						,		BR_PAYTOTAL	=	0
						,		FP_PAYTOTAL	=	0
						,		FP_SENDTOTAL=	0
						--,		SD_PAYTOTAL =	ISNULL(SUM(TF.TRANSFER_AMT), 0)
						--2015.09.23
						,		SD_PAYTOTAL =	ISNULL(SUM(TF.PAY_AMOUNT), 0)
						--2016.05.25
						,		BONSAHOLD_AMT	=	ISNULL(SUM(TF.BONSAHOLD_AMT), 0)

						FROM	FI_FPPREMIUM_TRANSFER			TF (NOLOCK)
								LEFT OUTER JOIN 점포마스터		CM (NOLOCK)	ON	TF.CD_DEPT = CM.점포코드
						WHERE	1=1
						AND		TF.ACCYYMM = @ACCYYMM
						GROUP BY TF.ACCYYMM,  CM.지점
						--HAVING ISNULL(SUM(TF.TRANSFER_AMT), 0) <> 0
						)	PT
				GROUP BY PT.ACCYYMM, PT.CD_BRANCH
				)	AA
				LEFT OUTER JOIN (
								SELECT	CM.지점			AS CD_BRANCH
								,		MIN(AM.ACCOUNTNUM)	AS BR_ACCOUNTNUM
								,		MIN(AM.DEPOSITOR)	AS BR_DEPOSITOR
								,		MIN(AM.BANKNM)		AS BR_BANKNM
								FROM	점포_계좌정보					CA
										LEFT OUTER JOIN IS_ACCOUNTMASTER	AM (NOLOCK)	ON	CA.ACCOUNTNUM = AM.ACCOUNTNUM
										LEFT OUTER JOIN 점포마스터			CM (NOLOCK)	ON	CA.CD_COMPANY = CM.점포코드
										
								WHERE	CA.ACC_ITEMCD = 'A01'	--수수료계좌
								AND		CM.지점 IS NOT NULL
								GROUP BY CM.지점
								)	BB
					ON	AA.CD_BRANCH = BB.CD_BRANCH
				LEFT OUTER JOIN (
								SELECT	DD.ACCYYMM
								,		CM.지점						AS CD_BRANCH
								,		CM.직할여부						AS YN_BS
								,		ISNULL(SUM(DD.SEND_AMOUNT), 0)	AS BR_PAYTOTAL

								FROM	BR_DIVISION_DEDUCT_ACCOUNT		DD (NOLOCK)
										LEFT OUTER JOIN 점포마스터		CM (NOLOCK)	ON	DD.CD_COMPANY = CM.점포코드
								
								WHERE	1=1
								AND		DD.ACCYYMM = @ACCYYMM
								AND		CM.직할여부	= 'T'
								GROUP BY DD.ACCYYMM, CM.지점, CM.직할여부	
								)	CC
					ON	AA.CD_BRANCH = CC.CD_BRANCH
		WHERE	1=1
		AND		AA.CD_BRANCH IS NOT NULL
		;
		 


		----송금일 업데이트
		--UPDATE	A
		--SET		A.BR_HOLDOFFAMT	= B.BR_HOLDOFFAMT
		--,		A.SD_BALANCE	= A.BR_PAYTOTAL - A.SD_PAYTOTAL - B.BR_HOLDOFFAMT
		--,		A.FP_SENDDATE	= B.FP_SENDDATE
		--,		A.BR_SENDDATE	= B.BR_SENDDATE
		--,		A.ETC_REMARK	= B.ETC_REMARK

		--FROM	FI_BR_PREMIUM_ACCOUNT_CHECK	A
		--		INNER JOIN #temp_table2		B	ON	A.ACCYYMM = B.ACCYYMM AND A.CD_BRANCH = B.CD_BRANCH
		--;
		--2016.05.25
		--송금일 업데이트
		UPDATE	A
		SET		A.FP_SENDDATE	= B.FP_SENDDATE
		,		A.BR_SENDDATE	= B.BR_SENDDATE
		,		A.ETC_REMARK	= B.ETC_REMARK
		--2016.12.23
		,		A.BO_HOLDOFFAMT	= B.BO_HOLDOFFAMT
		,		A.SD_BALANCE	= A.BR_PAYTOTAL - A.SD_PAYTOTAL - A.BR_HOLDOFFAMT - B.BO_HOLDOFFAMT

		FROM	FI_BR_PREMIUM_ACCOUNT_CHECK	A
				INNER JOIN #temp_table2		B	ON	A.ACCYYMM = B.ACCYYMM AND A.CD_BRANCH = B.CD_BRANCH
		;
	END

END

