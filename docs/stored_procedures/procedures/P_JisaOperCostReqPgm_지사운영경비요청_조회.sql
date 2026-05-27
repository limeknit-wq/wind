-- =============================================
-- Author:		S.H.J
-- Create date: 2016.03.30
-- Description:	지사운영경비 요청 - 경비 신청 내역 조회

-- exec  P_JisaOperCostReqPgm_지사운영경비요청_조회 'EX'
-- =============================================
CREATE PROCEDURE [dbo].[P_JisaOperCostReqPgm_지사운영경비요청_조회]
@GBN				AS	NVARCHAR(2)	=''
,@ACCYYMM			AS	NVARCHAR(8) =''

,@CD_DEPT			AS	NVARCHAR(10)=''
,@시작일자			AS	NVARCHAR(8)	=''
,@종료일자			AS	NVARCHAR(8)	=''
,@APP_STATUS		AS	NVARCHAR(10)=''

AS
BEGIN
	
	SET NOCOUNT ON;

	IF @GBN = 'CH' -- 마감체크
		BEGIN
			SELECT	ACCYYMM, YN_CLOSE
			FROM	FI_EXPENSE_CLOSE
			WHERE	ACCYYMM = @ACCYYMM
		END
	
	ELSE IF @GBN = 'S'
		BEGIN
			SELECT  FI.SEQNO, FI.APP_DATE, FI.CD_COMPANY, DP.본부명, DP.지사명, DP.지점명, FI.APP_NO_EMP, FI.APP_NM_KORNAME, FI.APP_AMOUNT, FI.BANKNM
					, FI.ACCOUNTNUM, FI.DEPOSITOR, FI.APP_BIGO, FI.PAYCHASU, FI.APP_STATUS
					,ISNULL(CL.YN_CLOSE, 'F')	AS YN_CLOSE
			
			FROM	FI_EXPENSE_COST_APPLY FI 
					LEFT OUTER JOIN	점포_계좌정보			AC	on AC.ACC_ITEMCD = 'A03' and FI.CD_COMPANY = AC.CD_COMPANY
					LEFT OUTER JOIN 점포_계좌마스터			AM	on AC.ACCOUNTNUM =	AM.ACCOUNTNUM
					LEFT OUTER JOIN	FI_EXPENSE_CLOSE		CL	on LEFT(FI.APP_DATE, 6) = CL.ACCYYMM
					INNER JOIN		F_ORG_TopDown(@CD_DEPT) DP	on FI.CD_COMPANY	 = DP.점포코드

			WHERE	FI.APP_DATE BETWEEN @시작일자 AND @종료일자
			AND		FI.APP_STATUS like @APP_STATUS +'%'

			ORDER BY FI.APP_DATE, DP.순서1
		END

	ELSE IF @GBN = 'EX'
	BEGIN
		SELECT A.CD_COMPANY, B.BANKNM, A.ACCOUNTNUM, B.DEPOSITOR 
		FROM 점포_계좌정보				A
		LEFT OUTER JOIN 점포_계좌마스터	B ON A.ACCOUNTNUM = B.ACCOUNTNUM	
		where A.ACC_ITEMCD = 'A03' -- 지사경비 ,  A01: 수수료/차입금, A02: 적립금/위험충당금, A04:위험충당금환급
	END
	 



END

