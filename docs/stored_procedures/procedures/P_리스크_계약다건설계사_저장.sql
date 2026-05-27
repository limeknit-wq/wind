
-- =============================================
-- Author:		박지영
-- Create date: 2021.02.17
-- Description:	계약다건설계사

-- select * from 리스크_계약다건설계사_당월
-- =============================================

CREATE PROCEDURE [dbo].[P_리스크_계약다건설계사_저장]
(
	 @기준년월	VARCHAR(8) = ''
    ,@사원코드	VARCHAR(8) = ''
)   
AS
BEGIN
	SET NOCOUNT ON;


	--인사유의자 등록
	UPDATE A 
	SET A.인사유의자여부 = 'Y'
	FROM 리스크_계약다건설계사_당월 AS A
	WHERE A.기준년월 = @기준년월
	AND 관련사원코드 = @사원코드
	
END

