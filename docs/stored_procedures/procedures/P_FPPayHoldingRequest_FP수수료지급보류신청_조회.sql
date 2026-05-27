-- =============================================
-- Author:		S.H.J
-- Create date: 2016.05.02
-- Description:	FP정산 수수료 지급보류 신청 조회

-- select * from FAV5_ACCOUNT_HOLDING

-- select * from 점포마스터v

-- exec P_FPPayHoldingRequest_FP수수료지급보류신청_조회 '201510','0000000001','' 
-- =============================================
CREATE PROCEDURE [dbo].[P_FPPayHoldingRequest_FP수수료지급보류신청_조회]
 @ACCYYMM			AS	NVARCHAR(6)
,@CD_DEPT			AS	NVARCHAR(10)
,@NO_EMP			AS	NVARCHAR(10)
AS
BEGIN

	SET NOCOUNT ON;

    SELECT  AH.ACCYYMM
	,		AH.NO_EMP
	,		AH.NM_KORNAME
	,		AH.HOLD_REASON

	,		AH.CD_BRANCH
	,		A.본부명
	,		A.점포명	AS 지점명
--	,		B.본부명		
--	,		B.지사명		
--	,		B.지점명
	
	,		AH.CD_APPROVE
	,		AH.ID_APPROVE
	,		AH.CANCEL_REASON
	,		AH.AFTER_RESULT

	,		AH.NO_REGIST
	,		H1.사원명							AS NM_REGIST
	,		CONVERT(NVARCHAR(22), AH.DT_REGIST, 120)	AS DT_REGIST

	FROM	FAV5_ACCOUNT_HOLDING			AH
			--INNER JOIN F_ORG_TopDown(@CD_DEPT)	A				ON	AH.CD_BRANCH = A.점포코드
			inner JOIN	F_ORG_TopDown_과거시점조직연동(@CD_DEPT,@ACCYYMM) A ON AH.CD_BRANCH = A.점포코드 and @ACCYYMM between left(A.시작일,6) and left(A.종료일,6) and A.점포코드 <> '0000000001'
			LEFT OUTER JOIN 사원마스터		HP	WITH(NOLOCK)	ON	AH.NO_EMP = HP.사원코드
			LEFT OUTER JOIN 사원마스터		H1	WITH(NOLOCK)	ON	AH.NO_REGIST = H1.사원코드
			--inner JOIN 점포마스터V			B	WITH(NOLOCK)	ON	AH.CD_BRANCH = A.점포코드

	WHERE	AH.ACCYYMM = @ACCYYMM

	AND		(CASE WHEN @NO_EMP = '' OR @NO_EMP ='%' THEN '1' ELSE AH.NO_EMP END)
		=	(CASE WHEN @NO_EMP = '' OR @NO_EMP ='%' THEN '1' ELSE @NO_EMP END)

	ORDER BY A.순서1, AH.NM_KORNAME

END

