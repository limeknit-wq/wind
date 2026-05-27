
-- =============================================
-- Author:		박지영
-- Create date: 2021.02.17
-- Description:	계약다건설계사

-- select * from 리스크_계약다건설계사_당월
-- =============================================
CREATE PROCEDURE [dbo].[P_리스크_계약다건설계사_조회]
(
  @점포코드		VARCHAR(10) = ''
 , @기준년월	VARCHAR(8) = ''
 , @사원코드	VARCHAR(8) = ''
 , @인사유의자	VARCHAR(10) = ''
 , @보험사코드	VARCHAR(10) = ''
)
AS
BEGIN

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	IF @보험사코드 = 'ISR100' SET @보험사코드 = 'ISR1'
	ELSE IF @보험사코드 = 'ISR200' SET @보험사코드 = 'ISR2'

	SELECT   B.사업단명
			,B.본부명
			,B.지점명
			,B.센터명 
			,B.팀명
			,A.관련사원코드 AS 사원코드
			,B.사원명
			,B.재직구분명 AS 재직구분
			,A.기준년월 
			,A.전전월_건수
			,A.전전월_보험료
			,A.직전월_건수
			,A.직전월_보험료
			,A.당월_건수
			,A.당월_보험료
			,A.보장_건수
			,A.보장_보험료
			,A.저축_건수
			,A.저축_보험료
			,A.종신_건수
			,A.종신_보험료
			,A.종신_건수비율
			,A.종신_보험료비율
			,A.보증보험가입합 AS 보증보험가입합
			,A.RMS등급
			,A.인사유의자여부
			,0 AS CHK
	FROM 리스크_계약다건설계사_당월 AS A
	INNER JOIN 사원마스터V AS B 
			ON A.관련사원코드 = B.사원코드
	INNER JOIN	F_ORG_TopDown(@점포코드) AS C 
			ON  B.직상점포코드 = C.점포코드
	WHERE	A.기준년월 = @기준년월
	AND	관련사원코드 LIKE @사원코드 +'%'
	AND	(
			(@인사유의자 = '1' AND A.인사유의자여부 = 'Y')
			OR
			(@인사유의자 = '2' AND ISNULL(A.인사유의자여부, '') <> 'Y')
			OR
			(ISNULL(@인사유의자,'') = '' AND 1=1)
	)
	ORDER BY C.순서3 

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED

end