

-- =============================================
-- Author:		김진영
-- Create date: <2019-02-19>
-- Description:	<Description,,>
-- SELECT * from 사원_평가관리_독립FP자격
-- select top 100 * from 사원마스터v  
-- exec P_IndepFpQualEval_사원_평가관리_독립FP자격_조회 '2019', '1', '','0000000001'
-- update 사원_평가관리_독립FP자격 set 상위MGR상이 = 'Y' where 사원코드 = '150930' or 사원코드 = 'admin'
--insert into 사원_평가관리_독립FP자격(대상사원코드, 평가년도, 평가분기, 독립FP위임차월, 본인NMC, 본인신인NC, 결과반영여부,비고 ) 
-- values ('000051', '2019', '1', '4', '1700', '3300',  '01','테스트데이터입니다.')
-- =============================================
CREATE PROCEDURE [dbo].[P_IndepFpQualEval_사원_평가관리_독립FP자격_조회]
	@평가년도			varchar(4)='',
	@평가분기			varchar(1)='',
	@사원코드			varchar(10)='',
	@점포코드			varchar(10)=''
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

    SELECT 평가년도       
		   ,평가분기
		   ,b.사원명
		   ,b.본부명 AS 본부
		   ,b.지점명 AS 지점
		   ,대상사원코드 AS 사원코드
		   ,e.사용인코드   
		   ,위촉차월       
		   ,독립FP위임차월 
		   ,본인NMC        
		   ,본인신인NC     
		   ,전체업적       
		   ,유지율         
		   ,전전분기평가결과
		   ,전분기평가결과 
		   ,당기평가결과
		   ,결과반영여부   
		   ,a.비고 
		   ,a.시작년월
		   ,a.임시평가결과   


	FROM 사원_평가관리_독립FP자격 a
	inner join 사원마스터V b on a.대상사원코드 = b.사원코드
	inner join F_ORG_TopDown(@점포코드) d on d.점포코드 = b.직상점포코드
	left outer join 사원_사용인코드 e on a.대상사원코드 = e.사원코드 
	                and 보험사코드 = 'ISR112' and convert(varchar(8),getdate(),112) between e.위촉일자 and e.해촉일자  

	
	WHERE a.대상사원코드 LIke @사원코드 + '%'
	AND a.평가분기 LIke @평가분기 + '%'
	AND a.평가년도 = @평가년도
	
	

END
