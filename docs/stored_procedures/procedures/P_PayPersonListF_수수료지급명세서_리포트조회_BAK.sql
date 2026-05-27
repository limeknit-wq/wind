
-- =============================================
-- Author:		Y.H.Y
-- Create date: 2019.04.30
-- Description:	급여명세서(본인) 리포트 조회

-- exec P_PayPersonListF_수수료지급명세서_리포트조회 'RPT01','000966','201901'
-- =============================================
Create PROCEDURE [dbo].[P_PayPersonListF_수수료지급명세서_리포트조회_BAK] 
	@화면순서		VARCHAR(5)
	,@사원코드		VARCHAR(10)	 = ''
	,@업적년월		VARCHAR(6)
AS
BEGIN
	
	SET NOCOUNT ON;

	IF @화면순서 = 'RPT01'	--사원정보
	BEGIN
		SELECT
			본부	,본부명		,지점		,지점명		,팀	
			,팀명	,직책		,사원코드	,사원명
		FROM 사원마스터V
		WHERE 사원코드 = @사원코드
	END

	IF @화면순서 = 'RPT02'	--생명보험사
	BEGIN
		SELECT 
			산출년월										, 사원코드											, A.보험사코드
			, B.보험사명 AS 보험사명						, SUM(신계약건수) AS 신계약건수						, SUM(초회환산P) AS 초회환산P	
			, SUM(MC) AS MET_MC								, SUM(성적이월NMC) AS MET_NMC						, SUM(MC) AS 타생보_신인CREDIT		
			, SUM(성적이월NMC) AS 타생보_신인NC				, SUM(0) AS 당월환수성적							, SUM(환수성적) AS 익월환수예상성적
			, ROUND(AVG(응당6유지율),1,1) AS 응당6유지율	, ROUND(AVG(확정25유지율),1,1) AS 확정25유지율
		FROM 계약_유지율_보험사별 A
		LEFT OUTER JOIN 계약마스터v B ON A.보험사코드 = B.보험사코드
		INNER JOIN SY_HRCODE C(NOLOCK) ON A.보험사코드 = C.CD_CODE and C.CL_CODE = 'IS01'  -- and b.STR_RELATION2 => L:생보, N:손보
		WHERE 사원코드 = '000346'
		  AND 산출년월 = '201901'
		  AND C.STR_RELATION2 = 'L' --C.STR_RELATION2 => L:생보, N:손보
		GROUP BY 산출년월, 사원코드, A.보험사코드, B.보험사명
		ORDER BY A.보험사코드 DESC -- 총계ROW 마지막
	END

	IF @화면순서 = 'RPT03'	--손해보험사
	BEGIN
		SELECT 
			산출년월					, 사원코드						, A.보험사코드
			, B.보험사명 AS 보험사명	, SUM(신계약건수) AS 장기건수	, SUM(보험료) AS 장기보험료
			, SUM(일반) AS 일반보험료	, SUM(자동차) AS 자동차보험료					
		FROM 계약_유지율_보험사별 A
		LEFT OUTER JOIN 계약마스터v B ON A.보험사코드 = B.보험사코드
		INNER JOIN SY_HRCODE C(NOLOCK) ON A.보험사코드 = C.CD_CODE and C.CL_CODE = 'IS01'  -- and b.STR_RELATION2 => L:생보, N:손보
		WHERE 사원코드 = @사원코드
		  AND 산출년월 = @업적년월
		  AND C.STR_RELATION2 = 'N' --C.STR_RELATION2 => L:생보, N:손보
		GROUP BY 산출년월, 사원코드, A.보험사코드, B.보험사명
		ORDER BY A.보험사코드 DESC -- 총계ROW 마지막

	END

	IF @화면순서 = 'RPT04'	--수수료지급내역(왼쪽)
	BEGIN
		SELECT * FROM (
			SELECT 
				산출년월				, 사원코드									, A.보험사코드
				, '생명보험사' AS 구분	, ISNULL(B.보험사명,'생보사 Total') AS 항목	, SUM(보험료) AS 금액					
			
			FROM 계약_유지율_보험사별 A
			LEFT OUTER JOIN 계약마스터v B ON A.보험사코드 = B.보험사코드
			INNER JOIN SY_HRCODE C(NOLOCK) ON A.보험사코드 = C.CD_CODE and C.CL_CODE = 'IS01'  -- and b.STR_RELATION2 => L:생보, N:손보
			WHERE 사원코드 = @사원코드
			  AND 산출년월 = @업적년월
			  AND C.STR_RELATION2 = 'L' --C.STR_RELATION2 => L:생보, N:손보
			GROUP BY ROLLUP( (산출년월, 사원코드, A.보험사코드, B.보험사명) )	-- ROLLUP (( A,B,C... )) : 소계없이 총계만 출력
			

			UNION ALL

			SELECT 
				산출년월				, 사원코드									, A.보험사코드
				, '손해보험사' AS 구분	, ISNULL(B.보험사명,'손보사 Total') AS 항목	, SUM(보험료) AS 금액					
			
			FROM 계약_유지율_보험사별 A
			LEFT OUTER JOIN 계약마스터v B ON A.보험사코드 = B.보험사코드
			INNER JOIN SY_HRCODE C(NOLOCK) ON A.보험사코드 = C.CD_CODE and C.CL_CODE = 'IS01'  -- and b.STR_RELATION2 => L:생보, N:손보
			WHERE 사원코드 = @사원코드
			  AND 산출년월 = @업적년월
			  AND C.STR_RELATION2 = 'N' --C.STR_RELATION2 => L:생보, N:손보
			GROUP BY ROLLUP( (산출년월, 사원코드, A.보험사코드, B.보험사명) )	-- ROLLUP (( A,B,C... )) : 소계없이 총계만 출력

			UNION ALL

			SELECT 
				지급년월 AS 산출년월, 사원코드, '' AS 보험사코드, '기타수수료 Total' AS 구분 , '' AS 항목, 기타수수료 AS 금액 
			FROM 수수료집계_사원
			WHERE 사원코드 = @사원코드
			  AND 지급년월 = @업적년월

			UNION ALL

			SELECT 
				지급년월 AS 산출년월, 사원코드, '' AS 보험사코드, '수수료 Total - ①' AS 구분 , '' AS 항목, 수수료합계 AS 금액 
			FROM 수수료집계_사원
			WHERE 사원코드 = @사원코드
			  AND 지급년월 = @업적년월
		)TMP
		
	END

	IF @화면순서 = 'RPT05'	--수수료지급내역(오른쪽) 미환수,적립금
	BEGIN

		SELECT 
			지급년월, 사원코드, 전월미환수합계, 당월미환수합계, 전월적립합계, 당월적립액, 0 AS 당월지급, (전월적립합계 + 당월적립액 + 실지급액) AS 총적립
			, 조서상선지급_생보, 조서상선지급_손보, 소득세, 주민세, 기타공제합계, (소득세 + 주민세 + 기타공제합계) AS 공제Total, 실지급액, 0 AS 구수당Total
		FROM 수수료집계_사원 
		WHERE 사원코드 = @사원코드
			AND 지급년월 = @업적년월

		  
	END
END
