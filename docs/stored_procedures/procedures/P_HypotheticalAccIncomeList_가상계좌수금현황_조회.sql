-- =============================================
-- Author:		S.H.J
-- Create date: 2016.09.30
-- Description:	가상계좌수금현황 조회

-- EXEC P_HypotheticalAccIncomeList_가상계좌수금현황_조회 '1','0000000001','201601','201606','','ISR202'
-- =============================================
CREATE PROCEDURE [dbo].[P_HypotheticalAccIncomeList_가상계좌수금현황_조회]
@TABINDEX			AS NVARCHAR(1)
, @점포코드			AS NVARCHAR(10)
, @시작년월			AS NVARCHAR(6)
, @종료년월			AS NVARCHAR(6)
, @사원코드			AS NVARCHAR(10)
, @보험사코드		AS NVARCHAR(10)


AS
DECLARE	
 @batch_보험사코드  VARCHAR(10) = '',
 @보험사명    VARCHAR(100) = '',
 @항목01      VARCHAR(100) = '',
 @항목02      VARCHAR(100) = '',

 @항목합01      VARCHAR(MAX) = '',
 @항목합02      VARCHAR(MAX) = '',
 @SQL01       VARCHAR(100) = '',
 @SQL02       VARCHAR(100) = '',
 @SQL08       VARCHAR(MAX) = ''
BEGIN
	
	SET NOCOUNT ON;
	
	
	IF @TABINDEX = 1
	BEGIN
		SELECT	  RA.업적년월
				, RA.보험사지점명
				, RA.보험사수금설계사명
				, RA.수금설계사코드
				, RA.증권번호
				, RA.계약자명
				, RA.계약일
				, RA.월납보험료
				, RA.최종납입월도
				, RA.전산등록납입방법
				, RA.실제납입방법
				, RA.입금자명
				, RA.입금일

				, RA.보험사코드
				
				
				, RA.수금사원코드
				, HM.사원명
				, CD.점포명
				
				
				
				


		FROM	리스크_가상계좌수금현황				RA	(NOLOCK)
				LEFT OUTER JOIN 사원마스터			HM	(NOLOCK) ON RA.수금사원코드 = HM.사원코드 
				INNER JOIN F_ORG_TopDown_현시점(@점포코드) CD ON HM.점포코드 = CD.점포코드

		WHERE	RA.업적년월		BETWEEN @시작년월 AND @종료년월
		AND		RA.보험사코드	like @보험사코드 + '%'
 		AND		RA.수금사원코드 LIKE @사원코드 +'%'

		order by RA.보험사코드
	END

	IF @TABINDEX = 0
	BEGIN
		
		CREATE TABLE #tmp_임시집계( 
		수금사원코드	VARCHAR(10) DEFAULT '',
		수금사원명		VARCHAR(30) DEFAULT '',
		보험사코드		VARCHAR(10) DEFAULT '',
		건수			INT			DEFAULT 0,   
		총보험료		NUMERIC(18,0) DEFAULT 0,
		)

		CREATE TABLE #tmp_결과(
		수금사원코드	VARCHAR(10) DEFAULT '',
		수금사원명		VARCHAR(30) DEFAULT '',
 
		)

		INSERT INTO #tmp_임시집계
		SELECT  RA.수금사원코드, HM.사원명, RA.보험사코드 ,COUNT(*) AS 건수,SUM(RA.월납보험료) AS 총보험료

		FROM	리스크_가상계좌수금현황				RA	(NOLOCK)
				LEFT OUTER JOIN 사원마스터			HM	(NOLOCK) ON RA.수금사원코드 = HM.사원코드 
				INNER JOIN F_ORG_TopDown_현시점(@점포코드) CD ON HM.점포코드 = CD.점포코드
		WHERE	RA.업적년월		BETWEEN @시작년월 AND @종료년월
 		AND		RA.수금사원코드 LIKE @사원코드 +'%'

		GROUP BY   RA.수금사원코드, HM.사원명, RA.보험사코드

		/******************************************************************************************************
                                      9. 보험사별 동적으로 칼럼 생성 작업 (시작)
	    ******************************************************************************************************/	
		DECLARE BB CURSOR FOR
	
		 --보험사코드, 보험사명 조회
	     SELECT CD_CODE, NM_CODE
		   FROM (
	             SELECT CD_CODE, LTRIM(RTRIM(NM_CODE)) AS NM_CODE, NO_SORT 
		           FROM SY_HRCODE (NOLOCK)
		          WHERE CL_CODE = 'IS01' 
		            AND CD_CODE NOT IN ('*','ISR000','ISR100','ISR200') 
		            AND YN_USE = 'T'
					AND STR_RELATION3 <> ''
					
	           --  UNION ALL
	           --  SELECT 'CAR' CD_CODE, '자동차' AS NM_CODE, 3 AS NO_SORT   --자동차 표시하기 위함.
		  	   ) A
		   ORDER BY NO_SORT, CD_CODE
	
	     OPEN BB;
		   
		 FETCH BB INTO  @batch_보험사코드, @보험사명
	
	     WHILE @@FETCH_STATUS <> -1
	     BEGIN  
		      SELECT @항목01 = '', @항목02 = '' 
			  SELECT @SQL01  = '', @SQL02  = '' 
	
		      SELECT @항목01  = @보험사명 + '_건수';
		      SELECT @항목02  = @보험사명 + '_총보험료';

			  SELECT @항목합01  =  @항목합01 + ' MAX(ISNULL('+@항목01+',0)) AS '+@항목01+','+' MAX(ISNULL('+@항목02+',0)) AS '+@항목02+',';
			  SELECT @항목합02  =  @항목합02 + ' ISNULL('+@항목01+',0),  ISNULL('+ @항목02 +',0) ';
		 
			  --컬럼 추가 (시작) ------------------------------------------------------------------------
			  SET @SQL01 = 'ALTER TABLE #tmp_결과 ADD '+ @항목01 +' INT DEFAULT 0'  --건수
			  SET @SQL02 = 'ALTER TABLE #tmp_결과 ADD '+ @항목02 +' NUMERIC(18,0) DEFAULT 0'  --총보험료
			
			  EXEC(@SQL01);
			  EXEC(@SQL02);
			  --컬럼 추가 (끝) ------------------------------------------------------------------------
			
			  --보험사별 자료 저장
			  SET @SQL08 =          ' INSERT #tmp_결과(수금사원코드,수금사원명, ' +  @항목01+ ','+ @항목02+ ') '	
			  
			  IF EXISTS (SELECT 'X' FROM #tmp_임시집계 WHERE 보험사코드 = @batch_보험사코드)
				BEGIN
				SET @SQL08 = @SQL08 + ' SELECT 수금사원코드, 수금사원명, MAX(ISNULL(건수,0)), MAX(ISNULL(총보험료,0)) '
				SET @SQL08 = @SQL08 + ' FROM #tmp_임시집계' 
				SET @SQL08 = @SQL08 + ' WHERE 보험사코드 = '''+ @batch_보험사코드 +'''  '
      			SET @SQL08 = @SQL08 + ' GROUP BY 수금사원코드,수금사원명'
				END
			  ELSE 
				BEGIN
				SET @SQL08 = @SQL08 + ' SELECT 수금사원코드, 수금사원명, 0, 0 '
				SET @SQL08 = @SQL08 + ' FROM #tmp_임시집계'
				END
				
	          EXEC(@SQL08);

	          FETCH BB INTO @batch_보험사코드, @보험사명
			  
	     END
	          
	     CLOSE BB;
	     DEALLOCATE BB;  

	   /******************************************************************************************************
	                                      9. 보험사별 동적으로 칼럼 생성 작업 (끝)
	    ******************************************************************************************************/	
	
	
	   /******************************************************************************************************
	                                      10. 결과 조회 (시작)
	    ******************************************************************************************************/
	   SET @SQL08 =         ' SELECT  B.단축본부명, B.지사명, B.지점명, A.수금사원코드,A.수금사원명,  '
	   SET @SQL08 = @SQL08 + LEFT(@항목합01, LEN(@항목합01)-1)  --보험사별 합계
	   SET @SQL08 = @SQL08 + '   FROM #tmp_결과  A'
	   SET @SQL08 = @SQL08 + '   INNER JOIN 사원마스터V   B  (NOLOCK) ON A.수금사원코드 = B.사원코드'    
	   SET @SQL08 = @SQL08 + ' GROUP BY B.단축본부명, B.지사명, B.지점명, A.수금사원코드,A.수금사원명'
	  
	   EXEC(@SQL08);
	   /******************************************************************************************************
	                                      10. 결과 조회 (끝)
	    ******************************************************************************************************/
 

	
		END

END

