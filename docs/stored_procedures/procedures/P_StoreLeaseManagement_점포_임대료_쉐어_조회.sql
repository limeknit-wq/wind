

-- =============================================
-- Author:		김진영
-- Create date: <2019-01-30>
-- Description:	<Description,,>
-- SELECT * from 점포_임대료_쉐어 DELETE FROM 점포_임대료_쉐어
-- SELECT * from 점포_임대료_마스터
-- exec P_StoreLeaseManagement_점포_임대료_쉐어_조회 '35', '0000000001', '30'
-- insert into 점포_임대료_쉐어(쉐어점포코드, 임대료_일련번호, 쉐어계약시작일, 쉐어계약종료일, 종료여부) values ('0000000477','20', '20190101','20200101','N') 
-- =============================================
CREATE PROCEDURE [dbo].[P_StoreLeaseManagement_점포_임대료_쉐어_조회]
@임대료일련번호 varchar(20)='',
@점포코드		varchar(20)='',
@쉐어_공유코드	int
AS
BEGIN

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	SELECT a.임대료_일련번호 as 임대료일련번호
			,a.쉐어_일련번호 as 쉐어일련번호
		
			,b.점포명 as 대표지점
			,c.점포명 as 쉐어링지점명
			,m.주소
			
			,m.건물명
			,쉐어점포코드
			,쉐어계약시작일 
			,쉐어계약종료일

			,a.담당자명
			,a.담당연락처

			,종료여부 
			,종료일자
			,a.쉐어_공유코드

	FROM 점포_임대료_쉐어 a
	inner join 점포_임대료_마스터 m on m.임대료_일련번호 = a.임대료_일련번호
	inner join 점포마스터 b on b.점포코드 = m.점포코드
	inner join 점포마스터 c on c.점포코드 = a.쉐어점포코드
	--inner join F_ORG_TopDown(@점포코드) TD on TD.점포코드 = a.쉐어점포코드

	WHERE m.쉐어_공유코드 = @쉐어_공유코드
	AND m.쉐어_공유코드 <> 0
	AND a.쉐어점포코드 <> @점포코드

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

END
