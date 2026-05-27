












-- ==================================================
-- Author:      Y.H.Y
-- Create date: 2019-07-08
-- Description: 경리회계 미환수관리 수수료상세 팝업 (PB1)
-- 참고사항 : 지급년월에 해촉한 대상은 PB수당이 없다. 해촉 안한 대상은 PB 상세데이터(증번포함)가 없다.

-- EXEC P_경리회계_미환수관리_수수료PB1_상세조회 '001481', '201904'
-- ==================================================
CREATE PROCEDURE [dbo].[P_경리회계_미환수관리_수수료PB1_상세조회]
@사원코드			AS VARCHAR(10)
,@지급년월			AS VARCHAR(6)




AS
BEGIN
	
	SET NOCOUNT ON;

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
			--3.PB수당(PB분급적립지급, PB적립지급, Risk적립지급)
			-- PB I(MT00002), PB II(MT00003)
			INSERT #결과(지급년월, 사원코드, 수수료금액, 수수료코드, 수수료명, 보험사코드, 증권번호, 구분)
			SELECT A.지급년월, A.사원코드
				, CASE  WHEN A.수수료코드 = 'MT00002' THEN SUM(A.지급액)
						ELSE 0
				  END
				  ,A.수수료코드, A.수수료명, A.보험사코드, '' AS 증권번호, A.구분
			 FROM Pay_지급수수료_인명별항목 A (NOLOCK)
			WHERE A.지급년월 = @지급년월
			  AND A.수수료코드 IN ('MT00002')
			  AND A.사원코드 = @사원코드
			  AND A.구분 IN ('분급적립지급','적립지급','Risk적립지급')
			GROUP BY A.지급년월, A.사원코드, A.수수료코드, A.수수료명, A.보험사코드, A.구분

			--3-1.PB수당(메트라이프생명_PB I_지급,메트라이프생명_PB I_환수,메트라이프생명_PB II 추가지급_지급,메트라이프생명_PB II_지급,메트라이프생명_PB II_환수)
			-- PB I(MT00002), PB II(MT00003)
			INSERT #결과(지급년월, 사원코드, 수수료금액, 수수료코드, 수수료명, 보험사코드, 증권번호, 구분)
			SELECT A.지급년월, A.사원코드
				, CASE  WHEN A.수수료코드 = 'MT00002' AND A.수수료명 = 'PB I' AND A.구분 IN ('지급','환수') THEN SUM(A.지급액)	--메트라이프생명_PB I_지급,메트라이프생명_PB I_환수
						WHEN A.수수료코드 = 'MT00003' AND A.수수료명 = 'PB II' AND A.구분 IN ('지급','환수') THEN SUM(A.지급액) --메트라이프생명_PB II_지급,메트라이프생명_PB II_환수
						WHEN A.수수료명 = 'PB II 추가지급' AND A.구분 IN ('지급') THEN SUM(A.지급액)							--메트라이프생명_PB II 추가지급_지급, 해당 수수료는 코드가 없음.
						ELSE 0
				  END AS 수수료금액
				  ,A.수수료코드, A.수수료명, A.보험사코드, '' AS 증권번호, A.구분
			 FROM Pay_지급수수료_수수료합계 A (NOLOCK)
			WHERE A.지급년월 = @지급년월
			  AND A.수수료명 IN ('PB I','PB II','PB II 추가지급') -- 메트라이프생명_PB II 추가지급_지급 항목은 수수료코드가 없어서 수수료명으로 진행함.
			  AND A.사원코드 = @사원코드
			GROUP BY A.지급년월, A.사원코드, A.구분, A.수수료명, A.수수료코드, A.보험사코드	

			--결과
			SELECT 
				HU.본부									,HU.본부명		, HU.지점		,HU.지점명		,A.사원코드
				,HU.사원명								,지급년월		, A.증권번호	,A.보험사코드	,C.NM_CODE AS 보험사명	
				,ROUND(A.수수료금액,0) AS PB1수당	, A.수수료코드	, A.수수료명	, A.구분
			FROM #결과 A WITH(NOLOCK)          
			INNER JOIN 사원마스터V HU (NOLOCK) ON A.사원코드 = HU.사원코드
			INNER JOIN SY_HRCODE C (NOLOCK) ON A.보험사코드 = C.CD_CODE AND C.CL_CODE = 'IS01'
			WHERE A.지급년월   = @지급년월
			  AND A.사원코드 = @사원코드
		END
	
    --P_경리회계_미환수관리_수수료PB1_상세조회 ------------------------------//끝
END


