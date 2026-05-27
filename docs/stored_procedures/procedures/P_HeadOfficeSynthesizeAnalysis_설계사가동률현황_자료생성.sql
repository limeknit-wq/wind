-- =============================================
-- Author:		S.H.J
-- Create date: 2016.12.22
-- Description:	설계사 가동률 현황 자료생성
-- =============================================
create PROCEDURE [dbo].[P_HeadOfficeSynthesizeAnalysis_설계사가동률현황_자료생성]
@업적년월		AS VARCHAR(6)
--, @점포코드		AS VARCHAR(10)

, @사원코드		AS VARCHAR(10)
AS
DECLARE	@P02_MON		AS NVARCHAR(6)
,		@P03_MON		AS NVARCHAR(6)
,		@P04_MON		AS NVARCHAR(6)
,		@P12_MON		AS NVARCHAR(6)
,		@PM_LASTDAY		AS NVARCHAR(8)
,		@CM_LASTDAY		AS NVARCHAR(8)
,		@PY_LASTDAY		AS NVARCHAR(8)
,		@PY_FIRSTDAY	AS NVARCHAR(8)
BEGIN

	SET NOCOUNT ON;
	
	SET @P02_MON = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, -1, CONVERT(DATETIME, @업적년월 + '01')), 112), 1, 6);
	SET @P03_MON = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, -2, CONVERT(DATETIME, @업적년월 + '01')), 112), 1, 6);
	SET @P04_MON = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, -3, CONVERT(DATETIME, @업적년월 + '01')), 112), 1, 6);
	SET @P12_MON = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, -12, CONVERT(DATETIME, @업적년월 + '01')), 112), 1, 6);
	SET @PM_LASTDAY = CONVERT(NVARCHAR(8), DATEADD(dd, -1, CAST(@업적년월 + '01' AS DATETIME)), 112);
	SET @CM_LASTDAY = CONVERT(NVARCHAR(8), DATEADD(dd, -1, CAST(SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, 1, CONVERT(DATETIME, @업적년월 + '01')), 112), 1, 6) + '01' AS DATETIME)), 112);
	SET @PY_LASTDAY = CONVERT(NVARCHAR(8), DATEADD(dd, -1, CAST(SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, -11, CONVERT(DATETIME, @업적년월 + '01')), 112), 1, 6) + '01' AS DATETIME)), 112);
	SET @PY_FIRSTDAY = CONVERT(NVARCHAR(6), DATEADD(dd, -1, CAST(SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, -11, CONVERT(DATETIME, @업적년월 + '01')), 112), 1, 6) + '01' AS DATETIME)), 112) + '01';

	

	--기등록건 삭제
	DELETE	AN
	FROM	FS_SYNTHESIZE_ANALYSIS_V2	AN
	WHERE	AN.ACCYYMM = @업적년월
			
	INSERT INTO	FS_SYNTHESIZE_ANALYSIS_V2
	(	ACCYYMM
	,	CD_BRANCH
	
	,	T01_F01
	,	T01_F02
	,	T01_F03
	,	T01_F04
	,	T01_F05
	
	,	NO_REGIST
	,	DT_REGIST
	)
	SELECT	@업적년월					AS ACCYYMM
	,		RD.CD_BRANCH				AS CD_BRANCH

	,		ISNULL(SUM(RD.T01_R01), 0)	AS T01_R01		--A
	,		ISNULL(SUM(RD.T01_R02), 0)	AS T01_R02		--B
	,		ISNULL(SUM(RD.T01_R03), 0)	AS T01_R03		--C=A-B
	,		ISNULL(SUM(RD.T01_R04), 0)	AS T01_R04		--D
	,		ISNULL(SUM(RD.T01_R05), 0)	AS T01_R05		--E

	,		@사원코드
	,		GETDATE()

	FROM	(
			--협회 등록된 본점만
			SELECT	AC.점포코드				AS CD_BRANCH
			
			,		0						AS T01_R01
			,		0						AS T01_R02
			,		0						AS T01_R03
			,		0						AS T01_R04
			,		0						AS T01_R05

			FROM	점포마스터							AC
			WHERE	AC.과거점포코드 NOT IN ('AAAA','AAKH')
			AND		AC.점포분류 = '05'

			UNION ALL

			--당월말등록설계사(A)
			--당월 말일 생보,손보중 1개라도 코드가 있는 설계사
			SELECT	HD.점포코드					AS CD_BRANCH

			,		COUNT(DISTINCT HD.사원코드)	AS T01_R01
			,		0							AS T01_R02
			,		0							AS T01_R03
			,		0							AS T01_R04
			,		0							AS T01_R05

			FROM	F_재적기준_사용인코드_전체기준(@CM_LASTDAY)	HD	--@CM_LASTDAY '20160931'
			GROUP BY HD.점포코드

			UNION ALL

			--신규등록설계산(B)
			SELECT	HD.점포코드					AS CD_BRANCH

			,		0							AS T01_R01
			,		COUNT(DISTINCT HD.사원코드)	AS T01_R02
			,		0							AS T01_R03
			,		0							AS T01_R04
			,		0							AS T01_R05
							
			FROM	(--당월포함 직전3개월 신규등록자
					SELECT	HU.점포코드
					,		JC.사원코드
					FROM	사원_사용인코드	JC (NOLOCK) 
							INNER JOIN	(
										SELECT	사원코드
										,		MIN(위촉일자)	AS 위촉일자
										FROM	사원_사용인코드 (NOLOCK) 
										GROUP BY 사원코드
										HAVING ISNULL(MIN(위촉일자), '') <> ''
										)				JD	ON		JC.사원코드 = JD.사원코드
															AND		JC.위촉일자 = JD.위촉일자
															AND		LEFT(JC.위촉일자, 6) BETWEEN 	@P03_MON AND @업적년월	--위촉일	@P03_MON AND @업적년월
															AND		ISNULL(JC.대표코드여부, 'F') = 'F'						--대표코드제외
							LEFT OUTER JOIN 사원마스터	HU	(NOLOCK) ON	JC.사원코드 = HU.사원코드
							LEFT OUTER JOIN 점포마스터	BR	(NOLOCK) ON	HU.점포코드 = BR.점포코드
											
					WHERE	LEFT(JC.위촉일자, 6) BETWEEN 	@P03_MON AND @업적년월	--위촉일 @P03_MON AND @업적년월
					AND		ISNULL(JC.대표코드여부, 'F') = 'F'				--대표코드제외
					AND		ISNULL(HU.점포코드, '') <> ''					--무소속제외
					GROUP BY HU.점포코드, JC.사원코드
					)	HD
			GROUP BY HD.점포코드

			UNION ALL
			--기준설계사수 : A(R1) - B(R2)
			--기준설계사수
			SELECT	HD.점포코드					AS CD_BRANCH

			,		0							AS T01_R01
			,		0							AS T01_R02
			,		COUNT(DISTINCT HD.사원코드)	AS T01_R03
			,		0							AS T01_R04
			,		0							AS T01_R05

			FROM	DBO.F_재적기준_사용인코드_전체기준(@CM_LASTDAY)	HD	--@CM_LASTDAY	'20160931'
					LEFT OUTER JOIN (--당월포함 직전3개월 신규등록자
									SELECT	JC.사원코드
									FROM	사원_사용인코드	JC
											INNER JOIN	(
														SELECT	사원코드
														,		MIN(위촉일자)	AS 위촉일자
														FROM	사원_사용인코드 (NOLOCK) 
														GROUP BY 사원코드
														HAVING ISNULL(MIN(위촉일자), '') <> ''
														)				JD	ON		JC.사원코드 = JD.사원코드
																			AND		JC.위촉일자 = JD.위촉일자
																			AND		LEFT(JC.위촉일자, 6) BETWEEN 	@P03_MON AND @업적년월	--위촉일	@P03_MON AND @업적년월
																			AND		ISNULL(JC.대표코드여부, 'F') = 'F'						--대표코드제외
											LEFT OUTER JOIN 사원마스터		HU	(NOLOCK) ON	JC.사원코드 = HU.사원코드
											LEFT OUTER JOIN 점포마스터		BR	(NOLOCK) ON	HU.점포코드 = BR.점포코드
									
									WHERE	LEFT(JC.위촉일자, 6) BETWEEN 	@P03_MON AND @업적년월	--위촉일	@P03_MON AND @업적년월
									AND		ISNULL(JC.대표코드여부, 'F') = 'F'				--대표코드제외
									AND		ISNULL(HU.점포코드, '') <> ''					--무소속제외
									GROUP BY JC.사원코드
									)	JC	ON HD.사원코드 = JC.사원코드
			
			WHERE	JC.사원코드 IS NULL
			GROUP BY HD.점포코드

			UNION ALL

			--비가동설계사(D)
			--C중 당월포함3개월간 신계약이 1건도 없는 설계사
			SELECT	HD.점포코드					AS CD_BRANCH

			,		0							AS T01_R01
			,		0							AS T01_R02
			,		0							AS T01_R03
			,		COUNT(DISTINCT HD.사원코드)	AS T01_R04
			,		0							AS T01_R05
									
			FROM	(--기준설계사수
					SELECT	HD.점포코드
					,		HD.사원코드
					FROM	DBO.F_재적기준_사용인코드_전체기준(@CM_LASTDAY)	HD	--@CM_LASTDAY	'20160931'
							LEFT OUTER JOIN (--당월포함 직전3개월 신규등록자
											SELECT	JC.사원코드
											FROM	사원_사용인코드	JC
													INNER JOIN	(
																SELECT	사원코드
																,		MIN(위촉일자)	AS 위촉일자
																FROM	사원_사용인코드(NOLOCK) 
																GROUP BY 사원코드
																HAVING ISNULL(MIN(위촉일자), '') <> ''
																)				JD	ON		JC.사원코드 = JD.사원코드
																					AND		JC.위촉일자 = JD.위촉일자
																					AND		LEFT(JC.위촉일자, 6) BETWEEN @P03_MON AND @업적년월		--위촉일	@P03_MON AND @업적년월
																					AND		ISNULL(JC.대표코드여부, 'F') = 'F'						--대표코드제외
													LEFT OUTER JOIN 사원마스터		HU	(NOLOCK) ON	JC.사원코드 = HU.사원코드
													LEFT OUTER JOIN 점포마스터		BR	(NOLOCK) ON	HU.점포코드 = BR.점포코드
											
											WHERE	LEFT(JC.위촉일자, 6) BETWEEN @P03_MON AND @업적년월		--위촉일	@P03_MON AND @업적년월
											AND		ISNULL(JC.대표코드여부, 'F') = 'F'				--대표코드제외
											AND		ISNULL(HU.점포코드, '') <> ''					--무소속제외
											GROUP BY JC.사원코드
											)	JC	ON	HD.사원코드 = JC.사원코드

					WHERE	JC.사원코드 IS NULL
					GROUP BY HD.점포코드, HD.사원코드
					)	HD
					LEFT OUTER JOIN (
									SELECT	A.NO_EMP
									FROM	(
											SELECT	NR.모집인사원코드			AS NO_EMP
											FROM	계약_장기신계약업로드		NR WITH(NOLOCK)
											WHERE	LEFT(NR.계약일자,6) BETWEEN @P03_MON AND @업적년월
											AND		NR.접수상태 = '정산'
											GROUP BY NR.모집인사원코드
											UNION ALL
											--SELECT	MB.TAMS_CODE	AS NO_EMP
											--FROM	KCARDB.KCAR.DBO.KCAR_PAY					KP
											--		LEFT OUTER JOIN KCARDB.KCAR.DBO.KCAR_GEYAK	GY	ON	KP.GUID = GY.UID
											--		LEFT OUTER JOIN KCARDB.KCAR.DBO.KCAR_MB		MB	ON	GY.MEBR_CODE = MB.MEBR_CODE
											--WHERE	LEFT(KP.INPUT_DATE, 6) BETWEEN @P03_MON AND @업적년월
											--AND		ISNULL(MB.TAMS_CODE, '') <> ''
											--AND		KP.DEL_YN = 'N'
											--GROUP BY MB.TAMS_CODE
											
											--2016.10.31
											SELECT	NR.사원번호_모집인			AS NO_EMP
											FROM	RAW_자동차						NR (NOLOCK) 

											WHERE	NR.업적년월 BETWEEN @P03_MON AND @업적년월
											AND		NR.영수유형 = '신규'
											GROUP BY NR.사원번호_모집인
											)	A
									GROUP BY A.NO_EMP
									)	BB	ON	HD.사원코드 = BB.NO_EMP
									
			WHERE	BB.NO_EMP IS NULL
			GROUP BY HD.점포코드

			UNION ALL
			--가동전환설계사(E)
			--전월D중 당월 신계약이 1건이상 판매 설계사
			SELECT	HD.점포코드					AS CD_BRANCH

			,		0							AS T01_R01
			,		0							AS T01_R02
			,		0							AS T01_R03
			,		0							AS T01_R04
			,		COUNT(DISTINCT HD.사원코드)	AS T01_R05
									
			FROM	(
					SELECT	HD.점포코드
					,		HD.사원코드
					FROM	(
							--기준설계사수(전월)
							SELECT	HD.점포코드
							,		HD.사원코드
							FROM	DBO.F_재적기준_사용인코드_전체기준(@PM_LASTDAY)	HD	--@PM_LASTDAY '20160831'
									LEFT OUTER JOIN (--당월포함 직전3개월 신규등록자
													SELECT	JC.사원코드
													FROM	사원_사용인코드	JC (NOLOCK) 
															INNER JOIN	(
																		SELECT	사원코드
																		,		MIN(위촉일자)	AS 위촉일자
																		FROM	사원_사용인코드 (NOLOCK) 
																		GROUP BY 사원코드
																		HAVING ISNULL(MIN(위촉일자), '') <> ''
																		)				JD	ON		JC.사원코드 = JD.사원코드
																							AND		JC.위촉일자 = JD.위촉일자
																							AND		LEFT(JC.위촉일자, 6) BETWEEN @P04_MON AND @P02_MON		--@P04_MON AND @P02_MON
																							AND		ISNULL(JC.대표코드여부, 'F') = 'F'						--대표코드제외
															LEFT OUTER JOIN 사원마스터	HU	ON	JC.사원코드 = HU.사원코드
															LEFT OUTER JOIN 점포마스터		BR	ON	HU.점포코드 = BR.점포코드
											
													WHERE	LEFT(JC.위촉일자, 6) BETWEEN @P04_MON AND @P02_MON
													AND		ISNULL(JC.대표코드여부, 'F') = 'F'						--대표코드제외
													AND		ISNULL(HU.점포코드, '') <> ''							--무소속제외
													GROUP BY JC.사원코드
													)	JC	ON	HD.사원코드 = JC.사원코드
							WHERE	JC.사원코드 IS NULL
							GROUP BY HD.점포코드, HD.사원코드
							)	HD
							LEFT OUTER JOIN (
											SELECT	A.NO_EMP
											FROM	(
													SELECT	NR.모집인사원코드			AS NO_EMP
													FROM	계약_장기신계약업로드		NR WITH(NOLOCK)
													WHERE	LEFT(NR.계약일자,6) BETWEEN @P04_MON AND @P02_MON
													AND		NR.접수상태 = '정산'
													GROUP BY NR.모집인사원코드
												
													UNION ALL
													--2016.10.31
													SELECT	NR.사원번호_모집인			AS NO_EMP
													FROM	RAW_자동차						NR (NOLOCK) 

													WHERE	NR.업적년월 BETWEEN @P04_MON AND @P02_MON
													AND		NR.영수유형 = '신규'
													GROUP BY NR.사원번호_모집인
													)	A
											GROUP BY A.NO_EMP
											)	BB	ON	HD.사원코드 = BB.NO_EMP
									
					WHERE	BB.NO_EMP IS NULL
					GROUP BY HD.점포코드, HD.사원코드
					)	HD
					INNER JOIN		(--당월
									SELECT	A.NO_EMP
									FROM	(
											SELECT	NR.모집인사원코드			AS NO_EMP
											FROM	계약_장기신계약업로드		NR WITH(NOLOCK)
											WHERE	LEFT(NR.계약일자,6) BETWEEN @P03_MON AND @업적년월
											AND		NR.접수상태 = '정산'
											GROUP BY NR.모집인사원코드
											
											UNION ALL
											--2016.10.31
											SELECT	NR.사원번호_모집인			AS NO_EMP
											FROM	RAW_자동차						NR (NOLOCK) 

											WHERE	NR.업적년월 BETWEEN @P03_MON AND @업적년월
											AND		NR.영수유형 = '신규'
											GROUP BY NR.사원번호_모집인
											)	A
									GROUP BY A.NO_EMP
									)	BB	ON	HD.사원코드 = BB.NO_EMP

			--WHERE	BB.NO_EMP IS NOT NULL
			GROUP BY HD.점포코드
			)	RD

	GROUP BY RD.CD_BRANCH

END
