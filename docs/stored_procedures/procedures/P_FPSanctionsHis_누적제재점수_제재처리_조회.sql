

-- =============================================
-- Author:		김진영
-- Create date: <2019-01-23>
-- Description:	<Description,,>
-- SELECT * from 사원_제재이력_관리자처분이력
-- select * from 사원_제재이력_관리자집계V
-- exec P_FPSanctionsHis_누적제재점수_제재처리_조회 '000904'
-- update 사원_제재이력관리 set 상위MGR상이 = 'Y' where 사원코드 = '150930' or 사원코드 = 'admin'
--insert into 사원_제재이력관리(접수일자, 사원코드, 세부사항, 제재양정, 위반세부) values ('20190121', '150930', '테스트데이터입니다.', '02', '02')
-- =============================================
CREATE PROCEDURE [dbo].[P_FPSanctionsHis_누적제재점수_제재처리_조회]
	@사원코드			varchar(10)=''
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	SELECT	A.일련번호
	,		a.사원코드
	,		m.사원명
	,		B.직전일년누적점수
	,		B.총전체누적점수
	,		B.최종집계일자
	,		M.본부명
	,		M.지점명
	,		M.팀명
	,		M.권한명 AS 직책
	,		a.처분일자
	,		a.처분결과
	,		a.비고
	from 사원_제재이력_관리자처분이력 A
	INNER JOIN 사원마스터V M ON A.사원코드 = M.사원코드
	INNER JOIN 사원_제재이력_관리자집계V B ON A.사원코드 = B.사원코드
	 
	WHERE a.사원코드 LIKE @사원코드 + '%'

	GROUP BY 	A.일련번호
	,		a.사원코드
	,		m.사원명
	,		B.직전일년누적점수
	,		B.총전체누적점수
	,		B.최종집계일자
	,		M.본부명
	,		M.지점명
	,		M.팀명
	,		M.권한명
	,		a.처분일자
	,		a.처분결과
	,		a.비고
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END

-- COUNT , MAX , MIN, AVG, SUM (그룹함수)

