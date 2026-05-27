
 
CREATE PROC [dbo].[P_PremiumAccountTransferRequest_계좌이체요청_조회]
/*========================================================*/
-- 작성일	:	2016.10.10
-- 작성자	:	BSPARK
-- 설명		:	FP수수료 계좌이체 요청 - 조회
-- 변경이력	:		
-- SELECT * FROM OG_DEPT WHERE NM_DEPT LIKE '%부천%'
-- EXEC [USP_PremiumAccountTransferRequest_Sel01] '201310','A300000','A307000','A307001'
-- EXEC P_PremiumAccountTransferRequest_계좌이체요청_조회	'201609','0000000001','',''
/*========================================================*/
 @업적년월			AS	NVARCHAR(6)
,@점포코드			AS	NVARCHAR(10)
--,@CD_REGION			AS	NVARCHAR(10)
--,@CD_DIVISION		AS	NVARCHAR(10)
--,@CD_BRANCH			AS	NVARCHAR(10)
,@YN_SEND			AS	NVARCHAR(10)
,@직책코드			AS	NVARCHAR(10)
,@사원명            as  nvarchar(20)
AS

BEGIN
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON
   
    if @사원명 is null set @사원명 = ''

	--신고자료
	SELECT	TF.SEQNO
	,		TF.ACCYYMM
	,		BB.본부					AS CD_REGION
	,		BB.지사					AS CD_DIVISION
	,		BB.지점					AS CD_BRANCH
	
	,		TF.NO_EMP
	,		TF.NM_KORNAME
	,		S1.NM_CODE					AS NM_JOBRES
	,		CASE WHEN HD.특별위촉여부 = 'T'
			THEN '예'
			ELSE '아니오'
			END							AS YN_SPECIAL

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
	,		CASE WHEN TF.NM_KORNAME = TF.DEPOSITOR THEN 'T' ELSE 'F' END	AS DIF_CHECK

	,		ISNULL(CS.YN_CLOSE, 'F')	AS YN_CLOSE
	
	,		1																AS APP_COUNT
	,		CASE WHEN ISNULL(TF.TRANSFER_AMT, 0) > 0 THEN 1 ELSE 0 END		AS SND_COUNT
	
	FROM	FI_FPPREMIUM_TRANSFER					TF(nolock)
			LEFT OUTER JOIN 사원마스터				HU(nolock)	ON	TF.NO_EMP = HU.사원코드
			LEFT OUTER JOIN 사원_상세1				HD(nolock)	ON	HU.사원코드 = HD.사원코드
			LEFT OUTER JOIN SY_HRCODE				S1(nolock)	ON	S1.CL_CODE = 'IS10' AND HU.직책코드 = S1.CD_CODE

			--LEFT OUTER JOIN	OG_DEPT					BR	ON	TF.CD_DEPT = BR.CD_DEPT
			--LEFT OUTER JOIN	OG_DEPT					DV	ON	BR.CD_DIVISION = DV.CD_DEPT
			--LEFT OUTER JOIN	OG_DEPT					RG	ON	DV.CD_DIVISION = RG.CD_DEPT
			--※선택한 조직으로 조회
	        INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) BB ON TF.CD_DEPT = BB.점포코드

			--마감정보
			LEFT OUTER JOIN FI_TRANSFER_CLOSE		CS(nolock)	ON	TF.ACCYYMM = CS.ACCYYMM AND TF.CD_DEPT = CS.CD_BRANCH
			
	WHERE TF.ACCYYMM = @업적년월	
	AND		(len(@YN_SEND)=0 OR TF.YN_SEND = @YN_SEND)
	AND		(len(@직책코드)=0 OR HU.직책코드 = @직책코드)
	and     TF.NM_KORNAME like @사원명+'%'
	ORDER BY BB.순서3, TF.NM_KORNAME
	;

END

