-- =============================================
-- Author:		김진영
-- Create date: 2019/05/03
-- Description: 선택교육관리 마스터
-- SELECT * FROM 준법_교육과정관리
-- SELECT * FROM 준법_교육과정이수자
-- EXEC P_EduBoardRequest_선택교육관리_마스터_조회 '20190503','20190808',''
-- =============================================
CREATE PROCEDURE [dbo].[P_EduBoardRequest_선택교육관리_디테일_조회]
@조회시작일			VARCHAR(8)
,@조회종료일		VARCHAR(8)
,@점포코드			VARCHAR(10)
,@교육과정일련번호	BIGINT
AS
BEGIN
	
	SET NOCOUNT ON;

	SELECT	교육과정일련번호
	,		일련번호
	,		M.본부명
	,		M.지점명
	,		M.직책명_new AS 직책
	,		A.사원코드
	,		M.사원명
	,		M.위촉일자
	,		ISNULL(A.교육이수여부,'N') AS 교육이수여부
	,		이수확인파일명
	,		이수확인파일경로

	 
	FROM 준법_교육과정이수자 A
	INNER JOIN 사원마스터V M ON A.사원코드 = M.사원코드
	inner join F_ORG_TopDown(@점포코드) TD on TD.점포코드 = M.직상점포코드
	
	WHERE A.교육과정일련번호 = @교육과정일련번호
END

