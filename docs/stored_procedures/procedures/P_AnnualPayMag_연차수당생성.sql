-- =============================================
-- Author:		김정기
-- Create date: 2019.04.24
-- Description:	연차수당생성

-- exec P_AnnualPayMag_연차수당생성 '2019','ADMIN'

-- =============================================
CREATE PROCEDURE [dbo].[P_AnnualPayMag_연차수당생성]
	@대상연차년도 VARCHAR(4) = ''
	,@등록사원코드 VARCHAR(10) = ''
	--,@신규사원코드 VARCHAR(10) = ''
AS
BEGIN

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

		--IF ISNULL(@신규사원코드,'') = ''
		--BEGIN
			-- 생성하기전 대상연차년도 삭제
			DELETE FROM 사원_내근_연차수당관리 WHERE 대상연차년도 = @대상연차년도
			
			-- 남은연차 집계
			SELECT	A.사원코드
					, (ISNULL(B.연차,0) - SUM(ISNULL(C.휴가기간, 0)+ISNULL(D.사용연차, 0))) AS 남은연차
					, @대상연차년도 AS 대상연차년도
					, ISNULL(F.기준급여,0) AS 기본급
			INTO	#TMP_내근사원추출
			FROM	사원마스터V AS A
			INNER JOIN
					사원_상세1 AS B
			ON		A.사원코드 = B.사원코드
			LEFT OUTER JOIN
					사원_휴가신청 AS C
			ON		A.사원코드 = C.사원코드
			AND		LEFT(휴가시작일자,4) = @대상연차년도
			AND		휴가구분 = 'A'
			AND		승인상태 = '02' --승인
			LEFT OUTER JOIN
					사원_상세1 AS D
			ON		A.사원코드 = D.사원코드
			AND		CONVERT(VARCHAR(8),GETDATE(),112) <= '20191231' -- 2019/12/31까지만 데이터 필요함
			LEFT OUTER JOIN
					사원_내근_기본급관리 AS F
			ON		A.사원코드 = F.사원코드
			AND     F.기준년월 = ( SELECT MAX(기준년월) FROM 사원_내근_기본급관리 WHERE 사원코드 = F.사원코드)
			WHERE	A.내근여부 = 'T'
			GROUP BY A.사원코드, B.연차, F.기준급여


			-- 연차미사용일수 계산
			-- 월기본급 * 8 /226 * 미사용 연차휴가일수
			SELECT	사원코드
					, 남은연차
					, 대상연차년도
					, FLOOR((((기본급 * 8) / 226) * 남은연차)) AS 지급액
			INTO	#TMP_내근사원추출_연차계산
			FROM	#TMP_내근사원추출
			
			-- 사원_내근_연차수당관리 저장
			INSERT INTO 사원_내근_연차수당관리 (사원코드, 대상연차년도, 미사용일수, 지급액, 등록사원코드, 수정사원코드) 
			SELECT	사원코드, 대상연차년도, 남은연차, 지급액, @등록사원코드, @등록사원코드
			FROM	#TMP_내근사원추출_연차계산 

		--END ELSE
		--BEGIN
		--	-- 사원_내근_연차수당관리 저장
		--	INSERT INTO 사원_내근_연차수당관리 (
		--		사원코드, 대상연차년도, 미사용일수, 지급액, 등록사원코드, 수정사원코드
		--	) VALUES(
		--		@신규사원코드, @대상연차년도, 0, 0, @등록사원코드, @등록사원코드
		--	)
		--	
		--
		--END


	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
