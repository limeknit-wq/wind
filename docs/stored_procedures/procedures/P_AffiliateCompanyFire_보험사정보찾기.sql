-- =============================================
-- Author:		김정기
-- Create date: 2019.11.22
-- Description: 법인서류신청

-- exec P_AffiliateCompanyFire_보험사정보찾기 'M000003', 'ISR103'
-- =============================================
CREATE PROCEDURE [P_AffiliateCompanyFire_보험사정보찾기]
	@사원코드		VARCHAR(10)	= ''
	,@보험사코드	VARCHAR(10)	= ''
AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
    
	SELECT	A.사원코드
			, B.보험사코드
			, B.사용인코드
			, B.위촉일자
			, B.해촉일자
			, A.변액자격
			, CASE WHEN LEFT(@보험사코드,4) = 'ISR1' THEN A.생보사 ELSE A.손보사 END AS 협회등록보험사
			, CASE WHEN LEFT(@보험사코드,4) = 'ISR2' THEN A.생보사자격 ELSE A.손보사자격 END AS 협회등록자격
			, CONVERT(INT,0) AS 계약건수
	INTO	#TMP_결과
	FROM	사원마스터 AS A
	INNER JOIN
			사원_사용인코드 AS B
	ON		A.사원코드 = B.사원코드
	AND		CONVERT(VARCHAR(8), GETDATE(),112) BETWEEN B.위촉일자 AND B.해촉일자
	WHERE	A.사원코드 = @사원코드
	AND		B.보험사코드 = @보험사코드


	UPDATE	A
	SET		계약건수 = B.계약건수
	FROM	#TMP_결과 AS A
	INNER JOIN (
					SELECT	사원코드
							,COUNT(*) AS 계약건수
					FROM	#TMP_결과 AS A
					INNER JOIN
							계약마스터 AS C
					ON		A.사원코드 = C.수금사원코드 
					AND		C.계약상태 IN ('C01','C07','C06') -- 정상, 실효, 만기
					GROUP BY 사원코드
				) AS B ON A.사원코드 = B.사원코드

	SELECT * FROM #TMP_결과


	
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
