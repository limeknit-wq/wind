














-- ==================================================
-- Author:      Y.H.Y
-- Create date: 2019-07-08
-- Description: 경리회계 미환수관리 수수료상세 팝업 (기타)
-- 001506
-- EXEC P_경리회계_미환수관리_수수료기타_상세조회_백업_20190716 '001506', '201905'
-- ==================================================
CREATE PROCEDURE [dbo].[P_경리회계_미환수관리_수수료기타_상세조회_백업_20190716]
@사원코드			AS VARCHAR(10)
,@지급년월			AS VARCHAR(6)


AS
BEGIN
	
	SET NOCOUNT ON;

		BEGIN	
			SELECT 
				A.지급년월, HU.본부, HU.본부명, HU.지점, HU.지점명, A.사원코드, HU.사원명,
				SUM(A.지급액) AS 수당, 수수료코드, 수수료명

			 FROM Pay_지급수수료_수수료합계 A (NOLOCK)
			 INNER JOIN 사원마스터V HU (NOLOCK) ON A.사원코드 = HU.사원코드
			WHERE A.지급년월 = @지급년월
			  --커미션(HR00001),Mentoring Bonus(MT00005),MP Override(MT00009),MP Override(생보)(MT00010),MP Override(손보)(MT00011)
			  -- Spin-off Bonus(MT00016), PB1(MT00002), SpecialSubsidy(HR00004),SpecialSubsidyPlus(HR00005),''(수수료코드가 없는 경우),타생보M.B(MT00014)
			  AND A.수수료코드 NOT IN ('MT00001','MT00002','MT00005','MT00009','MT00010','MT00011','MT00015','MT00016','HR00001','HR00004','HR00005','MT00014','') 
			  AND A.사원코드 = @사원코드
			GROUP BY A.지급년월, HU.본부, HU.본부명, HU.지점, HU.지점명, A.사원코드, HU.사원명, 수수료코드, 수수료명

			UNION ALL --수수료코드가 없고, 수수료명으로 존재하는 경우 취합

			SELECT 
				A.지급년월, HU.본부, HU.본부명, HU.지점, HU.지점명, A.사원코드, HU.사원명,
				SUM(A.지급액) AS 수당, 수수료코드, 수수료명

			 FROM Pay_지급수수료_수수료합계 A (NOLOCK)
			 INNER JOIN 사원마스터V HU (NOLOCK) ON A.사원코드 = HU.사원코드
			WHERE A.지급년월 = @지급년월
			  --커미션(HR00001),Mentoring Bonus(MT00005),MP Override(MT00009),MP Override(생보)(MT00010),MP Override(손보)(MT00011)
			  -- Spin-off Bonus(MT00016), PB1(MT00002), SpecialSubsidy(HR00004),SpecialSubsidyPlus(HR00005),''(수수료코드가 없는 경우)
			  AND (A.수수료코드 NOT IN ('MT00001','MT00002','MT00005','MT00009','MT00010','MT00011','MT00015','MT00016','HR00001','HR00004','HR00005') 
			  AND (A.수수료명 IN ('Mentoring Bonus추가지급','수당지급보류') AND A.수수료코드 IN ('')))
			  AND A.사원코드 = @사원코드
			GROUP BY A.지급년월, HU.본부, HU.본부명, HU.지점, HU.지점명, A.사원코드, HU.사원명, 수수료코드, 수수료명
		END
	
    --P_경리회계_미환수관리_수수료기타_상세조회 ------------------------------//끝
END


