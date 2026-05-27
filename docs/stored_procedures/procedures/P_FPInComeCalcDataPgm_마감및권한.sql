

CREATE PROC [dbo].[P_FPInComeCalcDataPgm_마감및권한]
/*========================================================*/
-- 작성일	:	2013.09.25
-- 작성자	:	OH.J.S
-- 설명		:	FP 정산자료 불러오기 - 마감정보
-- 변경이력	:	
-- (KTAMS) EXEC USP_FAPremiumLongShortInsDataV5_Close '201412','%','ADMIN'
/*========================================================*/
 @업적년월		AS	NVARCHAR(6)
,@점포코드		AS	NVARCHAR(10)
,@등록사원코드		AS	NVARCHAR(10)
AS

DECLARE	@CD_DEPT		AS	NVARCHAR(10)
DECLARE @조직권한코드	AS NVARCHAR(10)		--CD_ORG_AUTHORITY

SELECT @조직권한코드=CD_ORG_AUTHORITY FROM SY_SYSUSER
WHERE NO_EMP = @등록사원코드


BEGIN
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON

	--권한 및 소속정보
	--SELECT	@조직권한코드	=	CASE WHEN SY.CD_AUTHORITY IN ('A00','A01','A02','A03','A04','G00','G01','G90','G99')
	--							THEN 'T'
	--							ELSE 'F'
	--							END
	SELECT	@조직권한코드	=	CASE WHEN SY.CD_ORG_AUTHORITY = '00' --IN ('G00','G01','G90','G99')
								THEN 'T'
								ELSE 'F'
								END
	,		@CD_DEPT		=	HU.CD_DEPT
	FROM	SY_SYSUSER					SY
			LEFT OUTER JOIN HU_PERSON	HU	ON	SY.NO_EMP = HU.NO_EMP
	WHERE	ID_USER = @등록사원코드
	;

	--조회조건에서 선택한 지점이 있는 경우 해당 지점으로 마감여부 체크
	IF @점포코드 <> ''
		SET @CD_DEPT = @점포코드;
		
		
	--본사소속은 마감체크 안함
	IF @조직권한코드 = 'T'
		SELECT	'F' AS CLOSED
		,		'T' AS YN_ROWDATA
		;
	ELSE
		BEGIN
			IF EXISTS	(
						SELECT	1
						FROM	FAV5_ACCOUNT_CLOSE
						WHERE	ACCYYMM = @업적년월
						AND		CD_BRANCH = @CD_DEPT
						)
				--마감여부
				SELECT  ISNULL(YN_CLOSE, 'T')	AS CLOSED
				,		ISNULL(YN_ROWDATA, 'F')	AS YN_ROWDATA
				FROM	FAV5_ACCOUNT_CLOSE
				WHERE	ACCYYMM = @업적년월
				AND		CD_BRANCH = @CD_DEPT
				;
			ELSE
				SELECT	'T' AS CLOSED
				,		'F' AS YN_ROWDATA
				;
		END

END


