-- =============================================
-- Author:		S.H.J	
-- Create date: 2016.10.24
-- Description:	지사별 사업계획 - 자동생성

-- SELECT * FROM 통계_지사별사업계획 

-- EXEC P_BusinessPlanPgm_지사별사업계획_일괄생성 '2015','0000000001','ADMIN'
-- =============================================
CREATE PROCEDURE [dbo].[P_BusinessPlanPgm_지사별사업계획_일괄생성] 
 @ACCYYYY			AS	NVARCHAR(6)
,@점포코드			AS NVARCHAR(10)

,@NO_REGIST			AS	NVARCHAR(10)

AS
DECLARE	@P01_MON		AS NVARCHAR(6)
,		@P11_MON		AS NVARCHAR(6)
;
BEGIN
	 
	SET NOCOUNT ON;
	
	SET @P01_MON = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, -12, CONVERT(DATETIME, @ACCYYYY + '0101')), 112), 1, 6);
	SET @P11_MON = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, -2, CONVERT(DATETIME, @ACCYYYY + '0101')), 112), 1, 6);


	--기등록건 삭제
	DELETE	BP
	FROM	통계_지사별사업계획			BP
			INNER JOIN  F_ORG_TopDown(@점포코드) CD ON BP.CD_DIVISION = CD.점포코드

	WHERE	BP.BIZ_YYYY = @ACCYYYY
	;
			
	INSERT INTO	통계_지사별사업계획
	(	BIZ_YYYY
	,	CD_DIVISION
	,	BIZ_GUBUN
	,	NM_DIVISION

	,	PYEAR_AVG
	,	MON_01
	,	MON_02
	,	MON_03
	,	MON_04
	,	MON_05
	,	MON_06
	,	MON_07
	,	MON_08
	,	MON_09
	,	MON_10
	,	MON_11
	,	MON_12
	
	,	NO_REGIST
	,	DT_REGIST
	,	NO_MODIFY
	,	DT_MODIFY
	)
	SELECT	AA.BIZ_YYYY
	,		AA.CD_DIVISION
	,		AA.BIZ_GUBUN
	,		AA.NM_DIVISION

	,		ISNULL(AA.PYEAR_AVG, 0)
	,		AA.MON_01
	,		AA.MON_02
	,		AA.MON_03
	,		AA.MON_04
	,		AA.MON_05
	,		AA.MON_06
	,		AA.MON_07
	,		AA.MON_08
	,		AA.MON_09
	,		AA.MON_10
	,		AA.MON_11
	,		AA.MON_12
	
	,		@NO_REGIST
	,		GETDATE()
	,		@NO_REGIST
	,		GETDATE()
	FROM	( 
			SELECT	@ACCYYYY				AS BIZ_YYYY
			,		B0.CD_DIVISION
			,		B0.BIZ_GUBUN
			,		B0.NM_DIVISION

			,		B1.PYEAR_AVG			AS PYEAR_AVG
			,		0						AS MON_01
			,		0						AS MON_02
			,		0						AS MON_03
			,		0						AS MON_04
			,		0						AS MON_05
			,		0						AS MON_06
			,		0						AS MON_07
			,		0						AS MON_08
			,		0						AS MON_09
			,		0						AS MON_10
			,		0						AS MON_11
			,		0						AS MON_12

			,		B1.NO_SORT				AS NO_SORT
			FROM	(
					--협회 등록된 본점만
					SELECT	AC.지사				AS CD_DIVISION
					,		AC.지사명			AS NM_DIVISION
					,		AC.지점				AS CD_BRANCH
					,		SY.CD_CODE			AS BIZ_GUBUN
					FROM	점포마스터V				AC  
							LEFT OUTER JOIN	(
											SELECT	CD_CODE
											,		NM_CODE
											FROM	SY_HRCODE
											WHERE	CL_CODE = 'IS132'
											AND		CD_CODE <> '*'
											AND		YN_USE = 'T'
											)		SY	ON	1=1
					WHERE	1=1
					AND		AC.직할여부 = 'T'
					AND		AC.사용여부 = 'T'
					AND		AC.점포영업유무 = 'T'
					AND		AC.실적포함여부 = 'T'
					AND		AC.지역코드 <> 'AA' 
					AND		ISDATE(AC.협회신고일) = 1
					AND		ISNULL(AC.협회폐쇄일, '') = ''
					GROUP BY AC.지사, AC.지사명, AC.지점, SY.CD_CODE
					)	B0
					LEFT OUTER JOIN	(
									--협회 등록된 지사별 지점수
									SELECT	AC.지사				AS CD_DIVISION
									,		'B01'				AS BIZ_GUBUN
									,		AC.지사명			AS NM_DIVISION

									,		COUNT(BJ.점포코드)	AS PYEAR_AVG
									,		1					AS NO_SORT
									FROM	(
											SELECT	직할점포코드
											,		점포코드
											FROM	점포마스터				
											WHERE	1=1
											--AND		YN_BS = 'F'
											--AND		YN_USE = 'T'
											--AND		YN_LEASEDISPLAY = 'T'
											AND		실적포함여부 = 'T'
											AND		지역코드 <> 'AA' 
											AND		LEFT(협회신고일, 6) <= @P11_MON
											AND		ISDATE(협회신고일) = 1
											--AND		ISNULL(CLOSEDT, '') = ''	--폐쇄일 무관
											)								BJ
											LEFT OUTER JOIN 점포마스터V		AC	ON	BJ.점포코드 = AC.점포코드
											 
									WHERE	1=1
									GROUP BY AC.지사, AC.지사명

									UNION ALL

									--원수사 등록 FP코드로 재적인 검색
									SELECT	BR.지사							AS CD_DIVISION
									,		'B03'							AS BIZ_GUBUN
									,		BR.지사명						AS NM_DIVISION
									,		COUNT(DISTINCT J1.NO_EMP)		AS PYEAR_AVG
									,		3								AS NO_SORT
									FROM	DBO.[UFN_GET_ENROLLMENT_WITH_사용인코드_ALL](@P11_MON+'30')	J1
											LEFT OUTER JOIN 점포마스터V		BR	ON	J1.CD_DEPT = BR.점포코드
											 
									WHERE	1=1
									GROUP BY BR.지사	, BR.지사명

									UNION ALL

									--당시 소속으로 유실적 검색
									SELECT	BR.지사								AS CD_DIVISION
									,		'B04'								AS BIZ_GUBUN
									,		BR.지사명							AS NM_DIVISION
									,		COUNT(DISTINCT NR.모집인사원코드)	AS PYEAR_AVG
									,		4									AS NO_SORT
									FROM	계약_장기신계약업로드		NR	WITH(NOLOCK)
											LEFT OUTER JOIN 사원마스터V	BR	WITH(NOLOCK) ON	NR.모집인사원코드 = BR.사원코드
										 
									WHERE	1=1
									--AND		NR.CON_COMPANY = 'AAKG'
									AND		LEFT(NR.계약일자, 6) BETWEEN @P11_MON AND @P11_MON
									GROUP BY BR.지사, BR.지사명

									UNION ALL

									--장기보험 생보업적
									SELECT	HU.지사							AS CD_DIVISION
									,		'R01'							AS BIZ_GUBUN
									,		HU.지사명						AS NM_DIVISION
									--월납P
									,		FLOOR(ISNULL(SUM(CASE WHEN OC.납입주기 = '월납' THEN NR.월납P ELSE 0 END), 0) / 11)	AS PYEAR_AVG
									,		5								AS NO_SORT
									FROM	계약_장기신계약업로드				NR	WITH(NOLOCK)
											LEFT OUTER JOIN 계약마스터			OC	ON	NR.증권번호 = OC.증권번호
											LEFT OUTER JOIN 사원마스터V			HU	WITH(NOLOCK) ON	NR.모집인사원코드 = HU.사원코드
						 
									WHERE	1=1
									AND		NR.접수상태 = '접수'
									AND		LEFT(NR.보험사코드, 4) = 'ISR1'
									AND		LEFT(NR.계약일자, 6) BETWEEN @P01_MON AND @P11_MON
									AND		OC.보종코드 <> '일반'
									GROUP BY HU.지사	, HU.지사명

									UNION ALL

									--장기보험 손보업적
									SELECT	HU.지사							AS CD_DIVISION
									,		'R02'							AS BIZ_GUBUN
									,		HU.지사명						AS NM_DIVISION
									--월납P
									,		FLOOR(ISNULL(SUM(CASE WHEN OC.납입주기 = '월납' THEN NR.월납P ELSE 0 END), 0) / 11)	AS PYEAR_AVG
									,		6								AS NO_SORT
									FROM	계약_장기신계약업로드				NR	WITH(NOLOCK)
											LEFT OUTER JOIN 계약마스터			OC	ON	NR.증권번호 = OC.증권번호
											LEFT OUTER JOIN 사원마스터V			HU	WITH(NOLOCK) ON	NR.모집인사원코드 = HU.사원코드
									WHERE	1=1
									AND		NR.접수상태 = '접수'
									AND		LEFT(NR.보험사코드, 4) = 'ISR2'
									AND		LEFT(NR.계약일자, 6) BETWEEN @P01_MON AND @P11_MON
									AND		OC.보종코드 <> '일반'
									GROUP BY HU.지사	, HU.지사명

									UNION ALL

									--자동차
									/*SELECT	HU.지사						AS CD_DIVISION
									,		'R03'							AS BIZ_GUBUN
									,		HU.지사명						AS NM_DIVISION
									,		FLOOR(ISNULL(SUM(CAST(GY.ONE_INSPRICE AS NUMERIC(18, 0))), 0) / 11)		AS PYEAR_AVG
									,		7								AS NO_SORT
									FROM	KCAR.DBO.KCAR_GEYAK					GY
											LEFT OUTER JOIN KCAR.DBO.KCAR_MEBR	MB	ON	GY.MEBR_CODE = MB.MEBR_CODE
											LEFT OUTER JOIN SY_SYSUSER					SU	ON	MB.TAMS_CODE = SU.ID_USER
											LEFT OUTER JOIN 사원마스터V					HU	WITH(NOLOCK) ON	SU.NO_EMP = HU.사원코드
									
									WHERE	1=1
									AND		LEFT(REPLACE(GEYAK_DATE, '-', ''), 6) BETWEEN @P01_MON AND @P11_MON
									AND		ISNULL(MB.TAMS_CODE, '') <> ''
									GROUP BY HU.지사	, HU.지사명*/

									SELECT	HU.지사						AS CD_DIVISION
									,		'R03'							AS BIZ_GUBUN
									,		HU.지사명						AS NM_DIVISION
									,		FLOOR(ISNULL(SUM(CAST(CC.보험료 AS NUMERIC(18, 0))), 0) / 11)		AS PYEAR_AVG
									,		7								AS NO_SORT

									FROM	계약마스터_자동차				CC
											LEFT OUTER JOIN 사원마스터V		HU WITH(NOLOCK) ON CC.모집사원코드 = HU.사원코드
											
									WHERE	CC.계약일자 BETWEEN @P01_MON AND @P11_MON
									GROUP BY HU.지사	, HU.지사명

									UNION ALL

									--생보 수수료
									SELECT	AC.지사									AS CD_DIVISION
									,		'S01'										AS BIZ_GUBUN
									,		AC.지사명									AS NM_DIVISION
									,		FLOOR(ISNULL(SUM(PO.WIL_PAYMENT), 0) / 11)	AS PYEAR_AVG
									,		8											AS NO_SORT
									FROM	IS_PAYINGOUT						PO
											LEFT OUTER JOIN 점포마스터V			AC	ON	PO.CD_COMPANY = AC.점포코드
											 
									WHERE	1=1
									AND		LEFT(PO.ISRCORPCD, 4) = 'ISR1'
									AND		PO.ACCYYMM BETWEEN @P01_MON AND @P11_MON
									GROUP BY AC.지사, AC.지사명

									UNION ALL

									--손보 수수료
									SELECT	AC.지사							AS CD_DIVISION
									,		'S02'							AS BIZ_GUBUN
									,		AC.지사명						AS NM_DIVISION
									,		FLOOR(ISNULL(SUM(PO.WIL_PAYMENT), 0) / 11)	AS PYEAR_AVG
									,		9								AS NO_SORT
									FROM	IS_PAYINGOUT						PO
											LEFT OUTER JOIN 점포마스터V			AC	ON	PO.CD_COMPANY = AC.점포코드
									WHERE	1=1
									AND		LEFT(PO.ISRCORPCD, 4) = 'ISR2'
									AND		PO.ACCYYMM BETWEEN @P01_MON AND @P11_MON
									GROUP BY AC.지사, AC.지사명

									UNION ALL

									--자동차 수수료
									SELECT	AC.지사						AS CD_DIVISION
									,		'S03'							AS BIZ_GUBUN
									,		AC.지사명						AS NM_DIVISION
									,		FLOOR(ISNULL(SUM(PO.WIL_PAYMENT), 0) / 11)	AS PYEAR_AVG
									,		10								AS NO_SORT
									FROM	IS_PAYINGOUT						PO
											LEFT OUTER JOIN 점포마스터V		AC	ON	PO.CD_COMPANY = AC.점포코드
										 
									WHERE	1=1
									AND		LEFT(PO.ISRCORPCD, 3) = 'CAR'
									AND		PO.ACCYYMM BETWEEN @P01_MON AND @P11_MON
									GROUP BY AC.지사, AC.지사명
									)	B1
						ON	B0.CD_DIVISION = B1.CD_DIVISION AND B0.BIZ_GUBUN = B1.BIZ_GUBUN
			)							AA

			INNER JOIN  F_ORG_TopDown(@점포코드) CD ON AA.CD_DIVISION = CD.점포코드
			 
 
END

