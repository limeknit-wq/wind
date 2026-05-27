

-- =============================================
-- Author:		김진영
-- Create date: <2019-01-30>
-- Description:	<Description,,>
-- select * from 점포_임대료_쉐어
-- SELECT 점포코드,* from 점포_임대료_마스터 where 직상점포코드 = '0000000002'
-- exec P_점포관리_임대료_쉐어_조회 '', '', '','0000000001','','201901'
-- insert into 점포_임대료_쉐어(쉐어점포코드, 임대료_일련번호, 쉐어계약시작일, 쉐어계약종료일, 종료여부) values ('0000000002','1', '20190101','20200101','N') 
-- =============================================
CREATE PROCEDURE [dbo].[P_점포관리_임대료_쉐어_조회]

@점포코드		varchar(10)=''
AS
BEGIN

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	SELECT a.임대료_일련번호 as 임대료일련번호
			,a.쉐어_일련번호 as 쉐어일련번호
			,c.점포명 as 대표지점
			,c.점포명 as 쉐어링지점명
			,m.주소
			,m.건물명
			,쉐어점포코드
			,쉐어계약시작일 
			,쉐어계약종료일

			,종료여부 
			,종료일자

	FROM 점포_임대료_쉐어 a
	inner join 점포_임대료_마스터 m on m.쉐어_공유코드 = a.쉐어_공유코드
	inner join 점포마스터 c on c.점포코드 = a.쉐어점포코드
	--inner join F_ORG_TopDown(@점포코드) TD on TD.점포코드 = a.쉐어점포코드

	WHERE a.쉐어점포코드 <> @점포코드
	AND M.점포코드 = @점포코드

	
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
