
 
CREATE PROC [dbo].[P_PremiumAccountTransferRequest_계좌이체요청_마감확인]
/*========================================================*/
-- 작성일	:	2016.10.11
-- 작성자	:	BSPARK
-- 설명		:	FP수수료 계좌이체 요청 - 마감정보
-- 변경이력	:		
-- EXEC [USP_PremiumAccountTransferRequest_Sel03] '201112','','',''
/*========================================================*/
 @ACCYYMM			AS	NVARCHAR(6)
,@CD_BRANCH			AS	NVARCHAR(10)
AS

BEGIN
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON

	--마감여부 확인
	SELECT	ISNULL(MAX(TF.YN_CLOSE), 'F')	AS YN_CLOSE	
	FROM	FI_TRANSFER_CLOSE			TF
			--※선택한 조직으로 조회
	        INNER JOIN F_ORG_TopDown_과거시점조직연동(@CD_BRANCH,@ACCYYMM) BB ON TF.CD_BRANCH = BB.점포코드 AND (@ACCYYMM BETWEEN LEFT(BB.시작일,6) AND LEFT(BB.종료일,6)) 

	WHERE	TF.ACCYYMM = @ACCYYMM

	;

END

