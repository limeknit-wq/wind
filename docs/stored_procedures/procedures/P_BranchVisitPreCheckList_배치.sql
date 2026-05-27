

CREATE PROC [dbo].[P_BranchVisitPreCheckList_배치]
/*========================================================*/
-- 작성일	:	2016.06.28
-- 작성자	:	
-- 설명		:	점포방문체크리스트 - 자료생성
-- 변경이력	:	2015.12.21
--				민원현황 조회 추가
-- EXEC P_BranchVisitPreCheckList_배치 '201511'	,'20151228'		,'20150801','20151031'	,'201508','201510'	,'201511'	,'201511'	,'S'	,'ADMIN'
/*========================================================*/
 @B_EACCYYMM			AS	NVARCHAR(6)		--점포입보 기준년월

,@J_EDATE				AS	NVARCHAR(8)		--재적 기준년월

,@U_SDATE				AS	NVARCHAR(8)		--유실적기간
,@U_EDATE				AS	NVARCHAR(8)		--유실적기간

,@S_SACCYYMM			AS	NVARCHAR(6)		--수수료기간월
,@S_EACCYYMM			AS	NVARCHAR(6)		--수수료기간월

,@R_EACCYYMM			AS	NVARCHAR(6)		--유지율 기준년월

,@C_EACCYYMM			AS	NVARCHAR(6)		--수금율 기준년월

,@RECEIVE_STS			AS	NVARCHAR(10)	--접수정산

,@NO_REGIST				AS	NVARCHAR(10)
AS

DECLARE	@CUR_DATE		AS	NVARCHAR(8)
,		@UMON_CNT		AS	INT
,		@SMON_CNT		AS	INT

,		@CUR_MON_S		AS	NVARCHAR(8)
,		@CUR_MON_E		AS	NVARCHAR(8)
;

BEGIN
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON;


	SET	@CUR_DATE = CONVERT(NVARCHAR(8), GETDATE(), 112);
	SET @B_EACCYYMM = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, -1, CONVERT(DATETIME, @B_EACCYYMM + '01')), 112), 1, 6);

	SET	@UMON_CNT = DATEDIFF(MONTH	, CONVERT(DATETIME, @U_SDATE, 120), CONVERT(DATETIME, @U_EDATE, 120)) + 1;
	SET	@SMON_CNT = DATEDIFF(MONTH	, CONVERT(DATETIME, @S_SACCYYMM+'01', 120), CONVERT(DATETIME, @S_EACCYYMM+'01', 120)) + 1;


	--임시테이블 생성
	IF Not EXISTS (SELECT name FROM  sysobjects WHERE  name = '#temp_table' AND type = 'U')
	CREATE TABLE #temp_table (
	 CD_BRANCH		NVARCHAR(10)
	,AD_F01			NVARCHAR(10)
	,AD_F02			NVARCHAR(10)
	,AD_F03			NVARCHAR(10)
	,AD_F04			NVARCHAR(50)
	,AF_01			numeric(18, 0)
	,AF_02			numeric(18, 0)
	--,IF_01			smallint
	,IF_02			smallint
	--,IF_03			smallint
	,JF_02			smallint
	)
	--수수료지급구분 임시 저장
	INSERT INTO #temp_table
	SELECT	GT.CD_BRANCH
	,		GT.AD_F01
	,		GT.AD_F02
	,		GT.AD_F03
	,		GT.AD_F04
	,		GT.AF_01
	,		GT.AF_02
	--,		GT.IF_01
	,		GT.IF_02
	--,		GT.IF_03
	,		GT.JF_02
	FROM	RK_VISIT_PRECHECK			GT
	;

	--기등록건 삭제
	DELETE	GT
	FROM	RK_VISIT_PRECHECK			GT
	;
			
	INSERT INTO	RK_VISIT_PRECHECK
	(	CD_BRANCH		--지점

	,	GB_COMPANY		--점포유형
	,	OUT_COMPANY		--도입점포
	,	DT_BIRTH		--탐스개설일자
	,	SALES_MON		--영업차월
	,	DT_OPEN			--협회신고일자
	,	CD_RISKTYPE		--관심등급

	,	AD_F01			--판정등급확정
	,	AD_F02			--판정등급점검자
	,	AD_F03			--판정등급본부장
	,	AD_F04			--본부장의견
	,	AF_01			--사고금액발생액
	,	AF_02			--사고금액잔액
	--,	BF_01			--점포장실대표
	,	BF_02			--점포장협회
	,	CF_01			--임차원수사
	,	DF_01			--점포입보확정액
	,	DF_02			--점포입보입보액
	,	DF_03			--점포입보과부족
	,	EF_01			--총무재적
	,	EF_02			--총무재적중4대보험
	,	EF_03			--총무재적중미보험
	,	EF_04			--총무재적중협회등록
	,	EF_05			--총무재적중협회미등록
	,	FF_01			--재적전체
	,	FF_02			--재적관리자
	,	FF_03			--재적FP
	,	GF_01			--유실적전체
	,	GF_02			--유실적관리자
	,	GF_03			--유실적FP
	,	HF_01			--월납P평균
	,	HF_02			--수수료평균
	,	HF_03			--2~13유지율(2연체기준)전월유지율
	,	HF_04			--2~13유지율(2연체기준)당월유지율
	,	HF_05			--수금실적
	,	HF_06			--수금율
	,	IF_01			--민원발생금감원
	,	IF_02			--민원발생원수사
	,	IF_03			--민원발생본사
	,	JF_01			--전산보유탐스
	,	JF_02			--전산보유점검수량

	,	NO_REGIST
	,	DT_REGIST
	,	NO_MODIFY
	,	DT_MODIFY
	)
	SELECT	CD_BRANCH	=	AC.점포코드

	,		GB_COMPANY	=	S1.NM_CODE
	,		OUT_COMPANY	=	DD.점포명
	,		DT_BIRTH	=	AC.설립승인일
	,		SALES_MON	=	(
							CASE WHEN ISDATE(AC.설립승인일) = 1 
							THEN DATEDIFF(MONTH	, CONVERT(DATETIME, SUBSTRING(AC.설립승인일, 1, 4) + '-' + SUBSTRING(AC.설립승인일, 5, 2) + '-' + SUBSTRING(AC.설립승인일, 7, 2), 120)
												, CONVERT(DATETIME, @CUR_DATE, 120)
												) + 1
							ELSE 0
							END)
	,		DT_OPEN		=	AC.협회신고일
	,		CD_RISKTYPE	=	S2.NM_CODE

	,		AD_F01		=	''
	,		AD_F02		=	''
	,		AD_F03		=	''
	,		AD_F04		=	''

	,		RD.AF_01
	,		RD.AF_02

	--,		BF_01		=	AC.NM_CHIEF
	,		BF_02		=	AC.협회등록지점장명

	,		CF_01		=	CASE WHEN ISNULL(LS.YN_LEASE, 'F') = 'T'
							THEN ISNULL(LS.ISRCORPNM, '')
							ELSE ''
							END

	,		RD.DF_01
	,		RD.DF_02
	,		RD.DF_03

	,		RD.EF_01
	,		RD.EF_02
	,		RD.EF_03
	,		RD.EF_04
	,		RD.EF_05

	,		RD.FF_01
	,		RD.FF_02
	,		RD.FF_03

	,		RD.GF_01
	,		RD.GF_02
	,		RD.GF_03

	,		RD.HF_01
	,		RD.HF_02
	,		RD.HF_03
	,		RD.HF_04

	,		RD.HF_05
	,		RD.HF_06

	,		RD.IF_01
	,		RD.IF_02
	,		RD.IF_03

	,		RD.JF_01
	,		RD.JF_02

	,		@NO_REGIST
	,		GETDATE()
	,		@NO_REGIST
	,		GETDATE()

	FROM	점포마스터						AC		-- select * from 점포마스터
			--도입지사정보
			LEFT OUTER JOIN 점포마스터		DA	ON	AC.도입점포코드 = DA.점포코드		-- select * from 점포마스터
			--LEFT OUTER JOIN 점포마스터	DB	ON	DA.점포코드 = DB.점포코드
			LEFT OUTER JOIN 점포마스터		DD	ON	DA.직상점포코드 = DD.점포코드
			------------------------------------------------------------------------------
			--피도입(점포)정보
			--LEFT OUTER JOIN 점포마스터		BR	ON	AC.점포코드 = BR.점포코드
			LEFT OUTER JOIN 점포마스터		DV	ON	AC.직상점포코드 = DV.점포코드
			LEFT OUTER JOIN 점포마스터		RG	ON	DV.직상점포코드 = RG.점포코드
			--공통코드
			LEFT OUTER JOIN SY_HRCODE		S1	ON	S1.CL_CODE = 'IS21' AND AC.점포구분 = S1.CD_CODE
			LEFT OUTER JOIN SY_HRCODE		S2	ON	S2.CL_CODE = 'IS159' AND AC.점포유형 = S2.CD_CODE
			
			------------------------------------------------------------------------------
			--임차정보
			LEFT OUTER JOIN	(
							SELECT	점포코드
							,		MAX(S1.NM_CODE)		AS ISRCORPNM
							,		'T'					AS YN_LEASE
							,		MAX(임차상태)		AS STS_LEASE
							FROM	점포_임차정보		LS		-- select * from IS_ISRCORPBRANCHLEASE	r
									LEFT OUTER JOIN SY_HRCODE	S1	ON	S1.CL_CODE = 'IS01' AND LS.보험사코드 = S1.CD_CODE
							WHERE	임차상태 = 'A'
							GROUP BY 점포코드
							)				LS	ON	AC.점포코드 = LS.점포코드
			--본부장
			LEFT OUTER JOIN	(
							SELECT	RG.점포코드			AS CD_REGION
							,		MAX(HU.사원명)		AS NM_KORNAME
							FROM	사원마스터					HU
									LEFT OUTER JOIN SY_SYSUSER		SY	ON	HU.사원코드 = SY.NO_EMP
									LEFT OUTER JOIN 점포마스터		BR	ON	HU.점포코드 = BR.점포코드
									LEFT OUTER JOIN 점포마스터		DV	ON	BR.직상점포코드 = DV.점포코드
									LEFT OUTER JOIN 점포마스터		RG	ON	DV.직상점포코드 = RG.점포코드
							WHERE	ISNULL(HU.퇴직여부, 'F') = 'F'
							AND		SY.CD_AUTHORITY = 'B00'
							GROUP BY RG.점포코드
							)	BC	ON	RG.점포코드 = BC.CD_REGION
			--
			LEFT OUTER JOIN	(
							SELECT	SS.CD_DEPT
							,		AF_01	=	SUM(SS.AF_01)
							,		AF_02	=	SUM(SS.AF_02)

							,		DF_01	=	SUM(SS.DF_01)
							,		DF_02	=	SUM(SS.DF_02)
							,		DF_03	=	SUM(SS.DF_03)

							,		EF_01	=	SUM(SS.EF_01)
							,		EF_02	=	SUM(SS.EF_02)
							,		EF_03	=	SUM(SS.EF_03)
							,		EF_04	=	SUM(SS.EF_04)
							,		EF_05	=	SUM(SS.EF_05)

							,		FF_01	=	SUM(SS.FF_01)
							,		FF_02	=	SUM(SS.FF_02)
							,		FF_03	=	SUM(SS.FF_03)

							,		GF_01	=	SUM(SS.GF_01)
							,		GF_02	=	SUM(SS.GF_02)
							,		GF_03	=	SUM(SS.GF_03)

							,		HF_01	=	SUM(SS.HF_01)
							,		HF_02	=	SUM(SS.HF_02)
							,		HF_03	=	SUM(SS.HF_03)
							,		HF_04	=	SUM(SS.HF_04)

							,		HF_05	=	SUM(SS.HF_05)
							,		HF_06	=	SUM(SS.HF_06)

							,		IF_01	=	SUM(SS.IF_01)
							,		IF_02	=	SUM(SS.IF_02)
							,		IF_03	=	SUM(SS.IF_03)

							,		JF_01	=	SUM(SS.JF_01)
							,		JF_02	=	SUM(SS.JF_02)

							FROM	(
									--점포입보
									SELECT	CD_DEPT		=	AA.점포코드
									,		AF_01		=	0	--사고금액발생액
									,		AF_02		=	0	--사고금액잔액

									,		DF_01		=	ISNULL(SUM(AA.확정액3분의1), 0)		--점포입보확정액
									,		DF_02		=	ISNULL(SUM(AA.입보총액), 0)			--점포입보입보액
									,		DF_03		=	ISNULL(SUM(AA.과부족3분의1), 0)	--점포입보과부족

									,		EF_01		=	0	--총무재적
									,		EF_02		=	0	--총무재적중4대보험
									,		EF_03		=	0	--총무재적중미보험
									,		EF_04		=	0	--총무재적중협회등록
									,		EF_05		=	0	--총무재적중협회미등록

									,		FF_01		=	0	--재적 전체
									,		FF_02		=	0	--재적 관리자
									,		FF_03		=	0	--재적 FP

									,		GF_01		=	0	--유실적 전체
									,		GF_02		=	0	--유실적 관리자
									,		GF_03		=	0	--유실적 FP

									,		HF_01		=	0	--월납P평균
									,		HF_02		=	0	--수수료평균
									,		HF_03		=	0	--2~13유지율(2연체기준)전월유지율
									,		HF_04		=	0	--2~13유지율(2연체기준)당월유지율

									,		HF_05		=	0	--수금실적
									,		HF_06		=	0	--수금율

									,		IF_01		=	0	--민원발생금감원
									,		IF_02		=	0	--민원발생원수사
									,		IF_03		=	0	--민원발생본사

									,		JF_01		=	0	--전산보유탐스
									,		JF_02		=	0	--전산보유점검수량

									FROM	BR_GUARANTEE_SHORTS_BRANCH_VER3		AA		-- select * from BR_GUARANTEE_SHORTS_BRANCH_VER3
									WHERE	AA.업적년월 = @B_EACCYYMM
									GROUP BY AA.점포코드

									UNION ALL
									--재적(총무만, 전체, 관리자, FP)
									SELECT	AA.CD_DEPT
									,		AF_01		=	0	--사고금액발생액
									,		AF_02		=	0	--사고금액잔액

									,		DF_01		=	0	--점포입보확정액
									,		DF_02		=	0	--점포입보입보액
									,		DF_03		=	0	--점포입보과부족

									,		EF_01		=	COUNT(DISTINCT AA.NO_EMP)	--총무재적
									,		EF_02		=	COUNT(DISTINCT	(
																	CASE WHEN	ISNULL(HD.사대보험가입여부, 'F') = 'T'		-- select * from 사원_상세1
																	THEN AA.NO_EMP ELSE NULL
																	END
																	))	--총무재적중4대보험
									,		EF_03		=	COUNT(DISTINCT	(
																	CASE WHEN	ISNULL(HD.사대보험가입여부, 'F') = 'F'
																	THEN AA.NO_EMP ELSE NULL
																	END
																	))	--총무재적중미보험
									,		EF_04		=	COUNT(DISTINCT	(
																	CASE WHEN	SR.NO_EMP IS NOT NULL
																	THEN AA.NO_EMP ELSE NULL
																	END
																	))	--총무재적중협회등록
									,		EF_05		=	COUNT(DISTINCT	(
																	CASE WHEN	SR.NO_EMP IS NULL
																	THEN AA.NO_EMP ELSE NULL
																	END
																	))	--총무재적중협회미등록

									,		FF_01		=	0	--재적 전체
									,		FF_02		=	0	--재적 관리자
									,		FF_03		=	0	--재적 FP

									,		GF_01		=	0	--유실적 전체
									,		GF_02		=	0	--유실적 관리자
									,		GF_03		=	0	--유실적 FP

									,		HF_01		=	0	--월납P평균
									,		HF_02		=	0	--수수료평균
									,		HF_03		=	0	--2~13유지율(2연체기준)전월유지율
									,		HF_04		=	0	--2~13유지율(2연체기준)당월유지율

									,		HF_05		=	0	--수금실적
									,		HF_06		=	0	--수금율

									,		IF_01		=	0	--민원발생금감원
									,		IF_02		=	0	--민원발생원수사
									,		IF_03		=	0	--민원발생본사

									,		JF_01		=	0	--전산보유탐스
									,		JF_02		=	0	--전산보유점검수량


									FROM	DBO.[UFN_GET_ENROLLMENT_WITH_사용인코드_총무](@J_EDATE)	AA
											--생손보협회 SELECT * FROM UFN_GET_HU_SOCIETY_ENTRY_ERASURE('204846','','')
											LEFT OUTER JOIN UFN_GET_HU_협회_등록_말소('','','')  SR  ON  AA.NO_EMP = SR.NO_EMP
											
											LEFT OUTER JOIN 사원마스터	HU	ON	AA.NO_EMP = HU.사원코드
											LEFT OUTER JOIN 사원_상세1	HD	ON	HU.사원코드 = HD.사원코드

									GROUP BY AA.CD_DEPT

									UNION ALL
									--재적(총무외, 전체, 관리자, FP)
									SELECT	AA.CD_DEPT
									,		AF_01		=	0	--사고금액발생액
									,		AF_02		=	0	--사고금액잔액

									,		DF_01		=	0	--점포입보확정액
									,		DF_02		=	0	--점포입보입보액
									,		DF_03		=	0	--점포입보과부족

									,		EF_01		=	0	--총무재적
									,		EF_02		=	0	--총무재적중4대보험
									,		EF_03		=	0	--총무재적중미보험
									,		EF_04		=	0	--총무재적중협회등록
									,		EF_05		=	0	--총무재적중협회미등록

									,		FF_01		=	COUNT(DISTINCT AA.NO_EMP)	--재적 전체
									,		FF_02		=	COUNT(DISTINCT	(
																	CASE WHEN HU.직책코드 NOT IN ('F00','F01')
																	THEN AA.NO_EMP ELSE NULL
																	END
																	))	--재적 관리자
									,		FF_03		=	COUNT(DISTINCT	(
																	CASE WHEN HU.직책코드 IN ('F00','F01')
																	THEN AA.NO_EMP ELSE NULL
																	END
																	))	--재적 FP

									,		GF_01		=	0	--유실적 전체
									,		GF_02		=	0	--유실적 관리자
									,		GF_03		=	0	--유실적 FP

									,		HF_01		=	0	--월납P평균
									,		HF_02		=	0	--수수료평균
									,		HF_03		=	0	--2~13유지율(2연체기준)전월유지율
									,		HF_04		=	0	--2~13유지율(2연체기준)당월유지율

									,		HF_05		=	0	--수금실적
									,		HF_06		=	0	--수금율

									,		IF_01		=	0	--민원발생금감원
									,		IF_02		=	0	--민원발생원수사
									,		IF_03		=	0	--민원발생본사

									,		JF_01		=	0	--전산보유탐스
									,		JF_02		=	0	--전산보유점검수량


									FROM	DBO.[UFN_GET_ENROLLMENT_WITH_사용인코드_ALL](@J_EDATE)	AA
											--생손보협회 SELECT * FROM UFN_GET_HU_SOCIETY_ENTRY_ERASURE('204846','','')
											LEFT OUTER JOIN UFN_GET_HU_협회_등록_말소('','','')  SR  ON  AA.NO_EMP = SR.NO_EMP
											
											LEFT OUTER JOIN 사원마스터	HU	ON	AA.NO_EMP = HU.사원코드
											LEFT OUTER JOIN 사원_상세1	HD	ON	HU.사원코드 = HD.사원코드

									GROUP BY AA.CD_DEPT
									
									UNION ALL
									--유실적
									SELECT	CD_DEPT		=	AA.CD_BRANCH
									,		AF_01		=	0	--사고금액발생액
									,		AF_02		=	0	--사고금액잔액

									,		DF_01		=	0	--점포입보확정액
									,		DF_02		=	0	--점포입보입보액
									,		DF_03		=	0	--점포입보과부족

									,		EF_01		=	0	--총무재적
									,		EF_02		=	0	--총무재적중4대보험
									,		EF_03		=	0	--총무재적중미보험
									,		EF_04		=	0	--총무재적중협회등록
									,		EF_05		=	0	--총무재적중협회미등록

									,		FF_01		=	0	--재적 전체
									,		FF_02		=	0	--재적 관리자
									,		FF_03		=	0	--재적 FP

									,		GF_01		=	SUM(DISTINCT AA.NO_EMP_CNT1 * 1.0)	--유실적 전체
									,		GF_02		=	SUM(DISTINCT AA.NO_EMP_CNT2 * 1.0)	--유실적 관리자
									,		GF_03		=	SUM(DISTINCT AA.NO_EMP_CNT3 * 1.0)	--유실적 FP

									,		HF_01		=	0	--월납P평균
									,		HF_02		=	0	--수수료평균
									,		HF_03		=	0	--2~13유지율(2연체기준)전월유지율
									,		HF_04		=	0	--2~13유지율(2연체기준)당월유지율

									,		HF_05		=	0	--수금실적
									,		HF_06		=	0	--수금율

									,		IF_01		=	0	--민원발생금감원
									,		IF_02		=	0	--민원발생원수사
									,		IF_03		=	0	--민원발생본사

									,		JF_01		=	0	--전산보유탐스
									,		JF_02		=	0	--전산보유점검수량

									--FROM	DBO.[UFN_GET_SALES_RESULT_ONLYLONG](@U_SDATE, @U_EDATE, @RECEIVE_STS)		AA
									--		LEFT OUTER JOIN HU_PERSON	HU	ON	AA.NO_EMP = HU.NO_EMP
									--		LEFT OUTER JOIN HU_PERSOND	HD	ON	HU.NO_EMP = HD.NO_EMP
									--2015.12.02
									FROM	DBO.[UFN_GET_SALES_RESULT_ONLYLONG_AVG](@U_SDATE, @U_EDATE, @UMON_CNT, @RECEIVE_STS)	AA

									GROUP BY AA.CD_BRANCH
									
									UNION ALL
									--월납P
									SELECT	CD_DEPT		=	AA.CD_DEPT
									,		AF_01		=	0	--사고금액발생액
									,		AF_02		=	0	--사고금액잔액

									,		DF_01		=	0	--점포입보확정액
									,		DF_02		=	0	--점포입보입보액
									,		DF_03		=	0	--점포입보과부족

									,		EF_01		=	0	--총무재적
									,		EF_02		=	0	--총무재적중4대보험
									,		EF_03		=	0	--총무재적중미보험
									,		EF_04		=	0	--총무재적중협회등록
									,		EF_05		=	0	--총무재적중협회미등록

									,		FF_01		=	0	--재적 전체
									,		FF_02		=	0	--재적 관리자
									,		FF_03		=	0	--재적 FP

									,		GF_01		=	0	--유실적 전체
									,		GF_02		=	0	--유실적 관리자
									,		GF_03		=	0	--유실적 FP

									,		HF_01		=	CASE WHEN @UMON_CNT = 0
															THEN SUM(AA.TOT_MON)
															ELSE FLOOR(SUM(AA.TOT_MON) / @UMON_CNT)
															END	--월납P평균
									,		HF_02		=	0	--수수료평균
									,		HF_03		=	0	--2~13유지율(2연체기준)전월유지율
									,		HF_04		=	0	--2~13유지율(2연체기준)당월유지율

									,		HF_05		=	0	--수금실적
									,		HF_06		=	0	--수금율

									,		IF_01		=	0	--민원발생금감원
									,		IF_02		=	0	--민원발생원수사
									,		IF_03		=	0	--민원발생본사

									,		JF_01		=	0	--전산보유탐스
									,		JF_02		=	0	--전산보유점검수량

									FROM	DBO.[UFN_GET_SALES_RESULT_ONLYLONG](@U_SDATE, @U_EDATE, @RECEIVE_STS)	AA

									GROUP BY AA.CD_DEPT

									UNION ALL
									--당월 수수료총액
									SELECT	CD_DEPT		=	AA.CD_BRANCH
									,		AF_01		=	0	--사고금액발생액
									,		AF_02		=	0	--사고금액잔액

									,		DF_01		=	0	--점포입보확정액
									,		DF_02		=	0	--점포입보입보액
									,		DF_03		=	0	--점포입보과부족

									,		EF_01		=	0	--총무재적
									,		EF_02		=	0	--총무재적중4대보험
									,		EF_03		=	0	--총무재적중미보험
									,		EF_04		=	0	--총무재적중협회등록
									,		EF_05		=	0	--총무재적중협회미등록

									,		FF_01		=	0	--재적 전체
									,		FF_02		=	0	--재적 관리자
									,		FF_03		=	0	--재적 FP

									,		GF_01		=	0	--유실적 전체
									,		GF_02		=	0	--유실적 관리자
									,		GF_03		=	0	--유실적 FP

									,		HF_01		=	0	--월납P평균
									,		HF_02		=	CASE WHEN @SMON_CNT = 0
															THEN SUM(AA.PREMIUM_TOTAL)
															ELSE FLOOR(SUM(AA.PREMIUM_TOTAL) / @SMON_CNT)
															END	--수수료평균
									,		HF_03		=	0	--2~13유지율(2연체기준)전월유지율
									,		HF_04		=	0	--2~13유지율(2연체기준)당월유지율

									,		HF_05		=	0	--수금실적
									,		HF_06		=	0	--수금율

									,		IF_01		=	0	--민원발생금감원
									,		IF_02		=	0	--민원발생원수사
									,		IF_03		=	0	--민원발생본사

									,		JF_01		=	0	--전산보유탐스
									,		JF_02		=	0	--전산보유점검수량

									FROM	BR_DIVISION_PREMIUM_ACCOUNT		AA			--	select * from BR_DIVISION_PREMIUM_ACCOUNT
									WHERE	AA.ACCYYMM BETWEEN @S_SACCYYMM AND @S_EACCYYMM
									GROUP BY AA.CD_BRANCH

									UNION ALL
									--2연체 월납P 기준 2~13 유지율
									SELECT	CD_DEPT		=	AA.CD_BRANCH
									,		AF_01		=	0	--사고금액발생액
									,		AF_02		=	0	--사고금액잔액

									,		DF_01		=	0	--점포입보확정액
									,		DF_02		=	0	--점포입보입보액
									,		DF_03		=	0	--점포입보과부족

									,		EF_01		=	0	--총무재적
									,		EF_02		=	0	--총무재적중4대보험
									,		EF_03		=	0	--총무재적중미보험
									,		EF_04		=	0	--총무재적중협회등록
									,		EF_05		=	0	--총무재적중협회미등록

									,		FF_01		=	0	--재적 전체
									,		FF_02		=	0	--재적 관리자
									,		FF_03		=	0	--재적 FP

									,		GF_01		=	0	--유실적 전체
									,		GF_02		=	0	--유실적 관리자
									,		GF_03		=	0	--유실적 FP

									,		HF_01		=	0	--월납P평균
									,		HF_02		=	0	--수수료평균
									,		HF_03		=	CASE WHEN SUM(AA.MOJI000_AMT) = 0
															THEN 0
															ELSE ROUND(SUM(AA.YUJI000_AMT) / SUM(AA.MOJI000_AMT) * 100, 1)
															END	--2~13유지율(2연체기준)유지율
									,		HF_04		=	0	--2~13유지율(당월기준)유지율

									,		HF_05		=	0	--수금실적
									,		HF_06		=	0	--수금율

									,		IF_01		=	0	--민원발생금감원
									,		IF_02		=	0	--민원발생원수사
									,		IF_03		=	0	--민원발생본사

									,		JF_01		=	0	--전산보유탐스
									,		JF_02		=	0	--전산보유점검수량

									FROM	DBO.[UFN_GET_CONTRACTCONTINUERATE_FROMTO](@R_EACCYYMM,2,13,'B','A')	AA
									GROUP BY AA.CD_BRANCH

									UNION ALL
									--당월 월납P 기준 2~13 유지율
									--2015.12.09
									--당월 월납P 기준 3~14 유지율
									SELECT	CD_DEPT		=	AA.CD_BRANCH
									,		AF_01		=	0	--사고금액발생액
									,		AF_02		=	0	--사고금액잔액

									,		DF_01		=	0	--점포입보확정액
									,		DF_02		=	0	--점포입보입보액
									,		DF_03		=	0	--점포입보과부족

									,		EF_01		=	0	--총무재적
									,		EF_02		=	0	--총무재적중4대보험
									,		EF_03		=	0	--총무재적중미보험
									,		EF_04		=	0	--총무재적중협회등록
									,		EF_05		=	0	--총무재적중협회미등록

									,		FF_01		=	0	--재적 전체
									,		FF_02		=	0	--재적 관리자
									,		FF_03		=	0	--재적 FP

									,		GF_01		=	0	--유실적 전체
									,		GF_02		=	0	--유실적 관리자
									,		GF_03		=	0	--유실적 FP

									,		HF_01		=	0	--월납P평균
									,		HF_02		=	0	--수수료평균
									,		HF_03		=	0	--2~13유지율(2연체기준)유지율
									,		HF_04		=	CASE WHEN SUM(AA.MOJI000_AMT) = 0
															THEN 0
															ELSE ROUND(SUM(AA.YUJI000_AMT) / SUM(AA.MOJI000_AMT) * 100, 1)
															END	--2~13유지율(당월기준)유지율

									,		HF_05		=	0	--수금실적
									,		HF_06		=	0	--수금율

									,		IF_01		=	0	--민원발생금감원
									,		IF_02		=	0	--민원발생원수사
									,		IF_03		=	0	--민원발생본사

									,		JF_01		=	0	--전산보유탐스
									,		JF_02		=	0	--전산보유점검수량

									--FROM	DBO.[UFN_GET_CONTRACTCONTINUERATE_FROMTO](@R_EACCYYMM,2,13,'A','A')	AA
									--2015.12.09
									FROM	DBO.[UFN_GET_CONTRACTCONTINUERATE_FROMTO](@R_EACCYYMM,3,14,'A','A')	AA
									GROUP BY AA.CD_BRANCH

									UNION ALL
									--당월 월납P 기준 2~13 유지율
									SELECT	CD_DEPT		=	AA.CD_DEPT
									,		AF_01		=	0	--사고금액발생액
									,		AF_02		=	0	--사고금액잔액

									,		DF_01		=	0	--점포입보확정액
									,		DF_02		=	0	--점포입보입보액
									,		DF_03		=	0	--점포입보과부족

									,		EF_01		=	0	--총무재적
									,		EF_02		=	0	--총무재적중4대보험
									,		EF_03		=	0	--총무재적중미보험
									,		EF_04		=	0	--총무재적중협회등록
									,		EF_05		=	0	--총무재적중협회미등록

									,		FF_01		=	0	--재적 전체
									,		FF_02		=	0	--재적 관리자
									,		FF_03		=	0	--재적 FP

									,		GF_01		=	0	--유실적 전체
									,		GF_02		=	0	--유실적 관리자
									,		GF_03		=	0	--유실적 FP

									,		HF_01		=	0	--월납P평균
									,		HF_02		=	0	--수수료평균
									,		HF_03		=	0	--2~13유지율(2연체기준)유지율
									,		HF_04		=	0	--2~13유지율(당월기준)유지율

									,		HF_05		=	SUM(AA.DPST000_AMT)	--수금실적
									,		HF_06		=	CASE WHEN SUM(AA.DUTY000_AMT) = 0
															THEN 0
															ELSE ROUND(SUM(AA.DPST000_AMT) / SUM(AA.DUTY000_AMT) * 100, 1)
															END	--수금율

									,		IF_01		=	0	--민원발생금감원
									,		IF_02		=	0	--민원발생원수사
									,		IF_03		=	0	--민원발생본사

									,		JF_01		=	0	--전산보유탐스
									,		JF_02		=	0	--전산보유점검수량

									FROM	DBO.[UFN_GET_CONTRACTCOLLECTRATE_FROMTO](@C_EACCYYMM)	AA
									GROUP BY AA.CD_DEPT
									
									UNION ALL
									--민원현황
									SELECT	CD_DEPT		=	AA.CD_BRANCH
									,		AF_01		=	0	--사고금액발생액
									,		AF_02		=	0	--사고금액잔액

									,		DF_01		=	0	--점포입보확정액
									,		DF_02		=	0	--점포입보입보액
									,		DF_03		=	0	--점포입보과부족

									,		EF_01		=	0	--총무재적
									,		EF_02		=	0	--총무재적중4대보험
									,		EF_03		=	0	--총무재적중미보험
									,		EF_04		=	0	--총무재적중협회등록
									,		EF_05		=	0	--총무재적중협회미등록

									,		FF_01		=	0	--재적 전체
									,		FF_02		=	0	--재적 관리자
									,		FF_03		=	0	--재적 FP

									,		GF_01		=	0	--유실적 전체
									,		GF_02		=	0	--유실적 관리자
									,		GF_03		=	0	--유실적 FP

									,		HF_01		=	0	--월납P평균
									,		HF_02		=	0	--수수료평균
									,		HF_03		=	0	--2~13유지율(2연체기준)전월유지율
									,		HF_04		=	0	--2~13유지율(2연체기준)당월유지율

									,		HF_05		=	0	--수금실적
									,		HF_06		=	0	--수금율

									,		IF_01		=	SUM(AA.KUM_CNT)		--민원발생금감원
									,		IF_02		=	0	--민원발생원수사
									,		IF_03		=	SUM(AA.BON_CNT)		--민원발생본사

									,		JF_01		=	0	--전산보유탐스
									,		JF_02		=	0	--전산보유점검수량

									FROM	DBO.[UFN_GET_RK_민원수]('19000101',@CUR_DATE)	AA

									GROUP BY AA.CD_BRANCH
									HAVING ISNULL(AA.CD_BRANCH, '') <> ''

									UNION ALL
									--전산보유탐스
									SELECT	CD_DEPT		=	AA.점포코드
									,		AF_01		=	0	--사고금액발생액
									,		AF_02		=	0	--사고금액잔액

									,		DF_01		=	0	--점포입보확정액
									,		DF_02		=	0	--점포입보입보액
									,		DF_03		=	0	--점포입보과부족

									,		EF_01		=	0	--총무재적
									,		EF_02		=	0	--총무재적중4대보험
									,		EF_03		=	0	--총무재적중미보험
									,		EF_04		=	0	--총무재적중협회등록
									,		EF_05		=	0	--총무재적중협회미등록

									,		FF_01		=	0	--재적 전체
									,		FF_02		=	0	--재적 관리자
									,		FF_03		=	0	--재적 FP

									,		GF_01		=	0	--유실적 전체
									,		GF_02		=	0	--유실적 관리자
									,		GF_03		=	0	--유실적 FP

									,		HF_01		=	0	--월납P평균
									,		HF_02		=	0	--수수료평균
									,		HF_03		=	0	--2~13유지율(2연체기준)전월유지율
									,		HF_04		=	0	--2~13유지율(2연체기준)당월유지율

									,		HF_05		=	0	--수금실적
									,		HF_06		=	0	--수금율

									,		IF_01		=	0	--민원발생금감원
									,		IF_02		=	0	--민원발생원수사
									,		IF_03		=	0	--민원발생본사

									,		JF_01		=	COUNT(DISTINCT AA.전산기기관리번호)	--전산보유탐스
									,		JF_02		=	0	--전산보유점검수량

									FROM	점포_전산기기		AA	
									WHERE	AA.전산기기코드 = 'M01'	--2015.12.07 본체만
									AND		ISNULL(AA.전산기기관리번호, '') <> ''
									AND		ISNULL(AA.반납일자, '') = ''
									GROUP BY AA.점포코드
									)	SS
							GROUP BY SS.CD_DEPT
							)	RD	ON	AC.점포코드 = RD.CD_DEPT

	WHERE	RD.CD_DEPT NOT IN ('0000000001','0000000002','0000000003'
								,'0000000004','0000000005','0000000006'
								,'0000000007','0000000008','0000000009'
								,'0000000010','0000000033','0000000218'
								,'0000000262','0000000263','0000000264'
								,'0000000265','0000000266','0000000267'
								,'0000000268','0000000269','0000000270'
								,'0000000271','0000000272','0000000896'
								,'0000000897')		-- select * from 점포마스터 where LEFT(과거조직코드, 4) IN ('A000','A001','A904')
	AND		AC.점포영업유무 = 'T'
	;

	
	--수수료지급구분 업데이트
	UPDATE	GT
	SET		GT.AD_F01	= TT.AD_F01
	,		GT.AD_F02	= TT.AD_F02
	,		GT.AD_F03	= TT.AD_F03
	,		GT.AD_F04	= TT.AD_F04
	,		GT.AF_01	= TT.AF_01
	,		GT.AF_02	= TT.AF_02
	--,		GT.IF_01	= TT.IF_01
	,		GT.IF_02	= TT.IF_02
	--,		GT.IF_03	= TT.IF_03
	,		GT.JF_02	= TT.JF_02
	
	FROM	RK_VISIT_PRECHECK		GT						-- select * from RK_VISIT_PRECHECK
			INNER JOIN #temp_table	TT	ON	GT.CD_BRANCH = TT.CD_BRANCH
	;

	--조회조건 생서
	DELETE
	FROM	RK_VISIT_PRECHECK_PARAM							-- select * from RK_VISIT_PRECHECK_PARAM
	;

	INSERT INTO RK_VISIT_PRECHECK_PARAM
			(	ENTRY_DATE
			,	B_EACCYYMM
			,	J_EDATE
			,	U_SDATE
			,	U_EDATE
			,	S_SACCYYMM
			,	S_EACCYYMM
			,	R_EACCYYMM
			,	C_EACCYYMM
			,	RECEIVE_STS

			,	NO_REGIST
			,	DT_REGIST
			,	NO_MODIFY
			,	DT_MODIFY
			)
	VALUES	(	CONVERT(NVARCHAR(8), GETDATE(), 112)
			,	@B_EACCYYMM
			,	@J_EDATE
			,	@U_SDATE
			,	@U_EDATE
			,	@S_SACCYYMM
			,	@S_EACCYYMM
			,	@R_EACCYYMM
			,	@C_EACCYYMM
			,	@RECEIVE_STS

			,	@NO_REGIST
			,	GETDATE()
			,	@NO_REGIST
			,	GETDATE()
			)
	;

END

