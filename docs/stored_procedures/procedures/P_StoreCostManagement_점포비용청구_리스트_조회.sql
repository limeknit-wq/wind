
-- =============================================
-- Author:		김진영
-- Create date: <2019-03-11>
-- Description:	<Description,,> select * from 점포마스터v 
-- delete from 점포_임대료_집행관리
-- exec P_StoreCostManagement_점포비용청구_리스트_조회 '', '4'
-- insert into 점포_임대료_집행관리(대표점포코드,  집행년월, 임대료_일련번호, 지급항목, 집행여부, 실지급일자, 지급금액 ) values ('0000000572', '201901', '5','01', 'Y','20190107', '1100000') 
-- =============================================
CREATE PROCEDURE [dbo].[P_StoreCostManagement_점포비용청구_리스트_조회]
@점포코드			varchar(10)='',
@임대료_일련번호	varchar(10)=''
AS
BEGIN

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	CREATE TABLE #tmp_점포비용청구_리스트_조회
	(
		임대료_일련번호			int not null
		,대표점포코드			varchar(10) null
		,집행년월				varchar(6) null
		,본부명					varchar(80) null
		,건물명					varchar(80) null
		,대표지점명				varchar(80) null
		,쉐어링지점명			varchar(80) null
		,지급항목				varchar(2) null
		,집행여부_임차료		varchar(2) null
		,집행여부_정액관리비	varchar(2) null
		,집행여부_실비			varchar(2) null
		,집행여부_전기료		varchar(2) null
		,집행여부_청소비		varchar(2) null
		,비고					varchar(500) null
	)

	INSERT INTO #tmp_점포비용청구_리스트_조회
	SELECT	a.임대료_일련번호
	,		대표점포코드
	,		a.집행년월
	,		b.본부명
	,		c.건물명
	,		b.지점명 AS 대표지점명
	,		dbo.UFN_쉐어점포명(a.임대료_일련번호) as 쉐어링지점명
	,		'' AS 지급항목
	,		CASE 지급항목	WHEN '01'
							THEN 집행여부
							END AS 집행여부_임차료
	,		CASE 지급항목	WHEN '02'
							THEN 집행여부
							END AS 집행여부_정액관리비
	,		CASE 지급항목	WHEN '03'
							THEN 집행여부
							END AS 집행여부_실비
	,		CASE 지급항목	WHEN '04'
							THEN 집행여부
							END AS 집행여부_전기료
	,		CASE 지급항목	WHEN '05'
							THEN 집행여부
							END AS 집행여부_청소비
	,		a.비고


	FROM 점포_임대료_집행관리 a
	INNER JOIN 점포마스터v b on b.점포코드 = a.대표점포코드
	INNER JOIN 점포_임대료_마스터 c on c.임대료_일련번호 = a.임대료_일련번호

	SELECT TMP.임대료_일련번호		
		   ,대표점포코드		
		   ,집행년월			
		   ,본부명				
		   ,건물명				
		   ,대표지점명			
		   ,쉐어링지점명		
		   ,지급항목
		   ,CASE	WHEN MAX(집행여부_임차료) = 'N' THEN ''
					ELSE MAX(집행여부_임차료)
			END AS	집행여부_임차료
			,CASE	WHEN MAX(집행여부_정액관리비) = 'N' THEN ''
					ELSE MAX(집행여부_정액관리비)
			END AS	집행여부_정액관리비		
			,CASE	WHEN MAX(집행여부_실비) = 'N' THEN ''
					ELSE MAX(집행여부_실비)
			END AS	집행여부_실비		
			,CASE	WHEN MAX(집행여부_전기료) = 'N' THEN ''
					ELSE MAX(집행여부_전기료)
			END AS	집행여부_전기료		
			,CASE	WHEN MAX(집행여부_청소비) = 'N' THEN ''
					ELSE MAX(집행여부_청소비)
			END AS	집행여부_청소비
			,	비고	
			 
	FROM #tmp_점포비용청구_리스트_조회 TMP
	WHERE TMP.임대료_일련번호 = @임대료_일련번호

	GROUP BY 집행년월, TMP.임대료_일련번호, 본부명, 건물명, 대표점포코드, 대표지점명,쉐어링지점명,지급항목,비고
	ORDER BY 집행년월 desc
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
