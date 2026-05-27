-- =============================================
-- Author:		S.H.J
-- Create date: 2016.06.23
-- 수정자:		BSPARK
-- 수정일:		2016.08.26
-- 수정내용:
--		2016.08.26 인사정보에 계좌정보가 있고 입금계좌관리에 정보가 없는 경우 업데이트
--
-- Description:	FP입금계좌관리 조회
-- =============================================
CREATE PROCEDURE [dbo].[P_FPDepositAccount_FP입금계좌_조회]
@MOD				AS NVARCHAR(1)
, @점포코드			AS NVARCHAR(10)
, @등록수정사번		AS NVARCHAR(10)	
AS
BEGIN

	SET NOCOUNT ON;
	
	IF @MOD = 'S'
	BEGIN
	--인사기본에서 변경된 내용이 있는 경우 삭제
		DELETE	FI
		FROM	FI_FP_ACCOUNT						FI
				INNER JOIN 사원_계좌정보			EA	ON	FI.NO_EMP = EA.사원코드 and convert(varchar(8),getdate(),112) between EA.시작일자 and EA.종료일자 and EA.계좌구분 ='01'
				LEFT OUTER JOIN 사원마스터V			EM	ON	EA.사원코드 = EM.사원코드
				INNER JOIN F_ORG_TopDown(@점포코드)	CD	ON	EM.지점 = CD.점포코드	
				

		WHERE	(
				FI.ACCOUNTNUM	<> EA.계좌번호
		OR		FI.BANKNM		<> EA.은행코드
		OR		FI.DEPOSITOR	<> EA.예금주
		OR		FI.ACCTARGETYN	<> EM.정산대상
		OR		FI.DIVTARGETYN	<> EM.분급대상여부
		OR		FI.STANDARDYN	<> EM.활동여부
				)
		;

		--계좌정보 등록을 위한 신규사원
		INSERT INTO FI_FP_ACCOUNT
		SELECT	EA.사원코드
		,		EA.계좌번호
		,		EA.은행코드
		,		EA.예금주
		,		EM.정산대상
		,		EM.분급대상여부
		,		EM.활동여부
			
		,		@등록수정사번
		,		GETDATE()
		,		@등록수정사번
		,		GETDATE()

		FROM	사원_계좌정보								EA	
				LEFT OUTER JOIN	사원마스터V					EM	ON EA.사원코드 = EM.사원코드 AND convert(varchar(8),getdate(),112) between EA.시작일자 and EA.종료일자  and EA.계좌구분 ='01' 
				INNER JOIN		F_ORG_TopDown(@점포코드)	CD	ON EM.지점 = CD.점포코드
		
		WHERE	1=1
		AND		EA.사원코드 NOT IN	(
									SELECT	NO_EMP
									FROM	FI_FP_ACCOUNT
									)
		;

		--인사정보에 계좌정보가 있고 입금계좌관리에 정보가 없는 경우 업데이트
		UPDATE	FA
		SET		FA.ACCOUNTNUM	=	EA.계좌번호
		,		FA.BANKNM		=	EA.은행코드
		,		FA.DEPOSITOR	=	EA.예금주
		,		FA.ACCTARGETYN	=	EM.정산대상
		,		FA.DIVTARGETYN	=	EM.분급대상여부
		,		FA.STANDARDYN	=	EM.활동여부
		
		,		FA.NO_MODIFY	=	@등록수정사번
		,		FA.DT_MODIFY	=	GETDATE()

		FROM	FI_FP_ACCOUNT								FA	WITH(NOLOCK)
				INNER JOIN 사원_계좌정보					EA	WITH(NOLOCK)	ON	FA.NO_EMP = EA.사원코드	and EA.계좌구분 ='01' AND convert(varchar(8),getdate(),112) between EA.시작일자 and EA.종료일자
				LEFT OUTER JOIN	사원마스터V					EM					ON EA.사원코드 = EM.사원코드 
				INNER JOIN		F_ORG_TopDown(@점포코드)	CD					ON EM.지점 = CD.점포코드
		WHERE	ISNULL(EA.계좌번호, '') <> ''
		AND		ISNULL(FA.ACCOUNTNUM, '') = ''
		AND		EM.정산대상 = 'T'


		--조회			
		SELECT  CD.본부명
				, CD.지사명
				, CD.지점명

				, FA.NO_EMP
				, EM.사원명
				, EM.재직여부
				, FA.ACCOUNTNUM
				, FA.BANKNM
				, FA.DEPOSITOR

				, FA.ACCTARGETYN
				, FA.DIVTARGETYN
				, FA.STANDARDYN 

		FROM	FI_FP_ACCOUNT							FA
				LEFT OUTER JOIN	사원마스터V				EM ON FA.NO_EMP = EM.사원코드
				INNER JOIN	F_ORG_TopDown(@점포코드)	CD ON EM.지점 = CD.점포코드

		WHERE	1=1
		--2015.12.23
		--전체가 보이게
		-- AND EM.정산대상 = 'T'

		ORDER BY CD.순서2, EM.사원명
		
	END

	ELSE IF @MOD = 'C'
	BEGIN
		--마감여부 확인
		SELECT	ISNULL(NM_CODE, 'F')	AS YN_CLOSE	
		FROM	SY_HRCODE
		WHERE	CL_CODE = 'IS135'
		AND		CD_CODE = 'A'
	END



END

