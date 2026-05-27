-- =============================================
-- Author:		S.H.J
-- Create date: 2016.04.15
-- Description:	FP수수료정산(본사) - 추가수수료업로드(본사)

-- drop PROCEDURE P_AddPayUploadPgm_추가수수료업로드_조회

-- EXEC [P_AddPayUploadPgm_추가수수료업로드_조회] 'EX','','0000000001',''
-- =============================================
CREATE PROCEDURE [dbo].[P_AddPayUploadPgm_추가수수료업로드_조회]
@MOD				AS	NVARCHAR(2)
,@ACCYYMM			AS	NVARCHAR(6)
,@CD_DEPT			AS	NVARCHAR(10)
,@NO_EMP			AS	NVARCHAR(10)    --사원번호

AS
BEGIN
	
	SET NOCOUNT ON;
	
	IF @MOD = 'M'
		BEGIN
			--1 사용자정의 수수료만 조회한다.
			SELECT  AR.NO_EMP
			,		AR.NM_KORNAME
			,		AR.ACCITEMNAME
			,		AR.PAY_AMOUNT
			,		(case when AR.TAX_YN = 'T' then 1 else 0 end) AS TAX_YN
			,		(case when AR.DDT_YN = 'T' then 1 else 0 end) AS DDT_YN

			
			,		AR.SEQNO
			,		AR.CD_BRANCH
			,		ISNULL(HP.지점명,A.점포명) AS 지점명
	
			,		AR.ACCITEMCODE
		
			,		AR.REC_COUNT
			,		AR.CVT_AMOUNT
			,		AR.CAL_AMOUNT
			,		AR.ADD_AMOUNT
			

			
			,		AR.CONTRACT_LIST
			,		AR.USE_YN
			,		AR.ACCYYMM
			
			
			,		'0'					AS CHECKED
			FROM	FAV5_PREMIUM_ACCITEM_RESULT			AR WITH(NOLOCK)
					LEFT OUTER JOIN 사원마스터V					HP	WITH(NOLOCK)	ON	AR.NO_EMP = HP.사원코드
					INNER JOIN	F_ORG_TopDown(@CD_DEPT) A	ON AR.CD_BRANCH = A.점포코드

			WHERE	AR.ACCYYMM = @ACCYYMM
			AND		LEFT(AR.ACCITEMCODE, 3) = 'F99'		--사용자정의 수수료만
			AND		AR.NO_EMP LIKE @NO_EMP + '%'

			ORDER BY A.순서1, AR.NM_KORNAME, AR.ACCITEMCODE
		END

	ELSE IF @MOD = 'DP' -- 엑셀 업로드시 사원의 소속정보 가져오기
	BEGIN
		/*IF EXISTS	(
				SELECT	1
				FROM	사원마스터V
				WHERE	사원코드 = @NO_EMP
				)*/

		SELECT	BR.점포코드		
		,		BR.지점명		
		,		HU.사원명

		FROM	사원마스터				HU WITH(NOLOCK)
				LEFT OUTER JOIN	점포마스터V		BR WITH(NOLOCK)	ON	HU.점포코드 = BR.점포코드

		WHERE	HU.사원코드 = @NO_EMP
	END

	ELSE IF @MOD = 'EX' -- 엑셀 업로드시 사원의 소속정보 가져오기
	BEGIN

		SELECT	HU.점포코드		
		,			HU.지점명	
		,			HU.사원코드	
		
		FROM		사원마스터v											HU WITH(NOLOCK)
				INNER JOIN F_ORG_TopDown_과거시점조직연동(@CD_DEPT, @ACCYYMM) CD ON HU.점포코드 = CD.점포코드
		--WHERE	LEFT(HU.과거조직코드, 3) <> 'A00'
	END


END

