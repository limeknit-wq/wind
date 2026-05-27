

-- =============================================
-- Author:		김진영
-- Create date: <2019-02-18>
-- Description:	<Description,,>
-- SELECT * from 사원_평가관리_멘티평가
-- select top 100 * from 사원마스터v 
-- exec P_MenteeEvalMag_사원_평가관리_멘티평가_조회 '', '', '','0000000001'
-- update 사원_평가관리_멘티평가 set 상위MGR상이 = 'Y' where 사원코드 = '150930' or 사원코드 = 'admin'
--insert into 사원_평가관리_멘티평가(대상사원코드, 평가기준년월, 소속지점코드, 멘토사원코드, 직전누계MC, 직전누계신인NC, 평가년월유지율  ) 
-- values ('000051', '201902', '0000000477', 'admin', '1700', '2300', '65%')
-- =============================================
CREATE PROCEDURE [dbo].[P_MenteeEvalMag_사원_평가관리_멘티평가_조회]
	@평가기준년월		varchar(6)='',
	@독립FP가능여부		varchar(1)='',
	@사원코드			varchar(10)='',
	@점포코드			varchar(10)=''
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    SELECT a.대상사원코드 AS 사원코드 
		, b.사원명
		, e.사용인코드
		, 평가기준년월
		, 소속지점코드
		, b.본부명
		, b.지점명
		, 멘토사원코드
		, mb.사원명 AS 멘토사원명
		, 직전누계MC
		, 직전누계신인C
		, (직전누계MC + 직전누계신인C) AS 직전합계   
		, 평가년월유지율    
		, jw횟수            
		, jw달성여부        
		, a.독립FP가능여부    
		, MP추천여부
		, 본사처리_시작년월 
		, 본사처리_처리일자 
		, 본사처리_본사승인
		, 본사처리_처리사원
		, b.위촉일자 AS 위촉일
		, b.위촉차월수 AS 위촉차월

	FROM 사원_평가관리_멘티평가 a
	inner join 사원마스터V b on a.대상사원코드 = b.사원코드
	inner join 사원마스터V mb on a.멘토사원코드 = mb.사원코드
	inner join 사원마스터V modb on a.수정사원코드 = modb.사원코드
	inner join F_ORG_TopDown(@점포코드) d on d.점포코드 = b.직상점포코드
	left outer join 사원_사용인코드 e on a.대상사원코드 = e.사원코드 
	                and 보험사코드 = 'ISR112' and convert(varchar(8),getdate(),112) between e.위촉일자 and e.해촉일자  

	WHERE a.대상사원코드 LIke @사원코드 + '%'
	AND a.독립FP가능여부 LIKE @독립FP가능여부 + '%'
	AND a.평가기준년월 = @평가기준년월
	
	
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
	
END
