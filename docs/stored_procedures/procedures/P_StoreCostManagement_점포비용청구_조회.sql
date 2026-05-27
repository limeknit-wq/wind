

-- =============================================
-- Author:		김진영
-- Create date: <2019-02-07>
-- Description:	<Description,,>
-- select * from 점포_임대료_집행관리
-- exec P_StoreCostManagement_점포비용청구_조회  '0000000001', '201906'
-- insert into 점포_임대료_집행관리(대표점포코드,  집행년월, 임대료_일련번호, 지급항목, 집행여부, 실지급일자, 지급금액 ) values ('0000000572', '201901', '5','01', 'Y','20190107', '1100000') 
-- =============================================
CREATE PROCEDURE [dbo].[P_StoreCostManagement_점포비용청구_조회]
@점포코드		varchar(10)='',
@조회기준월		varchar(6)=''
AS
BEGIN

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	select  --'201901'
		집행년월, c.본부명, c.점포명 as 대표지점명
		, a.임대료_일련번호 as 임대료일련번호
		,dbo.UFN_쉐어점포명(b.임대료_일련번호) as 쉐어링지점명
		,b.건물명
		, a.지급항목_실납입일
		, a.지급항목_은행코드
		,a.지급항목_계좌번호
		,a.지급항목_예금주
		, a.지급항목_월납입일
		, a.지급항목_코드 -- g.집행년월, 
		,0 지급금액
		, '' 실지급일자
		, 집행여부 --g.지급금액, g.실지급일자,g.집행여부  
	from 점포_임대료_지급항목 a
     inner join 점포_임대료_마스터 b on  a.임대료_일련번호 =  b.임대료_일련번호 
     inner join 점포마스터v c on b.점포코드 = c.점포코드  
   left outer join 점포_임대료_집행관리 g on a.임대료_일련번호 = g.임대료_일련번호 and a.지급항목_코드 = g.지급항목 -- g.임대료_일련번호 = a.임대료_일련번호 
    
	where g.집행년월 = @조회기준월
  --  and  b.임대료_일련번호 = 5  -- 특정, 조직선택...




  SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
