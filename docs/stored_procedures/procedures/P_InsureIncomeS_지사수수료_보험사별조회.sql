

/***************************************************************/
-- 작성일	:	2016.02.25
-- 작성자	:	B.S.H
-- 설명		:	원수사별 지사수수료 내역 조회 

-- 변경이력	:	2017.01.03 사원코드 추가
-- 참고사항	: 

																							    
-- EXEC [GaSysII]..[P_InsureIncomeS_지사수수료_보험사별조회] '201510', '0000000001', 'ISR101', 'COL', 'DTL', '', '','', '02','S00',''  --칼럼 조회(상세 항목)
-- EXEC [GaSysII]..[P_InsureIncomeS_지사수수료_보험사별조회] '201611', '0000000001', 'ISR112', 'DAT', 'DTL', '11864161', '201612','201612', '01','C01,C02,C08,C09,C10,C11,C12,C13,C14,C15',''  --내용 조회(상세 항목)
																							    
-- EXEC [GaSysII]..[P_InsureIncomeS_지사수수료_보험사별조회] '201510', '0000000001', 'ISR101', 'COL', 'DTL', 'C02101'  --상세 조회(특정 수수료항목)
-- EXEC [GaSysII]..[P_InsureIncomeS_지사수수료_보험사별조회] '201510', '0000000694', 'ISR101', 'DAT', 'DTL', 'C02101'  --상세 조회(특정 수수료항목)

-- EXEC P_InsureIncomeS_지사수수료_보험사별조회 '201702','0000000001',NULL,'ISR102','DAT','DTL',NULL,'201703','201703','01','C01,C02,C08,C09,C10,C11,C12,C13,C14,C15',NULL

-- EXEC P_InsureIncomeS_지사수수료_보험사별조회 '201711','0000001101',NULL,'ISR101','DAT','DTL',NULL,NULL,NULL,'01','C01,C02,C08,C09,C10,C11,C12,C13,C14,C15',NULL

-- Drop Proc P_InsureIncomeS_지사수수료_보험사별조회
/***************************************************************/

CREATE PROC [dbo].[P_InsureIncomeS_지사수수료_보험사별조회]
 @업적년월		AS NVARCHAR(6),
 @점포코드   	AS NVARCHAR(10),
 @사원코드		AS NVARCHAR(6),
 @보험사코드	AS NVARCHAR(10), 
 @작업용도 	    AS NVARCHAR(10),   --COL : 칼럼조회, DAT : DATA 집계조회
 @작업내용	    AS NVARCHAR(10),   --TOT : DATA 집계조회, DTL : DATA 상세조회

 @증권번호  	AS VARCHAR(20),
 @조회시작년월	AS VARCHAR(6),
 @조회종료년월	AS VARCHAR(6),
 @조회구분	    AS VARCHAR(10),        --01:조회, 02:구간조회(원수사코드 OR 증권번호 필요) -> 증권번호 조회시 조직 필요 없음.
 @계약상태	    AS VARCHAR(100) = '',  --C01(신규),C02(유지),C03(갱신),C04(분납),C05(추징),C06(해지),C07(환급),C08(환수),C09(부활),C10(감액),C11(승환),C12(증액),C13(일반/화재/일시납),C14(분급)
 @조회칼럼코드	AS NVARCHAR(10)        --특정항목(칼럼) 수수료에 대한 내역만 조회시 (해당 항목이 <> 0 인 자료만 조회) (조건:@작업구분코드-DTL, @조회칼럼코드-6자리)
AS  

SET QUOTED_IDENTIFIER ON    
SET NOCOUNT ON

		--IF @작업용도 = 'DAT' AND @작업내용 = 'DTL'
		--BEGIN
		--	  --####################################################################################
		--	  IF EXISTS(	SELECT	'1'
		--  					FROM	SY_마감관리_지사수수료_정산마감
		--  					WHERE	업적년월 = @업적년월
		--  					AND		보험사코드 = @보험사코드
		--  					AND		수수료정산_지사오픈 = 'F'
		--  					AND		업적년월 > '201612'
		--	  )
		--	  BEGIN
		--  					RAISERROR('수수료 원장 업로드가 마감되지 않았습니다. 조회 할 수 없습니다.', 16, -1);
		--  					RETURN;
		--	  END
		--	  --####################################################################################
		--END

DECLARE
  @점포레벨           AS INT = 0,           --지점 -> 점포레벨 : 5, 팀 -> 점포레벨 : 6
  @원수사명	          AS VARCHAR(30) = '',
  @테이블명           AS VARCHAR(30),
  @항목명             AS VARCHAR(1000),  --테이블 칼럼명 -> 실제 보여주는 항목명
  @실제칼럼명_합계    AS VARCHAR(1000),  --테이블 칼럼명  
  @실제칼럼명         AS VARCHAR(1000),
  @실제칼럼명_조건절  AS VARCHAR(1000),  --칼럼합 <> 0 인 자료를 조회하기 위함.
  @D_항목합계         AS VARCHAR(MAX) = '',
  @D_항목             AS VARCHAR(MAX) = '',
  @W_항목             AS VARCHAR(MAX) = '',
  @SQL01              AS VARCHAR(MAX) = '',
  @SQL02              AS VARCHAR(MAX) = '',
  @SQL03              AS VARCHAR(MAX) = '',
  @SQL04              AS VARCHAR(MAX) = '',
  @SQL05              AS VARCHAR(MAX) = '',
  @SQL06              AS VARCHAR(MAX) = '',
  @SQL07              AS VARCHAR(MAX) = '',
  @SQL08              AS VARCHAR(MAX) = '',
  @SQL09              AS VARCHAR(MAX) = '',

  @SUM_SQL01          AS VARCHAR(MAX) = '',
  @SUM_SQL02          AS VARCHAR(MAX) = '',
  @SUM_SQL03          AS VARCHAR(MAX) = '',
  @SUM_SQL04          AS VARCHAR(MAX) = ''


--***************************** 임시 테이블 *****************************
CREATE TABLE #지사수수료정산(
 업적년월        VARCHAR(6),
 점포코드        VARCHAR(10),
 점포명          VARCHAR(50),
 팀코드          VARCHAR(10),
 팀명            VARCHAR(50),
 항목구분코드    VARCHAR(10),
 항목코드        VARCHAR(10),
 증권번호        VARCHAR(20),
 회차            VARCHAR(10), --INT,
 계약관리자      VARCHAR(10),
 계약관리자명    VARCHAR(30),
 계약구분정보    VARCHAR(20),
 계약구분정보명  VARCHAR(100),
 계약상세정보    VARCHAR(100),
 금액            NUMERIC(18,0) DEFAULT 0
)
CREATE NONCLUSTERED INDEX AA_IDX ON #지사수수료정산(업적년월, 점포코드)

CREATE TABLE #임시(
 항목구분코드  NVARCHAR(10),
 항목코드      NVARCHAR(10),
 실제칼럼명    NVARCHAR(100),
 컬럼ID        INT,
 user_type_id  INT,
 max_length    INT,
 항목명        NVARCHAR(100)
)
--***************************** 임시 테이블 *****************************

--보험사코드, 보험사명 설정
---------------------------------------------------------------------//START
SET @원수사명 = (SELECT LTRIM(RTRIM(STR_RELATION10)) FROM SY_HRCODE WHERE CD_CODE <> '*' AND CL_CODE = 'IS01' AND CD_CODE = @보험사코드);

--원수사 테이블명 설정
SET @테이블명 = 'Pay_'+@원수사명

IF ISNULL(@계약상태,'') = ''   SET @계약상태 = ''
IF @계약상태 <> ''             SET @계약상태 = @계약상태 + ',수기조정값'   --수기조정값도 보여줘야 함으로

--조회하고자 하는 조직코드의 레벨을 찾는다.(지점 -> 점포레벨 : 5, 팀 -> 점포레벨 : 6) 
SELECT @점포레벨 = 레벨 FROM F_ORG_TopDown_과거시점조직연동(@점포코드, @업적년월) WHERE lvl = 0;
---------------------------------------------------------------------//END

BEGIN   
    --1.원수사 테이블에서 수수료항목 조회  
	--[A:수수료]인 수수료항목만 집계함.
	-------------------------------------------------------------------------------------//START  
    INSERT #임시(항목구분코드, 항목코드, 실제칼럼명, 컬럼ID, user_type_id, max_length, 항목명)
    SELECT A.INITEMGBCD, A.INITEMCD, 
           (CASE WHEN A.INITEMGBCD = 'C04' AND (RTRIM(LTRIM(A.INITEMNM)) NOT LIKE '%공제%' AND RTRIM(LTRIM(A.INITEMNM)) NOT LIKE '%환수%') THEN '[공제]'+RTRIM(LTRIM(A.INITEMNM)) ELSE RTRIM(LTRIM(A.INITEMNM)) END) AS INITEMNM, 
           A.SORTNUM, 108, 18, 
    	   (CASE WHEN A.INITEMGBCD = 'C04' AND (RTRIM(LTRIM(A.INITEMNM)) NOT LIKE '%공제%' AND RTRIM(LTRIM(A.INITEMNM)) NOT LIKE '%환수%') THEN '[공제]'+RTRIM(LTRIM(A.INITEMNM)) ELSE RTRIM(LTRIM(A.INITEMNM)) END) AS INITEMNM
      FROM IS_INCOMEITEMCODE A (NOLOCK) 
     WHERE A.ISRCORPCD = @보험사코드
	   --AND A.INITEMGBCD <> 'C01'
       AND A.INITEMGBCD <> 'C03'  --사용하지 않는 코드값 제외
       AND A.USEYN  = 'T'  --지사수수료 사용하는 항목만
       --AND A.CALCYN = 'T'  --자동 계산하는 수수료항목만   (※수기입력 항목은 F 이므로 해당 조건은 삭제함)
	   --AND ISNULL(A.RPT_INITEMCD_OUT,'') = 'A'	--A:수수료	   
	   ORDER BY A.SORTNUM  
	------------------------------------------------------------------------------------//END
	 
    --2.지사수수료 자료 임시저장
	-------------------------------------------------------------------------------------//START 
	SELECT @SQL01 = '', @SQL02 = '', @SQL03 = '', @SQL04 = '', @SQL05 = '', @SQL06 = '', @SQL07 = '', @SQL08 = ''

    IF @조회구분 = '01'   --업적년월 기준 조회 (증권번호 및 조회시작년월, 조회종료년월 사용하지 않음)
	BEGIN
	     SELECT @SQL01 =  ' INSERT INTO #지사수수료정산(업적년월, 점포코드, 점포명, 팀코드, 팀명, 항목구분코드, 항목코드, 증권번호, 회차, 계약관리자, 계약관리자명, 계약구분정보, 계약구분정보명, 금액, 계약상세정보) '
	     SELECT @SQL02 =  ' SELECT A.업적년월, A.점포코드, CASE WHEN ISNULL(B.점포명,'''') = '''' THEN JJ.점포명 ELSE B.점포명 END, B.팀, B.팀명, A.항목구분코드, A.항목코드, A.증권번호, A.회차, A.계약관리자, B.사원명, A.계약구분정보, C.NM_CODE AS 계약구분정보명, A.금액, '

		 IF @보험사코드 = 'ISR207'  --현대해상인 경우
		    --1.계약구분정보(C02(유지)) 인데 계약상세정보(유지/정상,...) 여러건 일 경우 -> 계약상세정보 = '유지' 반영
		    SELECT @SQL02 =  @SQL02 + ' (CASE WHEN A.계약구분정보 = ''C02'' THEN ''유지'' ELSE A.계약상세정보 END) AS 계약상세정보 '
         ELSE
		    SELECT @SQL02 =  @SQL02 + ' A.계약상세정보'

         SELECT @SQL03 =  '   FROM '+@테이블명+' A (NOLOCK) '  
         --SELECT @SQL04 =  '        LEFT OUTER JOIN 사원마스터 B (NOLOCK) ON A.계약관리자 = B.사원코드 '
		 SELECT @SQL03 = @SQL03 + '    INNER JOIN PAY_증권번호별수수료 AS CC (NOLOCK) ON A.증권번호 = CC.원증권번호 AND A.회차 = CC.납입회차 AND CC.보험사코드 = ''' + @보험사코드 + ''' AND A.업적년월 = CC.업적년월  '
		 SELECT @SQL04 =  '          LEFT OUTER JOIN 사원점포변경이력_시점별V B (NOLOCK) ON CC.FP코드 = B.사원코드  AND '''+@업적년월+''' BETWEEN LEFT(B.시작년월,6) AND LEFT(B.종료년월,6)  '
		 --SELECT @SQL04 =  @SQL04 + '          LEFT OUTER JOIN F_ORG_TopDown( '''+@점포코드 +''' ) D ON B.직상점포코드 = D.점포코드  '
	     SELECT @SQL05 =  '          LEFT OUTER JOIN SY_HRCODE  C (NOLOCK) ON A.계약구분정보 = C.CD_CODE AND C.CL_CODE = ''IS74'' AND C.CD_CODE <> ''*''  '
		 
		 IF (@점포레벨 <= 5) --지점 -> 점포레벨 : 5, 팀 -> 점포레벨 : 6
		 BEGIN
		      IF @점포코드 <>  '0000000001'
		         SELECT @SQL06 =   '       INNER JOIN F_ORG_TopDown('''+@점포코드+''') JJ ON B.직상점포코드 = JJ.점포코드 '
			  ELSE
			     SELECT @SQL06 =   '       LEFT OUTER JOIN F_ORG_TopDown('''+@점포코드+''') JJ ON B.직상점포코드 = JJ.점포코드 '
         END
		 ELSE   --팀조회(팀 -> 점포레벨 : 6)
		 BEGIN
		      IF @점포코드 <>  '0000000001'
		         SELECT @SQL06 =   '       INNER JOIN F_ORG_TopDown('''+@점포코드+''') JJ ON B.팀 = JJ.점포코드 ' 
			  ELSE
			     SELECT @SQL06 =   '       LEFT OUTER JOIN F_ORG_TopDown('''+@점포코드+''') JJ ON B.팀 = JJ.점포코드 '         
		 END

		 SELECT @SQL07 =  '          INNER JOIN #임시 E                    ON A.항목구분코드 = E.항목구분코드 AND A.항목코드 = E.항목코드 '
         
		 SELECT @SQL08 =  '  WHERE A.업적년월 = '''+@업적년월 +''''
         --SELECT @SQL08 =  @SQL08 + ' AND A.항목구분코드 <> ''C01'' '		 
		 SELECT @SQL08 =  @SQL08 + ' AND A.계약구분정보 IN (SELECT VAL1 FROM dbo.[FN_SPLIT]('''+@계약상태+''','','')) '  --C01(신규),C02(유지),C03(갱신),C04(분납),C05(추징),C06(해지),C07(환급),C08(환수),C09(부활),C10(감액),C11(승환),C12(증액),C13(일반/화재/일시납),C14(분급)

		 IF ISNULL(@증권번호,'') <> ''
		    SELECT @SQL08 =  @SQL08 +  '    AND A.증권번호 = '''+@증권번호 +''''
		 
		 IF ISNULL(@사원코드,'') <> ''
			SELECT @SQL08 =  @SQL08 +  '    AND A.계약관리자 = '''+@사원코드 +''''
	END	
	ELSE IF @조회구분 = '02'  --02:구간조회(증권번호 조회시 -> 조직은 사용하지 않는다.)
	BEGIN
	     SELECT @SQL01 =  ' INSERT INTO #지사수수료정산(업적년월, 점포코드, 점포명, 팀코드, 팀명, 항목구분코드, 항목코드, 증권번호, 회차, 계약관리자, 계약관리자명, 계약구분정보, 계약구분정보명, 금액, 계약상세정보) '
	     SELECT @SQL02 =  ' SELECT A.업적년월, A.점포코드, CASE WHEN ISNULL(B.점포명,'''') = '''' THEN D.점포명 ELSE B.점포명 END, B.팀, B.팀명, A.항목구분코드, A.항목코드, A.증권번호, A.회차, A.계약관리자, B.사원명, A.계약구분정보, C.NM_CODE AS 계약구분정보명, A.금액, '

		 IF @보험사코드 = 'ISR207'  --현대해상인 경우
		    --1.계약구분정보(C02(유지)) 인데 계약상세정보(유지/정상,...) 여러건 일 경우 -> 계약상세정보 = '유지' 반영
		    SELECT @SQL02 =  @SQL02 + ' (CASE WHEN A.계약구분정보 = ''C02'' THEN ''유지'' ELSE A.계약상세정보 END) AS 계약상세정보 '
         ELSE
		    SELECT @SQL02 =  @SQL02 + ' A.계약상세정보'

         SELECT @SQL03 =  '   FROM '+@테이블명+' A (NOLOCK) '  
         --SELECT @SQL04 =  '          LEFT OUTER JOIN 사원마스터 B (NOLOCK) ON A.계약관리자 = B.사원코드 '
		 SELECT @SQL03 = @SQL03 + '    INNER JOIN PAY_증권번호별수수료 AS CC (NOLOCK) ON A.증권번호 = CC.원증권번호 AND A.회차 = CC.납입회차 AND CC.보험사코드 = ''' + @보험사코드 + ''' AND A.업적년월 = CC.업적년월 '
		 SELECT @SQL04 =  '          LEFT OUTER JOIN 사원점포변경이력_시점별V B (NOLOCK) ON CC.FP코드 = B.사원코드  AND A.업적년월 BETWEEN LEFT(B.시작년월,6) AND LEFT(B.종료년월,6) '
		 SELECT @SQL04 =  @SQL04 + '          LEFT OUTER JOIN F_ORG_TopDown( '''+@점포코드 +''' ) D ON B.직상점포코드 = D.점포코드 '
	     SELECT @SQL05 =  '          LEFT OUTER JOIN SY_HRCODE  C (NOLOCK) ON A.계약구분정보 = C.CD_CODE AND C.CL_CODE = ''IS74'' AND C.CD_CODE <> ''*''  '

		 SELECT @SQL07 =  '          INNER JOIN #임시 E                    ON A.항목구분코드 = E.항목구분코드 AND A.항목코드 = E.항목코드 '
         SELECT @SQL08 =  '  WHERE A.업적년월 BETWEEN '''+@조회시작년월 +''' AND '''+@조회종료년월 +''''
         --SELECT @SQL08 =  @SQL08 + ' AND A.항목구분코드 <> ''C01'' '		 
		 SELECT @SQL08 =  @SQL08 + ' AND A.계약구분정보 IN (SELECT VAL1 FROM dbo.[FN_SPLIT]('''+@계약상태+''','','')) '  --C01(신규),C02(유지),C03(갱신),C04(분납),C05(추징),C06(해지),C07(환급),C08(환수),C09(부활),C10(감액),C11(승환),C12(증액),C13(일반/화재/일시납),C14(분급)
		 
		 IF ISNULL(@증권번호,'') <> ''		 
		    SELECT @SQL08 =  @SQL08 + ' AND A.증권번호 = '''+@증권번호 +''''
	END	
    
	/*
	PRINT '1 ' + @SQL01
	PRINT '2 ' + @SQL02
	PRINT '3 ' + @SQL03
	PRINT '4 ' + @SQL04
	PRINT '5 ' + @SQL05
	PRINT '6 ' + @SQL06
	PRINT '7 ' + @SQL07
	PRINT '8 ' + @SQL08;
	*/

	--RETURN;
	EXEC(@SQL01+@SQL02+@SQL03+@SQL04+@SQL05+@SQL06+@SQL07+@SQL08);


	SELECT @SQL01 = '', @SQL02 = '', @SQL03 = '', @SQL04 = '', @SQL05 = '', @SQL06 = '', @SQL07 = '', @SQL08 = ''
	-------------------------------------------------------------------------------------//END   
	 
   IF @작업내용 = 'TOT' --TOT : DATA 집계조회, DTL : DATA 상세조회
      BEGIN
	      --숫자 칼럼이 아닌 자료 삭제
	      DELETE FROM #임시 WHERE user_type_id <> 108

		  --※전체 집계이므로 [합계] 칼럼 수기 생성
		  INSERT #임시(항목구분코드, 항목코드, 실제칼럼명, 컬럼ID, user_type_id, max_length, 항목명)
		  VALUES('C99','000', '합계', 99999, 108, 26, '합계')
      END
   ELSE
	  BEGIN
		  
	      --1.상세조회 중 특정 칼럼(수수료항목)만 조회시
		  --숫자 칼럼중 조회하고자 하는 수수료항목만 제외하고 다른 항목은 삭제
          IF @조회칼럼코드 <> ''
	         DELETE FROM #임시 WHERE user_type_id = 108 and (항목구분코드+항목코드 <> @조회칼럼코드)

		  --※상세조회이므로 [점포명] 칼럼 수기 생성
	      INSERT #임시(항목구분코드, 항목코드, 실제칼럼명, 컬럼ID, user_type_id, max_length, 항목명)
	      VALUES('C00','000', '업적년월', 0, 167, 100, '업적년월')		  		     

		  --INSERT #임시(항목구분코드, 항목코드, 실제칼럼명, 컬럼ID, user_type_id, max_length, 항목명)
		  --VALUES('C00','000', '점포코드', 1, 167, 100, '점포코드')

		  INSERT #임시(항목구분코드, 항목코드, 실제칼럼명, 컬럼ID, user_type_id, max_length, 항목명)
		  VALUES('C00','000', '점포명', 2, 167, 100, '점포명')
		  
		  --INSERT #임시(항목구분코드, 항목코드, 실제칼럼명, 컬럼ID, user_type_id, max_length, 항목명)
		  --VALUES('C00','000', '팀코드', 3, 167, 100, '팀코드')

		  INSERT #임시(항목구분코드, 항목코드, 실제칼럼명, 컬럼ID, user_type_id, max_length, 항목명)
		  VALUES('C00','000', '팀명', 4, 167, 100, '팀명')

		  INSERT #임시(항목구분코드, 항목코드, 실제칼럼명, 컬럼ID, user_type_id, max_length, 항목명)
		  VALUES('C00','000', '증권번호', 5, 167, 100, '증권번호')

		  INSERT #임시(항목구분코드, 항목코드, 실제칼럼명, 컬럼ID, user_type_id, max_length, 항목명)
		  VALUES('C00','000', '회차', 6, 167, 100, '회차')

		  INSERT #임시(항목구분코드, 항목코드, 실제칼럼명, 컬럼ID, user_type_id, max_length, 항목명)
		  VALUES('C00','000', '계약관리자', 7, 167, 100, '계약관리자')

		  INSERT #임시(항목구분코드, 항목코드, 실제칼럼명, 컬럼ID, user_type_id, max_length, 항목명)
		  VALUES('C00','000', '계약관리자명', 8, 167, 100, '계약관리자명')
		  		  
		  INSERT #임시(항목구분코드, 항목코드, 실제칼럼명, 컬럼ID, user_type_id, max_length, 항목명)
		  VALUES('C00','000', '계약구분정보명', 9, 167, 100, '계약구분정보명')

		  INSERT #임시(항목구분코드, 항목코드, 실제칼럼명, 컬럼ID, user_type_id, max_length, 항목명)
		  VALUES('C00','000', '계약상세정보', 10, 167, 100, '계약상세정보')

		  INSERT #임시(항목구분코드, 항목코드, 실제칼럼명, 컬럼ID, user_type_id, max_length, 항목명)
		  VALUES('C99','000', '합계', 99999, 108, 26, '합계')
	  END

   IF @작업용도 = 'COL' --컬럼(헤더) 조회
   BEGIN	   
      SELECT 항목구분코드, 항목코드, 실제칼럼명, 컬럼ID, user_type_id, max_length, 항목명
        FROM #임시
      ORDER BY 항목구분코드, 항목코드, 컬럼ID
   END
   ELSE IF @작업용도 = 'DAT' --DATA (SUM/DETAIL)조회
   BEGIN

	   --1.수수료항목 결과값
	   DECLARE BB CURSOR FOR
	   	   
        SELECT 'SUM(CASE WHEN 항목구분코드 = '''+항목구분코드+''' AND 항목코드 = '''+항목코드+''' THEN 금액 ELSE 0 END) AS '''+실제칼럼명+''',',
		       (CASE WHEN user_type_id <> 108 
			         THEN '0+' 
					 ELSE 'SUM(CASE WHEN 항목구분코드 = '''+항목구분코드+''' AND 항목코드 = '''+항목코드+''' THEN 금액 ELSE 0 END)+' END)  --숫자칼럼만 사용
         FROM #임시	
		WHERE 항목구분코드 NOT IN ('C00','C99')   --※실제 존재하지 않는 가상의 칼럼이므로 제외함.
	    ORDER BY 항목구분코드, 항목코드, 컬럼ID

       OPEN BB;
       	     		  
       FETCH BB INTO  @실제칼럼명, @실제칼럼명_합계--, @실제칼럼명_조건절
       	     
       while @@fetch_status <> -1
       begin        
		  SELECT @D_항목     = @D_항목 + @실제칼럼명;            -- 그리드 DATA 
		  SELECT @D_항목합계 = @D_항목합계 + @실제칼럼명_합계;   -- 그리드 DATA 합계용
		  --SELECT @W_항목   = @W_항목 + @실제칼럼명_조건절;     -- 그리드 DATA 건별 조회시 항목별합 <> 0 인 자료만 조회하기 위함.
		  
          FETCH BB INTO  @실제칼럼명, @실제칼럼명_합계--, @실제칼럼명_조건절
       end
       	     
       CLOSE BB;
       deallocate BB;  	   	   


	   --회사전체 수기조정값인 경우에는 삭제함.(※점포별 합계액을 보여줘야 함)
       DELETE FROM #지사수수료정산 WHERE 점포코드 = '0000000001' AND 계약구분정보 = '수기조정값';


            /*******************************************************************************************
	                                               1.SUM  SCRIPT (START)
            --※lvl = 0 (조회하는 조직 기준값) 지점 -> 점포레벨 : 5, 팀 -> 점포레벨 : 6	'''' AS 점포코드,'''' AS 팀코드, 
			*******************************************************************************************/
	        SELECT @SUM_SQL01 =  'SELECT ''합    계'' AS 업적년월, '''' AS 점포명, '''' AS 팀명, '''' AS 증권번호,'''' AS 회차, '''' AS 계약관리자, '''' AS 계약관리자명, '''' AS 계약구분정보명, '''' AS 계약상세정보,  '
	        SELECT @SUM_SQL02 =         @D_항목 --left(@D_항목, LEN(@D_항목)-1)
		    SELECT @SUM_SQL03 =         left(@D_항목합계, LEN(@D_항목합계)-1) + ' AS 합계'  --합계
		    SELECT @SUM_SQL04 =  '  FROM #지사수수료정산 SS '  
            /*******************************************************************************************
	                                               1.SUM  SCRIPT (END)
			*******************************************************************************************/		    
		    
            /*******************************************************************************************
	                                               2.DETAIL  SCRIPT (START)
			--※lvl = 0 (조회하는 조직 기준값) 지점 -> 점포레벨 : 5, 팀 -> 점포레벨 : 6
			*******************************************************************************************/
	        --ISR103(동양생명), ISR109(AIA생명), ISR115(PCA생명), ISR111(신한생명), ISR104(흥국생명),ISR203(MG손보),ISR206(한화손보) : 증권번호, 회차, 계약관리자, 계약구분정보코드(명) 으로만 GROUP화 시킴
	        IF (@보험사코드 IN ('ISR103','ISR109','ISR115','ISR111','ISR104','ISR203','ISR206'))  
			BEGIN
	             SELECT @SQL01 =          'SELECT AA.* '
		         SELECT @SQL02 =          '  FROM ( '
                 
				 IF (@보험사코드 IN ('ISR206'))  --한화손보 : 계약상세정보를 MAX값으로 보여지도록
				 BEGIN
                    SELECT @SQL03 =          '        SELECT A.업적년월, A.점포명, A.팀명, A.증권번호, A.회차, A.계약관리자, A.계약관리자명, A.계약구분정보명, MAX(A.계약상세정보) AS 계약상세정보, '	--A.점포코드, A.팀코드, 
                 END
				 ELSE    --한화손보를 제외한 보험사는 계약상세정보 = '' 처리
				 BEGIN
				    SELECT @SQL03 =          '        SELECT A.업적년월, A.점포명, A.팀명, A.증권번호, A.회차, A.계약관리자, A.계약관리자명, A.계약구분정보명, '''' AS 계약상세정보, '		--A.점포코드, A.팀코드, 
				 END

	             SELECT @SQL04 =                   @D_항목 --left(@D_항목, LEN(@D_항목)-1)	      
		         SELECT @SQL05 =                   left(@D_항목합계, LEN(@D_항목합계)-1) + ' AS 합계'  --합계								   
		         SELECT @SQL06 =          '        FROM #지사수수료정산 A '
                 SELECT @SQL06 = @SQL06 + '       GROUP BY A.업적년월, A.점포명, A.팀명, A.증권번호, A.회차, A.계약관리자, A.계약관리자명, A.계약구분정보명) AA'				--A.점포코드,  A.팀코드, 
				 SELECT @SQL06 = @SQL06 + '   WHERE AA.합계 <> 0 '		  
                 SELECT @SQL07 = ' ORDER BY 업적년월 DESC, 증권번호, 회차, 계약관리자, 계약구분정보명'			--점포코드, 팀코드,   
		         
				 /*
				 PRINT '1 ' + @SUM_SQL01
				 PRINT '2 ' + @SUM_SQL02
				 PRINT '3 ' + @SUM_SQL03
				 PRINT '4 ' + @SUM_SQL04
				 
				 PRINT 'UNION ALL 5 ' + @SQL01
				 
				 PRINT '6 ' + @SQL02
				 PRINT '7 ' + @SQL03
				 PRINT '8 ' + @SQL04
				 PRINT '9 ' + @SQL05
				 PRINT '10 ' + @SQL06
				 PRINT '11 ' + @SQL07
		         */

                 EXEC(@SUM_SQL01+@SUM_SQL02+@SUM_SQL03+@SUM_SQL04+' UNION ALL  ' +@SQL01+@SQL02+@SQL03+@SQL04+@SQL05+@SQL06+@SQL07);

			END
			ELSE
			BEGIN
	             SELECT @SQL01 =          'SELECT AA.* '
		         SELECT @SQL02 =          '  FROM ( '
                 SELECT @SQL03 =          '        SELECT A.업적년월, A.점포명, A.팀명, A.증권번호, A.회차, A.계약관리자, A.계약관리자명, A.계약구분정보명, A.계약상세정보, '		--A.점포코드, A.팀코드, 
	             SELECT @SQL04 =                   @D_항목 --left(@D_항목, LEN(@D_항목)-1)	      
		         SELECT @SQL05 =                   left(@D_항목합계, LEN(@D_항목합계)-1) + ' AS 합계'  --합계								   
		         SELECT @SQL06 =          '        FROM #지사수수료정산 A '
                 SELECT @SQL06 = @SQL06 + '       GROUP BY A.업적년월, A.점포명, A.팀명, A.증권번호, A.회차, A.계약관리자, A.계약관리자명, A.계약구분정보명, A.계약상세정보) AA'		--A.점포코드,   A.팀코드, 
                 SELECT @SQL07 = ' ORDER BY 업적년월 DESC, 증권번호, 회차, 계약관리자, 계약구분정보명'			--점포코드, 팀코드, 	  
		         
				 /*
				 PRINT '1 ' + @SUM_SQL01
				 PRINT '2 ' + @SUM_SQL02
				 PRINT '3 ' + @SUM_SQL03
				 PRINT '4 ' + @SUM_SQL04

				 PRINT 'UNION ALL 5 ' + @SQL01
				 PRINT '6 ' + @SQL02
				 PRINT '7 ' + @SQL03
				 PRINT '8 ' + @SQL04
				 PRINT '9 ' + @SQL05
				 PRINT '10 ' + @SQL06
				 PRINT '11 ' + @SQL07
				 */

				 --PRINT (@SQL07);
                 EXEC(@SUM_SQL01+@SUM_SQL02+@SUM_SQL03+@SUM_SQL04+' UNION ALL  '+ @SQL01+@SQL02+@SQL03+@SQL04+@SQL05+@SQL06+@SQL07);
			END
            /*******************************************************************************************
	                                               2.DETAIL  SCRIPT (END)
			*******************************************************************************************/
   END	
   	 
END


