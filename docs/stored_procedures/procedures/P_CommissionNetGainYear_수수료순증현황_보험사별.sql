-- =============================================
-- Author:		S.H.J
-- Create date: 2016.07.01
-- Description:	수수료 순증현황(보험사별)

-- exec P_CommissionNetGainYear_수수료순증현황_보험사별 '0000000001','201510',''
-- =============================================
CREATE PROCEDURE [dbo].[P_CommissionNetGainYear_수수료순증현황_보험사별]
  @점포코드		AS VARCHAR(10)
, @업적년월		AS VARCHAR(6)
, @NO_REGIST	AS VARCHAR(10)	--로그인 사용자

AS
DECLARE	
 @P01_MON	  VARCHAR(6), -- 전월
 @P02_MON	  VARCHAR(6), -- 전전월
 @P12_MON	  VARCHAR(6), -- 전년동월
 @보험사코드  VARCHAR(10) = '',
 @보험사명    VARCHAR(100) = '',
 @항목01      VARCHAR(100) = '',
 @항목02      VARCHAR(100) = '',
 @항목03      VARCHAR(100) = '',
 @항목04      VARCHAR(100) = '',
 @항목05      VARCHAR(100) = '',
 @항목06      VARCHAR(100) = '',
 @항목07      VARCHAR(100) = '',  
 @항목합      VARCHAR(MAX) = '',
 @SQL01       VARCHAR(100) = '',
 @SQL02       VARCHAR(100) = '',
 @SQL03       VARCHAR(100) = '',
 @SQL04       VARCHAR(100) = '',
 @SQL05       VARCHAR(100) = '',
 @SQL06       VARCHAR(100) = '',
 @SQL07       VARCHAR(100) = '',
 @SQL08       VARCHAR(MAX) = ''

BEGIN
	
	SET NOCOUNT ON;

	-- 0. 전월, 전전월, 전년 날짜 셋팅 ===============================================================================================================
	SET @P01_MON = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM,   -1, CONVERT(DATETIME, @업적년월 + '01')), 112), 1, 6);
	SET @P02_MON = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM,   -2, CONVERT(DATETIME, @업적년월 + '01')), 112), 1, 6);
	SET @P12_MON = SUBSTRING(CONVERT(NVARCHAR, DATEADD(YEAR, -1, CONVERT(DATETIME, @업적년월 + '01')), 112), 1, 6);
	-- 0. 끝 ==========================================================================================================================================

	-- 1. 임시 테이블 생성 ============================================================================================================================
	CREATE TABLE #tmp_임시집계(
	업적년월		VARCHAR(8) DEFAULT '',
	점포코드		VARCHAR(10) DEFAULT '',
	본부			VARCHAR(10) DEFAULT '',
	본부명			VARCHAR(50) DEFAULT '',
	지사			VARCHAR(10) DEFAULT '',
	지사명			VARCHAR(50) DEFAULT '',
	지점			VARCHAR(10) DEFAULT '',
	지점명			VARCHAR(50) DEFAULT '',
	보험사코드		VARCHAR(10) DEFAULT '',
	PAYTOTAL		NUMERIC(18,0) DEFAULT 0,
	순서			BIGINT		DEFAULT 0,
	레벨			INT			DEFAULT 0,   
	)

	CREATE TABLE #tmp_집계(
	업적년월		VARCHAR(8) DEFAULT '',
	점포코드		VARCHAR(10) DEFAULT '',
	본부			VARCHAR(10) DEFAULT '',
	본부명			VARCHAR(50) DEFAULT '',
	지사			VARCHAR(10) DEFAULT '',
	지사명			VARCHAR(50) DEFAULT '',
	지점			VARCHAR(10) DEFAULT '',
	지점명			VARCHAR(50) DEFAULT '',
	보험사코드		VARCHAR(10) DEFAULT '',
	PAYTOTAL		NUMERIC(18,0) DEFAULT 0,
	순서			BIGINT		DEFAULT 0,
	레벨			INT			DEFAULT 0,   
	)	

    CREATE TABLE #TEMP_RST(
	 점포코드      VARCHAR(10) DEFAULT '',
     본부          VARCHAR(10) DEFAULT '',  --1.본부계/지사계/지역본부계
     본부명        VARCHAR(50) DEFAULT '',
     지사          VARCHAR(10) DEFAULT '',  --2.지사계 
     지사명        VARCHAR(50) DEFAULT '',
     지점          VARCHAR(10) DEFAULT '',  --3.점포계 
     지점명        VARCHAR(50) DEFAULT '',
     보험사코드    VARCHAR(10), 
     당월          NUMERIC(18,0) DEFAULT 0,
     전월          NUMERIC(18,0) DEFAULT 0,
     전월순증      NUMERIC(18,4) DEFAULT 0,
     전전월        NUMERIC(18,0) DEFAULT 0,
     전전월순증    NUMERIC(18,4) DEFAULT 0,
     전년동월      NUMERIC(18,0) DEFAULT 0,
     전년동월순증  NUMERIC(18,4) DEFAULT 0,
    
     순서          BIGINT DEFAULT 0,    --SORT1
     레벨          INT    DEFAULT 0,    --SORT2
     순서3         NUMERIC(18,0) DEFAULT 0
    )
    
    CREATE TABLE #RST(
	 점포코드      VARCHAR(10) DEFAULT '',
     본부          VARCHAR(10) DEFAULT '',  --1.본부계/지사계/지역본부계
     본부명        VARCHAR(50) DEFAULT '',
     지사          VARCHAR(10) DEFAULT '',  --2.지사계 
     지사명        VARCHAR(50) DEFAULT '',
     지점          VARCHAR(10) DEFAULT '',  --3.점포계 
     지점명        VARCHAR(50) DEFAULT '', 
     당월          NUMERIC(18,0) DEFAULT 0,
     전월          NUMERIC(18,0) DEFAULT 0,
     전월순증      NUMERIC(18,4) DEFAULT 0,
     전전월        NUMERIC(18,0) DEFAULT 0,
     전전월순증    NUMERIC(18,4) DEFAULT 0,
     전년동월      NUMERIC(18,0) DEFAULT 0,
     전년동월순증  NUMERIC(18,4) DEFAULT 0,
    
     순서          BIGINT DEFAULT 0,    --SORT1
     레벨          INT    DEFAULT 0,    --SORT2
     순서3         NUMERIC(18,0) DEFAULT 0
    )
	-- 1. 끝 ==========================================================================================================================================
	
	-- 2. 기본자료 ====================================================================================================================================
	SELECT	  A.ACCYYMM
			, A.CD_COMPANY
			, B.본부
			, B.본부명
			, B.지사
			, B.지사명
			, B.지점
			, B.지점명
			, A.ISRCORPCD
			, ISNULL(SUM(A.PAYTOTAL),0) AS PAYTOTAL
	INTO	#tmp_기본자료
	FROM	IS_INCOMETOTAL					A (NOLOCK)
			--LEFT OUTER JOIN	점포마스터V		B (NOLOCK) ON A.CD_COMPANY = B.점포코드
			INNER JOIN	F_ORG_TopDown_과거시점조직연동(@점포코드, @업적년월) B ON A.CD_COMPANY = B.점포코드
	WHERE	A.ACCYYMM IN (@업적년월, @P01_MON, @P02_MON, @P12_MON)
	AND		B.본부 <> '0000000010'
    AND		B.점포코드 NOT IN ('0000000023','0000000916','0000000917','0000000033','0000000896','0000000897') -- '0000000001' 포함중 
	--AND		B.지역코드 <> 'AA'	
	--AND		B.사용여부 ='T'
	--AND		B.수수료대상유무 = 'T'
	--AND		B.소득정산대상유무 = 'T'

	GROUP BY A.ACCYYMM, A.CD_COMPANY, B.본부, B.본부명, B.지사, B.지사명, B.지점, B.지점명, A.ISRCORPCD
	-- 2. 끝 ==========================================================================================================================================


	-- 3. 회사계 =======================================================================================================================================
	-- 순서 = 1 레벨 = 1
	INSERT INTO #tmp_임시집계(업적년월, 점포코드, 본부, 본부명, 지사, 지사명, 지점, 지점명, 보험사코드, PAYTOTAL, 순서, 레벨)
	SELECT	ACCYYMM, '', '', '회사계', '', '', '', '', ISRCORPCD,
			ISNULL(SUM(PAYTOTAL),0) AS PAYTOTAL,
			1 AS 순서,
			1 AS 레벨
	FROM #tmp_기본자료
	WHERE CD_COMPANY = '0000000001'
	GROUP BY ACCYYMM, ISRCORPCD
	-- 3. 끝 ==========================================================================================================================================


	-- 4. 지사계 ======================================================================================================================================
	-- 순서 = 2 레벨 = 2
	INSERT INTO #tmp_임시집계(업적년월, 점포코드, 본부, 본부명, 지사, 지사명, 지점, 지점명, 보험사코드, PAYTOTAL, 순서, 레벨)
	SELECT	ACCYYMM, '', '', '지사계', '', '', '', '', ISRCORPCD,
			ISNULL(SUM(PAYTOTAL),0) AS PAYTOTAL,
			2 AS 순서,
			2 AS 레벨
	FROM #tmp_기본자료
	WHERE CD_COMPANY <> '0000000001'
	GROUP BY ACCYYMM, ISRCORPCD
	-- 4. 끝 ==========================================================================================================================================


	-- 5. 본부 집계 ===================================================================================================================================
	-- 순서 = 3 레벨 = 3
	INSERT INTO #tmp_임시집계(업적년월, 점포코드, 본부, 본부명, 지사, 지사명, 지점, 지점명, 보험사코드, PAYTOTAL, 순서, 레벨)
	SELECT	A.ACCYYMM, A.본부 AS 점포코드, A.본부, A.본부명, '', '', '', '', A.ISRCORPCD,
			ISNULL(SUM(PAYTOTAL),0) AS PAYTOTAL,
			3 AS 순서,
			3 AS 레벨
	FROM	#tmp_기본자료	A
			INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드, @업적년월) B	ON A.CD_COMPANY = B.점포코드
	WHERE	A.CD_COMPANY <> '0000000001'
	GROUP BY A.ACCYYMM, A.본부, A.본부명, A.ISRCORPCD
	-- 5. 끝 ==========================================================================================================================================


	-- 6. 지사 집계 ===================================================================================================================================
	-- 순서 = 3 레벨 = 4
	INSERT INTO #tmp_임시집계(업적년월, 점포코드, 본부, 본부명, 지사, 지사명, 지점, 지점명, 보험사코드, PAYTOTAL, 순서, 레벨)
	SELECT	A.ACCYYMM, A.지사 AS 점포코드, A.본부, A.본부명, A.지사, A.지사명, '', '', A.ISRCORPCD,
			ISNULL(SUM(PAYTOTAL),0) AS PAYTOTAL,
			3 AS 순서,
			4 AS 레벨
	FROM	#tmp_기본자료	A
			INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드, @업적년월) B	ON A.CD_COMPANY = B.점포코드
	WHERE	A.CD_COMPANY <> '0000000001'
	GROUP BY A.ACCYYMM, A.본부, A.본부명, A.지사, A.지사명, A.ISRCORPCD
	-- 6. 끝 ==========================================================================================================================================
	

	-- 7. 지점(점포) 집계 =============================================================================================================================
	-- 순서 = 3 레벨 = 9
	INSERT INTO #tmp_임시집계(업적년월, 점포코드, 본부, 본부명, 지사, 지사명, 지점, 지점명, 보험사코드, PAYTOTAL, 순서, 레벨)
	SELECT ACCYYMM, CD_COMPANY, 본부, 본부명, 지사, 지사명, 지점, 지점명, ISRCORPCD,
		   ISNULL(PAYTOTAL,0) AS PAYTOTAL,
		   3 AS 순서,
		   9 AS 레벨
	  FROM #tmp_기본자료 
	 WHERE CD_COMPANY <> '0000000001'
	-- 7. 끝 ==========================================================================================================================================
	

   /******************************************************************************************************
                              8. 당월/전월/전전월/전년동월 자료 생성 작업 (시작)
    ******************************************************************************************************/	    
    --8-1.당월/전월/전전월/전년동월 자료 생성
	INSERT #TEMP_RST(점포코드, 본부, 본부명, 지사, 지사명, 지점, 지점명, 보험사코드,
                     당월, 전월, 전전월, 전년동월, 
                     순서, 레벨)
    SELECT 점포코드, 본부, 본부명, 지사, 지사명, 지점, 지점명, 보험사코드,
           SUM(CASE WHEN 업적년월 = @업적년월 THEN PAYTOTAL ELSE 0 END) AS '당월',
    	   SUM(CASE WHEN 업적년월 = @P01_MON  THEN PAYTOTAL ELSE 0 END) AS '전월',
    	   SUM(CASE WHEN 업적년월 = @P02_MON  THEN PAYTOTAL ELSE 0 END) AS '전전월',
    	   SUM(CASE WHEN 업적년월 = @P12_MON  THEN PAYTOTAL ELSE 0 END) AS '전년동월',
           MAX(순서) AS 순서,
    	   MAX(레벨) AS 레벨
      FROM #tmp_임시집계
     GROUP BY 점포코드, 본부, 본부명, 지사, 지사명, 지점, 지점명, 보험사코드
    
    --8-2.전월순증/전전월순증/전년동월순증 자료 생성
    UPDATE A
       SET 전월순증     = (CASE WHEN 전월 = 0     THEN 0 ELSE (당월 - 전월)     / 전월     END) * 100,
           전전월순증   = (CASE WHEN 전전월 = 0   THEN 0 ELSE (당월 - 전전월)   / 전전월   END) * 100,
           전년동월순증 = (CASE WHEN 전년동월 = 0 THEN 0 ELSE (당월 - 전년동월) / 전년동월 END) * 100
      FROM #TEMP_RST A
   /******************************************************************************************************
                              8. 당월/전월/전전월/전년동월 자료 생성 작업 (끝)
    ******************************************************************************************************/	 

   -- 순서맞추기   
   UPDATE A
      SET 순서3 = B.순서3
     FROM #TEMP_RST A
	      INNER JOIN 점포마스터 B (NOLOCK) ON A.점포코드 = B.점포코드

   /******************************************************************************************************
                                      9. 보험사별 동적으로 칼럼 생성 작업 (시작)
    ******************************************************************************************************/	
	DECLARE BB CURSOR FOR

	 --보험사코드, 보험사명 조회
     SELECT CD_CODE, NM_CODE
	   FROM (
             SELECT CD_CODE, LTRIM(RTRIM(NM_CODE)) AS NM_CODE, NO_SORT 
	           FROM SY_HRCODE (NOLOCK)
	          WHERE CD_CODE <> '*' 
	            AND CL_CODE = 'IS01' 
	            AND STR_RELATION3 <> ''
           --  UNION ALL
           --  SELECT 'CAR' CD_CODE, '자동차' AS NM_CODE, 3 AS NO_SORT   --자동차 표시하기 위함.
	  	   ) A
	   ORDER BY NO_SORT, CD_CODE

     OPEN BB;
	   
	 FETCH BB INTO  @보험사코드, @보험사명

     WHILE @@FETCH_STATUS <> -1
     BEGIN  
	      SELECT @항목01 = '', @항목02 = '', @항목03 = '', @항목04 = '', @항목05 = '', @항목06 = '', @항목07 = ''
		  SELECT @SQL01  = '', @SQL02  = '', @SQL03  = '', @SQL04  = '', @SQL05  = '', @SQL06  = '', @SQL07  = ''

	      SELECT @항목01  = @보험사명 + '_당월';
	      SELECT @항목02  = @보험사명 + '_전월';
		  SELECT @항목03  = @보험사명 + '_전월순증';
		  SELECT @항목04  = @보험사명 + '_전전월';
		  SELECT @항목05  = @보험사명 + '_전전월순증';
		  SELECT @항목06  = @보험사명 + '_전년동월';
		  SELECT @항목07  = @보험사명 + '_전년동월순증';

	 	  SELECT @항목합  =  @항목합 + ' ISNULL(SUM('+ @항목01 +'),0) AS '+@항목01+','+' ISNULL(SUM('+ @항목02 +'),0) AS '+@항목02+',';
		  SELECT @항목합  =  @항목합 + ' ISNULL(MAX('+ @항목03 +'),0) AS '+@항목03+','+' ISNULL(SUM('+ @항목04 +'),0) AS '+@항목04+',';
		  SELECT @항목합  =  @항목합 + ' ISNULL(MAX('+ @항목05 +'),0) AS '+@항목05+','+' ISNULL(SUM('+ @항목06 +'),0) AS '+@항목06+',';
		  SELECT @항목합  =  @항목합 + ' ISNULL(MAX('+ @항목07 +'),0) AS '+@항목07+',';
		  
		  --컬럼 추가 (시작) ------------------------------------------------------------------------
		  SET @SQL01 = 'ALTER TABLE #RST ADD '+ @항목01 +' NUMERIC(18,0) DEFAULT 0'  --당월
		  SET @SQL02 = 'ALTER TABLE #RST ADD '+ @항목02 +' NUMERIC(18,0) DEFAULT 0'  --전월
		  SET @SQL03 = 'ALTER TABLE #RST ADD '+ @항목03 +' NUMERIC(18,4) DEFAULT 0'  --전월순증
		  SET @SQL04 = 'ALTER TABLE #RST ADD '+ @항목04 +' NUMERIC(18,0) DEFAULT 0'  --전전월
		  SET @SQL05 = 'ALTER TABLE #RST ADD '+ @항목05 +' NUMERIC(18,4) DEFAULT 0'  --전전월순증
		  SET @SQL06 = 'ALTER TABLE #RST ADD '+ @항목06 +' NUMERIC(18,0) DEFAULT 0'  --전년동월
		  SET @SQL07 = 'ALTER TABLE #RST ADD '+ @항목07 +' NUMERIC(18,4) DEFAULT 0'  --전년동월순증

		  EXEC(@SQL01);
		  EXEC(@SQL02);
		  EXEC(@SQL03);
		  EXEC(@SQL04);
		  EXEC(@SQL05);
		  EXEC(@SQL06);
		  EXEC(@SQL07);
		  --컬럼 추가 (끝) ------------------------------------------------------------------------


		  --보험사별 자료 저장
		  IF ( @보험사코드 IN ('ISR100','ISR200') )  --생보전체,손보전체
		     BEGIN
		          SET @SQL08 =          ' INSERT #RST(점포코드, 본부, 본부명, 지사, 지사명, 지점, 지점명, 순서, 레벨, 순서3, ' 
				  SET @SQL08 = @SQL08 +               @항목01+ ','+ @항목02+ ','+ @항목03+ ','+ @항목04+ ','+ @항목05+ ','+ @항목06+ ','+ @항목07+') '
		          SET @SQL08 = @SQL08 + ' SELECT A.점포코드, A.본부, A.본부명, A.지사, A.지사명, A.지점, A.지점명, MAX(A.순서), MAX(A.레벨), MAX(A.순서3), '
		          SET @SQL08 = @SQL08 + '        SUM(A.당월), SUM(A.전월), MAX(A.전월순증), SUM(A.전전월), MAX(A.전전월순증), SUM(A.전년동월), MAX(A.전년동월순증) '
		          SET @SQL08 = @SQL08 + '   FROM #TEMP_RST  A ' 
				  SET @SQL08 = @SQL08 + '        INNER JOIN SY_HRCODE (NOLOCK) B ON A.보험사코드 = B.CD_CODE AND B.CL_CODE = ''IS01''  ' 
		          
				  IF (@보험사코드 = 'ISR100')  --생보전체
		               SET @SQL08 = @SQL08 + '      AND B.STR_RELATION2 = ''L''  '
                  ELSE  --손보전체
                       SET @SQL08 = @SQL08 + '      AND B.STR_RELATION2 = ''N''  '
		          
		          SET @SQL08 = @SQL08 + ' GROUP BY A.점포코드, A.본부, A.본부명, A.지사, A.지사명, A.지점, A.지점명' 

		     END
          ELSE    --생손보전체, 보험사
		     BEGIN
		          SET @SQL08 =          ' INSERT #RST(점포코드, 본부, 본부명, 지사, 지사명, 지점, 지점명, 순서, 레벨, 순서3, ' 
				  SET @SQL08 = @SQL08 +               @항목01+ ','+ @항목02+ ','+ @항목03+ ','+ @항목04+ ','+ @항목05+ ','+ @항목06+ ','+ @항목07+') '
		          SET @SQL08 = @SQL08 + ' SELECT 점포코드, 본부, 본부명, 지사, 지사명, 지점, 지점명, MAX(순서), MAX(레벨), MAX(순서3), '
		          SET @SQL08 = @SQL08 + '        SUM(당월), SUM(전월), MAX(전월순증), SUM(전전월), MAX(전전월순증), SUM(전년동월), MAX(전년동월순증) '
		          SET @SQL08 = @SQL08 + '   FROM #TEMP_RST  ' 
		          
                  IF (@보험사코드 <> 'ISR000')  --생손보전체
		          BEGIN
		               SET @SQL08 = @SQL08 + ' WHERE 보험사코드 = '''+ @보험사코드 +'''  '
                  END
		          
		          SET @SQL08 = @SQL08 + ' GROUP BY 점포코드, 본부, 본부명, 지사, 지사명, 지점, 지점명' 
		     END
			           
          EXEC(@SQL08);

          FETCH BB INTO @보험사코드, @보험사명
     END
     	     
     CLOSE BB;
     DEALLOCATE BB;  
   /******************************************************************************************************
                                      9. 보험사별 동적으로 칼럼 생성 작업 (끝)
    ******************************************************************************************************/	


   /******************************************************************************************************
                                      10. 결과 조회 (시작)
    ******************************************************************************************************/
   SET @SQL08 =         ' SELECT 점포코드, 본부, 본부명, 지사, 지사명, 지점, 지점명, MAX(순서) AS 순서, MAX(레벨) AS 레벨, MAX(순서3) AS 순서3, '
   SET @SQL08 = @SQL08 + LEFT(@항목합, LEN(@항목합)-1)  --보험사별 합계
   SET @SQL08 = @SQL08 + '   FROM #RST  '    
   SET @SQL08 = @SQL08 + ' GROUP BY 점포코드, 본부, 본부명, 지사, 지사명, 지점, 지점명' 
   SET @SQL08 = @SQL08 + ' ORDER BY 순서, 순서3 , 본부, 지사, 지점' 

   --SELECT(@SQL08);
   EXEC(@SQL08);
   /******************************************************************************************************
                                      10. 결과 조회 (끝)
    ******************************************************************************************************/
	
END


