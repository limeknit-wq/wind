-- =============================================
-- Author:		김진영
-- Create date: <Create Date,,>
-- Description:SELECT * FROM 사원_인사일정표	
-- exec P_InsaCalManage_인사일정관리_조회 '202002','202002','','','',''
-- =============================================
CREATE PROCEDURE [dbo].[P_InsaCalManage_인사일정관리_조회]
	@시작년월	VARCHAR(6) = ''
,	@종료년월	VARCHAR(6) = ''
,	@차수		VARCHAR(2) = ''
,	@인사일정	VARCHAR(2) = ''
,	@접수명		VARCHAR(200) = ''
,	@보험사코드	VARCHAR(10) = ''
AS
BEGIN
	SET NOCOUNT ON;

    SELECT	A.일련번호
	,		A.일정구분
	,		A.일정년월
	,		A.보험사코드
	,		A.차수
	,		A.처리일자
	,		A.신청시작일자
	,		A.신청종료일자
	,		A.접수명
	,		A.달력표기일자
	,		A.달력표기
	,		A.비고
	,		A.본사서류도착일
	,		A.이사회승인일


	FROM	사원_인사일정표 as A (NOLOCK)
	
	WHERE	A.일정년월 BETWEEN @시작년월 AND @종료년월
	AND		A.일정구분 LIKE @인사일정 + '%'
	AND		A.접수명 LIKE ISNULL(@접수명,'') + '%'
	AND		A.보험사코드 LIKE @보험사코드 + '%'
END
