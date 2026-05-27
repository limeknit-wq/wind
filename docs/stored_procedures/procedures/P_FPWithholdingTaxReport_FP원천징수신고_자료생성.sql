-- =============================================
-- Author:		S.H.J
-- Create date: 2016.08.04
-- Description:	FP원천징수 신고

-- TAMS 프로시저 [USP_FAPremiumSecondeCalculateV5_Batch01]
--   P_FPWithholdingTaxReport_FP원천징수신고_자료생성  '201507','0000000211','' 
-- =============================================
CREATE PROCEDURE [dbo].[P_FPWithholdingTaxReport_FP원천징수신고_자료생성]
  @업적년월			AS NVARCHAR(6)
, @점포코드			AS NVARCHAR(10)

, @등록사원코드		AS NVARCHAR(10)

AS
BEGIN
	
	SET NOCOUNT ON;

    --임시테이블 생성
	IF Not EXISTS (SELECT name FROM  sysobjects WHERE  name = '#temp_table' AND type = 'U')
	CREATE TABLE #temp_table (  -- DROP TABLE #temp_table
	 ACCYYMM		NVARCHAR(6)
	,CD_BRANCH		NVARCHAR(10)
	,NO_EMP			NVARCHAR(10)
	,ADD_AMOUNT		NUMERIC(18, 0)
	,ADD_TAX		NUMERIC(18, 0)
	,GOD_AMOUNT		NUMERIC(18, 0)
	,GOD_TAX		NUMERIC(18, 0)
	--,RISKSUF_AMOUNT NUMERIC(18, 0)  -- 위험충당금  2016.08.24 추가.
	--,RISKSUF_TAX    NUMERIC(18, 0)  -- 위험충당금 세금
	--,RISKSUF_SACODE NVARCHAR(10)    -- 위험충당금 - 협회등록점포장코드
	)
	/*
	 -- 위험충당금 추출... 2016.08.24 KIC 추가..
	 SELECT A.CD_COMPANY 점포코드, 
			SUM(ISNULL(A.RESERVEAMOUNT,0)) + SUM(ISNULL(A.RESERVEAMOUNT1,0)) AS 위험충당금,
			MAX(B.협회등록지점장코드) 협회등록지점장코드 ,
			MAX(B.협회등록지점장명) 지점장명
	   into #tmp_위험충당금
	   FROM IS_PAYINGOUT A
			INNER JOIN 점포마스터 B ON A.CD_COMPANY = B.점포코드 
			INNER JOIN	F_ORG_TopDown_과거시점조직연동(@점포코드, @업적년월) CD ON A.CD_COMPANY = CD.점포코드
	  WHERE ACCYYMM = @업적년월
		AND CD_COMPANY <> '0000000001'  
	  GROUP BY CD_COMPANY 
	  */
	--수수료지급구분 임시 저장
	INSERT INTO #temp_table
	SELECT	AN.ACCYYMM
	,		AN.CD_BRANCH
	,		AN.NO_EMP
	,		AN.ADD_AMOUNT
	,		AN.ADD_TAX
	,		AN.GOD_AMOUNT
	,		AN.GOD_TAX
	--,       ISNULL(RK.위험충당금,0)
	--,       FLOOR(ISNULL(RK.위험충당금,0) * 0.033)
	--,       RK.협회등록지점장코드
	FROM	FAV5_PREMIUM_SECOND_PAY		AN
			INNER JOIN	F_ORG_TopDown_과거시점조직연동(@점포코드, @업적년월)
			 CD ON AN.CD_BRANCH = CD.점포코드
			--LEFT OUTER JOIN #tmp_위험충당금 RK ON AN.CD_BRANCH = RK.점포코드 AND AN.NO_EMP = RK.협회등록지점장코드
	WHERE	AN.ACCYYMM = @업적년월

	; 
   
 /*
    IF EXISTS(SELECT 'X' FROM #tmp_위험충당금 WHERE ISNULL(협회등록지점장코드,'') = '') BEGIN
	    Raiserror(' 협회등록지점장코드가 없는 지점이 있어서 자료 생성이 불가합니다....',16, -1, '', '', '')
		RETURN
	END
 */

	--ELSE BEGIN

			--기등록건 삭제
			DELETE	AN
			FROM	FAV5_PREMIUM_SECOND_PAY		AN
					INNER JOIN	F_ORG_TopDown_과거시점조직연동(@점포코드, @업적년월) CD ON AN.CD_BRANCH = CD.점포코드
			WHERE	AN.ACCYYMM = @업적년월
			;
			
			INSERT INTO	FAV5_PREMIUM_SECOND_PAY
			(	ACCYYMM
			,	CD_BRANCH
			,	NO_EMP
			,	NM_KORNAME
			,	NO_RES

			,	ACC_AMOUNT
			,	ACC_TAX
			,	ADD_NOTAX
			,	SND_AMOUNT

			,   RISKSUF_AMOUNT
			,   RISKSUF_TAX

			,	ADD_AMOUNT
			,	ADD_TAX
			,	GOD_AMOUNT
			,	GOD_TAX

			,	TOT_AMOUNT

			,	BIGODESC
	
			,	NO_REGIST
			,	DT_REGIST
			,	NO_MODIFY
			,	DT_MODIFY
			)
			--신고자료
			SELECT	TF.ACCYYMM
			,		TF.CD_DEPT
			,		TF.NO_EMP
			,		TF.NM_KORNAME
			,		ISNULL(CONVERT(nvarchar,HU.주민번호),'') AS 주민번호

			,		ISNULL(SUM(PT.ASSESSMENT), 0)						AS ACC_AMOUNT
			,		ISNULL(SUM(PT.TAX_AMOUNT), 0)						AS ACC_TAX
			,		ISNULL(SUM(PT.FREE_TOTAL), 0)						AS ADD_NOTAX
			,		ISNULL(SUM(TF.TRANSFER_AMT), 0)						AS SND_AMOUNT

			, 0
			, 0

			,		0
			,		0
			,		0
			,		0

			,		ISNULL(SUM(PT.ASSESSMENT), 0)						AS TOT_AMOUNT

			,		''
	
			,		@등록사원코드
			,		GETDATE()
			,		@등록사원코드
			,		GETDATE()

			FROM	FI_FPPREMIUM_TRANSFER						TF
					LEFT OUTER JOIN	FAV5_PREMIUM_PERSON_TOTAL	PT	ON	TF.ACCYYMM = PT.ACCYYMM AND TF.CD_DEPT = PT.CD_BRANCH AND TF.NO_EMP = PT.NO_EMP
					LEFT OUTER JOIN 사원마스터					HU	ON	TF.NO_EMP = HU.사원코드
					INNER JOIN		F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) CD ON TF.CD_DEPT = CD.점포코드
					--마감정보
					LEFT OUTER JOIN FI_TRANSFER_CLOSE		CS	ON	TF.ACCYYMM = CS.ACCYYMM AND TF.CD_DEPT = CS.CD_BRANCH

			        -- 사용인코드 있는 사람만..
					left outer join ( select 사원코드,max(사용인코드) 사용인코드 from 사원_사용인코드 (nolock) group by 사원코드 ) G on TF.NO_EMP = G.사원코드

			WHERE	1=1
			AND		TF.ACCYYMM = @업적년월
	        and     G.사원코드 is not null
			GROUP BY TF.ACCYYMM, TF.CD_DEPT, TF.NO_EMP, TF.NM_KORNAME , HU.주민번호

			--HAVING MAX(ISNULL(CS.YN_CLOSE, 'F')) = 'T'
			;

	
			--수수료지급구분 업데이트
			UPDATE	FAV5_PREMIUM_SECOND_PAY
			SET		ADD_AMOUNT		= B.ADD_AMOUNT
			,		ADD_TAX			= B.ADD_TAX
			,		GOD_AMOUNT		= B.GOD_AMOUNT
			,		GOD_TAX			= B.GOD_TAX
			--,   RISKSUF_AMOUNT      = B.RISKSUF_AMOUNT  -- 위험충당금
			--,   RISKSUF_TAX         = B.RISKSUF_TAX     -- 위험충당금TAX

			,		TOT_AMOUNT		= A.ACC_AMOUNT + B.ADD_AMOUNT + B.GOD_AMOUNT --+ b.RISKSUF_AMOUNT
			FROM	FAV5_PREMIUM_SECOND_PAY A
					INNER JOIN #temp_table B	ON	A.ACCYYMM = B.ACCYYMM AND A.CD_BRANCH = B.CD_BRANCH AND A.NO_EMP = B.NO_EMP
			;
	-- END
	
	
     
 -- 기존 수수료 자료가 없는 사원거 위험충당금만 신규등록. 2016.08.24 KIC 추가. //////////////////////////////////////////////////
/*
	INSERT INTO	FAV5_PREMIUM_SECOND_PAY
			(	ACCYYMM
			,	CD_BRANCH
			,	NO_EMP
			,	NM_KORNAME
			,	NO_RES

			,	ACC_AMOUNT
			,	ACC_TAX
			,	ADD_NOTAX
			,	SND_AMOUNT

			,   RISKSUF_AMOUNT
			,   RISKSUF_TAX

			,	ADD_AMOUNT
			,	ADD_TAX
			,	GOD_AMOUNT
			,	GOD_TAX

			,	TOT_AMOUNT

			,	BIGODESC
	
			,	NO_REGIST
			,	DT_REGIST
			,	NO_MODIFY
			,	DT_MODIFY
			)
	  SELECT @업적년월,A.점포코드,A.협회등록지점장코드,B.사원명,B.주민번호,0,0,0,0, ISNULL(A.위험충당금,0),FLOOR(ISNULL(A.위험충당금,0) * 0.033),
	         0,0,0,0,ISNULL(A.위험충당금,0) TOT_AMOUNT,'위험충당금 신규 등록' 
			 ,		@등록사원코드
			 ,		GETDATE()
			 ,		@등록사원코드
			 ,		GETDATE()
	    FROM #tmp_위험충당금 A 
	         INNER JOIN 사원마스터 B ON A.협회등록지점장코드 = B.사원코드
	   WHERE NOT EXISTS(SELECT 'X' FROM FAV5_PREMIUM_SECOND_PAY WHERE ACCYYMM = @업적년월 AND NO_EMP = A.협회등록지점장코드)
	   */
   --/////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
END


