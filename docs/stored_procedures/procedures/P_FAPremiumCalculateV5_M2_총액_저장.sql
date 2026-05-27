

CREATE PROC [dbo].[P_FAPremiumCalculateV5_M2_총액_저장]
/*========================================================*/
-- 작성일	:	2016.07.28
-- 작성자	:	BSPARK
-- 설명		:	FP수수료 정산 V5 - 총소득 저장
-- 변경이력	:
-- EXEC USP_FAPremiumCalculateV5_Save02_M2 '201601', '','','','',	'ADMIN'
-- EXEC P_FAPremiumCalculateV5_M2_총액_저장 '201601', '','','','',	'ADMIN'
/*========================================================*/
 @업적년월			AS	NVARCHAR(6)
,@점포코드			AS  NVARCHAR(10)
--,@본부코드			AS	NVARCHAR(10)
--,@지사코드			AS	NVARCHAR(10)
--,@지점코드			AS	NVARCHAR(10)
,@사원코드			AS	NVARCHAR(10)

,@등록사원코드			AS	NVARCHAR(10)
AS

DECLARE @MESSAGE			AS  NVARCHAR(200);

--출력문구 저장용
DECLARE	@FA_DEPTCD			AS	NVARCHAR(10)
,		@SENTENCE			AS	NVARCHAR(500)

,		@PRE_ACCYYMM		AS	NVARCHAR(6)
;

BEGIN
--교착상태가 발생하지 않기 위해 NOLOCK 설정
--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON


	--마감 여부 체크
	IF EXISTS	(
				SELECT	1
				FROM	FAV5_ACCOUNT_CLOSE	WITH(NOLOCK)
				WHERE	ACCYYMM = @업적년월
				AND		CD_BRANCH = @점포코드
				AND		YN_CLOSE = 'T'
				)
		BEGIN
			--SET @MESSAGE = '이미 마감되었거나 정산 기능이 활성화되지 않아 저장할 수 없습니다.';
			--RAISERROR(@MESSAGE, 16, -1);
			RETURN;
		END


/**********************************************************************************************************************/
--출력 문구 조회용 소속 및 등록 지사
/**********************************************************************************************************************/

	/*-------------------------------------------------------------------------*/
	--소속지점
	SET @FA_DEPTCD = '0000000001';
	
	--마지막 년월로 등록된 출력문구
	SELECT	@SENTENCE = SENTENCE
	FROM	FAV5_REPORT_SENTENCE	WITH(NOLOCK)
	WHERE	ACCYYMM =	(
						SELECT	MAX(ACCYYMM)
						FROM	FAV5_REPORT_SENTENCE
						WHERE	CD_DEPT = @FA_DEPTCD
						)
	AND		CD_DEPT =	@FA_DEPTCD
	;
	
	--전월
	SET	@PRE_ACCYYMM = CONVERT(NVARCHAR(6),DATEADD(MONTH, -1, CONVERT(DATETIME, @업적년월+'01', 112)), 112);
	/*-------------------------------------------------------------------------*/

/**********************************************************************************************************************/
-- 소득정산 총소득 등록
-- 1. 각 합계를 구하고 총액을 등록한다.
--		산출수수료 : 과세 산출수수료 합
--		수수료가감 : 과세 수수료가감 합
--		과세표준   : 산출수수료합 + 수수료가감합
--		세금 :	과세표준 - 소득세(원단위절사) - 주민세(원단위절사)
--				소득세 = 과세표준 * 0.03
--						 FLOOR(@ASSESSMENT * 0.03 / 10) * 10;
--				주민세 = 소득세 * 0.1
--						 FLOOR(@TAXAMT_SO * 0.1 / 10) * 10;
--		수수료가감(세후) : 비과세 수수료가감 합
--		실지급액 : 과세표준-세금 + 수수료가감(세후)
--
--		소득세 1000 이하면 세금 0원
--		과세표준금액 마이너스인 경우 세금 0 원 처리
/**********************************************************************************************************************/


/**********************************************************************************************************************/
-- 2. 총액 등록
/**********************************************************************************************************************/
	BEGIN
		--조건으로 검색된 사번만 삭제
		--DELETE	PT
		--FROM	FAV5_PREMIUM_PERSON_TOTAL	PT
		--		INNER JOIN	(
		--					SELECT	NO_EMP
		--					FROM	FAV5_PREMIUM_ACCITEM_RESULT		AR
		--							--시점별 조직에서
		--							LEFT OUTER JOIN OG_DEPT			BR	ON	AR.CD_BRANCH = BR.CD_DEPT
		--							LEFT OUTER JOIN OG_DEPT			DV	ON	BR.CD_DIVISION = DV.CD_DEPT
		--							LEFT OUTER JOIN OG_DEPT			RG	ON	DV.CD_DIVISION = RG.CD_DEPT
		--					WHERE	ACCYYMM = @ACCYYMM
		--					AND		CASE WHEN @CD_REGION = '' OR @CD_REGION = '%' THEN '1' ELSE RG.CD_DEPT END
		--						=	CASE WHEN @CD_REGION = '' OR @CD_REGION = '%' THEN '1' ELSE @CD_REGION END
								
		--					AND		CASE WHEN @CD_DIVISION = '' OR @CD_DIVISION = '%' THEN '1' ELSE DV.CD_DEPT END
		--						=	CASE WHEN @CD_DIVISION = '' OR @CD_DIVISION = '%' THEN '1' ELSE @CD_DIVISION END

		--					AND		CASE WHEN @CD_BRANCH = '' OR @CD_BRANCH = '%' THEN '1' ELSE BR.CD_DEPT END
		--						=	CASE WHEN @CD_BRANCH = '' OR @CD_BRANCH = '%' THEN '1' ELSE @CD_BRANCH END

		--					AND		CASE WHEN @NO_EMP = '' OR @NO_EMP = '%' THEN '1' ELSE AR.NO_EMP END
		--						=	CASE WHEN @NO_EMP = '' OR @NO_EMP = '%' THEN '1' ELSE @NO_EMP END
		--					)	AR	ON	PT.NO_EMP = AR.NO_EMP
		--WHERE	PT.ACCYYMM	= @ACCYYMM
		--;
	
		--2013.11.05	OH.J.S
		--정산된 수수료 항목이 없는 경우 CLEAR 안되어
		DELETE	PT
		FROM	FAV5_PREMIUM_PERSON_TOTAL			PT	WITH(NOLOCK)
				--현조직에서
				--LEFT OUTER JOIN 점포마스터			BR	WITH(NOLOCK)	ON	PT.CD_BRANCH = BR.점포코드
				--LEFT OUTER JOIN 점포마스터			DV	WITH(NOLOCK)	ON	BR.직상점포코드 = DV.점포코드
				--LEFT OUTER JOIN 점포마스터			RG	WITH(NOLOCK)	ON	DV.직상점포코드 = RG.점포코드
				--※선택한 조직으로 조회
				INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드, @업적년월) BB ON PT.CD_BRANCH = BB.점포코드

				--LEFT OUTER JOIN FAV5_ACCOUNT_BRANCH_CONFIG	BC	WITH(NOLOCK)	ON	PT.CD_BRANCH = BC.CD_DEPT

		WHERE	PT.ACCYYMM = @업적년월

		--AND		(len(@지점코드)=0 OR BR.점포코드 = @지점코드)

		AND		(len(@사원코드)=0 OR PT.NO_EMP = @사원코드)
		--2015.02.10
		--AND		ISNULL(BC.YN_ACCOUNT, 'T') = 'T'
		
		--AND		(len(@본부코드)=0 OR RG.점포코드 = @본부코드)
	
		--AND		(len(@지사코드)=0 OR DV.점포코드 = @지사코드)
		;
					
		INSERT INTO FAV5_PREMIUM_PERSON_TOTAL
				(	ACCYYMM
				,	CD_BRANCH
				,	NO_EMP
				
				,	PAY_TOTAL
				,	ADD_TOTAL
				,	ASSESSMENT
				,	TAX_AMOUNT
				,	FREE_TOTAL
				,	FORWARD_AMOUNT
				
				,	REALPAY_AMOUNT

				,	SENTENCE
				
				,	NO_REGIST
				,	DT_REGIST
				,	NO_MODIFY
				,	DT_MODIFY
				)
		SELECT	AR.ACCYYMM
		,       AR.점포코드   --,		AR.CD_BRANCH,
		,		AR.NO_EMP

		,		AR.TAXPAYSUM
		,		AR.TAXADDSUM
		,		AR.ASSESSMENT
		,		TAX_AMOUNT		=	CASE WHEN AR.ASSESSMENT < 0
									THEN	0
									ELSE	CASE WHEN AR.TAXAMT_SO <= 1000
											THEN 0
											ELSE AR.TAXAMT_SO
											END
									END
								+
									CASE WHEN AR.ASSESSMENT < 0
									THEN	0
									ELSE	CASE WHEN AR.TAXAMT_SO <= 1000
											THEN 0
											ELSE AR.TAXAMT_JU
											END
									END
		,		AR.FREE_TOTAL
		,		ISNULL(AR.FORWARD_AMOUNT, 0)
		
		,		REALPAY_AMOUNT	=	AR.ASSESSMENT
								-	(
									CASE WHEN AR.ASSESSMENT < 0
									THEN	0
									ELSE	CASE WHEN AR.TAXAMT_SO <= 1000
											THEN 0
											ELSE AR.TAXAMT_SO
											END
									END
									+
									CASE WHEN AR.ASSESSMENT < 0
									THEN	0
									ELSE	CASE WHEN AR.TAXAMT_SO <= 1000
											THEN 0
											ELSE AR.TAXAMT_JU
											END
									END
									)
								+	AR.FREE_TOTAL
								+	ISNULL(AR.FORWARD_AMOUNT, 0)

		,		@SENTENCE
				
		,		@등록사원코드
		,		GETDATE()
		,		@등록사원코드
		,		GETDATE()

		FROM	(
				SELECT	A.ACCYYMM
				,       A.점포코드 --,		A.CD_BRANCH
				,		A.NO_EMP
				
				,		ISNULL(SUM(A.TAXPAYSUM), 0)			AS TAXPAYSUM
				,		ISNULL(SUM(A.TAXADDSUM), 0)			AS TAXADDSUM
				,		ISNULL(SUM(A.ASSESSMENT), 0)		AS ASSESSMENT
				,		ISNULL(SUM(A.FREE_TOTAL), 0)		AS FREE_TOTAL
				,		ISNULL(SUM(A.FORWARD_AMOUNT), 0)	AS FORWARD_AMOUNT
				,		ISNULL(SUM(A.TAXAMT_SO), 0)			AS TAXAMT_SO
				,		ISNULL(SUM(A.TAXAMT_JU), 0)			AS TAXAMT_JU
				FROM	(
						SELECT	AR.ACCYYMM
						,       AA.점포코드 --,		AR.CD_BRANCH
						,		AR.NO_EMP

						,		TAXPAYSUM		= ISNULL(SUM(CASE WHEN AR.TAX_YN = 'T' THEN AR.CAL_AMOUNT ELSE 0 END), 0)
						,		TAXADDSUM		= ISNULL(SUM(CASE WHEN AR.TAX_YN = 'T' THEN AR.ADD_AMOUNT ELSE 0 END), 0)
						,		ASSESSMENT		= ISNULL(SUM(CASE WHEN AR.TAX_YN = 'T' THEN AR.CAL_AMOUNT + AR.ADD_AMOUNT ELSE 0 END), 0)
						,		FREE_TOTAL		= ISNULL(SUM(CASE WHEN AR.TAX_YN = 'F' THEN AR.CAL_AMOUNT + AR.ADD_AMOUNT ELSE 0 END), 0)	
						,		FORWARD_AMOUNT	= 0
						,		TAXAMT_SO		= FLOOR(ISNULL(SUM(CASE WHEN AR.TAX_YN = 'T' THEN AR.CAL_AMOUNT + AR.ADD_AMOUNT ELSE 0 END), 0) * 0.03 / 10) * 10
						,		TAXAMT_JU		= FLOOR((FLOOR(ISNULL(SUM(CASE WHEN AR.TAX_YN = 'T' THEN AR.CAL_AMOUNT + AR.ADD_AMOUNT ELSE 0 END), 0) * 0.03 / 10) * 10) * 0.1 / 10) * 10
						
						FROM	FAV5_PREMIUM_ACCITEM_RESULT		AR	WITH(NOLOCK)
								--현 조직에서
								--LEFT OUTER JOIN 점포마스터			BR	WITH(NOLOCK)	ON	AR.CD_BRANCH = BR.점포코드
								--LEFT OUTER JOIN 점포마스터			DV	WITH(NOLOCK)	ON	BR.직상점포코드 = DV.점포코드
								--LEFT OUTER JOIN 점포마스터			RG	WITH(NOLOCK)	ON	DV.직상점포코드 = RG.점포코드

								--(기존 로직임 : 변경이유 홍길동 사원이 A지점, B지점 2개의 수수료항목이 존재하면 지점(점포)단위로 GROUP 하면 안됨)
								-- 사원코드로 GROUP 처리 해야 함 (※2017.02.27 백성흠 추가)
								---------------------------------------------------------------------------------------------//시작
								--※선택한 조직으로 조회  
								--INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드, @업적년월) BB ON AR.CD_BRANCH = BB.점포코드
								                                
                               INNER JOIN 사원점포변경이력_시점별V	AA	(NOLOCK) ON (@업적년월 BETWEEN AA.시작년월 AND AA.종료년월) AND AR.NO_EMP = AA.사원코드
                               INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드, @업적년월) BB ON AA.점포코드 = BB.점포코드	
								---------------------------------------------------------------------------------------------//끝

						WHERE	AR.ACCYYMM = @업적년월
						
						--AND		(len(@지점코드)=0 OR AR.CD_BRANCH = @지점코드)

						AND		(len(@사원코드)=0 OR AR.NO_EMP = @사원코드)

						--AND		(len(@본부코드)=0 OR RG.점포코드 = @본부코드)
	
						--AND		(len(@지사코드)=0 OR DV.점포코드 = @지사코드)

						GROUP BY AR.ACCYYMM, AA.점포코드, AR.NO_EMP
--2014.01.23 임시 주석						
						--UNION ALL
						----전월 부치
						--SELECT	@ACCYYMM			AS ACCYYMM
						--,		CD_BRANCH
						--,		NO_EMP
						
						--,		0					AS TAXPAYSUM
						--,		0					AS TAXADDSUM
						--,		0					AS ASSESSMENT
						--,		0					AS FREE_TOTAL
						--,		REALPAY_AMOUNT		AS FORWARD_AMOUNT
						--,		0					AS TAXAMT_SO
						--,		0					AS TAXAMT_JU
						--FROM	FAV5_PREMIUM_PERSON_TOTAL
						--WHERE	ACCYYMM = @PRE_ACCYYMM
						--AND		REALPAY_AMOUNT < 0
						)	A
				GROUP BY A.ACCYYMM, A.점포코드, A.NO_EMP
				)								AR
				--현 조직에서
				--LEFT OUTER JOIN 점포마스터			BR	WITH(NOLOCK)	ON	AR.CD_BRANCH = BR.점포코드
				--LEFT OUTER JOIN 점포마스터			DV	WITH(NOLOCK)	ON	BR.직상점포코드 = DV.점포코드
				--LEFT OUTER JOIN 점포마스터			RG	WITH(NOLOCK)	ON	DV.직상점포코드 = RG.점포코드
				
				--※선택한 조직으로 조회
				--INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드, @업적년월) BB ON AR.CD_BRANCH = BB.점포코드  --위쪽에서 조직조건을 사용했으므로 여기서는 필요없음.

				--2015.02.10 정산대상 점포
				--LEFT OUTER JOIN FAV5_ACCOUNT_BRANCH_CONFIG	BC	WITH(NOLOCK)	ON	AR.CD_BRANCH = BC.CD_DEPT

		WHERE	AR.ACCYYMM = @업적년월
		--2015.02.10
		--AND		ISNULL(BC.YN_ACCOUNT, 'T') = 'T'

		--AND		(len(@지점코드)=0 OR BR.점포코드 = @지점코드)

		AND		(len(@사원코드)=0 OR AR.NO_EMP = @사원코드)

		--AND		(len(@본부코드)=0 OR RG.점포코드 = @본부코드)

		--AND		(len(@지사코드)=0 OR DV.점포코드 = @지사코드)
		;
	END

END

