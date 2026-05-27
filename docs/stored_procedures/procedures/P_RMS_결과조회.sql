-- =============================================
-- Author:		오종민
-- Create date: 2017.11.27
-- Description:	RMS 결과 조회

/*
	EXEC P_RMS_결과조회 '1', '201711', '', '0000000001', ''
	EXEC P_RMS_결과조회 '2', '201711'

	EXEC P_RMS_결과조회 '1','202004','','0000000001','M213249'

	select * From RMS_산출결과 where 적용월 = '202007'
*/
-- =============================================
CREATE PROCEDURE [dbo].[P_RMS_결과조회](
	  @구분		VARCHAR(2)	= '1'
	, @적용년월	VARCHAR(6)	= ''
	, @평가등급	VARCHAR(20)	= ''
	, @점포코드	VARCHAR(10)	= ''
	, @사원코드	VARCHAR(10)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	SELECT @평가등급 = ISNULL(@평가등급, '')
	SELECT @사원코드 = ISNULL(@사원코드, '')

	IF @구분 = '0'
	BEGIN
		SELECT	'' AS CD_CODE, '- 전체 -' AS NM_CODE

		UNION ALL

		SELECT	STR_RELATION1 AS CD_CDOE, STR_RELATION1 AS NM_CODE
		FROM	SY_HRCODE
		WHERE	CL_CODE = 'MRM007'
		AND		CD_CODE <> '*'
		AND		YN_USE = 'T'
	END

	IF @구분 = '1'
	BEGIN
		IF @점포코드 = '0000000000'
		BEGIN
			SELECT	 B.사업단, B.사업단명, B.본부, B.본부명,  B.지점, B.지점명,B.센터,B.센터명, B.팀, B.팀명, A.적용월, A.사원코드, A.사원명
					, A.정기_종신, A.생손보계, A.기초리스크, A.연체율, A.연체가중치, A.미유지합계 AS 미유지금액, A.미유지율가중치
					, A.말일자비중, A.말일자가중치, A.근속월수, A.근속월가중치, A.리스크총액, A.보증금액, A.잔존리스크, A.평가등급
					, (CASE WHEN A.전월집중관리여부 ='Y' THEN '전월집중관리대상자' ELSE '' END) AS 전월집중관리여부
			FROM	RMS_산출결과 AS A
			LEFT OUTER JOIN 
					사원마스터V AS B
			ON		A.사원코드 = B.사원코드
			LEFT OUTER JOIN 
					F_ORG_TopDown(@점포코드) AS C
			ON		B.직상점포코드 = C.점포코드
			WHERE	A.적용월 = @적용년월
			AND		CASE WHEN @평가등급 = '' THEN '1' ELSE 평가등급 END
			=		CASE WHEN @평가등급 = '' THEN '1' ELSE @평가등급 END

			AND		CASE WHEN @사원코드 = '' THEN '1' ELSE A.사원코드 END
			=		CASE WHEN @사원코드 = '' THEN '1' ELSE @사원코드 END
			ORDER BY A.잔존리스크 DESC
		END ELSE
		BEGIN
			SELECT	B.사업단, B.사업단명, B.본부, B.본부명,  B.지점, B.지점명,B.센터,B.센터명, B.팀, B.팀명,  A.적용월, A.사원코드, A.사원명
					, A.정기_종신, A.생손보계, A.기초리스크, A.연체율, A.연체가중치, A.미유지합계 AS 미유지금액, A.미유지율가중치
					, A.말일자비중, A.말일자가중치, A.근속월수, A.근속월가중치, A.리스크총액, A.보증금액, A.잔존리스크, A.평가등급
			FROM	RMS_산출결과 AS A
			INNER JOIN
					사원마스터V AS B
			ON		A.사원코드 = B.사원코드
			INNER JOIN 
					F_ORG_TopDown(@점포코드) AS C
			ON		B.직상점포코드 = C.점포코드
			WHERE	적용월 = @적용년월
			AND		CASE WHEN @평가등급 = '' THEN '1' ELSE 평가등급 END
			=		CASE WHEN @평가등급 = '' THEN '1' ELSE @평가등급 END

			AND		CASE WHEN @사원코드 = '' THEN '1' ELSE A.사원코드 END
			=		CASE WHEN @사원코드 = '' THEN '1' ELSE @사원코드 END
			ORDER BY A.잔존리스크 DESC
		END
	END

	IF @구분 = '2'
	BEGIN
		-- 1. #fc등급별구성 생성
		-- DROP TABLE #fc등급별구성
		CREATE TABLE #fc등급별구성(	
			  사업단명		varchar(80)
			, 정상합계		numeric(18, 0)	default 0
			, 관심합계		numeric(18, 0)	default 0
			, 요주의합계	numeric(18, 0)	default 0
			, 집중관리합계	numeric(18, 0)	default 0
			, 총합계		numeric(18, 0)	default 0
		)
	
		INSERT INTO #fc등급별구성
		SELECT	사업단명, SUM(정상) AS 정상, SUM(관심) AS 관심, SUM(요주의) AS 요주의, SUM(집중관리) AS 집중관리
				, SUM(정상 + 관심 + 요주의 + 집중관리) AS 총합계
		FROM	(
					SELECT	B.사업단명
							, CASE WHEN A.평가등급 = '정상'		THEN count(a.평가등급) ELSE 0 END AS 정상
							, CASE WHEN A.평가등급 = '관심'		THEN count(a.평가등급) ELSE 0 END AS 관심
							, CASE WHEN A.평가등급 = '요주의'	THEN count(a.평가등급) ELSE 0 END AS 요주의
							, CASE WHEN A.평가등급 = '집중관리'	THEN count(a.평가등급) ELSE 0 END AS 집중관리
					FROM	RMS_산출결과 AS A (NOLOCK)
					INNER JOIN
							사원마스터V AS B (NOLOCK)
					ON		A.사원코드 = B.사원코드
					WHERE	적용월 = @적용년월
					GROUP BY B.사업단명, A.평가등급
		) AS A
		GROUP BY 사업단명

		--=======================================================================================
		-- 2. #fc등급별구성비율 생성
		-- DROP TABLE #fc등급별구성비율
		CREATE TABLE #fc등급별구성비율(
			  사업단명		varchar(80)
			, 정상비율		numeric(18, 1)	default 0
			, 관심비율		numeric(18, 1)	default 0
			, 요주의비율	numeric(18, 1)	default 0
			, 집중관리비율	numeric(18, 1)	default 0
		)

		INSERT INTO #fc등급별구성비율		
		SELECT	사업단명
				, ROUND((정상합계		/ 총합계) * 100, 1) AS 정상비율
				, ROUND((관심합계		/ 총합계) * 100, 1) AS 관심비율
				, ROUND((요주의합계		/ 총합계) * 100, 1) AS 요주의비율
				, ROUND((집중관리합계	/ 총합계) * 100, 1) AS 집중관리비율
		FROM	#fc등급별구성

		SELECT	A.사업단명			AS 사업단명 
				, A.정상합계		AS 구성_정상
				, A.관심합계		AS 구성_관심
				, A.요주의합계		AS 구성_요주의
				, A.집중관리합계	AS 구성_집중관리
				, A.총합계			AS 구성_총합계
				, B.정상비율		AS 구성비_정상
				, B.관심비율		AS 구성비_관심
				, B.요주의비율		AS 구성비_요주의
				, B.집중관리비율	AS 구성비_집중관리 
		FROM	#fc등급별구성 AS A
		INNER JOIN
				#fc등급별구성비율 AS B
		ON		A.사업단명 = B.사업단명
	END

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
