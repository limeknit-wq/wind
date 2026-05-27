

-- =============================================
-- Author:		김진영
-- Create date: <2019-02-07>
-- Description:	<Description,,> 
-- SELECT * from 점포_임대료_집행관리 where 직상점포코드 = '0000000002' delete from 점포_임대료_지급항목
-- exec P_StoreCostManagement_점포비용_조회 '','2019'
-- insert into 점포_임대료_마스터(점포코드, 건물명, 계약시작일, 계약종료일, 전월세구분, 월세, 보증금) values ('0000000572', '메트라이프 본사', '2019301','20210301', '02', '1100000', '50000000') 
-- =============================================
CREATE PROCEDURE [dbo].[P_StoreCostManagement_점포비용_조회]

@점포코드		varchar(10)='',
@조회기준년		varchar(4)=''
AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	CREATE TABLE #tmp_점포비용_조회
	(
		임대료_일련번호			int not null
		,본부명					varchar(80) null
		,건물명					varchar(80) null
		,대표지점명				varchar(80) null
		,쉐어링지점명			varchar(80) null

		,일월_임차료			numeric(18,0)
		,일월_정액관리비		numeric(18,0)
		,일월_실비				numeric(18,0)
		,일월_전기료			numeric(18,0)
		,일월_청소비			numeric(18,0)
	--	,일월_소계				numeric(18,0)

		,이월_임차료			numeric(18,0)
		,이월_정액관리비		numeric(18,0)
		,이월_실비				numeric(18,0)
		,이월_전기료			numeric(18,0)
		,이월_청소비			numeric(18,0)
		--,이월_소계			numeric(18,0)
		,삼월_임차료			numeric(18,0)
		,삼월_정액관리비		numeric(18,0)
		,삼월_실비				numeric(18,0)
		,삼월_전기료			numeric(18,0)
		,삼월_청소비			numeric(18,0)
		--,삼월_소계			numeric(18,0)
		,사월_임차료			numeric(18,0)
		,사월_정액관리비		numeric(18,0)
		,사월_실비				numeric(18,0)
		,사월_전기료			numeric(18,0)
		,사월_청소비			numeric(18,0)
		--,사월_소계			numeric(18,0)
		,오월_임차료			numeric(18,0)
		,오월_정액관리비		numeric(18,0)
		,오월_실비				numeric(18,0)
		,오월_전기료			numeric(18,0)
		,오월_청소비			numeric(18,0)
		--,오월_소계			numeric(18,0)
		,유월_임차료			numeric(18,0)
		,유월_정액관리비		numeric(18,0)
		,유월_실비				numeric(18,0)
		,유월_전기료			numeric(18,0)
		,유월_청소비			numeric(18,0)
		--,유월_소계			numeric(18,0)
		,칠월_임차료			numeric(18,0)
		,칠월_정액관리비		numeric(18,0)
		,칠월_실비				numeric(18,0)
		,칠월_전기료			numeric(18,0)
		,칠월_청소비			numeric(18,0)
		--,칠월_소계			numeric(18,0)
		,팔월_임차료			numeric(18,0)
		,팔월_정액관리비		numeric(18,0)
		,팔월_실비				numeric(18,0)
		,팔월_전기료			numeric(18,0)
		,팔월_청소비			numeric(18,0)
		--,팔월_소계			numeric(18,0)
		,구월_임차료			numeric(18,0)
		,구월_정액관리비		numeric(18,0)
		,구월_실비				numeric(18,0)
		,구월_전기료			numeric(18,0)
		,구월_청소비			numeric(18,0)
		--,구월_소계			numeric(18,0)
		,시월_임차료			numeric(18,0)
		,시월_정액관리비		numeric(18,0)
		,시월_실비				numeric(18,0)
		,시월_전기료			numeric(18,0)
		,시월_청소비			numeric(18,0)
		--,시월_소계			numeric(18,0)
		,십일월_임차료			numeric(18,0)
		,십일월_정액관리비		numeric(18,0)
		,십일월_실비			numeric(18,0)
		,십일월_전기료			numeric(18,0)
		,십일월_청소비			numeric(18,0)
		--,십일월_소계			numeric(18,0)
		,십이월_임차료			numeric(18,0)
		,십이월_정액관리비		numeric(18,0)
		,십이월_실비			numeric(18,0)
		,십이월_전기료			numeric(18,0)
		,십이월_청소비			numeric(18,0)
		--,십이월_소계			numeric(18,0)
		
	)


	INSERT INTO #tmp_점포비용_조회
	SELECT	a.임대료_일련번호
			,c.본부명
			,건물명
			,c.점포명 as 대표지점명
			,dbo.UFN_쉐어점포명(a.임대료_일련번호) as 쉐어링지점명
			
			, CASE WHEN SUBSTRING(e.집행년월,5,2)		= '01'
			  AND e.지급항목							= '01'
														THEN e.지급금액
														END AS 일월_임차료

			, CASE WHEN SUBSTRING(e.집행년월,5,2)		= '01'
			  AND e.지급항목							= '02'
														THEN e.지급금액
														END AS 일월_정액관리비
			, CASE WHEN SUBSTRING(e.집행년월,5,2)		= '01'
			  AND e.지급항목							= '03'
														THEN e.지급금액
														END AS 일월_실비
			, CASE WHEN SUBSTRING(e.집행년월,5,2)			= '01'
			  AND e.지급항목							= '04'
															THEN e.지급금액
															END AS 일월_전기료
			,CASE WHEN SUBSTRING(e.집행년월,5,2)			= '01'
			  AND e.지급항목							= '05'
															THEN e.지급금액
															END AS 일월_청소비


			, CASE WHEN SUBSTRING(e.집행년월,5,2)			= '02'
			  AND e.지급항목							= '01'
															THEN e.지급금액
															END AS 이월_임차료

			, CASE WHEN SUBSTRING(e.집행년월,5,2)			= '02'
			  AND e.지급항목							= '02'
															THEN e.지급금액
															END AS 이월_정액관리비
			, CASE WHEN SUBSTRING(e.집행년월,5,2)			= '02'
			  AND e.지급항목							= '03'
															THEN e.지급금액
															END AS 이월_실비
			, CASE WHEN SUBSTRING(e.집행년월,5,2)			= '02'
			  AND e.지급항목							= '04'
															THEN e.지급금액
															END AS 이월_전기료
			,CASE WHEN SUBSTRING(e.집행년월,5,2)			= '02'
			  AND e.지급항목							= '05'
															THEN e.지급금액
															END AS 이월_청소비

			, CASE WHEN SUBSTRING(e.집행년월,5,2)			= '03'
			  AND e.지급항목							= '01'
															THEN e.지급금액
															END AS 삼월_임차료

			, CASE WHEN SUBSTRING(e.집행년월,5,2)			= '03'
			  AND e.지급항목							= '02'
															THEN e.지급금액
															END AS 삼월_정액관리비
			, CASE WHEN SUBSTRING(e.집행년월,5,2)			= '03'
			  AND e.지급항목							= '03'
															THEN e.지급금액
															END AS 삼월_실비
			, CASE WHEN SUBSTRING(e.집행년월,5,2)			= '03'
			  AND e.지급항목							= '04'
															THEN e.지급금액
															END AS 삼월_전기료
			,CASE WHEN SUBSTRING(e.집행년월,5,2)			= '03'
			  AND e.지급항목							= '05'
															THEN e.지급금액
															END AS 삼월_청소비

			, CASE WHEN SUBSTRING(e.집행년월,5,2)			= '04'
			  AND e.지급항목							= '01'
															THEN e.지급금액
															END AS 사월_임차료
			, CASE WHEN SUBSTRING(e.집행년월,5,2)			= '04'
			  AND e.지급항목							= '02'
															THEN e.지급금액
															END AS 사월_정액관리비
			, CASE WHEN SUBSTRING(e.집행년월,5,2)			= '04'
			  AND e.지급항목							= '03'
															THEN e.지급금액
															END AS 사월_실비
			, CASE WHEN SUBSTRING(e.집행년월,5,2)			= '04'
			  AND e.지급항목							= '04'
															THEN e.지급금액
															END AS 사월_전기료
			,CASE WHEN SUBSTRING(e.집행년월,5,2)			= '04'
			  AND e.지급항목							= '05'
															THEN e.지급금액
															END AS 사월_청소비

			, CASE WHEN SUBSTRING(e.집행년월,5,2)	= '05'
			  AND e.지급항목							= '01'
															THEN e.지급금액
															END AS 오월_임차료
			, CASE WHEN SUBSTRING(e.집행년월,5,2)	= '05'
			  AND e.지급항목							= '02'
															THEN e.지급금액
															END AS 오월_정액관리비
			, CASE WHEN SUBSTRING(e.집행년월,5,2)	= '05'
			  AND e.지급항목							= '03'
															THEN e.지급금액
															END AS 오월_실비
			, CASE WHEN SUBSTRING(e.집행년월,5,2)	= '05'
			  AND e.지급항목							= '04'
															THEN e.지급금액
															END AS 오월_전기료
			,CASE WHEN SUBSTRING(e.집행년월,5,2)	= '05'
			  AND e.지급항목							= '05'
															THEN e.지급금액
															END AS 오월_청소비

			, CASE WHEN SUBSTRING(e.집행년월,5,2)	= '06'
			  AND e.지급항목							= '01'
															THEN e.지급금액
															END AS 유월_임차료
			, CASE WHEN SUBSTRING(e.집행년월,5,2)	= '06'
			  AND e.지급항목							= '02'
															THEN e.지급금액
															END AS 유월_정액관리비
			, CASE WHEN SUBSTRING(e.집행년월,5,2)	= '06'
			  AND e.지급항목							= '03'
															THEN e.지급금액
															END AS 유월_실비
			, CASE WHEN SUBSTRING(e.집행년월,5,2)	= '06'
			  AND e.지급항목							= '04'
															THEN e.지급금액
															END AS 유월_전기료
			,CASE WHEN SUBSTRING(e.집행년월,5,2)	= '06'
			  AND e.지급항목							= '05'
															THEN e.지급금액
															END AS 유월_청소비

			, CASE WHEN SUBSTRING(e.집행년월,5,2)	= '07'
			  AND e.지급항목							= '01'
															THEN e.지급금액
															END AS 칠월_임차료
			, CASE WHEN SUBSTRING(e.집행년월,5,2)	= '07'
			  AND e.지급항목							= '02'
															THEN e.지급금액
															END AS 칠월_정액관리비
			, CASE WHEN SUBSTRING(e.집행년월,5,2)	= '07'
			  AND e.지급항목							= '03'
															THEN e.지급금액
															END AS 칠월_실비
			, CASE WHEN SUBSTRING(e.집행년월,5,2)	= '07'
			  AND e.지급항목							= '04'
															THEN e.지급금액
															END AS 칠월_전기료
			, CASE WHEN SUBSTRING(e.집행년월,5,2)	= '07'
			  AND e.지급항목							= '05'
															THEN e.지급금액
															END AS 칠월_청소비
															

			, CASE WHEN SUBSTRING(e.집행년월,5,2)	= '08'
			  AND e.지급항목							= '01'
															THEN e.지급금액
															END AS 팔월_임차료
			, CASE WHEN SUBSTRING(e.집행년월,5,2)	= '08'
			  AND e.지급항목							= '02'
															THEN e.지급금액
															END AS 팔월_정액관리비
			, CASE WHEN SUBSTRING(e.집행년월,5,2)	= '08'
			  AND e.지급항목							= '03'
															THEN e.지급금액
															END AS 팔월_실비
			, CASE WHEN SUBSTRING(e.집행년월,5,2)	= '08'
			  AND e.지급항목							= '04'
															THEN e.지급금액
															END AS 팔월_전기료
			,CASE WHEN SUBSTRING(e.집행년월,5,2)	= '08'
			  AND e.지급항목							= '05'
															THEN e.지급금액
															END AS 팔월_청소비

			, CASE WHEN SUBSTRING(e.집행년월,5,2)	= '09'
			  AND e.지급항목							= '01'
															THEN e.지급금액
															END AS 구월_임차료
			, CASE WHEN SUBSTRING(e.집행년월,5,2)	= '09'
			  AND e.지급항목							= '02'
															THEN e.지급금액
															END AS 구월_정액관리비
			, CASE WHEN SUBSTRING(e.집행년월,5,2)	= '09'
			  AND e.지급항목							= '03'
															THEN e.지급금액
															END AS 구월_실비
			, CASE WHEN SUBSTRING(e.집행년월,5,2)	= '09'
			  AND e.지급항목							= '04'
															THEN e.지급금액
															END AS 구월_전기료
			,CASE WHEN SUBSTRING(e.집행년월,5,2)	= '09'
			  AND e.지급항목							= '05'
															THEN e.지급금액
															END AS 구월_청소비
			
			, CASE WHEN SUBSTRING(e.집행년월,5,2)	= '10'
			  AND e.지급항목							= '01'
															THEN e.지급금액
															END AS 시월_임차료
			, CASE WHEN SUBSTRING(e.집행년월,5,2)	= '10'
			  AND e.지급항목							= '02'
															THEN e.지급금액
															END AS 시월_정액관리비
			, CASE WHEN SUBSTRING(e.집행년월,5,2)	= '10'
			  AND e.지급항목							= '03'
															THEN e.지급금액
															END AS 시월_실비
			, CASE WHEN SUBSTRING(e.집행년월,5,2)	= '10'
			  AND e.지급항목							= '04'
															THEN e.지급금액
															END AS 시월_전기료
			,CASE WHEN SUBSTRING(e.집행년월,5,2)			= '10'
			  AND e.지급항목							= '05'
															THEN e.지급금액
															END AS 시월_청소비


			, CASE WHEN SUBSTRING(e.집행년월,5,2)			= '11'
			  AND e.지급항목							= '01'
															THEN e.지급금액
															END AS 십일월_임차료
			, CASE WHEN SUBSTRING(e.집행년월,5,2)			= '11'
			  AND e.지급항목							= '02'
															THEN e.지급금액
															END AS 십일월_정액관리비
			, CASE WHEN SUBSTRING(e.집행년월,5,2)	= '11'
			  AND e.지급항목							= '03'
															THEN e.지급금액
															END AS 십일월_실비
			, CASE WHEN SUBSTRING(e.집행년월,5,2)	= '11'
			  AND e.지급항목							= '04'
															THEN e.지급금액
															END AS 십일월_전기료
			,CASE WHEN SUBSTRING(e.집행년월,5,2)	= '11'
			  AND e.지급항목							= '05'
															THEN e.지급금액
															END AS 십일월_청소비

			, CASE WHEN SUBSTRING(e.집행년월,5,2)	= '12'
			  AND e.지급항목							= '01'
															THEN e.지급금액
															END AS 십이월_임차료
			, CASE WHEN SUBSTRING(e.집행년월,5,2)	= '12'
			  AND e.지급항목							= '02'
															THEN e.지급금액
															END AS 십이월_정액관리비
			, CASE WHEN SUBSTRING(e.집행년월,5,2)	= '12'
			  AND e.지급항목							= '03'
															THEN e.지급금액
															END AS 십이월_실비
			, CASE WHEN SUBSTRING(e.집행년월,5,2)	= '12'
			  AND e.지급항목							= '04'
															THEN e.지급금액
															END AS 십이월_전기료
			,CASE WHEN SUBSTRING(e.집행년월,5,2)	= '12'
			  AND e.지급항목							= '05'
															THEN e.지급금액
															END AS 십이월_청소비
			
			
	FROM 점포_임대료_마스터 a
	
	inner join 점포마스터v c on c.점포코드 = a.점포코드
	inner join F_ORG_TopDown(@점포코드) TD on TD.점포코드 = a.점포코드
	left outer join 점포_임대료_쉐어 d on a.임대료_일련번호 = d.임대료_일련번호
	left outer join 점포마스터 dc on dc.점포코드 = d.쉐어점포코드 --쉐어점포코드
	inner join 점포_임대료_집행관리 e on a.임대료_일련번호 = e.임대료_일련번호
	left outer join 점포_임대료_지급항목 b on e.임대료_일련번호 = b.임대료_일련번호

	WHERE @조회기준년 BETWEEN LEFT(e.집행년월, 4) AND LEFT(e.집행년월, 4)
	AND e.집행여부 = 'Y'
	
	SELECT 임대료_일련번호		
		   ,TMP.본부명
		   ,대표지점명			
		   ,건물명		
		   ,쉐어링지점명		
		   ,MAX(일월_임차료		)		AS 일월_임차료
		   ,MAX(일월_정액관리비	)		AS 일월_정액관리비		
		   ,MAX(일월_실비		)		AS 일월_실비			
		   ,MAX(일월_전기료		)		AS 일월_전기료			
		   ,MAX(일월_청소비		)		AS 일월_청소비			
	--	   ,SUM(ISNULL(일월_임차료,0)+ISNULL(일월_정액관리비,0)+ISNULL(일월_실비,0)+ISNULL(일월_전기료,0)+ISNULL(일월_청소비,0))	AS 일월_소계
		   ,MAX(ISNULL(일월_임차료,0)) + MAX(ISNULL(일월_정액관리비,0)) + MAX(ISNULL(일월_실비,0)) + MAX(ISNULL(일월_전기료,0)) +MAX(ISNULL(일월_청소비,0))  AS 일월_소계
		   ,MAX(이월_임차료		)		AS 이월_임차료			
		   ,MAX(이월_정액관리비	)		AS 이월_정액관리비		
		   ,MAX(이월_실비		)		AS 이월_실비			
		   ,MAX(이월_전기료		)		AS 이월_전기료			
		   ,MAX(이월_청소비		)		AS 이월_청소비			
		    ,MAX(ISNULL(이월_임차료,0)) + MAX(ISNULL(이월_정액관리비,0)) + MAX(ISNULL(이월_실비,0)) + MAX(ISNULL(이월_전기료,0)) +MAX(ISNULL(이월_청소비,0))  AS 이월_소계
		   ,MAX(삼월_임차료		)		AS 삼월_임차료			
		   ,MAX(삼월_정액관리비	)		AS 삼월_정액관리비		
		   ,MAX(삼월_실비		)		AS 삼월_실비			
		   ,MAX(삼월_전기료		)		AS 삼월_전기료			
		   ,MAX(삼월_청소비		)		AS 삼월_청소비			
		   ,MAX(ISNULL(삼월_임차료,0)) + MAX(ISNULL(삼월_정액관리비,0)) + MAX(ISNULL(삼월_실비,0)) + MAX(ISNULL(삼월_전기료,0)) +MAX(ISNULL(삼월_청소비,0))  AS 삼월_소계		
		   ,MAX(사월_임차료		)		AS 사월_임차료			
		   ,MAX(사월_정액관리비	)		AS 사월_정액관리비		
		   ,MAX(사월_실비		)		AS 사월_실비			
		   ,MAX(사월_전기료		)		AS 사월_전기료			
		   ,MAX(사월_청소비		)		AS 사월_청소비			
		   ,MAX(ISNULL(사월_임차료,0)) + MAX(ISNULL(사월_정액관리비,0)) + MAX(ISNULL(사월_실비,0)) + MAX(ISNULL(사월_전기료,0)) +MAX(ISNULL(사월_청소비,0))  AS 사월_소계		
		   ,MAX(오월_임차료		)		AS 오월_임차료			
		   ,MAX(오월_정액관리비	)		AS 오월_정액관리비		
		   ,MAX(오월_실비		)		AS 오월_실비			
		   ,MAX(오월_전기료		)		AS 오월_전기료			
		   ,MAX(오월_청소비		)		AS 오월_청소비			
		   ,MAX(ISNULL(오월_임차료,0)) + MAX(ISNULL(오월_정액관리비,0)) + MAX(ISNULL(오월_실비,0)) + MAX(ISNULL(오월_전기료,0)) +MAX(ISNULL(오월_청소비,0))  AS 오월_소계		
		   ,MAX(유월_임차료		)		AS 유월_임차료			
		   ,MAX(유월_정액관리비	)		AS 유월_정액관리비		
		   ,MAX(유월_실비		)		AS 유월_실비			
		   ,MAX(유월_전기료		)		AS 유월_전기료			
		   ,MAX(유월_청소비		)		AS 유월_청소비			
		   ,MAX(ISNULL(유월_임차료,0)) + MAX(ISNULL(유월_정액관리비,0)) + MAX(ISNULL(유월_실비,0)) + MAX(ISNULL(유월_전기료,0)) +MAX(ISNULL(유월_청소비,0))  AS 유월_소계		
		   ,MAX(칠월_임차료		)		AS 칠월_임차료			
		   ,MAX(칠월_정액관리비	)		AS 칠월_정액관리비		
		   ,MAX(칠월_실비		)		AS 칠월_실비			
		   ,MAX(칠월_전기료		)		AS 칠월_전기료			
		   ,MAX(칠월_청소비		)		AS 칠월_청소비			
		   ,MAX(ISNULL(칠월_임차료,0)) + MAX(ISNULL(칠월_정액관리비,0)) + MAX(ISNULL(칠월_실비,0)) + MAX(ISNULL(칠월_전기료,0)) +MAX(ISNULL(칠월_청소비,0))  AS 칠월_소계		
		   ,MAX(팔월_임차료		)		AS 팔월_임차료			
		   ,MAX(팔월_정액관리비	)		AS 팔월_정액관리비		
		   ,MAX(팔월_실비		)		AS 팔월_실비			
		   ,MAX(팔월_전기료		)		AS 팔월_전기료			
		   ,MAX(팔월_청소비		)		AS 팔월_청소비			
		   ,MAX(ISNULL(팔월_임차료,0)) + MAX(ISNULL(팔월_정액관리비,0)) + MAX(ISNULL(팔월_실비,0)) + MAX(ISNULL(팔월_전기료,0)) +MAX(ISNULL(팔월_청소비,0))  AS 팔월_소계		
		   ,MAX(구월_임차료		)		AS 구월_임차료			
		   ,MAX(구월_정액관리비	)		AS 구월_정액관리비		
		   ,MAX(구월_실비		)		AS 구월_실비			
		   ,MAX(구월_전기료		)		AS 구월_전기료			
		   ,MAX(구월_청소비		)		AS 구월_청소비			
		   ,MAX(ISNULL(구월_임차료,0)) + MAX(ISNULL(구월_정액관리비,0)) + MAX(ISNULL(구월_실비,0)) + MAX(ISNULL(구월_전기료,0)) +MAX(ISNULL(구월_청소비,0))  AS 구월_소계		
		   ,MAX(시월_임차료		)		AS 시월_임차료			
		   ,MAX(시월_정액관리비	)		AS 시월_정액관리비		
		   ,MAX(시월_실비		)		AS 시월_실비			
		   ,MAX(시월_전기료		)		AS 시월_전기료			
		   ,MAX(시월_청소비		)		AS 시월_청소비			
		   ,MAX(ISNULL(시월_임차료,0)) + MAX(ISNULL(시월_정액관리비,0)) + MAX(ISNULL(시월_실비,0)) + MAX(ISNULL(시월_전기료,0)) +MAX(ISNULL(시월_청소비,0))  AS 시월_소계		
		   ,MAX(십일월_임차료	)		AS 십일월_임차료		
		   ,MAX(십일월_정액관리비)		AS 십일월_정액관리비	
		   ,MAX(십일월_실비		)		AS 십일월_실비			
		   ,MAX(십일월_전기료	)		AS 십일월_전기료		
		   ,MAX(십일월_청소비	)		AS 십일월_청소비		
		   ,MAX(ISNULL(십일월_임차료,0)) + MAX(ISNULL(십일월_정액관리비,0)) + MAX(ISNULL(십일월_실비,0)) + MAX(ISNULL(십일월_전기료,0)) +MAX(ISNULL(십일월_청소비,0))  AS 십일월_소계		
		   ,MAX(십이월_임차료	)		AS 십이월_임차료		
		   ,MAX(십이월_정액관리비)		AS 십이월_정액관리비	
		   ,MAX(십이월_실비	)			AS 십이월_실비			
		   ,MAX(십이월_전기료)			AS 십이월_전기료		
		   ,MAX(십이월_청소비)			AS 십이월_청소비		
		   ,MAX(ISNULL(십이월_임차료,0)) + MAX(ISNULL(십이월_정액관리비,0)) + MAX(ISNULL(십이월_실비,0)) + MAX(ISNULL(십이월_전기료,0)) +MAX(ISNULL(십이월_청소비,0))  AS 십이월_소계		
		   ,SUM(ISNULL(일월_임차료,0)+ISNULL(이월_임차료,0)+ISNULL(삼월_임차료,0)+ISNULL(사월_임차료,0)+ISNULL(오월_임차료,0)+ISNULL(유월_임차료,0)
		   +ISNULL(칠월_임차료,0)+ISNULL(팔월_임차료,0)+ISNULL(구월_임차료,0)+ISNULL(시월_임차료,0)+ISNULL(십일월_임차료,0)+ISNULL(십이월_임차료,0))	AS Total_임차료합계	
		   ,SUM(ISNULL(일월_정액관리비,0)+ISNULL(이월_정액관리비,0)+ISNULL(삼월_정액관리비,0)+ISNULL(사월_정액관리비,0)+ISNULL(오월_정액관리비,0)
		   +ISNULL(유월_정액관리비,0)+ISNULL(칠월_정액관리비,0)+ISNULL(팔월_정액관리비,0)+ISNULL(구월_정액관리비,0)+ISNULL(시월_정액관리비,0)
		   +ISNULL(십일월_정액관리비,0)+ISNULL(십이월_정액관리비,0))		AS Total_정액관리비합계
		   ,SUM(ISNULL(일월_실비,0)+ISNULL(이월_실비,0)+ISNULL(삼월_실비,0)+ISNULL(사월_실비,0)+ISNULL(오월_실비,0)+ISNULL(유월_실비,0)+ISNULL(칠월_실비,0)
		   +ISNULL(팔월_실비,0)+ISNULL(구월_실비,0)+ISNULL(시월_실비,0)+ISNULL(십일월_실비,0)+ISNULL(십이월_실비,0))		AS Total_실비합계		
		   ,SUM(ISNULL(일월_전기료,0)+ISNULL(이월_전기료,0)+ISNULL(삼월_전기료,0)+ISNULL(사월_전기료,0)+ISNULL(오월_전기료,0)+ISNULL(유월_전기료,0)
		   +ISNULL(칠월_전기료,0)+ISNULL(팔월_전기료,0)+ISNULL(구월_전기료,0)+ISNULL(시월_전기료,0)+ISNULL(십일월_전기료,0)+ISNULL(십이월_전기료,0))		AS Total_전기료합계	
		   ,SUM(ISNULL(일월_청소비,0)+ISNULL(이월_청소비,0)+ISNULL(삼월_청소비,0)+ISNULL(사월_청소비,0)+ISNULL(오월_청소비,0)+ISNULL(유월_청소비,0)
		   +ISNULL(칠월_청소비,0)+ISNULL(팔월_청소비,0)+ISNULL(구월_청소비,0)+ISNULL(시월_청소비,0)+ISNULL(십일월_청소비,0)+ISNULL(십이월_청소비,0))		AS Total_청소비합계	


	FROM #tmp_점포비용_조회 TMP
	
	GROUP BY TMP.임대료_일련번호, TMP.대표지점명, TMP.본부명, TMP.건물명, 쉐어링지점명

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

END
