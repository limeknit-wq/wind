














-- ==================================================
-- Author:      Y.H.Y
-- Create date: 2019-07-08
-- Description: 경리회계 미환수관리 수수료상세 팝업 (타생손보)
-- 참고사항 : 

-- EXEC P_경리회계_미환수관리_수수료타생손보_상세조회_백업_20190716 '001305', '201905'
-- ==================================================
CREATE PROCEDURE [dbo].[P_경리회계_미환수관리_수수료타생손보_상세조회_백업_20190716]
@사원코드			AS VARCHAR(10)
,@지급년월			AS VARCHAR(6)




AS
BEGIN
	
	SET NOCOUNT ON;

		BEGIN	
			SELECT 
				본부		,본부명		,지점						,지점명													,A.사원코드
				,사원명		,지급년월	, 증권번호					,보험사코드												,C.NM_CODE AS 보험사명	
				,계약상태	,회차		,지급액 AS 타생손보수당		,LEFT(CONVERT(VARCHAR,(A.지급율 * 100)),7) AS 지급율	,유지지급율				
				,쉐어율
			FROM Pay_지급수수료_증권번호별항목 A WITH(NOLOCK)          
			INNER JOIN 사원마스터V HU (NOLOCK) ON A.사원코드 = HU.사원코드
			INNER JOIN SY_HRCODE C (NOLOCK) ON A.보험사코드 = C.CD_CODE AND C.CL_CODE = 'IS01'
			WHERE A.지급년월   = @지급년월
			  AND A.보험사코드 <> 'ISR112' --메트라이프 생명 제외
			  AND A.수수료명 <> '미환수상환액'
			  AND A.사원코드 = @사원코드
		END
	
    --P_경리회계_미환수관리_수수료타생손보_상세조회 ------------------------------//끝
END


