-- =============================================
-- Author:		김정기
-- Create date: 2019-04-02
-- Description:	BCM수금이관

-- exec P_BcmCollectEscalation_수금이관_조회 'S1','0000000001','','20000101','99991231',''
-- exec P_BcmCollectEscalation_수금이관_조회 'S2','0000000001','1','20000101','99991231',''
-- exec P_BcmCollectEscalation_수금이관_조회 'S2', '0000000001','87','','',''
-- exec P_BcmCollectEscalation_수금이관_조회 'S2', '0000000001','87','','',''

-- =============================================
CREATE PROCEDURE [dbo].[P_BcmCollectEscalation_수금이관_조회_bak2]
	@구분				VARCHAR(2)	= ''
	,@점포코드			VARCHAR(10)	= ''	
	,@이관일련번호		INT			= 0
	,@해촉예정시작일자	VARCHAR(10)	= ''
	,@해촉예정종료일자	VARCHAR(10)	= ''
	,@사원코드			VARCHAR(10)	= ''
AS
BEGIN

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	IF @구분 = 'S1'
	BEGIN
		SELECT	A.이관일련번호
				, B.본부명
				, B.지점명
				, B.권한명 AS 직책
				, A.해촉사원코드
				, B.위촉차월수
				, B.사원명 AS 해촉사원명
				, A.해촉예정일
				, A.이관요청_CM사원코드
				, F.사원명 AS CM사원명
				, A.이관요청_일자
				, A.이관요청_MP승인여부
				, A.이관요청_MP승인사원코드
				, C.사원명 AS MP승인사원명
				, A.이관요청_MP승인일자
				, A.이관요청_EP승인여부
				, A.이관요청_EP승인사원코드
				, D.사원명 AS EP승인사원명
				, A.이관요청_EP승인일자
				, A.이관요청_본사승인여부
				, A.이관요청_본사승인사원코드
				, E.사원명 AS 본사승인사원명
				, A.이관요청_본사승인일자
		FROM	사원_블루계약_이관관리 AS A
		INNER JOIN 
				사원마스터v AS B
		ON		A.해촉사원코드 = B.사원코드
		INNER JOIN 
				F_ORG_TopDown(@점포코드) AS DT
		ON		B.직상점포코드 = DT.점포코드
		LEFT OUTER JOIN
				사원마스터v AS C
		ON		A.이관요청_MP승인사원코드 = C.사원코드 
		LEFT OUTER JOIN
				사원마스터v AS D
		ON		A.이관요청_EP승인사원코드 = D.사원코드
		LEFT OUTER JOIN
				사원마스터v AS E
		ON		A.이관요청_본사승인사원코드 = E.사원코드 
		LEFT OUTER JOIN
				사원마스터v AS F
		ON		A.이관요청_CM사원코드 = F.사원코드
		WHERE	해촉예정일 BETWEEN @해촉예정시작일자 AND @해촉예정종료일자
		AND		해촉사원코드 LIKE @사원코드 + '%'
		ORDER BY A.해촉예정일 DESC
	END

	IF @구분 = 'S2'
	BEGIN
		SELECT	A.이관일련번호
				, SA.본부
				, SA.본부명
				, SA.지점
				, SA.지점명
				, A.해촉사원코드
				, SA.사원명 AS 해촉사원명
				, SA.Mentor사번
				, (SELECT 사원명 FROM 사원마스터V WHERE 사원코드 = SA.Mentor사번) AS Mentor명
				, C.모집_사원코드 AS 모집_사원코드
				, C.모집_사원명
				, C.수금_사원코드 AS 수금_사원코드
				, C.수금_사원명
				, B.보험사코드
				, D.NM_CODE AS 보험사명
				, C.증권번호
				, C.상품명
				, C.계약자명
				, C.주피보험자명
				, C.실보험료
				, (CASE WHEN C.공유율 <> 100 THEN 'Y' ELSE 'N' END) AS C_S
				, B.사용인코드
				, B.위촉일자
				, CASE WHEN B.해촉일자 = '99991231' 
					   THEN '' 
					   ELSE B.해촉일자 
				  END AS 해촉일자
				, CASE WHEN ISNULL(A.이관요청_본사승인사원코드,'') <> '' THEN 'Y' ELSE 'N' END AS 이관요청_본사승인여부
				, CASE WHEN ISNULL(A.이관요청_MP승인사원코드,'') <> '' THEN 'Y' ELSE 'N' END AS 이관요청_MP승인여부
				, CASE WHEN ISNULL(A.이관요청_EP승인사원코드,'') <> '' THEN 'Y' ELSE 'N' END AS 이관요청_EP승인여부
		INTO	#TMP   -- DROP TABLE #TMP
		FROM	사원_블루계약_이관관리 AS A
		INNER JOIN
				사원마스터v AS SA
		ON		A.해촉사원코드 = SA.사원코드
		LEFT OUTER JOIN
				사원_사용인코드 AS B 
		ON		A.해촉사원코드 = B.사원코드
		LEFT OUTER JOIN
				계약마스터 AS F
		ON		A.해촉사원코드 = F.수금사원코드
		AND		B.보험사코드 = F.보험사코드
		LEFT OUTER JOIN
				계약마스터_보유계약V AS C
		ON		F.보험사코드 = C.보험사코드
		AND		F.증권번호 = C.증권번호
		AND		C.계약상태 IN ('C01','C07') -- 정상, 실효
		AND		C.모집자구분 = '1' --대표인것만
		LEFT OUTER JOIN
				sy_hrcode AS D
		ON		B.보험사코드 = D.CD_CODE 
		AND		CL_CODE = 'IS01'
		WHERE	A.이관일련번호 = @이관일련번호
		AND		C.증권번호 IS NOT null
		ORDER BY D.NO_SORT


		SELECT	A.이관일련번호
				, A.본부
				, A.본부명
				, A.지점
				, A.지점명
				, A.해촉사원코드
				, A.해촉사원명
				, A.Mentor사번
				, A.Mentor명
				, A.모집_사원코드
				, A.모집_사원명
				, A.수금_사원코드
				, A.수금_사원명
				, A.보험사코드
				, A.보험사명
				, A.증권번호
				, A.상품명
				, A.계약자명
				, A.주피보험자명
				, A.실보험료
				, A.C_S
				, A.사용인코드
				, A.위촉일자
				, A.해촉일자
				, B.이관요청_QFP사원코드
				, D.사원명 AS 이관요청_QFP사원명
				, B.이관요청_QFP사용인코드
				, '' AS 선택QFP
				,A.이관요청_본사승인여부
				,A.이관요청_MP승인여부
				,A.이관요청_EP승인여부
		FROM	#TMP AS A
		LEFT OUTER JOIN 
				사원_블루계약_이관관리_상세 AS B 
		ON		A.이관일련번호 = B.이관일련번호 
		AND		A.보험사코드 = B.보험사코드
		AND		A.증권번호 = B.증권번호
		LEFT OUTER JOIN 
				사원마스터V AS D
		ON		B.이관요청_QFP사원코드 = D.사원코드 
		
	END

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
