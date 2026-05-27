
-- =============================================
-- Author:		김진영
-- Create date: <2019-05-20>
-- Description:	<Description,,>
-- SELECT * from 점포_임대료_지급항목
-- exec P_StoreLeaseManagement_점포_임대료_지급항목_조회 '1', '0000000340'
-- insert into 점포_임대료_쉐어(쉐어점포코드, 임대료_일련번호, 쉐어계약시작일, 쉐어계약종료일, 종료여부) values ('0000000477','20', '20190101','20200101','N') 
-- =============================================
CREATE PROCEDURE [dbo].[P_StoreLeaseManagement_점포_임대료_지급항목_조회]
	-- Add the parameters for the stored procedure here
	@임대료일련번호 varchar(20)='',
	@점포코드 varchar(20)=''
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	CREATE TABLE #tmp_점포_임대료_지급항목
	(
		--지급항목_코드			varchar(2) not null
		임대료_일련번호			int not null
		,점포코드				varchar(10) null
		,점포명					varchar(80) null
		,건물명					varchar(80) not null
		,비용_임차료			varchar(13) null
		,비용_정액관리비		varchar(13) null
		,비용_실비				varchar(13) null
		,비용_전기료			varchar(13) null
		,비용_청소비			varchar(13) null

		,납입일자_임차료		varchar(10) null
		,납입일자_정액관리비	varchar(10) null
		,납입일자_실비			varchar(10) null
		,납입일자_전기료		varchar(10) null
		,납입일자_청소비		varchar(10) null

		,은행코드_임차료		varchar(4) null
		,은행코드_정액관리비	varchar(4) null
		,은행코드_실비			varchar(4) null
		,은행코드_전기료		varchar(4) null
		,은행코드_청소비		varchar(4) null
		
		,계좌번호_임차료		varchar(30) null
		,계좌번호_정액관리비	varchar(30) null
		,계좌번호_실비			varchar(30) null
		,계좌번호_전기료		varchar(30) null
		,계좌번호_청소비		varchar(30) null

		,예금주_임차료			varchar(50) null
		,예금주_정액관리비		varchar(50) null
		,예금주_실비			varchar(50) null
		,예금주_전기료			varchar(50) null
		,예금주_청소비			varchar(50) null

		,귀속월_임차료			varchar(50) null
		,귀속월_정액관리비		varchar(50) null
		,귀속월_실비			varchar(50) null
		,귀속월_전기료			varchar(50) null
		,귀속월_청소비			varchar(50) null

	)
	INSERT INTO #tmp_점포_임대료_지급항목
	SELECT a.임대료_일련번호
			, m.점포코드
			, c.점포명
			, 건물명

			, CASE 지급항목_코드 WHEN '01' 
								 THEN 지급항목_비용 
								 END AS 비용_임차료
			, CASE 지급항목_코드 WHEN '02' 
								 THEN 지급항목_비용 
								 END AS 비용_정액관리비
			, CASE 지급항목_코드 WHEN '03' 
								 THEN 지급항목_비용 
								 END AS 비용_실비
			, CASE 지급항목_코드 WHEN '04' 
								 THEN 지급항목_비용 
								 END AS 비용_전기료
			, CASE 지급항목_코드 WHEN '05' 
								 THEN 지급항목_비용 
								 END AS 비용_청소비

			, CASE 지급항목_코드 WHEN '01' 
								 THEN 지급항목_월납입일 
								 END AS 납입일자_임차료
			, CASE 지급항목_코드 WHEN '02' 
								 THEN 지급항목_월납입일 
								 END AS 납입일자_정액관리비
			, CASE 지급항목_코드 WHEN '03' 
								 THEN 지급항목_월납입일 
								 END AS 납입일자_실비
			, CASE 지급항목_코드 WHEN '04' 
								 THEN 지급항목_월납입일 
								 END AS 납입일자_전기료
			, CASE 지급항목_코드 WHEN '05' 
								 THEN 지급항목_월납입일 
								 END AS 납입일자_청소비

			, CASE 지급항목_코드 WHEN '01' 
								 THEN 지급항목_은행코드 
								 END AS 은행코드_임차료
			, CASE 지급항목_코드 WHEN '02' 
								 THEN 지급항목_은행코드 
								 END AS 은행코드_정액관리비
			, CASE 지급항목_코드 WHEN '03' 
								 THEN 지급항목_은행코드 
								 END AS 은행코드_실비
			, CASE 지급항목_코드 WHEN '04' 
								 THEN 지급항목_은행코드 
								 END AS 은행코드_전기료
			, CASE 지급항목_코드 WHEN '05' 
								 THEN 지급항목_은행코드 
								 END AS 은행코드_청소비

			, CASE 지급항목_코드 WHEN '01' 
								 THEN 지급항목_계좌번호 
								 END AS 계좌번호_임차료
			, CASE 지급항목_코드 WHEN '02' 
								 THEN 지급항목_계좌번호 
								 END AS 계좌번호_정액관리비
			, CASE 지급항목_코드 WHEN '03' 
								 THEN 지급항목_계좌번호 
								 END AS 계좌번호_실비
			, CASE 지급항목_코드 WHEN '04' 
								 THEN 지급항목_계좌번호 
								 END AS 계좌번호_전기료
			, CASE 지급항목_코드 WHEN '05' 
								 THEN 지급항목_계좌번호 
								 END AS 계좌번호_청소비

			, CASE 지급항목_코드 WHEN '01' 
								 THEN 지급항목_예금주 
								 END AS 예금주_임차료
			, CASE 지급항목_코드 WHEN '02' 
								 THEN 지급항목_예금주 
								 END AS 예금주_정액관리비
			, CASE 지급항목_코드 WHEN '03' 
								 THEN 지급항목_예금주 
								 END AS 예금주_실비
			, CASE 지급항목_코드 WHEN '04' 
								 THEN 지급항목_예금주 
								 END AS 예금주_전기료
			, CASE 지급항목_코드 WHEN '05' 
								 THEN 지급항목_예금주 
								 END AS 예금주_청소비

			, CASE 지급항목_코드 WHEN '01' 
								 THEN 지급항목_귀속월
								 END AS 귀속월_임차료
			, CASE 지급항목_코드 WHEN '02' 
								 THEN 지급항목_귀속월 
								 END AS 귀속월_정액관리비
			, CASE 지급항목_코드 WHEN '03' 
								 THEN 지급항목_귀속월 
								 END AS 귀속월_실비
			, CASE 지급항목_코드 WHEN '04' 
								 THEN 지급항목_귀속월 
								 END AS 귀속월_전기료
			, CASE 지급항목_코드 WHEN '05' 
								 THEN 지급항목_귀속월 
								 END AS 귀속월_청소비

	FROM 점포_임대료_지급항목 a
	inner join 점포_임대료_마스터 m on m.임대료_일련번호 = a.임대료_일련번호
	inner join 점포마스터 c on c.점포코드 = m.점포코드

	SELECT	TMP.임대료_일련번호
			,TMP.점포코드
			,점포명 as 지점명
			,TMP.건물명
			,MAX(비용_임차료)				AS 비용_임차료
			,MAX(비용_정액관리비)			AS 비용_정액관리비	
			,MAX(비용_실비)					AS 비용_실비	
			,MAX(비용_전기료)				AS 비용_전기료	
			,MAX(비용_청소비)				AS 비용_청소비	

			,MAX(납입일자_임차료)			AS 납입일자_임차료
			,MAX(납입일자_정액관리비)		AS 납입일자_정액관리비	
			,MAX(납입일자_실비)				AS 납입일자_실비
			,MAX(납입일자_전기료)			AS 납입일자_전기료	
			,MAX(납입일자_청소비)			AS 납입일자_청소비	

			,MAX(은행코드_임차료)			AS 은행코드_임차료
			,MAX(은행코드_정액관리비)		AS 은행코드_정액관리비	
			,MAX(은행코드_실비)				AS 은행코드_실비	
			,MAX(은행코드_전기료)			AS 은행코드_전기료	
			,MAX(은행코드_청소비)			AS 은행코드_청소비

			,MAX(계좌번호_임차료)			AS 계좌번호_임차료
			,MAX(계좌번호_정액관리비)		AS 계좌번호_정액관리비	
			,MAX(계좌번호_실비)				AS 계좌번호_실비	
			,MAX(계좌번호_전기료)			AS 계좌번호_전기료	
			,MAX(계좌번호_청소비)			AS 계좌번호_청소비

			,MAX(예금주_임차료)				AS 예금주_임차료
			,MAX(예금주_정액관리비)			AS 예금주_정액관리비	
			,MAX(예금주_실비)				AS 예금주_실비	
			,MAX(예금주_전기료)				AS 예금주_전기료	
			,MAX(예금주_청소비)				AS 예금주_청소비

			,MAX(귀속월_임차료)				AS 귀속월_임차료
			,MAX(귀속월_정액관리비)			AS 귀속월_정액관리비	
			,MAX(귀속월_실비)				AS 귀속월_실비	
			,MAX(귀속월_전기료)				AS 귀속월_전기료	
			,MAX(귀속월_청소비)				AS 귀속월_청소비

	FROM #tmp_점포_임대료_지급항목 TMP
	INNER JOIN 점포_임대료_마스터 JM ON JM.임대료_일련번호 = TMP.임대료_일련번호
	WHERE TMP.임대료_일련번호 = @임대료일련번호
	AND TMP.점포코드 = @점포코드
	--WHERE JM.점포코드 = @점포코드

	GROUP BY TMP.임대료_일련번호, TMP.건물명, TMP.점포코드, TMP.점포명

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
