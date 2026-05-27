

-- =============================================
-- Author:		김진영
-- Create date: <2019-03-07>
-- Description:	<Description,,>
-- SELECT * from 사원_보수교육이력
-- select top 100 * from 사원마스터v  
-- exec P_IndepFpQualEval_사원_평가관리_최종생성년월_조회 ''
-- update 사원_평가관리_독립FP자격 set 상위MGR상이 = 'Y' where 사원코드 = '150930' or 사원코드 = 'admin'
--insert into 사원_평가관리_독립FP자격(대상사원코드, 평가년도, 평가분기, 독립FP위임차월, 본인NMC, 본인신인NC, 결과반영여부,비고 ) 
-- values ('000051', '2019', '1', '4', '1700', '3300',  '01','테스트데이터입니다.')
-- =============================================
CREATE PROCEDURE [dbo].[P_사원_보수교육대상자_최종생성년월_조회]
	@평가구분				varchar(2)=''
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	SELECT TOP 1 보수교육년월 AS 최종생성년월
				, MAX(등록일자) as 최근등록일자

	FROM 사원_보수교육이력 a

	GROUP BY 보수교육년월,등록일자 

	ORDER BY 등록일자 desc


END
