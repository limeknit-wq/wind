-- =============================================
-- Author:		S.H.J
-- Create date: 2016.09.20
-- Description:	일일리포트 조회

-- EXEC P_Home_p01_일일리포트_조회 '0000000001','00'
-- EXEC P_Home_p01_일일리포트_조회 '0000000210','03'
-- EXEC P_Home_p01_일일리포트_조회 '0000000001','04'
-- EXEC P_Home_p01_일일리포트_조회 '0000000305','04'
-- EXEC P_Home_p01_일일리포트_조회 '0000000904','06'

-- =============================================
CREATE PROCEDURE [dbo].[P_Home_p01_일일리포트_조회]
@점포코드		AS VARCHAR(10)
, @조직권한		AS VARCHAR(10)

AS

DECLARE	@DATE_S		AS	NVARCHAR(8)
,		@DATE_E		AS	NVARCHAR(8)

BEGIN
 
	SET NOCOUNT ON;
	SET ANSI_WARNINGS OFF; -- '경고: 집계 또는 다른 SET 작업에 의해 Null 값이 제거되었습니다.' 처리

	/************************************************************************************************************************************************************************************
	  0.집계성 테이블
	*************************************************************************************************************************************************************************************/
	CREATE TABLE #TAMP_신계약실적(  

		  생보_건수				INT				DEFAULT 0
		, 생보_금액				NUMERIC(18, 0)	DEFAULT 0
		, 손보_건수				INT				DEFAULT 0
		, 손보_금액				NUMERIC(18, 0)	DEFAULT 0
		, 일반화재_건수			INT				DEFAULT 0
		, 일반화재_금액			NUMERIC(18, 0)	DEFAULT 0
		, 자동차_건수			INT				DEFAULT 0
		, 자동차_금액			NUMERIC(18, 0)	DEFAULT 0

		, 매칭					VARCHAR(1)
		 
		)
	CREATE TABLE #TAMP_자동차(  

		  자동차_건수				INT				DEFAULT 0
		, 자동차_금액				NUMERIC(18, 0)	DEFAULT 0
		 
		, 매칭						VARCHAR(1)
		 
		)
	
	CREATE TABLE #TAMP_일반화재(  

		  일반화재_건수				INT				DEFAULT 0
		, 일반화재_금액				NUMERIC(18, 0)	DEFAULT 0
		 
		, 매칭						VARCHAR(1)
		 
		)

	CREATE TABLE #TAMP_리쿠르팅(  

		  사원코드				VARCHAR(10)
		, 협회등록일자			VARCHAR(8)

		)
	CREATE TABLE #TAMP_월(  
		
		년도			VARCHAR(4)
		, 월			VARCHAR(2)
 
		)

	CREATE TABLE #TAMP_월2(   -- 지사지점용
	항목			VARCHAR(10)
	,년월			VARCHAR(6)
	)
	

	CREATE TABLE #TAMP_수금연체(  
		
		생보_건수		INT	DEFAULT 0
		, 손보_건수		INT	DEFAULT 0

		, 매칭			VARCHAR(1)
 
		)
	CREATE TABLE #TAMP_손보연체(  
		
		 손보_건수		INT	DEFAULT 0

		, 매칭			VARCHAR(1)
 
		)


	


	/************************************************************************************************************************************************************************************
	  1. 전일 신계약 실적
	*************************************************************************************************************************************************************************************/
	
	-- 01.신계약 차트 ===================================================================================================================================================================
	
		SET	@DATE_S = CONVERT(VARCHAR(6), GETDATE(), 112)+'01'	-- 당월 1일 만들기
		SET	@DATE_E = CONVERT(VARCHAR(8), GETDATE(), 112)		-- 당일
 
		IF @조직권한 = '00' -- 본사
			BEGIN

				SELECT DD.본부명, SUM(DD.계약건수) AS 계약건수, DD.순서3
				FROM	(
						SELECT '<![CDATA['+B.단축본부명+']]>' AS 본부명, COUNT(*) AS 계약건수, C.순서3
						FROM	[dbo].[계약_장기신계약업로드]	a WITH(NOLOCK)
								INNER JOIN 사원마스터v			B ON A.모집인사원코드 = B.사원코드 
								INNER JOIN 점포마스터			C ON B.본부 = C.점포코드
						WHERE	A.계약일자 BETWEEN  @DATE_S AND @DATE_E
						--AND		B.본부 <> '0000000010'
						GROUP BY B.단축본부명, C.순서3
						
						UNION ALL
						SELECT	'<![CDATA['+B.단축본부명+']]>' AS 본부명, COUNT(*) AS 계약건수, C.순서3
						FROM	계약_일반계약업로드		A
								INNER JOIN 사원마스터v	B ON A.모집인사원코드 = B.사원코드 
								INNER JOIN 점포마스터	C ON B.본부 = C.점포코드
						WHERE	A.영수일자 BETWEEN  @DATE_S AND @DATE_E
						--AND		B.본부 <> '0000000010'
						GROUP BY B.단축본부명, C.순서3

						UNION ALL
						SELECT '<![CDATA['+B.단축본부명+']]>' AS 본부명, COUNT(*) AS 계약건수, C.순서3
						FROM	계약_자동차신계약업로드_시점별조직V A  --계약_자동차신계약업로드		A
								INNER JOIN 사원마스터v		B ON A.모집사원코드 = B.사원코드 
								INNER JOIN 점포마스터		C ON B.본부 = C.점포코드
						WHERE A.업적년월 = left(@DATE_S,6) 
						AND   A.영수일자 BETWEEN  @DATE_S AND @DATE_E
						--AND	  B.본부 <> '0000000010'
						GROUP BY B.단축본부명, C.순서3) DD
						 

				GROUP BY DD.본부명, DD.순서3

				ORDER BY DD.순서3
			END

		ELSE IF @조직권한 in ('05','06') -- 지점레벨
			BEGIN
				SELECT 본부명, SUM(계약건수) AS 계약건수

				FROM (	SELECT	'<![CDATA['+C.점포명_단축+']]>' AS 본부명, COUNT(*) AS 계약건수
						FROM	계약_장기신계약업로드	a WITH(NOLOCK)
							 	INNER JOIN 사원마스터v	b ON A.모집인사원코드 = B.사원코드
	 						 	INNER JOIN F_ORG_TopDown_현시점(@점포코드) C ON B.팀 = C.점포코드
						WHERE A.계약일자 BETWEEN  @DATE_S AND @DATE_E
						GROUP BY C.점포명_단축 
						
						UNION ALL
						SELECT	'<![CDATA['+C.점포명_단축+']]>' AS 본부명, COUNT(*) AS 계약건수
						FROM	계약_일반계약업로드					A WITH(NOLOCK)
								INNER JOIN 사원마스터v				B ON A.모집인사원코드 = B.사원코드 
								INNER JOIN F_ORG_TopDown_현시점(@점포코드) C ON B.팀 = C.점포코드
						WHERE	A.영수일자 BETWEEN  @DATE_S AND @DATE_E
						--AND		B.본부 <> '0000000010'
						GROUP BY C.점포명_단축

						UNION ALL
						SELECT	'<![CDATA['+C.점포명_단축+']]>' AS 본부명, COUNT(*) AS 계약건수
						FROM	계약_자동차신계약업로드		A WITH(NOLOCK)
								INNER JOIN 사원마스터v				B ON A.모집사원코드 = B.사원코드
	 							INNER JOIN F_ORG_TopDown_현시점(@점포코드) C ON B.팀 = C.점포코드
						WHERE	A.영수일자 BETWEEN  @DATE_S AND @DATE_E
						--AND		B.본부 <> '0000000010'
						GROUP BY C.점포명_단축
				
				)DD

				GROUP BY 본부명 
			END 

		ELSE  
			BEGIN

				SELECT 본부명, SUM(계약건수) AS 계약건수

				FROM (	SELECT	'<![CDATA['+C.점포명_단축+']]>' AS 본부명, COUNT(*) AS 계약건수
						FROM	계약_장기신계약업로드	a WITH(NOLOCK)
							 	INNER JOIN 사원마스터v	b ON A.모집인사원코드 = B.사원코드
	 						 	INNER JOIN F_ORG_TopDown_현시점(@점포코드) C ON B.점포코드 = C.점포코드
						WHERE A.계약일자 BETWEEN  @DATE_S AND @DATE_E
						GROUP BY C.점포명_단축 
						
						UNION ALL
						SELECT	'<![CDATA['+C.점포명_단축+']]>' AS 본부명, COUNT(*) AS 계약건수
						FROM	계약_일반계약업로드			A WITH(NOLOCK)
								INNER JOIN 사원마스터v				B ON A.모집인사원코드 = B.사원코드 
								INNER JOIN F_ORG_TopDown_현시점(@점포코드) C ON B.점포코드 = C.점포코드
						WHERE	A.영수일자 BETWEEN  @DATE_S AND @DATE_E
						--AND		B.본부 <> '0000000010'
						GROUP BY C.점포명_단축

						UNION ALL
						SELECT	'<![CDATA['+C.점포명_단축+']]>' AS 본부명, COUNT(*) AS 계약건수
						FROM	계약_자동차신계약업로드		A WITH(NOLOCK)
								INNER JOIN 사원마스터v				B ON A.모집사원코드 = B.사원코드
	 							INNER JOIN F_ORG_TopDown_현시점(@점포코드) C ON B.점포코드 = C.점포코드
						WHERE	A.영수일자 BETWEEN  @DATE_S AND @DATE_E
						--AND		B.본부 <> '0000000010'
						GROUP BY C.점포명_단축
				
				)DD

				GROUP BY 본부명 
			END 
 
	-- 02.신계약 건수, 금액 =============================================================================================================================================================

		-- 생보,손보 건수, 금액

		IF @조직권한 = '00'
		BEGIN
			-- 신계약 실적 집계
			INSERT INTO #TAMP_신계약실적
			SELECT  ISNULL(COUNT(DISTINCT(CASE WHEN LEFT(A.보험사코드,4) = 'ISR1' THEN A.증권번호 ELSE NULL END)), 0) AS 생보건수  
			,		SUM(CASE WHEN LEFT(A.보험사코드,4) = 'ISR1' and 납입방법 ='월납' THEN ISNULL(A.원보험료,0) ELSE 0 END) AS 생보_금액
			,		ISNULL(COUNT(DISTINCT(CASE WHEN LEFT(A.보험사코드,4) = 'ISR2' THEN A.증권번호 ELSE NULL END)), 0) AS 손보건수
	 		,		SUM(CASE WHEN LEFT(A.보험사코드,4) = 'ISR2' THEN ISNULL(A.원보험료,0) ELSE 0 END) AS 손보_금액

			,		0	AS 일반화재_건수
			,		0	AS 일반화재_금액

			,		0	AS 자동차_건수
			,		0	AS 자동차_금액

			,		'A' AS 매칭

			FROM	계약_장기신계약업로드 a WITH(NOLOCK)
					INNER JOIN 사원마스터v b ON A.모집인사원코드 = B.사원코드
			WHERE	A.계약일자 BETWEEN  @DATE_S AND @DATE_E
			--AND		B.본부 <> '0000000010'

			-- 일반화재 건수, 금액
			INSERT INTO #TAMP_일반화재
			SELECT	ISNULL(COUNT(*),0)				AS 일반화재_건수  
			,		SUM(ISNULL(A.원보험료,0))	    AS 일반화재_금액
			,		'A' AS 매칭
			FROM	계약_일반계약업로드 a WITH(NOLOCK)
					INNER JOIN 사원마스터v b ON A.모집인사원코드 = B.사원코드
			WHERE A.영수일자 BETWEEN  @DATE_S AND @DATE_E
			--AND		B.본부 <> '0000000010'
			 

			-- 자동차 건수, 금액
			INSERT INTO #TAMP_자동차
			SELECT	COUNT(*)		AS 자동차_건수
			,		SUM(A.보험료)	AS 자동차_금액
			,		'A'				AS 매칭
			FROM	계약_자동차신계약업로드		A WITH(NOLOCK)
					INNER JOIN 사원마스터v				B ON A.모집사원코드 = B.사원코드
	 		 
			WHERE A.영수일자 BETWEEN  @DATE_S AND @DATE_E
			--AND		B.본부 <> '0000000010'
		END

		ELSE 
			BEGIN
				
				-- 신계약 실적 집계
				INSERT INTO #TAMP_신계약실적
				SELECT  ISNULL(COUNT(DISTINCT(CASE WHEN LEFT(A.보험사코드,4) = 'ISR1' THEN A.증권번호 ELSE NULL END)), 0) AS 생보건수  
				,		SUM(CASE WHEN LEFT(A.보험사코드,4) = 'ISR1' THEN ISNULL(A.원보험료,0) ELSE 0 END) AS 생보_금액
				,		ISNULL(COUNT(DISTINCT(CASE WHEN LEFT(A.보험사코드,4) = 'ISR2' THEN A.증권번호 ELSE NULL END)), 0) AS 손보건수
	 			,		SUM(CASE WHEN LEFT(A.보험사코드,4) = 'ISR2' THEN ISNULL(A.원보험료,0) ELSE 0 END) AS 손보_금액

				,		0	AS 일반화재_건수
				,		0	AS 일반화재_금액

				,		0	AS 자동차_건수
				,		0	AS 자동차_금액

				,		'A' AS 매칭

				FROM 계약_장기신계약업로드 a WITH(NOLOCK)
				INNER JOIN 사원마스터v b ON A.모집인사원코드 = B.사원코드
	 			INNER JOIN F_ORG_TopDown_현시점(@점포코드) C ON B.점포코드 = C.점포코드

				WHERE A.계약일자 BETWEEN  @DATE_S AND @DATE_E

				-- 일반화재 건수, 금액
				INSERT INTO #TAMP_일반화재
				SELECT	ISNULL(COUNT(*),0)				AS 일반화재_건수  
				,		SUM(ISNULL(A.원보험료,0))	    AS 일반화재_금액

				,		'A' AS 매칭

				FROM	계약_일반계약업로드 a WITH(NOLOCK)
						INNER JOIN 사원마스터v b ON A.모집인사원코드 = B.사원코드
						INNER JOIN F_ORG_TopDown_현시점(@점포코드) C ON B.점포코드 = C.점포코드
				WHERE	A.영수일자 BETWEEN  @DATE_S AND @DATE_E
				--AND		B.본부 <> '0000000010'


				-- 자동차 건수, 금액
				INSERT INTO #TAMP_자동차
				SELECT COUNT(*) AS 자동차_건수, SUM(A.보험료) AS 자동차_금액 , 'A' AS 매칭
				FROM 계약_자동차신계약업로드		A WITH(NOLOCK)
				INNER JOIN 사원마스터v				B ON A.모집사원코드 = B.사원코드
	 			INNER JOIN F_ORG_TopDown_현시점(@점포코드) C ON B.점포코드 = C.점포코드
				WHERE A.영수일자 BETWEEN  @DATE_S AND @DATE_E
			END


		-- 자동차 건수 셋팅
		UPDATE	A
		SET		A.일반화재_건수 = C.일반화재_건수
		,		A.일반화재_금액 = C.일반화재_금액
		,		A.자동차_건수	= B.자동차_건수
		,		A.자동차_금액	= B.자동차_금액 

		FROM	#TAMP_신계약실적	A
		INNER JOIN #TAMP_자동차		B ON A.매칭 = B.매칭
		INNER JOIN #TAMP_일반화재	C ON A.매칭 = B.매칭
 

	-- 02.최종 쿼리 =====================================================================================================================================================================

		SELECT	ISNULL(생보_건수,0)			AS 생보_건수
				, ISNULL(생보_금액,0)		AS 생보_금액
				, ISNULL(손보_건수,0)		AS 손보_건수
				, ISNULL(손보_금액,0)		AS 손보_금액
				, ISNULL(일반화재_건수,0)	AS 일반화재_건수
				, ISNULL(일반화재_금액,0)	AS 일반화재_금액
				, ISNULL(자동차_건수,0)		AS 자동차_건수
				, ISNULL(자동차_금액,0)		AS 자동차_금액
 

		FROM	#TAMP_신계약실적


	/************************************************************************************************************************************************************************************
	  2. 신규 리쿠르팅 조회 : 회사전체, 협회등록일 기준, 재적자 조회...,단순 신규등록만...(말소자 제외처리 안함) 전년~올해(당월)
	*************************************************************************************************************************************************************************************/

		SET	@DATE_S = CONVERT(VARCHAR(4), DATEADD(YYYY,-1,GETDATE()), 112)	-- 전년
		SET	@DATE_E = CONVERT(VARCHAR(4), GETDATE(), 112)					-- 올해

		INSERT INTO #TAMP_월 --DROP TABLE #TAMP_월 DROP TABLE #TAMP_리쿠르팅
		VALUES		(@DATE_S,'01'),(@DATE_S,'02'),(@DATE_S,'03'),(@DATE_S,'04'),(@DATE_S,'05'),(@DATE_S,'06'),(@DATE_S,'07'),(@DATE_S,'08'),(@DATE_S,'09'),(@DATE_S,'10'),(@DATE_S,'11'),(@DATE_S,'12')
					,(@DATE_E,'01'),(@DATE_E,'02'),(@DATE_E,'03'),(@DATE_E,'04'),(@DATE_E,'05'),(@DATE_E,'06'),(@DATE_E,'07'),(@DATE_E,'08'),(@DATE_E,'09'),(@DATE_E,'10'),(@DATE_E,'11'),(@DATE_E,'12')


		IF @조직권한 = '00'
		BEGIN
			-- 01.리쿠르팅 차트 =================================================================================================================================================================

			-- 리쿠르팅 자료집계
			INSERT INTO #TAMP_리쿠르팅
			SELECT A.사원코드, MIN(A.협회등록일자) 협회등록일자
			FROM 사원_생손보협회등록말소이력 a
			LEFT OUTER JOIN 사원마스터 b ON A.사원코드 = B.사원코드
			GROUP BY A.사원코드   
			

			-- 차트 최종 결과
			SELECT	(CASE WHEN a.년도 = @DATE_S THEN '전년' ELSE '당해' END ) AS 구분
					, a.월
					, ISNULL(COUNT(b.사원코드),0) 인원  
			FROM	#TAMP_월 A
					LEFT OUTER JOIN #TAMP_리쿠르팅 B ON A.년도 = LEFT(B.협회등록일자,4) and A.월 = SUBSTRING(B.협회등록일자,5,2)
			GROUP BY A.년도, A.월		 
			ORDER BY A.년도, A.월
			  
			 -- 02.리쿠르팅 총인원, 당월신규 =====================================================================================================================================================
		
			SET	@DATE_S = CONVERT(VARCHAR(6), GETDATE(), 112)

			SELECT  COUNT(DISTINCT A.사원코드) AS 총인원, COUNT(DISTINCT C.사원코드) AS 당월신규
			FROM	사원마스터 A
			LEFT OUTER JOIN #TAMP_리쿠르팅 C ON A.사원코드 = C.사원코드 AND LEFT(C.협회등록일자,6)= @DATE_S
			WHERE  ISNULL(A.퇴직여부,'F') = 'F'

		END

		ELSE 
			BEGIN
				/****************************************************************************************************************************************************************************
				 2.지사 접수 업적추이
				****************************************************************************************************************************************************************************/
  
				INSERT INTO #TAMP_월2 --DROP TABLE #TAMP_월 
				VALUES		('업적',CONVERT(NVARCHAR(6), GETDATE(), 112))
							,('업적',CONVERT(NVARCHAR(6), DATEADD(MM, -1, GETDATE()), 112))
							,('업적',CONVERT(NVARCHAR(6), DATEADD(MM, -2, GETDATE()), 112))
							,('업적',CONVERT(NVARCHAR(6), DATEADD(MM, -3, GETDATE()), 112))
							,('업적',CONVERT(NVARCHAR(6), DATEADD(MM, -4, GETDATE()), 112))
							,('업적',CONVERT(NVARCHAR(6), DATEADD(MM, -5, GETDATE()), 112))
							,('유실적',CONVERT(NVARCHAR(6), GETDATE(), 112))
							,('유실적',CONVERT(NVARCHAR(6), DATEADD(MM, -1, GETDATE()), 112))
							,('유실적',CONVERT(NVARCHAR(6), DATEADD(MM, -2, GETDATE()), 112))
							,('유실적',CONVERT(NVARCHAR(6), DATEADD(MM, -3, GETDATE()), 112))
							,('유실적',CONVERT(NVARCHAR(6), DATEADD(MM, -4, GETDATE()), 112))
							,('유실적',CONVERT(NVARCHAR(6), DATEADD(MM, -5, GETDATE()), 112))
							,('재적',CONVERT(NVARCHAR(6), GETDATE(), 112))
							,('재적',CONVERT(NVARCHAR(6), DATEADD(MM, -1, GETDATE()), 112))
							,('재적',CONVERT(NVARCHAR(6), DATEADD(MM, -2, GETDATE()), 112))
							,('재적',CONVERT(NVARCHAR(6), DATEADD(MM, -3, GETDATE()), 112))
							,('재적',CONVERT(NVARCHAR(6), DATEADD(MM, -4, GETDATE()), 112))
							,('재적',CONVERT(NVARCHAR(6), DATEADD(MM, -5, GETDATE()), 112))
				
				-- SELECT * FROM #TAMP_월

				SELECT  A.항목, A.년월, ISNULL(SUM(A.값),0) AS 값
				INTO	#TEMP_최종결과
				FROM	리포트_점포추이6개월데이터 A  
						INNER JOIN F_ORG_TopDown_현시점(@점포코드) B ON A.점포코드 = B.점포코드
				GROUP BY A.항목, A.년월

				-- 최종쿼리
				SELECT  A.항목, A.년월, ISNULL(B.값,0) AS 값
				FROM	#TAMP_월2						A
						LEFT OUTER JOIN #TEMP_최종결과	B ON A.항목 = B.항목 AND A.년월 = B.년월
				ORDER BY 년월, 항목
			END
	
	/************************************************************************************************************************************************************************************
	  3. 수금 연체건 조회 (최근 2개월치이상 넘어갈 경우) -- 2개월: 연체, 3개월: 실효
	*************************************************************************************************************************************************************************************/

	IF @조직권한 = '00'
	BEGIN
		-- 생보 연체 건수 집계
		INSERT INTO #TAMP_수금연체
		SELECT	COUNT(*)			AS 생보_건수
		,		0					AS 손보_건수
		,		'A'					AS 매칭

		FROM	계약마스터_미유지V  WITH(NOLOCK)
		WHERE	LEFT(보험사코드,4) = 'ISR1' 
		  and 수납상태 ='연체'
	 

		-- 손보 연체 건수 집계
		INSERT INTO #TAMP_손보연체
		SELECT	COUNT(*)			AS 손보_건수
		,		'A'					AS 매칭

		FROM	계약마스터_미유지V WITH(NOLOCK)
		WHERE	LEFT(보험사코드,4) = 'ISR2' 
		  and 수납상태 ='연체'
		 
	END

	ELSE 
		BEGIN
			-- 생보 연체 건수 집계
			INSERT INTO #TAMP_수금연체
			SELECT	COUNT(*)			AS 생보_건수
			,		0					AS 손보_건수
			,		'A'					AS 매칭

			FROM	계약마스터_미유지V A WITH(NOLOCK)

			INNER JOIN F_ORG_TopDown_현시점(@점포코드) C ON A.수금_직상점포 = C.점포코드
			
			WHERE	LEFT(A.보험사코드,4) = 'ISR1' 
			 and 수납상태 ='연체'
		 

			-- 손보 연체 건수 집계
			INSERT INTO #TAMP_손보연체
			SELECT	COUNT(*)			AS 손보_건수
			,		'A'					AS 매칭

			FROM	계약마스터_미유지V A WITH(NOLOCK)
			INNER JOIN F_ORG_TopDown_현시점(@점포코드) c ON A.수금_직상점포 = C.점포코드
			WHERE	LEFT(A.보험사코드,4) = 'ISR2' 
			and 수납상태 ='연체'
			 
		END
  
	UPDATE  A
	SET		A.손보_건수	= B.손보_건수
	FROM	#TAMP_수금연체 A
			INNER JOIN #TAMP_손보연체 B ON A.매칭 = B.매칭


	SELECT 생보_건수, 손보_건수 FROM #TAMP_수금연체

	/************************************************************************************************************************************************************************************
	  4. 자동차 만기리스트 (향후 3개월이내)
	*************************************************************************************************************************************************************************************/
	IF @조직권한 = '00'
	BEGIN
		SELECT	COUNT(*) AS 자동차_건수
		FROM	계약마스터_자동차2V  A WITH(NOLOCK)
		WHERE	 보험종기일자 BETWEEN convert(varchar(8),getdate(),112) AND convert(varchar(8),dateadd(m,+3,getdate()),112)  -- 향후3개월 
	END
	 

	ELSE 
	BEGIN

		SELECT	COUNT(*) AS 자동차_건수
		
		FROM	계약마스터_자동차2V  A WITH(NOLOCK)
				INNER JOIN F_ORG_TopDown_현시점(@점포코드)	C ON A.모집_점포코드 = C.점포코드

		WHERE	 보험종기일자 BETWEEN convert(varchar(8),getdate(),112) AND convert(varchar(8),dateadd(m,+3,getdate()),112)  -- 향후3개월 
	END
 
END

