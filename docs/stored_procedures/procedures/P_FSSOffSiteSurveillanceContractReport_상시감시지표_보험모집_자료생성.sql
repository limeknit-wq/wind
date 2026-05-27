

CREATE PROC [dbo].[P_FSSOffSiteSurveillanceContractReport_상시감시지표_보험모집_자료생성]
/*========================================================*/
-- 작성일	:	2015.02.03
-- 작성자	:	OH.J.S
-- 수정일   :   2016.08.19
-- 수정자   :   BSPARK
-- 설명		:	상시감시지표 - 자동생성(보험계약모집)
-- 변경이력	:	
-- EXEC P_FSSOffSiteSurveillanceContractReport_상시감시지표_보험모집_자료생성 '2016', '1', 'ADMIN'
-- EXEC USP_FSSOffSiteSurveillanceContractReport_Batch01 '2014', '1', 'ADMIN'
-- EXEC USP_FSSOffSiteSurveillanceContractReport_Batch01 '2014', '2', 'ADMIN'
-- EXEC USP_FSSOffSiteSurveillanceContractReport_Batch01 '2014', '3', 'ADMIN'
-- EXEC USP_FSSOffSiteSurveillanceContractReport_Batch01 '2014', '4', 'ADMIN'
-- SELECT * FROM IS_ACCCOMPANY WHERE CD_DEPT = 'A309002'
-- SELECT * FROM FS_OFFSITE_SURVEILLANCE_T01
/*========================================================*/
 @평가년도			AS	NVARCHAR(4)
,@분기			AS	NVARCHAR(1)

,@등록사원코드			AS	NVARCHAR(10)
AS

DECLARE	@M1_MON			AS NVARCHAR(6)
,		@M2_MON			AS NVARCHAR(6)
,		@M3_MON			AS NVARCHAR(6)

,		@PP1_MON		AS NVARCHAR(6)
,		@PP2_MON		AS NVARCHAR(6)
,		@PP3_MON		AS NVARCHAR(6)
,		@PP_FISTDAY		AS NVARCHAR(8)
,		@PP_LASTDAY		AS NVARCHAR(8)

,		@P14_MON1		AS NVARCHAR(6)
,		@P14_MON2		AS NVARCHAR(6)
,		@P14_MON3		AS NVARCHAR(6)
,		@P14_FISTDAY	AS NVARCHAR(8)
,		@P14_LASTDAY	AS NVARCHAR(8)

,		@M1_ENTRUSTDT	AS	NVARCHAR(8)
,		@M2_ENTRUSTDT	AS	NVARCHAR(8)
,		@M3_ENTRUSTDT	AS	NVARCHAR(8)

,		@P24_FISTDAY	AS	NVARCHAR(8)
,		@P24_LASTDAY	AS	NVARCHAR(8)
;

BEGIN
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON


	IF @분기 = '1'
		BEGIN
			SET @M1_MON = @평가년도 + '01';
			SET @M2_MON = @평가년도 + '02';
			SET @M3_MON = @평가년도 + '03';

			SET @M1_ENTRUSTDT = CONVERT(NVARCHAR(8), DATEADD(dd, -1, CAST(@평가년도 + '0201' AS DATETIME)), 112);
			SET @M2_ENTRUSTDT = CONVERT(NVARCHAR(8), DATEADD(dd, -1, CAST(@평가년도 + '0301' AS DATETIME)), 112);
			SET @M3_ENTRUSTDT = CONVERT(NVARCHAR(8), DATEADD(dd, -1, CAST(@평가년도 + '0401' AS DATETIME)), 112);
			
			--전분기
			SET @PP1_MON = CAST((CAST(@평가년도 AS INT) - 1) AS NVARCHAR(4)) + '10';
			SET @PP2_MON = CAST((CAST(@평가년도 AS INT) - 1) AS NVARCHAR(4)) + '11';
			SET @PP3_MON = CAST((CAST(@평가년도 AS INT) - 1) AS NVARCHAR(4)) + '12';
			SET @PP_FISTDAY = CAST((CAST(@평가년도 AS INT) - 1) AS NVARCHAR(4)) + '1001';
			SET @PP_LASTDAY = CONVERT(NVARCHAR(8), DATEADD(dd, -1, CAST(@평가년도 + '0101' AS DATETIME)), 112);

			--24개월전~
			SET @P24_FISTDAY = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, -23, CONVERT(DATETIME, @평가년도 + '0301')), 112), 1, 6) + '01';
			SET @P24_LASTDAY = CONVERT(NVARCHAR(8), DATEADD(dd, -1, CAST(@평가년도 + '0401' AS DATETIME)), 112);

			--14개월전~
			SET @P14_MON1 = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, -13, CONVERT(DATETIME, @평가년도 + '0101')), 112), 1, 6);
			SET @P14_MON2 = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, -13, CONVERT(DATETIME, @평가년도 + '0201')), 112), 1, 6);
			SET @P14_MON3 = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, -13, CONVERT(DATETIME, @평가년도 + '0301')), 112), 1, 6);
			SET @P14_FISTDAY = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, -13, CONVERT(DATETIME, @평가년도 + '0101')), 112), 1, 6) + '01';
			SET @P14_LASTDAY = CONVERT(NVARCHAR(8), DATEADD(dd, -1, CONVERT(NVARCHAR, DATEADD(MM, -12, CONVERT(DATETIME, @평가년도 + '0301')), 112)), 112);
		END
	ELSE IF @분기 = '2'
		BEGIN
			SET @M1_MON = @평가년도 + '04';
			SET @M2_MON = @평가년도 + '05';
			SET @M3_MON = @평가년도 + '06';

			SET @M1_ENTRUSTDT = CONVERT(NVARCHAR(8), DATEADD(dd, -1, CAST(@평가년도 + '0501' AS DATETIME)), 112);
			SET @M2_ENTRUSTDT = CONVERT(NVARCHAR(8), DATEADD(dd, -1, CAST(@평가년도 + '0601' AS DATETIME)), 112);
			SET @M3_ENTRUSTDT = CONVERT(NVARCHAR(8), DATEADD(dd, -1, CAST(@평가년도 + '0701' AS DATETIME)), 112);
			
			--전분기
			SET @PP1_MON = @평가년도 + '01';
			SET @PP2_MON = @평가년도 + '02';
			SET @PP3_MON = @평가년도 + '03';
			SET @PP_FISTDAY = @평가년도 + '0101';
			SET @PP_LASTDAY = CONVERT(NVARCHAR(8), DATEADD(dd, -1, CAST(@평가년도 + '0401' AS DATETIME)), 112);

			--24개월전~
			SET @P24_FISTDAY = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, -23, CONVERT(DATETIME, @평가년도 + '0601')), 112), 1, 6) + '01';
			SET @P24_LASTDAY = CONVERT(NVARCHAR(8), DATEADD(dd, -1, CAST(@평가년도 + '0701' AS DATETIME)), 112);

			--14개월전~
			SET @P14_MON1 = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, -13, CONVERT(DATETIME, @평가년도 + '0401')), 112), 1, 6);
			SET @P14_MON2 = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, -13, CONVERT(DATETIME, @평가년도 + '0501')), 112), 1, 6);
			SET @P14_MON3 = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, -13, CONVERT(DATETIME, @평가년도 + '0601')), 112), 1, 6);
			SET @P14_FISTDAY = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, -13, CONVERT(DATETIME, @평가년도 + '0401')), 112), 1, 6) + '01';
			SET @P14_LASTDAY = CONVERT(NVARCHAR(8), DATEADD(dd, -1, CONVERT(NVARCHAR, DATEADD(MM, -12, CONVERT(DATETIME, @평가년도 + '0601')), 112)), 112);
		END
	ELSE IF @분기 = '3'
		BEGIN
			SET @M1_MON = @평가년도 + '07';
			SET @M2_MON = @평가년도 + '08';
			SET @M3_MON = @평가년도 + '09';

			SET @M1_ENTRUSTDT = CONVERT(NVARCHAR(8), DATEADD(dd, -1, CAST(@평가년도 + '0801' AS DATETIME)), 112);
			SET @M2_ENTRUSTDT = CONVERT(NVARCHAR(8), DATEADD(dd, -1, CAST(@평가년도 + '0901' AS DATETIME)), 112);
			SET @M3_ENTRUSTDT = CONVERT(NVARCHAR(8), DATEADD(dd, -1, CAST(@평가년도 + '1001' AS DATETIME)), 112);
			
			--전분기
			SET @PP1_MON = @평가년도 + '04';
			SET @PP2_MON = @평가년도 + '05';
			SET @PP3_MON = @평가년도 + '06';
			SET @PP_FISTDAY = @평가년도 + '0401';
			SET @PP_LASTDAY = CONVERT(NVARCHAR(8), DATEADD(dd, -1, CAST(@평가년도 + '0701' AS DATETIME)), 112);

			--24개월전~
			SET @P24_FISTDAY = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, -23, CONVERT(DATETIME, @평가년도 + '0901')), 112), 1, 6) + '01';
			SET @P24_LASTDAY = CONVERT(NVARCHAR(8), DATEADD(dd, -1, CAST(@평가년도 + '1001' AS DATETIME)), 112);

			--14개월전~
			SET @P14_MON1 = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, -13, CONVERT(DATETIME, @평가년도 + '0701')), 112), 1, 6);
			SET @P14_MON2 = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, -13, CONVERT(DATETIME, @평가년도 + '0801')), 112), 1, 6);
			SET @P14_MON3 = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, -13, CONVERT(DATETIME, @평가년도 + '0901')), 112), 1, 6);
			SET @P14_FISTDAY = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, -13, CONVERT(DATETIME, @평가년도 + '0701')), 112), 1, 6) + '01';
			SET @P14_LASTDAY = CONVERT(NVARCHAR(8), DATEADD(dd, -1, CONVERT(NVARCHAR, DATEADD(MM, -12, CONVERT(DATETIME, @평가년도 + '0901')), 112)), 112);
		END
	ELSE IF @분기 = '4'
		BEGIN
			SET @M1_MON = @평가년도 + '10';
			SET @M2_MON = @평가년도 + '11';
			SET @M3_MON = @평가년도 + '12';

			SET @M1_ENTRUSTDT = CONVERT(NVARCHAR(8), DATEADD(dd, -1, CAST(@평가년도 + '0101' AS DATETIME)), 112);
			SET @M2_ENTRUSTDT = CONVERT(NVARCHAR(8), DATEADD(dd, -1, CAST(@평가년도 + '1201' AS DATETIME)), 112);
			SET @M3_ENTRUSTDT = @평가년도 + '1231';
			
			--전분기
			SET @PP1_MON = @평가년도 + '07';
			SET @PP2_MON = @평가년도 + '08';
			SET @PP3_MON = @평가년도 + '09';
			SET @PP_FISTDAY = @평가년도 + '0701';
			SET @PP_LASTDAY = CONVERT(NVARCHAR(8), DATEADD(dd, -1, CAST(@평가년도 + '1001' AS DATETIME)), 112);

			--24개월전~
			SET @P24_FISTDAY = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, -23, CONVERT(DATETIME, @평가년도 + '1201')), 112), 1, 6) + '01';
			SET @P24_LASTDAY = @평가년도 + '1231';

			--14개월전~
			SET @P14_MON1 = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, -13, CONVERT(DATETIME, @평가년도 + '1001')), 112), 1, 6);
			SET @P14_MON2 = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, -13, CONVERT(DATETIME, @평가년도 + '1101')), 112), 1, 6);
			SET @P14_MON3 = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, -13, CONVERT(DATETIME, @평가년도 + '1201')), 112), 1, 6);
			SET @P14_FISTDAY = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, -13, CONVERT(DATETIME, @평가년도 + '1001')), 112), 1, 6) + '01';
			SET @P14_LASTDAY = CONVERT(NVARCHAR(8), DATEADD(dd, -1, CONVERT(NVARCHAR, DATEADD(MM, -12, CONVERT(DATETIME, @평가년도 + '1201')), 112)), 112);
		END

	--기등록건 삭제
	DELETE
	FROM	FS_OFFSITE_SURVEILLANCE_T01
	WHERE	년도 = @평가년도
	AND		분기 = @분기
	;

	INSERT INTO	FS_OFFSITE_SURVEILLANCE_T01
	(	년도
	,	분기
	,	점포코드

	,	개설월
	,	점포구분
	,	개설차월

	,	직전분기신계약건수1
	,	직전분기신계약건수2
	,	직전분기신계약건수3
	,	직전분기신계약건수계

	,	조기해지건수1
	,	조기해지건수2
	,	조기해지건수3
	,	조기해지건수계
	,	조기해지율

	,	청약철회건수1
	,	청약철회건수2
	,	청약철회건수3
	,	청약철회건수계
	,	청약철회율

	,	직전24개월평균신계약건수
	,	모집관련민원건수1
	,	모집관련민원건수2
	,	모집관련민원건수3
	,	모집관련민원건수계
	,	모집민원발생율

	,	[14개월전신계약건수1]
	,	[14개월전신계약건수2]
	,	[14개월전신계약건수3]
	,	[14개월전신계약건수계]

	,	[14회차해지계약건수1]
	,	[14회차해지계약건수2]
	,	[14회차해지계약건수3]
	,	[14회차해지계약건수계]
	,	[14회차계약해지율]

	,	등록사원코드
	,	등록일자
	,	수정사원코드
	,	수정일자
	)
	SELECT	@평가년도
	,		@분기
	,		AA.점포코드

	,		AA.개설월
	,		AA.점포구분
	,		AA.개설차월

	,		AA.직전분기신계약건수1
	,		AA.직전분기신계약건수2
	,		AA.직전분기신계약건수3
	,		AA.직전분기신계약건수계

	,		AA.조기해지건수1
	,		AA.조기해지건수2
	,		AA.조기해지건수3
	,		AA.조기해지건수계
	,		AA.조기해지율

	,		AA.청약철회건수1
	,		AA.청약철회건수2
	,		AA.청약철회건수3
	,		AA.청약철회건수계
	,		AA.청약철회율

	,		AA.직전24개월평균신계약건수

	,		AA.모집관련민원건수1
	,		AA.모집관련민원건수2
	,		AA.모집관련민원건수3
	,		AA.모집관련민원건수계
	,		AA.모집민원발생율

	,		AA.[14개월전신계약건수1]
	,		AA.[14개월전신계약건수2]
	,		AA.[14개월전신계약건수3]
	,		AA.[14개월전신계약건수계]

	,		AA.[14회차해지계약건수1]
	,		AA.[14회차해지계약건수2]
	,		AA.[14회차해지계약건수3]
	,		AA.[14회차해지계약건수계]
	,		AA.[14회차계약해지율]
	
	,		@등록사원코드
	,		GETDATE()
	,		@등록사원코드
	,		GETDATE()
	FROM	(
			SELECT	BR.점포코드

			,		ISNULL(MAX(B1.개설월), '')						AS 개설월
			,		ISNULL(MAX(B1.점포구분), '')					AS 점포구분
			,		ISNULL(MAX(B1.개설차월), 0)						AS 개설차월
			
			,		SUM(ISNULL(RD.직전분기신계약건수1, 0))			AS 직전분기신계약건수1
			,		SUM(ISNULL(RD.직전분기신계약건수2, 0))			AS 직전분기신계약건수2
			,		SUM(ISNULL(RD.직전분기신계약건수3, 0))			AS 직전분기신계약건수3
			,		SUM(ISNULL(RD.직전분기신계약건수계, 0))			AS 직전분기신계약건수계
			
			,		SUM(ISNULL(RD.조기해지건수1, 0))				AS 조기해지건수1
			,		SUM(ISNULL(RD.조기해지건수2, 0))				AS 조기해지건수2
			,		SUM(ISNULL(RD.조기해지건수3, 0))				AS 조기해지건수3
			,		SUM(ISNULL(RD.조기해지건수계, 0))				AS 조기해지건수계
			,		CASE WHEN SUM(ISNULL(RD.직전분기신계약건수계, 0)) = 0
					THEN 0
					ELSE (SUM(ISNULL(RD.조기해지건수계, 0)) * 1.0) / (SUM(ISNULL(RD.직전분기신계약건수계, 0)) * 1.0)
					END												AS 조기해지율

			,		SUM(ISNULL(RD.청약철회건수1, 0))				AS 청약철회건수1
			,		SUM(ISNULL(RD.청약철회건수2, 0))				AS 청약철회건수2
			,		SUM(ISNULL(RD.청약철회건수3, 0))				AS 청약철회건수3
			,		SUM(ISNULL(RD.청약철회건수계, 0))				AS 청약철회건수계
			,		CASE WHEN SUM(ISNULL(RD.직전분기신계약건수계, 0)) = 0
					THEN 0
					ELSE (SUM(ISNULL(RD.청약철회건수계, 0)) * 1.0) / (SUM(ISNULL(RD.직전분기신계약건수계, 0)) * 1.0)
					END												AS 청약철회율

			,		SUM(ISNULL(RD.직전24개월평균신계약건수, 0))		AS 직전24개월평균신계약건수
			
			,		SUM(ISNULL(RD.모집관련민원건수1, 0))			AS 모집관련민원건수1
			,		SUM(ISNULL(RD.모집관련민원건수2, 0))			AS 모집관련민원건수2
			,		SUM(ISNULL(RD.모집관련민원건수3, 0))			AS 모집관련민원건수3
			,		SUM(ISNULL(RD.모집관련민원건수계, 0))			AS 모집관련민원건수계
			,		CASE WHEN SUM(ISNULL(RD.직전24개월평균신계약건수, 0)) = 0
					THEN 0
					ELSE (SUM(ISNULL(RD.모집관련민원건수계, 0)) * 1.0) / (SUM(ISNULL(RD.직전24개월평균신계약건수, 0)) * 1.0)
					END												AS 모집민원발생율
			
			,		SUM(ISNULL(RD.[14개월전신계약건수1], 0))		AS [14개월전신계약건수1]
			,		SUM(ISNULL(RD.[14개월전신계약건수2], 0))		AS [14개월전신계약건수2]
			,		SUM(ISNULL(RD.[14개월전신계약건수3], 0))		AS [14개월전신계약건수3]
			,		SUM(ISNULL(RD.[14개월전신계약건수계], 0))		AS [14개월전신계약건수계]
			
			,		SUM(ISNULL(RD.[14회차해지계약건수1], 0))		AS [14회차해지계약건수1]
			,		SUM(ISNULL(RD.[14회차해지계약건수2], 0))		AS [14회차해지계약건수2]
			,		SUM(ISNULL(RD.[14회차해지계약건수3], 0))		AS [14회차해지계약건수3]
			,		SUM(ISNULL(RD.[14회차해지계약건수계], 0))		AS [14회차해지계약건수계]
			,		CASE WHEN SUM(ISNULL(RD.[14개월전신계약건수계], 0)) = 0
					THEN 0
					ELSE (SUM(ISNULL(RD.[14회차해지계약건수계], 0)) * 1.0) / (SUM(ISNULL(RD.[14개월전신계약건수계], 0)) * 1.0)
					END												AS [14회차계약해지율]
			
			FROM	
					(
					--점포기준을 잡기 위해
					SELECT	BB.점포코드

					,		0					AS 직전분기신계약건수1
					,		0					AS 직전분기신계약건수2
					,		0					AS 직전분기신계약건수3
					,		0					AS 직전분기신계약건수계

					,		0					AS 조기해지건수1
					,		0					AS 조기해지건수2
					,		0					AS 조기해지건수3
					,		0					AS 조기해지건수계

					,		0					AS 청약철회건수1
					,		0					AS 청약철회건수2
					,		0					AS 청약철회건수3
					,		0					AS 청약철회건수계

					,		0					AS 직전24개월평균신계약건수

					,		0					AS 모집관련민원건수1
					,		0					AS 모집관련민원건수2
					,		0					AS 모집관련민원건수3
					,		0					AS 모집관련민원건수계

					,		0					AS [14개월전신계약건수1]
					,		0					AS [14개월전신계약건수2]
					,		0					AS [14개월전신계약건수3]
					,		0					AS [14개월전신계약건수계]

					,		0					AS [14회차해지계약건수1]
					,		0					AS [14회차해지계약건수2]
					,		0					AS [14회차해지계약건수3]
					,		0					AS [14회차해지계약건수계]
					FROM	점포마스터	BB
					WHERE	ISDATE(BB.협회신고일) = 1
					AND		ISNULL(BB.협회폐쇄일, '') = ''

					--신계약건수
					UNION ALL
					SELECT	CASE WHEN ISDATE(AC.협회신고일) <> 1
							THEN AD.점포코드
							ELSE R01.점포코드
							END					AS 점포코드

					,		R01.CNT1			AS 직전분기신계약건수1
					,		R01.CNT2			AS 직전분기신계약건수2
					,		R01.CNT3			AS 직전분기신계약건수3
					,		R01.CNTTOT			AS 직전분기신계약건수계

					,		0					AS 조기해지건수1
					,		0					AS 조기해지건수2
					,		0					AS 조기해지건수3
					,		0					AS 조기해지건수계

					,		0					AS 청약철회건수1
					,		0					AS 청약철회건수2
					,		0					AS 청약철회건수3
					,		0					AS 청약철회건수계

					,		0					AS 직전24개월평균신계약건수

					,		0					AS 모집관련민원건수1
					,		0					AS 모집관련민원건수2
					,		0					AS 모집관련민원건수3
					,		0					AS 모집관련민원건수계

					,		0					AS [14개월전신계약건수1]
					,		0					AS [14개월전신계약건수2]
					,		0					AS [14개월전신계약건수3]
					,		0					AS [14개월전신계약건수계]

					,		0					AS [14회차해지계약건수1]
					,		0					AS [14회차해지계약건수2]
					,		0					AS [14회차해지계약건수3]
					,		0					AS [14회차해지계약건수계]

					FROM	--DBO.UFN_GET_3MONTHS_NEWCONTRACT_QUARTER(@PP1_MON, @PP2_MON, @PP3_MON, @PP_LASTDAY)	R01
							(
							--신계약건수 및 월납P
							SELECT	NR.점포코드

							,		ISNULL(SUM(NR.CNT1), 0)		AS CNT1
							,		ISNULL(SUM(NR.CNT2), 0)		AS CNT2
							,		ISNULL(SUM(NR.CNT3), 0)		AS CNT3
							,		ISNULL(SUM(NR.CNT1), 0)
								+	ISNULL(SUM(NR.CNT2), 0)
								+	ISNULL(SUM(NR.CNT3), 0)		AS CNTTOT

							,		ISNULL(SUM(NR.MON1), 0)		AS MON1
							,		ISNULL(SUM(NR.MON2), 0)		AS MON2
							,		ISNULL(SUM(NR.MON3), 0)		AS MON3

							,		ROUND(
											(ISNULL(SUM(NR.MON1), 0) + ISNULL(SUM(NR.MON2), 0) + ISNULL(SUM(NR.MON3), 0))
										/	(ISNULL(SUM(NR.SAL1), 0) + ISNULL(SUM(NR.SAL2), 0) + ISNULL(SUM(NR.SAL3), 0))
											, 2)					AS AVER
							FROM	(
									SELECT	DP.점포코드

									,		SUM(CASE WHEN NR.접수상태 = '정산' AND LEFT(NR.계약일자, 6) = @PP1_MON AND OC.납입주기 = '월납' THEN 1 ELSE 0 END)	AS CNT1
									,		SUM(CASE WHEN NR.접수상태 = '정산' AND LEFT(NR.계약일자, 6) = @PP2_MON AND OC.납입주기 = '월납' THEN 1 ELSE 0 END)	AS CNT2
									,		SUM(CASE WHEN NR.접수상태 = '정산' AND LEFT(NR.계약일자, 6) = @PP3_MON AND OC.납입주기 = '월납' THEN 1 ELSE 0 END)	AS CNT3

									,		SUM(CASE WHEN NR.접수상태 = '정산' AND LEFT(NR.계약일자, 6) = @PP1_MON AND OC.납입주기 = '월납' THEN ISNULL(NR.월납P, 0) ELSE 0 END)	AS MON1
									,		SUM(CASE WHEN NR.접수상태 = '정산' AND LEFT(NR.계약일자, 6) = @PP2_MON AND OC.납입주기 = '월납' THEN ISNULL(NR.월납P, 0) ELSE 0 END)	AS MON2
									,		SUM(CASE WHEN NR.접수상태 = '정산' AND LEFT(NR.계약일자, 6) = @PP3_MON AND OC.납입주기 = '월납' THEN ISNULL(NR.월납P, 0) ELSE 0 END)	AS MON3

									,		MAX(CASE WHEN NR.접수상태 = '정산' AND LEFT(NR.계약일자, 6) = @PP1_MON AND OC.납입주기 = '월납' THEN 1 ELSE 0 END)	AS SAL1
									,		MAX(CASE WHEN NR.접수상태 = '정산' AND LEFT(NR.계약일자, 6) = @PP2_MON AND OC.납입주기 = '월납' THEN 1 ELSE 0 END)	AS SAL2
									,		MAX(CASE WHEN NR.접수상태 = '정산' AND LEFT(NR.계약일자, 6) = @PP3_MON AND OC.납입주기 = '월납' THEN 1 ELSE 0 END)	AS SAL3

									FROM	계약_장기신계약업로드			NR	(NOLOCK)
											LEFT OUTER JOIN 계약마스터		OC	(NOLOCK)	ON	NR.보험사코드	= OC.보험사코드 AND NR.증권번호 = OC.증권번호
											LEFT OUTER JOIN 사원마스터		EP	(NOLOCK)	ON	OC.모집사원코드 = EP.사원코드
											LEFT OUTER JOIN 점포마스터		DP	(NOLOCK)	ON	EP.점포코드		= DP.점포코드

									WHERE	1=1
									AND		NR.계약일자 BETWEEN @PP1_MON + '01' AND @PP_LASTDAY
									--AND		DP.CON_COMPANY = 'AAKG'
									AND		NR.접수상태 = '정산'	--모두 정산 기준 (TAMS A:접수 S:정산)

									AND		CASE WHEN LEFT(NR.보험사코드, 4) = 'ISR2' AND OC.보종코드 = '일반' THEN '0' ELSE '1' END
										=	CASE WHEN LEFT(NR.보험사코드, 4) = 'ISR2' AND OC.보종코드 = '일반' THEN '1' ELSE '1' END
									GROUP BY DP.점포코드
									)	NR
							GROUP BY NR.점포코드
							) R01
							LEFT OUTER JOIN 점포마스터	AC	ON	R01.점포코드 = AC.점포코드
							LEFT OUTER JOIN 점포마스터	AD	ON	AC.직할점포코드 = AD.점포코드

					--조기해지건수
					UNION ALL
					SELECT	CASE WHEN ISDATE(AC.협회신고일) <> 1
							THEN AD.점포코드
							ELSE R02.점포코드
							END					AS 점포코드

					,		0					AS 직전분기신계약건수1
					,		0					AS 직전분기신계약건수2
					,		0					AS 직전분기신계약건수3
					,		0					AS 직전분기신계약건수계

					,		R02.B_CNT1			AS 조기해지건수1
					,		R02.B_CNT2			AS 조기해지건수2
					,		R02.B_CNT3			AS 조기해지건수3
					,		R02.B_CNTTOT		AS 조기해지건수계

					,		0					AS 청약철회건수1
					,		0					AS 청약철회건수2
					,		0					AS 청약철회건수3
					,		0					AS 청약철회건수계

					,		0					AS 직전24개월평균신계약건수

					,		0					AS 모집관련민원건수1
					,		0					AS 모집관련민원건수2
					,		0					AS 모집관련민원건수3
					,		0					AS 모집관련민원건수계

					,		0					AS [14개월전신계약건수1]
					,		0					AS [14개월전신계약건수2]
					,		0					AS [14개월전신계약건수3]
					,		0					AS [14개월전신계약건수계]

					,		0					AS [14회차해지계약건수1]
					,		0					AS [14회차해지계약건수2]
					,		0					AS [14회차해지계약건수3]
					,		0					AS [14회차해지계약건수계]

					FROM	--DBO.UFN_GET_3MONTHS_EARLY_CANCEL_QUARTER(@M1_MON, @M2_MON, @M3_MON, @M3_ENTRUSTDT, @PP_FISTDAY, @PP_LASTDAY)	R02
							(
							--전분기 신계약건  중 동 분기말까지 조기해지된 건수
							SELECT	BS.점포코드

							,		ISNULL(SUM(BS.B_CNT1), 0)		AS B_CNT1
							,		ISNULL(SUM(BS.B_CNT2), 0)		AS B_CNT2
							,		ISNULL(SUM(BS.B_CNT3), 0)		AS B_CNT3
							,		ISNULL(SUM(BS.B_CNT1), 0)
								+	ISNULL(SUM(BS.B_CNT2), 0)
								+	ISNULL(SUM(BS.B_CNT3), 0)		AS B_CNTTOT
									
							FROM	(
									SELECT	BS.소속지점코드_수금인				AS 점포코드

									,		SUM(CASE WHEN LEFT(BS.소멸해지일자, 6) = @M1_MON THEN 1 ELSE 0 END)	AS B_CNT1
									,		SUM(CASE WHEN LEFT(BS.소멸해지일자, 6) = @M2_MON THEN 1 ELSE 0 END)	AS B_CNT2
									,		SUM(CASE WHEN LEFT(BS.소멸해지일자, 6) = @M3_MON THEN 1 ELSE 0 END)	AS B_CNT3

									FROM	불완전판매_ROWDATA					BS	
											INNER JOIN 계약_장기신계약업로드	NR	ON	BS.보험사코드 = NR.보험사코드 AND BS.증권번호 = NR.증권번호

											LEFT OUTER JOIN 계약마스터	OC	ON	BS.보험사코드 = OC.보험사코드 AND BS.증권번호 = OC.증권번호

									WHERE	1=1
									AND		BS.소멸해지일자 BETWEEN @M1_MON + '01' AND @M3_ENTRUSTDT
									AND		BS.해지사유_IS152 <> '청약철회'

									AND		NR.계약일자 BETWEEN @M1_MON + '01' AND @M3_ENTRUSTDT
									--AND		NR.CON_COMPANY = 'AAKG'
									AND		NR.접수상태 = '정산'	--모두 정산 기준

									AND		CASE WHEN LEFT(NR.보험사코드, 4) = 'ISR2' AND OC.보종코드 = '일반' THEN '0' ELSE '1' END
										=	CASE WHEN LEFT(NR.보험사코드, 4) = 'ISR2' AND OC.보종코드 = '일반' THEN '1' ELSE '1' END

									GROUP BY BS.소속지점코드_수금인
									)	BS
							GROUP BY BS.점포코드
							)							R02
							LEFT OUTER JOIN 점포마스터	AC	ON	R02.점포코드 = AC.점포코드
							LEFT OUTER JOIN 점포마스터	AD	ON	AC.직할점포코드 = AD.점포코드

					--청약철회건수
					UNION ALL
					SELECT	CASE WHEN ISDATE(AC.협회신고일) <> 1
							THEN AD.점포코드
							ELSE R03.점포코드
							END					AS 점포코드

					,		0					AS 직전분기신계약건수1
					,		0					AS 직전분기신계약건수2
					,		0					AS 직전분기신계약건수3
					,		0					AS 직전분기신계약건수계

					,		0					AS 조기해지건수1
					,		0					AS 조기해지건수2
					,		0					AS 조기해지건수3
					,		0					AS 조기해지건수계
					
					,		R03.B_CNT1			AS 청약철회건수1
					,		R03.B_CNT2			AS 청약철회건수2
					,		R03.B_CNT3			AS 청약철회건수3
					,		R03.B_CNTTOT		AS 청약철회건수계

					,		0					AS 직전24개월평균신계약건수

					,		0					AS 모집관련민원건수1
					,		0					AS 모집관련민원건수2
					,		0					AS 모집관련민원건수3
					,		0					AS 모집관련민원건수계

					,		0					AS [14개월전신계약건수1]
					,		0					AS [14개월전신계약건수2]
					,		0					AS [14개월전신계약건수3]
					,		0					AS [14개월전신계약건수계]

					,		0					AS [14회차해지계약건수1]
					,		0					AS [14회차해지계약건수2]
					,		0					AS [14회차해지계약건수3]
					,		0					AS [14회차해지계약건수계]

					FROM	--DBO.UFN_GET_3MONTHS_SUBSCRIP_CANCEL_QUARTER(@M1_MON, @M2_MON, @M3_MON, @M3_ENTRUSTDT, @PP_FISTDAY, @PP_LASTDAY)	R03
							(
							--전분기 신계약건  중 동 분기말까지 조기해지된 건수
							SELECT	BS.점포코드

							,		ISNULL(SUM(BS.B_CNT1), 0)		AS B_CNT1
							,		ISNULL(SUM(BS.B_CNT2), 0)		AS B_CNT2
							,		ISNULL(SUM(BS.B_CNT3), 0)		AS B_CNT3
							,		ISNULL(SUM(BS.B_CNT1), 0)
								+	ISNULL(SUM(BS.B_CNT2), 0)
								+	ISNULL(SUM(BS.B_CNT3), 0)		AS B_CNTTOT
									
							FROM	(
									SELECT	BS.소속지점코드_수금인				AS 점포코드

									,		SUM(CASE WHEN LEFT(BS.소멸해지일자, 6) = @M1_MON THEN 1 ELSE 0 END)	AS B_CNT1
									,		SUM(CASE WHEN LEFT(BS.소멸해지일자, 6) = @M2_MON THEN 1 ELSE 0 END)	AS B_CNT2
									,		SUM(CASE WHEN LEFT(BS.소멸해지일자, 6) = @M3_MON THEN 1 ELSE 0 END)	AS B_CNT3

									FROM	불완전판매_ROWDATA					BS	
											INNER JOIN 계약_장기신계약업로드	NR	ON	BS.보험사코드 = NR.보험사코드 AND BS.증권번호 = NR.증권번호

											LEFT OUTER JOIN 계약마스터	OC	ON	BS.보험사코드 = OC.보험사코드 AND BS.증권번호 = OC.증권번호

									WHERE	1=1
									AND		BS.소멸해지일자 BETWEEN @M1_MON + '01' AND @M3_ENTRUSTDT
									AND		BS.해지사유_IS152 = '청약철회'

									AND		NR.계약일자 BETWEEN @M1_MON + '01' AND @M3_ENTRUSTDT
									--AND		NR.CON_COMPANY = 'AAKG'
									AND		NR.접수상태 = '정산'	--모두 정산 기준

									AND		CASE WHEN LEFT(NR.보험사코드, 4) = 'ISR2' AND OC.보종코드 = '일반' THEN '0' ELSE '1' END
										=	CASE WHEN LEFT(NR.보험사코드, 4) = 'ISR2' AND OC.보종코드 = '일반' THEN '1' ELSE '1' END

									GROUP BY BS.소속지점코드_수금인
									)	BS
							GROUP BY BS.점포코드
							)							R03
							LEFT OUTER JOIN 점포마스터	AC	ON	R03.점포코드 = AC.점포코드
							LEFT OUTER JOIN 점포마스터	AD	ON	AC.직할점포코드 = AD.점포코드

					--직전 24개월평균 신계약 건수
					UNION ALL
					SELECT	CASE WHEN ISDATE(AC.협회신고일) <> 1
							THEN AD.점포코드
							ELSE R04.점포코드
							END					AS 점포코드

					,		0					AS 직전분기신계약건수1
					,		0					AS 직전분기신계약건수2
					,		0					AS 직전분기신계약건수3
					,		0					AS 직전분기신계약건수계

					,		0					AS 조기해지건수1
					,		0					AS 조기해지건수2
					,		0					AS 조기해지건수3
					,		0					AS 조기해지건수계
					
					,		0					AS 청약철회건수1
					,		0					AS 청약철회건수2
					,		0					AS 청약철회건수3
					,		0					AS 청약철회건수계

					,		R04.CNTAVG			AS 직전24개월평균신계약건수

					,		0					AS 모집관련민원건수1
					,		0					AS 모집관련민원건수2
					,		0					AS 모집관련민원건수3
					,		0					AS 모집관련민원건수계

					,		0					AS [14개월전신계약건수1]
					,		0					AS [14개월전신계약건수2]
					,		0					AS [14개월전신계약건수3]
					,		0					AS [14개월전신계약건수계]

					,		0					AS [14회차해지계약건수1]
					,		0					AS [14회차해지계약건수2]
					,		0					AS [14회차해지계약건수3]
					,		0					AS [14회차해지계약건수계]

					FROM	--DBO.UFN_GET_24MONTHS_NEWCONTRACT_AVERAGE(@P24_FISTDAY, @P24_LASTDAY)	R04
							(
							--동 분기말 기준 직전 24개월의 월평균 신계약 건수
							SELECT	RD.점포코드
							,		CNTTOT	=	SUM(RD.CNT1)
							,		SALMON	=	CAST(MAX(RD.SALES_MON) AS INT)
							,		CNTAVG	=	ROUND(SUM(RD.CNT1) * 1.0 / CAST(MAX(RD.SALES_MON) AS INT), 2)

							FROM	(
									SELECT	DP.점포코드
									,		CASE WHEN CAST(MAX(B1.SALES_MON) AS INT) > 24
											THEN	24
											ELSE
													CASE WHEN CAST(MAX(B1.SALES_MON) AS INT) < 1
													THEN	1
													ELSE	ISNULL(MAX(B1.SALES_MON), 24)
													END
											END																					AS SALES_MON
									,		SUM(CASE WHEN NR.접수상태 = '정산' AND OC.납입주기 = '월납' THEN 1 ELSE 0 END)		AS CNT1

									FROM	계약_장기신계약업로드				NR	(NOLOCK)
											LEFT OUTER JOIN 계약마스터			OC	(NOLOCK) ON	NR.보험사코드 = OC.보험사코드 AND NR.증권번호 = OC.증권번호
											LEFT OUTER JOIN 사원마스터			EP	(NOLOCK)	ON	OC.모집사원코드 = EP.사원코드
											LEFT OUTER JOIN 점포마스터			DP	(NOLOCK)	ON	EP.점포코드		= DP.점포코드
											LEFT OUTER JOIN (
															--점포정보
															SELECT	AC.점포코드
															,		SALES_MON	=	CASE WHEN ISDATE(AC.설립승인일) = 1 
																					THEN DATEDIFF(MONTH	, CONVERT(DATETIME, SUBSTRING(AC.설립승인일, 1, 4) + '-' + SUBSTRING(AC.설립승인일, 5, 2) + '-' + SUBSTRING(AC.설립승인일, 7, 2), 120)
																										, @P24_LASTDAY
																										) + 1
																					ELSE 0
																					END

															FROM	점포마스터				AC
															WHERE	1=1
															AND		AC.점포영업유무 = 'T'
															)	B1	ON	DP.점포코드 = B1.점포코드

									WHERE	1=1
									AND		NR.계약일자 BETWEEN @P24_FISTDAY AND @P24_LASTDAY
									--AND		NR.CON_COMPANY = 'AAKG'
									AND		NR.접수상태 = '정산'	--모두 정산 기준

									AND		CASE WHEN LEFT(NR.보험사코드, 4) = 'ISR2' AND OC.보종코드 = '일반' THEN '0' ELSE '1' END
										=	CASE WHEN LEFT(NR.보험사코드, 4) = 'ISR2' AND OC.보종코드 = '일반' THEN '1' ELSE '1' END
									GROUP BY DP.점포코드
									)	RD
							GROUP BY RD.점포코드
							)							R04

							LEFT OUTER JOIN 점포마스터	AC	ON	R04.점포코드 = AC.점포코드
							LEFT OUTER JOIN 점포마스터	AD	ON	AC.직할점포코드 = AD.점포코드

					----모집관련민원건수
					--UNION ALL
					--SELECT	CASE WHEN ISDATE(AC.OPENDT) <> 1
					--		THEN AD.CD_DEPT
					--		ELSE R06.CD_DEPT
					--		END					AS CD_DEPT

					--,		0					AS 직전분기신계약건수1
					--,		0					AS 직전분기신계약건수2
					--,		0					AS 직전분기신계약건수3
					--,		0					AS 직전분기신계약건수계

					--,		0					AS 조기해지건수1
					--,		0					AS 조기해지건수2
					--,		0					AS 조기해지건수3
					--,		0					AS 조기해지건수계

					--,		0					AS 청약철회건수1
					--,		0					AS 청약철회건수2
					--,		0					AS 청약철회건수3
					--,		0					AS 청약철회건수계

					--,		0					AS 직전24개월평균신계약건수

					--,		0					AS 모집관련민원건수1
					--,		0					AS 모집관련민원건수2
					--,		0					AS 모집관련민원건수3
					--,		0					AS 모집관련민원건수계

					--,		0					AS [14개월전신계약건수1]
					--,		0					AS [14개월전신계약건수2]
					--,		0					AS [14개월전신계약건수3]
					--,		0					AS [14개월전신계약건수계]

					--,		0					AS [14회차해지계약건수1]
					--,		0					AS [14회차해지계약건수2]
					--,		0					AS [14회차해지계약건수3]
					--,		0					AS [14회차해지계약건수계]

					--FROM	DBO.UFN_GET_3MONTHS_NEWCONTRACT_PRE14MONTHS(@P14_MON1, @P14_MON2, @P14_MON3, @P14_FISTDAY, @P14_LASTDAY)	R06
					--		LEFT OUTER JOIN IS_ACCCOMPANY	AC	ON	R06.CD_DEPT = AC.CD_DEPT
					--		LEFT OUTER JOIN IS_ACCCOMPANY	AD	ON	AC.BJ_COMPANY = AD.CD_COMPANY
					--14개월전 신계약 건수
					UNION ALL
					SELECT	CASE WHEN ISDATE(AC.협회신고일) <> 1
							THEN AD.점포코드
							ELSE R07.점포코드
							END					AS 점포코드

					,		0					AS 직전분기신계약건수1
					,		0					AS 직전분기신계약건수2
					,		0					AS 직전분기신계약건수3
					,		0					AS 직전분기신계약건수계

					,		0					AS 조기해지건수1
					,		0					AS 조기해지건수2
					,		0					AS 조기해지건수3
					,		0					AS 조기해지건수계

					,		0					AS 청약철회건수1
					,		0					AS 청약철회건수2
					,		0					AS 청약철회건수3
					,		0					AS 청약철회건수계

					,		0					AS 직전24개월평균신계약건수

					,		0					AS 모집관련민원건수1
					,		0					AS 모집관련민원건수2
					,		0					AS 모집관련민원건수3
					,		0					AS 모집관련민원건수계

					,		R07.B_CNT1			AS [14개월전신계약건수1]
					,		R07.B_CNT2			AS [14개월전신계약건수2]
					,		R07.B_CNT3			AS [14개월전신계약건수3]
					,		R07.B_CNTTOT		AS [14개월전신계약건수계]

					,		0					AS [14회차해지계약건수1]
					,		0					AS [14회차해지계약건수2]
					,		0					AS [14회차해지계약건수3]
					,		0					AS [14회차해지계약건수계]

					FROM	--DBO.UFN_GET_3MONTHS_14TIMES_CANCEL_QUARTER(@M1_MON, @M2_MON, @M3_MON, @M3_ENTRUSTDT, @P14_FISTDAY, @P14_LASTDAY)	R07
							(
							--14회차월에 해지(해약, 실효, 취소 포함)된 계약 건수
							SELECT	BS.점포코드

							,		ISNULL(SUM(BS.B_CNT1), 0)		AS B_CNT1
							,		ISNULL(SUM(BS.B_CNT2), 0)		AS B_CNT2
							,		ISNULL(SUM(BS.B_CNT3), 0)		AS B_CNT3
							,		ISNULL(SUM(BS.B_CNT1), 0)
								+	ISNULL(SUM(BS.B_CNT2), 0)
								+	ISNULL(SUM(BS.B_CNT3), 0)		AS B_CNTTOT
									
							FROM	(
									SELECT	BS.소속지점코드_수금인				AS 점포코드

									,		SUM(CASE WHEN LEFT(BS.소멸해지일자, 6) = @M1_MON THEN 1 ELSE 0 END)	AS B_CNT1
									,		SUM(CASE WHEN LEFT(BS.소멸해지일자, 6) = @M2_MON THEN 1 ELSE 0 END)	AS B_CNT2
									,		SUM(CASE WHEN LEFT(BS.소멸해지일자, 6) = @M3_MON THEN 1 ELSE 0 END)	AS B_CNT3

									FROM	불완전판매_ROWDATA					BS	
											INNER JOIN 계약_장기신계약업로드	NR	ON	BS.보험사코드 = NR.보험사코드 AND BS.증권번호 = NR.증권번호

											LEFT OUTER JOIN 계약마스터			OC	ON	BS.보험사코드 = OC.보험사코드 AND BS.증권번호 = OC.증권번호

									WHERE	1=1
									AND		BS.납입횟수 = 14
									AND		BS.소멸해지일자 BETWEEN @M1_MON + '01' AND @M3_ENTRUSTDT
									AND		BS.해지사유_IS152 <> '청약철회'

									AND		NR.계약일자 BETWEEN @M1_MON + '01' AND @M3_ENTRUSTDT
									--AND		NR.CON_COMPANY = 'AAKG'
									AND		NR.접수상태 = '정산'	--모두 정산 기준

									AND		CASE WHEN LEFT(NR.보험사코드, 4) = 'ISR2' AND OC.보종코드 = '일반' THEN '0' ELSE '1' END
										=	CASE WHEN LEFT(NR.보험사코드, 4) = 'ISR2' AND OC.보종코드 = '일반' THEN '1' ELSE '1' END

									GROUP BY BS.소속지점코드_수금인
									)	BS
							GROUP BY BS.점포코드
							)							R07
							LEFT OUTER JOIN 점포마스터	AC	ON	R07.점포코드 = AC.점포코드
							LEFT OUTER JOIN 점포마스터	AD	ON	AC.직할점포코드 = AD.점포코드
					)							RD	
					LEFT OUTER JOIN 점포마스터		BR	WITH(NOLOCK)	ON	RD.점포코드 = BR.점포코드
					LEFT OUTER JOIN 점포마스터		DV	WITH(NOLOCK)	ON	BR.직상점포코드 = DV.점포코드
					LEFT OUTER JOIN 점포마스터		RG	WITH(NOLOCK)	ON	DV.직상점포코드 = RG.점포코드
					LEFT OUTER JOIN (
									--점포정보
									SELECT	AC.점포코드
									,		LEFT(AC.설립승인일, 6)	AS 개설월
									,		개설차월	=	CASE WHEN ISDATE(AC.설립승인일) = 1 
															THEN DATEDIFF(MONTH	, CONVERT(DATETIME, SUBSTRING(AC.설립승인일, 1, 4) + '-' + SUBSTRING(AC.설립승인일, 5, 2) + '-' + SUBSTRING(AC.설립승인일, 7, 2), 120)
																				, CASE @분기
																					WHEN '1' THEN CONVERT(DATETIME, @평가년도 + '-03-01', 120)
																					WHEN '2' THEN CONVERT(DATETIME, @평가년도 + '-06-01', 120)
																					WHEN '3' THEN CONVERT(DATETIME, @평가년도 + '-09-01', 120)
																					WHEN '4' THEN CONVERT(DATETIME, @평가년도 + '-12-01', 120)
																					END
																				) + 1
															ELSE 0
															END
									,		AC.점포구분

									FROM	점포마스터					AC	
									WHERE	1=1
									--AND		AC.YN_LEASEDISPLAY = 'T'
									)			B1	ON	RD.점포코드 = B1.점포코드

			WHERE	1=1
			--AND		LEFT(RD.CD_DEPT, 3) <> 'A00'	--본사제외
			AND		RG.점포코드 IS NOT NULL
			GROUP BY RG.점포코드, DV.점포코드, BR.점포코드, RD.점포코드
			)	AA
	WHERE	1=1
	;

END

