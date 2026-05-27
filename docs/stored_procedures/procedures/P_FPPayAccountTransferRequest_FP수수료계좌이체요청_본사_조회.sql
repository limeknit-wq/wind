-- =============================================
-- Author:		S.H.J
-- Create date: 2016.08.10
-- Description: FP수수료 계좌이체 요청(본사) 조회

-- EXEC P_FPPayAccountTransferRequest_FP수수료계좌이체요청_본사_조회 '0000000001','201510','',''
-- =============================================
CREATE PROCEDURE [dbo].[P_FPPayAccountTransferRequest_FP수수료계좌이체요청_본사_조회]
@점포코드		AS NVARCHAR(10)
, @업적년월		AS NVARCHAR(6)
, @직책			AS NVARCHAR(10)
, @송금상태		AS NVARCHAR(10)
AS
BEGIN
	
	SET NOCOUNT ON;

	--신고자료
	SELECT	TF.SEQNO
	,		TF.ACCYYMM
	,		TF.CD_DEPT
	,		CD.단축본부명 as 본부명
	,		CD.지사명
	,		CD.지점명		
	
	,		TF.NO_EMP
	,		TF.NM_KORNAME
	,		HU.직책코드
	,		CASE WHEN HD.특별위촉여부 = 'T' THEN '예' ELSE '아니오' END AS 특별위촉여부

	,		TF.ACCOUNTNUM
	,		TF.BANKNAME
	,		TF.DEPOSITOR
	,		TF.TRANSFER_AMT
	--2015.09.23
    ,       TF.BONSAHOLD_AMT
    ,       TF.PAY_AMOUNT

	,		TF.SENDER_MEMO
	,		TF.RECEIVE_MEMO

	,		ISNULL(TF.YN_SEND, 'F')		AS YN_SEND
	,		TF.ETC_REMARK

	--사원명과 예금주 비교
	,		CASE WHEN TF.NM_KORNAME = TF.DEPOSITOR THEN 'T' ELSE 'F' END	AS 일치여부

	,		ISNULL(CS.YN_CLOSE, 'F')	AS 마감여부
	
	,		1																AS 신청인수
	,		CASE WHEN ISNULL(TF.TRANSFER_AMT, 0) > 0 THEN 1 ELSE 0 END		AS 송금대상
	
	FROM	FI_FPPREMIUM_TRANSFER					TF
			LEFT OUTER JOIN 사원마스터				HU	ON TF.NO_EMP	= HU.사원코드
			LEFT OUTER JOIN 사원_상세1				HD	ON HU.사원코드	= HD.사원코드
			INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드, @업적년월) CD ON TF.CD_DEPT = CD.점포코드
			--마감정보
			LEFT OUTER JOIN FI_TRANSFER_CLOSE		CS	ON	TF.ACCYYMM = CS.ACCYYMM AND TF.CD_DEPT = CS.CD_BRANCH
			
	WHERE	1=1
	AND		TF.ACCYYMM = @업적년월
	AND		TF.YN_SEND LIKE @송금상태 +'%'
	AND		HU.직책코드 LIKE @직책 +'%'

	ORDER BY CD.순서3, TF.NM_KORNAME
	;

END

