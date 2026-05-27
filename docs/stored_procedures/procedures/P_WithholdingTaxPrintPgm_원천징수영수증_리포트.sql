-- =============================================
-- Author:		S.H.J
-- Create date: 2016.11.04
-- Description:	원천징수영수증 리포트

-- EXEC P_WithholdingTaxPrintPgm_원천징수영수증_리포트 '2016','217135', 58
-- =============================================
CREATE PROCEDURE [dbo].[P_WithholdingTaxPrintPgm_원천징수영수증_리포트]
@귀속년도		AS NVARCHAR(4)
, @사원코드		AS NVARCHAR(10)
, @신청번호		AS BIGINT
 
AS
BEGIN
	SET NOCOUNT ON;

declare @귀속이전년도   VARCHAR(4)='',
		@귀속월도시작	VARCHAR(6)='',
		@귀속월도종료	VARCHAR(6)=''

	SELECT @귀속이전년도 = CONVERT(VARCHAR, CONVERT(INT, @귀속년도) - 1)

	SELECT @귀속월도시작 = @귀속이전년도 + '12'

	SELECT @귀속월도종료 = @귀속년도 + '11'

	
	SELECT  @귀속년도																						AS 귀속년도
	,		'114-86-73903'																					AS 사업자등록번호
	,		'케이지에이에셋(주)'																			AS 상호
	,		NM_EMP																							AS 성명
	,		'서울특별시 강남구 테헤란로8길 21, 1층 (역삼동, 신원빌딩)'								AS 소재지
	,		NM_EMP+' - '+NM_BRANCH																			AS 성명_지점명
	,		(CASE WHEN ISNULL(WT.주민번호비공개,'F') = 'T' THEN LEFT(NO_RES,6)+'*******' ELSE NO_RES END)	AS 주민번호
	,		NO_RES 																							AS ORG_주민번호
	-- 20170316 s 현 주소로 변경
	--,	    [ADDRESS]																						AS 주소
	,		SM.현주소1 + ' ' + SM.현주소2																	AS 주소
	-- 20170316 s 현 주소로 변경
	--,	    left(ACCYYMM,4)																					AS 지급년
	,		@귀속년도																						AS 지급년
	--,		right(accyymm,2)																				AS 지급월
	,		CASE WHEN RIGHT(ACCYYMM, 2) = '12' THEN '01'
				 WHEN RIGHT(ACCYYMM, 2) = '01' THEN '02'
				 WHEN RIGHT(ACCYYMM, 2) = '02' THEN '03'
				 WHEN RIGHT(ACCYYMM, 2) = '03' THEN '04'
				 WHEN RIGHT(ACCYYMM, 2) = '04' THEN '05'
				 WHEN RIGHT(ACCYYMM, 2) = '05' THEN '06'
				 WHEN RIGHT(ACCYYMM, 2) = '06' THEN '07'
				 WHEN RIGHT(ACCYYMM, 2) = '07' THEN '08'
				 WHEN RIGHT(ACCYYMM, 2) = '08' THEN '09'
				 WHEN RIGHT(ACCYYMM, 2) = '09' THEN '10'
				 WHEN RIGHT(ACCYYMM, 2) = '10' THEN '11'
				 WHEN RIGHT(ACCYYMM, 2) = '11' THEN '12'
			END																								AS 지급월
	,		RIGHT(convert(varchar(10), DATEADD(D, -1, DATEADD(M, 1, CONVERT(DATETIME,
			CASE WHEN RIGHT(ACCYYMM, 2) = '12' THEN @귀속년도 + '01'
				 WHEN RIGHT(ACCYYMM, 2) = '01' THEN @귀속년도 + '02'
				 WHEN RIGHT(ACCYYMM, 2) = '02' THEN @귀속년도 + '03'
				 WHEN RIGHT(ACCYYMM, 2) = '03' THEN @귀속년도 + '04'
				 WHEN RIGHT(ACCYYMM, 2) = '04' THEN @귀속년도 + '05'
				 WHEN RIGHT(ACCYYMM, 2) = '05' THEN @귀속년도 + '06'
				 WHEN RIGHT(ACCYYMM, 2) = '06' THEN @귀속년도 + '07'
				 WHEN RIGHT(ACCYYMM, 2) = '07' THEN @귀속년도 + '08'
				 WHEN RIGHT(ACCYYMM, 2) = '08' THEN @귀속년도 + '09'
				 WHEN RIGHT(ACCYYMM, 2) = '09' THEN @귀속년도 + '10'
				 WHEN RIGHT(ACCYYMM, 2) = '10' THEN @귀속년도 + '11'
				 WHEN RIGHT(ACCYYMM, 2) = '11' THEN @귀속년도 + '12'
			END + '01'))), 120), 2)																				AS 지급일
	--,		right(CONVERT(Char(8),	DateAdd(day, -1, DateAdd(month, -2, accyymm + '01')), 112),2)			AS 지급일

	--,	    left(ACCYYMM,4)																					AS 귀속년
	,		@귀속년도																						AS 귀속년
	--,		right(accyymm,2)																				AS 귀속월
	,		CASE WHEN RIGHT(ACCYYMM, 2) = '12' THEN '01'
				 WHEN RIGHT(ACCYYMM, 2) = '01' THEN '02'
				 WHEN RIGHT(ACCYYMM, 2) = '02' THEN '03'
				 WHEN RIGHT(ACCYYMM, 2) = '03' THEN '04'
				 WHEN RIGHT(ACCYYMM, 2) = '04' THEN '05'
				 WHEN RIGHT(ACCYYMM, 2) = '05' THEN '06'
				 WHEN RIGHT(ACCYYMM, 2) = '06' THEN '07'
				 WHEN RIGHT(ACCYYMM, 2) = '07' THEN '08'
				 WHEN RIGHT(ACCYYMM, 2) = '08' THEN '09'
				 WHEN RIGHT(ACCYYMM, 2) = '09' THEN '10'
				 WHEN RIGHT(ACCYYMM, 2) = '10' THEN '11'
				 WHEN RIGHT(ACCYYMM, 2) = '11' THEN '12'
			END																								AS 귀속월
	,	    FIX_AMOUNT																						AS 지급총액
	,	    '3.0%'																							AS 세율
	-- 20170316 S 계산틀림
	--,	    floor((FIX_AMOUNT * 0.03)/10)*10																AS 소득세
	,		FLOOR(FIX_AMOUNT * 0.03 / 10) * 10																AS 소득세
	,		FLOOR((FLOOR(FIX_AMOUNT * 0.03 / 10) * 10) * 0.1 / 10) * 10										AS 지방소득세
	,		FLOOR(FIX_AMOUNT * 0.03 / 10) * 10 + FLOOR((FLOOR(FIX_AMOUNT * 0.03 / 10) * 10) * 0.1 / 10) * 10 AS 세액계
	--						 FLOOR(@ASSESSMENT * 0.03 / 10) * 10;
	--,	    floor(((FIX_AMOUNT * 0.03)*0.01)/10)*10															AS 지방소득세
	--,	    (floor((FIX_AMOUNT * 0.03)/10)*10 + floor(((FIX_AMOUNT * 0.03)*0.01)/10)*10)					AS 세액계	
 
	FROM	IS_WITHHOLDINGFILE							WH
			LEFT OUTER JOIN 사원_원천징수영수증발급		WT ON WH.NO_EMP = WT.사원코드
			LEFT OUTER JOIN 사원마스터                  SM ON SM.사원코드 = WH.NO_EMP
	-- 20170316 S 시작조건 변경
	--WHERE	WH.ACCYYMM LIKE @귀속년도 +'%' 
	WHERE	WH.ACCYYMM >= @귀속월도시작 AND WH.ACCYYMM <= @귀속월도종료
	AND		WH.NO_EMP = @사원코드
	AND		WT.신청번호 = @신청번호
	
	ORDER BY ACCYYMM

 
END

