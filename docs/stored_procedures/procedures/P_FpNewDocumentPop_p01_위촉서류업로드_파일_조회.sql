-- =============================================
-- Author:		김진영
-- Create date: 2019 / 04 / 24
-- select * from 사원_위촉관련서류
-- select * from 사원_위촉서류
-- exec P_FpNewDocumentPop_p01_위촉서류업로드_파일_조회 '0000000001', '002002', '20000101','20190505'
--insert into 사원_위촉서류 (사원코드, 위촉서류명, 파일경로, 등록사원코드) values ('002022','test2','test2','admin')
-- =============================================
CREATE PROCEDURE [dbo].[P_FpNewDocumentPop_p01_위촉서류업로드_파일_조회]
	-- Add the parameters for the stored procedure here
	@사원코드		VARCHAR(10)=''
AS
BEGIN
	
	SET NOCOUNT ON;
	
	SELECT	A.사원코드
	,		A.일련번호
	,		A.위촉서류명 AS FILE_NAME
	,		A.파일경로 AS FILE_URL
	,		A.비고
	,		0 AS CHK
	FROM 사원_위촉서류 A(nolock)

	WHERE A.사원코드 LIKE @사원코드 + '%'
END
