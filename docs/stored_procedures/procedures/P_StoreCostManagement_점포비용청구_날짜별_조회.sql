
-- =============================================
-- Author:		김진영
-- Create date: <2019-03-11>
-- Description:	<Description,,> select * from 점포마스터v 
-- select * from 점포_임대료_집행관리
-- exec P_StoreCostManagement_점포비용청구_날짜별_조회 '0000000001','201906'
-- insert into 점포_임대료_집행관리(대표점포코드,  집행년월, 임대료_일련번호, 지급항목, 집행여부, 실지급일자, 지급금액 ) values ('0000000572', '201901', '5','01', 'Y','20190107', '1100000') 
-- =============================================
CREATE PROCEDURE [dbo].[P_StoreCostManagement_점포비용청구_날짜별_조회]
@점포코드			varchar(10)='',
@집행년월			VARCHAR(6)=''
AS
BEGIN

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	SELECT	A.실지급일자 AS 지급예상일
	--		CASE WHEN B.지급항목_월납입일 = '말' THEN CONVERT(VARCHAR(8), DATEADD(Month, 1, @집행년월+'01') - DAY(@집행년월+'01'), 112)
	--		ELSE @집행년월 + B.지급항목_월납입일
	--		END AS 지급예상일
	,		A.집행년월
	,		A.임대료_일련번호

	,		TD.본부명
	,		TD.지점명 AS 대표지점명
	,		A.지급항목
	,		A.지급금액 AS 지급비용
	,		M.건물명
	,		dbo.UFN_쉐어점포명(a.임대료_일련번호) as 쉐어링지점명
	,		ISNULL(A.집행여부,'N') AS 집행여부
	FROM 점포_임대료_집행관리 A (nolock)
	INNER JOIN 점포_임대료_마스터 M ON A.임대료_일련번호 = M.임대료_일련번호
	inner join F_ORG_TopDown(@점포코드) TD on TD.점포코드 = a.대표점포코드

	WHERE 집행년월 = @집행년월
	AND A.실지급일자 <> ''
	AND A.지급금액 IS NOT NULL
	AND ISNULL(A.집행여부, 'N') <> 'Y'
	
	ORDER BY 지급예상일, 순서3

	
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

	
END
