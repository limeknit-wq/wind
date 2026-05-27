











-- ==================================================
-- Author:      Y.H.Y
-- Create date: 2019-07-08
-- Description: 경리회계 미환수관리 수수료상세 팝업 (커미션&오버라이드)

-- EXEC P_경리회계_미환수관리_수수료커미션_상세조회 '001039', '201904'
-- ==================================================
CREATE PROCEDURE [dbo].[P_경리회계_미환수관리_수수료커미션_상세조회]
@사원코드			AS VARCHAR(10)
,@지급년월			AS VARCHAR(6)




AS
BEGIN
	
	SET NOCOUNT ON;
	
	--**************************** 임시 테이블 생성 (시작) ****************************
	 CREATE TABLE #결과(
 		[사원코드]			[VARCHAR](10) NULL,
		[지급년월]			[VARCHAR](6)  NULL,
		[수수료코드]		[VARCHAR](10) NULL,
		[수수료명]			[VARCHAR](50) NULL,
		[보험사코드]		[VARCHAR](10) NULL,
		[증권번호]			[VARCHAR](50) NULL,
		[구분]				[VARCHAR](50) NULL,
		[수수료금액]		[float] DEFAULT 0
	 )

		BEGIN
			--가. Pay_지급수수료_수수료합계(TA,Commission,Mentoring Bonus,MP Override 2,MP Override,TA,대체계약환수_유지커미션대체계약환수,동행월납Promotion,수금수당,신인정착지원수당 I,타생보M.B,타생보TA)
			INSERT #결과(지급년월, 사원코드, 수수료금액, 수수료코드, 수수료명, 보험사코드, 증권번호, 구분)
			SELECT A.지급년월, A.사원코드, CASE WHEN A.수수료명 IN ('타생보TA', '타생보M.B') AND A.보험사코드 <> 'ISR112' AND A.구분 = '분급적립지급' THEN SUM(A.지급액)
												WHEN A.수수료명 IN ('TA','Commission','Mentoring Bonus','MP Override 2','MP Override','TA'
																	,'대체계약환수_유지커미션','대체계약환수','동행월납Promotion','수금수당','신인정착지원수당 I') AND A.보험사코드 = 'ISR112' THEN SUM(A.지급액)
												ELSE 0
											END
					, A.수수료코드, A.수수료명, A.보험사코드, '' AS 증권번호, A.구분
			FROM Pay_지급수수료_수수료합계 A (NOLOCK)
			WHERE A.지급년월 = @지급년월
			  AND A.수수료명 IN ('TA','Commission','Mentoring Bonus','MP Override 2','MP Override','TA'
								,'대체계약환수_유지커미션','대체계약환수','동행월납Promotion','수금수당','신인정착지원수당 I','타생보M.B','타생보TA')
			  AND A.보험사코드 = 'ISR112'
			  AND A.사원코드 = @사원코드
			GROUP BY A.지급년월, A.사원코드, A.수수료명, A.보험사코드, A.수수료코드, A.구분

		   -- 나. Pay_지급수수료_증권번호별항목(Commission적립지급)
			INSERT #결과(지급년월, 사원코드, 수수료금액, 수수료코드, 수수료명, 보험사코드, 증권번호, 구분)
			SELECT 
				A.지급년월, A.사원코드, SUM(A.지급액), A.수수료코드, A.수수료명, A.보험사코드, '' AS 증권번호, '' AS 구분
			FROM Pay_지급수수료_증권번호별항목 A (NOLOCK)
			WHERE A.지급년월 = @지급년월
			  AND A.수수료명 = 'Commission적립지급'
			  AND A.보험사코드 = 'ISR112'
			  AND A.사원코드 = @사원코드
			GROUP BY A.지급년월, A.사원코드, A.수수료명, A.보험사코드, A.수수료코드

		   -- 다. Pay_지급수수료_인명별항목(Mentoring Bonus,MP Override)
			INSERT #결과(지급년월, 사원코드, 수수료금액, 수수료코드, 수수료명, 보험사코드, 증권번호, 구분)
			SELECT 
					A.지급년월, A.사원코드, CASE WHEN A.수수료명 IN ('Mentoring Bonus','MP Override') AND A.보험사코드 = 'ISR112' AND A.구분 = '분급적립지급' THEN SUM(A.지급액)
												ELSE 0
											END
					, A.수수료코드, A.수수료명, A.보험사코드, '' AS 증권번호, A.구분
			FROM Pay_지급수수료_인명별항목 A (NOLOCK)
			WHERE A.지급년월 = @지급년월
			  AND A.수수료명 IN ('Mentoring Bonus','MP Override')
			  AND A.사원코드 = @사원코드
			  AND A.구분 = '분급적립지급'
			GROUP BY A.지급년월, A.사원코드, A.수수료코드, A.수수료명, A.보험사코드, A.구분

		   -- 다_2. Pay_지급수수료_인명별항목(타원수사 MP Override분급적립지급)
			INSERT #결과(지급년월, 사원코드, 수수료금액, 수수료코드, 수수료명, 보험사코드, 증권번호, 구분)
			SELECT 
				A.지급년월,A.사원코드,SUM(A.지급액) AS 지급액, A.수수료코드, A.수수료명, A.보험사코드, '' AS 증권번호, A.구분
			FROM Pay_지급수수료_인명별항목 A (NOLOCK) 
			where A.지급년월 = @지급년월
			  AND A.사원코드 = @사원코드
			  AND A.구분 IN ('분급적립지급')
			  AND A.수수료코드 IN ('MT00010','MT00011') --MP Override(생보) :MT00010,MP Override(손보):MT00011
			GROUP BY A.지급년월,A.사원코드,A.구분, A.수수료코드, 수수료명, 보험사코드


		   -- 라. Pay_수입수수료_수수료적립(타원수사적립지급)
			INSERT #결과(지급년월, 사원코드, 수수료금액, 수수료코드, 수수료명, 보험사코드, 증권번호, 구분)
			SELECT 
				A.지급년월, A.사원코드, SUM(A.적립액), A.수수료코드, A.수수료명, A.보험사코드, A.증권번호, '' AS 구분
			FROM Pay_수입수수료_수수료적립 A (NOLOCK)
			WHERE A.지급년월 = @지급년월
			  AND LTRIM(RTRIM(A.지급구분)) = '타원수사적립지급'
			  AND A.사원코드 = @사원코드
			GROUP BY A.지급년월, A.사원코드, A.지급구분	, A.수수료코드, A.수수료명, A.보험사코드, A.증권번호

			--결과
			SELECT 
				HU.본부									,HU.본부명		, HU.지점		,HU.지점명		,A.사원코드
				,HU.사원명								,지급년월		, A.증권번호	,A.보험사코드	,C.NM_CODE AS 보험사명	
				,ROUND(A.수수료금액,0) AS 커미션OVR수당	, A.수수료코드	, A.수수료명	, A.구분
			FROM #결과 A WITH(NOLOCK)          
			INNER JOIN 사원마스터V HU (NOLOCK) ON A.사원코드 = HU.사원코드
			INNER JOIN SY_HRCODE C (NOLOCK) ON A.보험사코드 = C.CD_CODE AND C.CL_CODE = 'IS01'
			WHERE A.지급년월   = @지급년월
			  AND A.사원코드 = @사원코드
		END
	
    --P_경리회계_미환수관리_수수료커미션_상세조회 ------------------------------//끝
END


