

-- =============================================
-- Author:		김진영
-- Create date: <2019-01-16>
-- Description:	<Description,,>
-- 2019.03.15 조회년월 -> 보수교육시작일 FROM ~ TO 변경 김정기주임

-- SELECT * from 사원_보수교육이력v  사원_생손보협회등록말소이력 
-- exec P_보수교육현황_조회 '20000101', '99991231', '', '0000000658'
--insert into 사원_보수교육이력(사원코드, 보수교육구분, 보수교육년월, 보수교육시작일, 보수교육종료일) values ('admin', 'H03', '201901', '20190101', '20190701')
-- =============================================
CREATE PROCEDURE [dbo].[P_보수교육현황_조회]
@시작일자		varchar(8)='',
@종료일자		varchar(8)='',
@조회구분		varchar(20)='',
@점포코드		varchar(10)=''
AS
BEGIN

	SET NOCOUNT ON;



	CREATE TABLE #tmp_사원보수교육관리
	(
		사원코드						varchar(10) not null
		, 사원명						varchar(40) null
		, 본부명						varchar(50) null
		, 지점명						varchar(50) null
		, 팀명							varchar(50) null
		, CI번호						varchar(50) null
		, 협회고유번호                  varchar(50) null
		, 생보_협회등록일자				varchar(8) null
		, 생보_제3보험_협회등록일자		varchar(8) null	
		, 손보_협회등록일자				varchar(8) null
		, 손보_제3보험_협회등록일자		varchar(8) null
		
		--, 보수교육종류명				varchar(40) null
		
		, 생보_보수교육시작일			varchar(8) null
		, 손보_보수교육시작일			varchar(8) null
		, 생보_제3보험_보수교육시작일	varchar(8) null
		, 손보_제3보험_보수교육시작일	varchar(8) null
		, 생보_보수교육종료일			varchar(8) null
		, 손보_보수교육종료일			varchar(8) null
		, 생보_제3보험_보수교육종료일	varchar(8) null
		, 손보_제3보험_보수교육종료일	varchar(8) null
		, 생보_보수교육수료일			varchar(8) null
		, 손보_보수교육수료일			varchar(8) null
		, 제3보험_보수교육수료일		varchar(8) null	
		, 생보_수료여부					varchar(2) null
		, 손보_수료여부					varchar(2) null
		, 제3보험_수료여부				varchar(2) null

		, 보수교육종류					varchar(10) null
		, 보수교육구분					varchar(10) null
		, 말소여부						varchar(2) null
		
	)
	
	INSERT INTO #tmp_사원보수교육관리
	SELECT	 a.사원코드
			, 사원명
			, a.본부명
			, a.지점명
			, a.팀명
			, CI번호
			, a.협회고유번호
			, 생보_협회등록일자
			, 생보_제3보험_협회등록일자
			, 손보_협회등록일자
			, 손보_제3보험_협회등록일자
			--, 보수교육종류명

			, CASE 보수교육구분 WHEN 'H01' 
								THEN 보수교육시작일 
								END AS 생보_보수교육시작일
			, CASE 보수교육구분 WHEN 'H02' 
								THEN 보수교육시작일
								END AS 손보_보수교육시작일
			, CASE 보수교육구분 WHEN 'H03' 
								THEN 보수교육시작일 
								END AS 생보_제3보험_보수교육시작일
			, CASE 보수교육구분 WHEN 'H04' 
								THEN 보수교육시작일
								END AS 손보_제3보험_보수교육시작일
			, CASE 보수교육구분 WHEN 'H01' 
								THEN 보수교육종료일	
								END AS 생보_보수교육종료일
			, CASE 보수교육구분 WHEN 'H02' 
								THEN 보수교육종료일 
								END AS 손보_보수교육종료일
			, CASE 보수교육구분 WHEN 'H03' 
								THEN 보수교육종료일
								END AS 생보_제3보험_보수교육종료일
			, CASE 보수교육구분 WHEN 'H04' 
								THEN 보수교육종료일 
								END AS 손보_제3보험_보수교육종료일

			, CASE 보수교육구분	WHEN 'H01' 
								THEN 보수교육수료일
								END AS 생보_보수교육수료일
			, CASE 보수교육구분	WHEN 'H02' 
								THEN 보수교육수료일
								END AS 손보_보수교육수료일
			, CASE 보수교육구분	WHEN 'H03'
								THEN 보수교육수료일
								WHEN 'H04'
								THEN 보수교육수료일
								END AS 제3보험_보수교육수료일
			, CASE 보수교육구분	WHEN 'H01' 
								THEN 수료여부
								END AS 생보_수료여부
			, CASE 보수교육구분	WHEN 'H02' 
								THEN 수료여부
								END AS 손보_수료여부
			, CASE 보수교육구분	WHEN 'H03'
								THEN 수료여부
								WHEN 'H04'
								THEN 수료여부
								END AS 제3보험_수료여부
			, 보수교육종류
			, 보수교육구분
			, a.말소여부

	FROM 사원_보수교육이력V a
	inner join F_ORG_TopDown(@점포코드) c on c.점포코드 = a.직상점포코드

	WHERE A.보수교육시작일 BETWEEN @시작일자 AND @종료일자
	AND a.보수교육구분 LIKE @조회구분 +'%'
	

	-- 말소여부 체크
	UPDATE	#tmp_사원보수교육관리
	SET		생보_협회등록일자 = CASE	WHEN EXISTS(SELECT * FROM #tmp_사원보수교육관리 A WHERE A.보수교육구분 = 'H01' AND 말소여부 = 'Y' AND A.사원코드 = #tmp_사원보수교육관리.사원코드) 
										THEN NULL
										ELSE 생보_협회등록일자
								END
	,		생보_제3보험_협회등록일자 = CASE	WHEN EXISTS(SELECT * FROM #tmp_사원보수교육관리 A WHERE 보수교육구분 = 'H03' AND 말소여부 = 'Y' AND A.사원코드 = #tmp_사원보수교육관리.사원코드) 
												THEN NULL
												ELSE 생보_제3보험_협회등록일자
										END
	,		손보_협회등록일자 = CASE	WHEN	EXISTS(SELECT * FROM #tmp_사원보수교육관리 A WHERE 보수교육구분 = 'H02' AND 말소여부 = 'Y' AND A.사원코드 = #tmp_사원보수교육관리.사원코드) 
												THEN NULL
												ELSE 손보_협회등록일자
										END
	,		손보_제3보험_협회등록일자 = CASE	WHEN	EXISTS(SELECT * FROM #tmp_사원보수교육관리 A WHERE 보수교육구분 = 'H04' AND 말소여부 = 'Y' AND A.사원코드 = #tmp_사원보수교육관리.사원코드) 
												THEN	NULL
												ELSE 손보_제3보험_협회등록일자
										END


	SELECT	사원코드					
			, 사원명					
			, 본부명					
			, 지점명					
			, 팀명						
			, CI번호
			, 협회고유번호					
			, 생보_협회등록일자			
			, 생보_제3보험_협회등록일자	
			, 손보_협회등록일자			
			, 손보_제3보험_협회등록일자		
			--, 보수교육종류명
			
			, MAX(생보_보수교육시작일)				AS 생보_보수교육시작일
			, MAX(손보_보수교육시작일)				AS 손보_보수교육시작일
			, MAX(생보_제3보험_보수교육시작일)		AS 생보_제3보험_보수교육시작일
			, MAX(손보_제3보험_보수교육시작일)		AS 손보_제3보험_보수교육시작일
			, MAX(생보_보수교육종료일)				AS 생보_보수교육종료일
			, MAX(손보_보수교육종료일)				AS 손보_보수교육종료일
			, MAX(생보_제3보험_보수교육종료일)		AS 생보_제3보험_보수교육종료일
			, MAX(손보_제3보험_보수교육종료일)		AS 손보_제3보험_보수교육종료일
			, MAX(생보_보수교육수료일)				AS 생보_보수교육수료일
			, MAX(손보_보수교육수료일)				AS 손보_보수교육수료일
			, MAX(제3보험_보수교육수료일)			AS 제3보험_보수교육수료일
			, MAX(생보_수료여부)					AS 생보_수료여부
			, MAX(손보_수료여부)					AS 손보_수료여부
			, MAX(제3보험_수료여부)					AS 제3보험_수료여부
			, 보수교육종류

	FROM #tmp_사원보수교육관리 AS TMP
	GROUP BY 사원코드					
			, 사원명					
			, 본부명					
			, 지점명					
			, 팀명						
			, CI번호	
			, 협회고유번호				
			, 생보_협회등록일자			
			, 생보_제3보험_협회등록일자	
			, 손보_협회등록일자			
			, 손보_제3보험_협회등록일자
			, 보수교육종류
			--, 보수교육종류명
			

	ORDER BY TMP.본부명, TMP.지점명, TMP.팀명, TMP.사원코드
END
