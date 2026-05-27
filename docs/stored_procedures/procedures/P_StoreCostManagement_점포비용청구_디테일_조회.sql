

-- =============================================
-- Author:		김진영
-- Create date: <2019-03-11>
-- Description:	<Description,,>
-- select * from 점포_임대료_집행관리
-- exec P_StoreCostManagement_점포비용청구_디테일_조회 '35','201903'
-- insert into 점포_임대료_집행관리(대표점포코드,  집행년월, 임대료_일련번호, 지급항목, 집행여부, 실지급일자, 지급금액 ) values ('0000000572', '201901', '5','01', 'Y','20190107', '1100000') 
-- =============================================
CREATE PROCEDURE [dbo].[P_StoreCostManagement_점포비용청구_디테일_조회]
@집행년월			varchar(6)='',
@임대료_일련번호	varchar(10)=''
AS
BEGIN

	SET NOCOUNT ON;
	
	SELECT	임대료_일련번호
	,		지급항목
	,		지급금액
	,		실지급일자
	,		CASE WHEN 집행여부 = 'N' THEN ''
			ELSE 집행여부
			END AS 집행여부
	,		집행년월
	,		대표점포코드
	
	FROM 점포_임대료_집행관리

	WHERE	임대료_일련번호 = @임대료_일련번호
	AND		집행년월		= @집행년월


END
