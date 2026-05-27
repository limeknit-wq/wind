-- =============================================
-- Author:		박지영
-- Create date: 20200221
-- Description:	
-- SELECT * FROM 점포_임대료_통계
-- EXEC [dbo].[P_StoreLeaseManagement_점포_임대료_마스터_통계조회] '0000000000', '', ''
-- =============================================

CREATE PROCEDURE [dbo].[P_StoreLeaseManagement_점포_임대료_마스터_통계조회] 
(
	@점포코드		varchar(10)=''
	, @시작일자		varchar(8)=''
	, @종료일자		varchar(8)=''
)   
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	select c.사업단 AS 사업단_점포코드
			, c.사업단명 as 사업단명
			, sum(a.보증금) as 총임차보증금
			, sum(a.대출금) as 총대출금
			, count(c.사업단) as 총임차건수
			
	into #tmp_결과
	from 점포_임대료_마스터 a (nolock)
	INNER JOIN 점포마스터V C ON A.점포코드 = C.점포코드
	group by c.사업단, c.사업단명


	select a.*
		, isnull(b.총대출한도,'0') as 총대출한도
		, b.비고
		, (isnull(b.총대출한도,'0') - a.총대출금) as 대출가능잔액
	from #tmp_결과 as a
	inner join
			F_ORG_TopDown(@점포코드) TD 
	on		TD.점포코드 = a.사업단_점포코드
	left outer join 
			점포_임대료_통계 as b
	on		a.사업단_점포코드 = b.사업단_점포코드
	


	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

end

