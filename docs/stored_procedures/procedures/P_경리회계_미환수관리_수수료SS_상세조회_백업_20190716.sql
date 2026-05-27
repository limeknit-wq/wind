













-- ==================================================
-- Author:      Y.H.Y
-- Create date: 2019-07-08
-- Description: 경리회계 미환수관리 수수료상세 팝업 (SS)

-- EXEC P_경리회계_미환수관리_수수료SS_상세조회_백업_20190716 '000936', '201905'
-- ==================================================
CREATE PROCEDURE [dbo].[P_경리회계_미환수관리_수수료SS_상세조회_백업_20190716]
@사원코드			AS VARCHAR(10)
,@지급년월			AS VARCHAR(6)


AS
BEGIN
	
	SET NOCOUNT ON;

		BEGIN	
			 SELECT 
				A.지급년월, HU.본부, HU.본부명, HU.지점, HU.지점명, A.사원코드, HU.사원명,
				SUM(CASE WHEN A.수수료코드 = 'HR00004' THEN A.지급액 ELSE 0 END) AS SS수당,
				SUM(CASE WHEN A.수수료코드 = 'HR00005' THEN A.지급액 ELSE 0 END) AS SSPlus수당,
				SUM(CASE WHEN A.수수료코드 IN ('HR00004','HR00005') THEN A.지급액 ELSE 0 END) AS SS합계
			 FROM Pay_지급수수료_수수료합계 A (NOLOCK)
			 INNER JOIN 사원마스터V HU (NOLOCK) ON A.사원코드 = HU.사원코드
			WHERE A.지급년월 = @지급년월
			  AND A.수수료코드 IN ('HR00004','HR00005') --HR00004(Special Subsidy), HR00005(Special Subsidy Plus)
			  AND A.사원코드 = @사원코드
			GROUP BY A.지급년월, HU.본부, HU.본부명, HU.지점, HU.지점명, A.사원코드, HU.사원명
		END
	
    --P_경리회계_미환수관리_수수료SS_상세조회 ------------------------------//끝
END


