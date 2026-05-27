-- =============================================
-- Author:		김진영
-- Create date: 2019/02/27
-- Description: 선택교육관리 마스터
-- SELECT * FROM 준법_교육과정관리
-- EXEC P_EduBoardRequest_선택교육관리_마스터_조회 '20190503','20190808',''
-- =============================================
CREATE PROCEDURE [dbo].[P_EduBoardRequest_선택교육관리_마스터_조회]
@조회시작일			VARCHAR(8)
,@조회종료일		VARCHAR(8)
,@점포코드			VARCHAR(10)

AS
BEGIN
	
	SET NOCOUNT ON;

	SELECT 일련번호
		   , 일련번호 AS 교육과정일련번호
		   , 교육과정명
		   , 교육유형	
		   , 교육대상	
		   , 교육시작일
		   , 교육종료일
		   , 시작시간	
		   , 종료시간	
		   , 교육시간	
		   , 교육강사
		   , 비고
	 
	FROM 준법_교육과정관리
	
	WHERE 교육시작일 BETWEEN @조회시작일 AND @조회종료일
	
	
END

