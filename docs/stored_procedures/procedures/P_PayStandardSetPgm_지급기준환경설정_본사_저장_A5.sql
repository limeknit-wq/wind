-- =============================================
-- Author:		BSPARK
-- Create date: 2016.10.24
-- Description:	통합FP수수료규정(지사용) V5 - 저장(FP수수료 계좌정보 및 정산대상)
-- 수정내용: 2017.03.09 FI_FP_ACCOUNT 에서 사원마스터 로 변경
-- =============================================
CREATE PROCEDURE [dbo].[P_PayStandardSetPgm_지급기준환경설정_본사_저장_A5] 
 @점포명			AS	NVARCHAR(100)	=	''
,@NO_EMP			AS	NVARCHAR(10)
,@사원명			AS	NVARCHAR(20)	=	''
,@퇴직여부			AS	NVARCHAR(4)		=	''

,@ACCOUNTNUM		AS	NVARCHAR(20)	=	''
,@BANKNM			AS	NVARCHAR(30)	=	''
,@DEPOSITOR			AS	NVARCHAR(30)	=	''
,@ACCTARGETYN		AS	NVARCHAR(1)
,@DIVTARGETYN		AS	NVARCHAR(1)
,@STANDARDYN		AS	NVARCHAR(1)

,@NO_REGIST			AS	NVARCHAR(10)
AS 

BEGIN
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON

	-- 정산대상여부		사원마스터
	IF EXISTS	(
				SELECT	*
				FROM	사원마스터
				WHERE	사원코드 = @NO_EMP
				)
		BEGIN
			UPDATE	사원마스터
			SET		정산대상		= @ACCTARGETYN
			,		분급대상여부	= @DIVTARGETYN
			,		활동여부		= @STANDARDYN

			,		수정사원코드	= @NO_REGIST
			,		수정일자		= GETDATE()
			WHERE	사원코드		= @NO_EMP
			;
		END

END

