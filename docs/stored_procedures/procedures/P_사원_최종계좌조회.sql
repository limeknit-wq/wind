-- =============================================
-- Author: 서정배
-- Create date: 2017-04-05
-- Description:	사원최종계좌조회
-- exec P_사원_최종계좌조회 '219841', '01'
-- =============================================
CREATE PROCEDURE [dbo].[P_사원_최종계좌조회]
@사원코드					AS	VARCHAR(10) = ''
,@계좌구분						AS	VARCHAR(2) = '01'
AS
BEGIN
	SET NOCOUNT ON;

	SELECT @계좌구분 = ISNULL(@계좌구분, '01')

	SELECT		T1.사원코드
	,			T1.은행코드
	,			T1.계좌번호
	,			T1.예금주
	,			T2.NM_CODE 은행명
	FROM		사원_계좌정보		T1
				LEFT OUTER JOIN SY_HRCODE T2 ON T2.CL_CODE = 'IS46' AND T2.YN_USE = 'T' AND T2.CD_CODE = T1.은행코드
	WHERE		T1.종료일자 = '99991231'
	AND			T1.계좌구분 = @계좌구분
	AND			T1.사원코드 = @사원코드
END
