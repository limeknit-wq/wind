

-- =============================================
-- Author:		김진영
-- Create date: <2019-03-07>
-- Description:	P_사원_인사_최종생성년월_조회
-- 2019-03-13 김정기 평가관리에서만 사용하던걸 인사쪽 화면에서 공통으로 사용할수있게 변경함.

-- =============================================
CREATE PROCEDURE [dbo].[P_사원_인사_최종생성년월_조회]
	@화면명	varchar(100)=''
AS
BEGIN

	SET NOCOUNT ON;

	IF @화면명 = 'Mentee평가관리'
	BEGIN
		--SELECT TOP 1 평가기준년월
		--			 , MAX(등록일자) as 최근등록일자
		--FROM 사원_평가관리_멘티평가 a
		--GROUP BY 평가기준년월,등록일자 
		--ORDER BY 등록일자 desc

		SELECT TOP 1 MAX(평가기준년월) AS 평가기준년월
		FROM 사원_평가관리_멘티평가 AS A

	END

	IF @화면명 = 'Mentor자격평가'
	BEGIN
		--SELECT TOP 1 평가년도 AS 최종생성년도 
		--			, 평가반기 AS 최종생성반기
		--			, MAX(등록일자) as 최근등록일자
		--FROM 사원_평가관리_멘토자격 a
		--GROUP BY 평가년도, 평가반기, 등록일자 
		--ORDER BY 등록일자 desc

		SELECT TOP 1 MAX(평가년도) AS 최종생성년도
					, MAX(평가반기) AS 최종생성반기
		FROM 사원_평가관리_멘토자격 AS A
		 where 평가년도 = ( select max(평가년도) from  사원_평가관리_멘토자격)

	END

	IF @화면명 = '독립FP자격평가'
	BEGIN
		--SELECT TOP 1 평가년도 AS 최종생성년도
		--			, 평가분기 AS 최종생성분기
		--			, MAX(등록일자) as 최근등록일자
		--FROM 사원_평가관리_독립FP자격 a
		--GROUP BY 평가년도, 평가분기,등록일자 
		--ORDER BY 등록일자 desc

		SELECT TOP 1 MAX(평가년도) AS 최종생성년도
					, MAX(평가분기) AS 최종생성분기
		FROM 사원_평가관리_독립FP자격
		where 평가년도 = ( select max(평가년도) from 사원_평가관리_독립FP자격 )
		  

	END

	IF @화면명 = '신계약입력정지관리'
	BEGIN

		SELECT TOP 1 MAX(적용년월) AS 적용년월
		FROM 사원_신계약입력정지V AS A

	END

	IF @화면명 = '최저업적유예대상자'
	BEGIN

		SELECT TOP 1 MAX(기준년월) AS 기준년월
		FROM 사원_최저업적대상 AS A

	END


    

END
