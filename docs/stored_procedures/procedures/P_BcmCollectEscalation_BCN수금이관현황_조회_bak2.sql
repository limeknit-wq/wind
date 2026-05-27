-- =============================================
-- Author:		김정기
-- Create date: 2019-04-11
-- Description:	BCM수금이관현황 조회

-- exec P_BcmCollectEscalation_BCN수금이관현황_조회 '0000000001','','' -- 1379
-- select 계약상태,* from 계약마스터 where 증권번호 = '217027009788'
-- select 계약상태,* from 계약마스터 where 증권번호 = '0012232546'

-- select * from 사원_블루계약_이관관리_상세 -- 1379


-- =============================================
Create PROCEDURE [dbo].[P_BcmCollectEscalation_BCN수금이관현황_조회_bak2]
	@점포코드			VARCHAR(10)	= ''	
	,@사원코드			VARCHAR(10)	= ''
	,@보험사코드		VARCHAR(10) = ''
AS
BEGIN

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	SELECT	A.증권번호
			,A.보험사코드
			,F.NM_CODE AS 보험사명
			,C.상품명
			,C.계약자명
			,C.주피보험자명 AS 보험자명
			,C.실보험료 AS 보험료
			, (CASE WHEN D.공유율 <> 100 THEN 'Y' ELSE 'N' END) AS C_S
			,I.해촉예정일
			,B.본부명				AS 변경전_본부명
			,B.지점명				AS 변경전_지점명
			,A.해촉사원코드			AS 변경전_수금사원코드
			,B.사원명				AS 변경전_수금사원명
			,G.사용인코드			AS 변경전_사용인코드
			,E.본부명				AS 변경후_본부명
			,E.지점명				AS 변경후_지점명
			,A.이관요청_QFP사원코드 AS 변경후_수금사원코드
			,E.사원명				AS 변경후_수금사원명
			,H.사용인코드			AS 변경후_사용인코드
	FROM	사원_블루계약_이관관리_상세 AS A (NOLOCK)
	INNER JOIN 
			사원마스터v AS B
	ON		A.해촉사원코드 = B.사원코드 
	INNER JOIN 
			F_ORG_TopDown(@점포코드) AS DT
	ON		B.직상점포코드 = DT.점포코드
	INNER JOIN 
			계약마스터 AS C
	ON		A.이관요청_QFP사원코드 = C.수금사원코드
	AND		A.증권번호 = C.증권번호
	AND		A.보험사코드 = C.보험사코드
	AND		C.계약상태 IN ('C01','C07') -- 정상, 실효
	INNER JOIN 
			계약마스터_보유계약V AS D
	ON		C.증권번호 = D.증권번호
	AND		C.보험사코드 = D.보험사코드
	AND		모집자구분 = '1'-- 대표인것만
	LEFT OUTER JOIN 
			사원마스터V AS E
	ON		A.이관요청_QFP사원코드 = E.사원코드 
	LEFT OUTER JOIN 
			SY_HRCODE AS F
	ON		A.보험사코드 = F.CD_CODE 
	AND		F.CL_CODE  = 'IS01'
	LEFT OUTER JOIN
			사원_사용인코드 AS G
	ON		A.해촉사원코드 = G.사원코드
	AND		A.보험사코드 = G.보험사코드
	LEFT OUTER JOIN
			사원_사용인코드 AS H
	ON		A.이관요청_QFP사원코드 = H.사원코드
	AND		A.보험사코드 = H.보험사코드
	LEFT OUTER JOIN
			사원_블루계약_이관관리 AS I
	ON		A.이관일련번호 = I.이관일련번호
	AND		A.해촉사원코드 = I.해촉사원코드
	WHERE	A.해촉사원코드 LIKE @사원코드 + '%'
	AND		A.보험사코드 LIKE @보험사코드 + '%'
	
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
