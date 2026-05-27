
--SELECT * FROM Pay_동부화재 WHERE 증권번호 = '966120624982' 

/**********************************************************************************
 설명   : FP수입수수료 내역을 해당 보험사테이블에서 증권번호별 상세내역 조회
 작성자 : B.S.H
 작성일 : 2019.02.11

 -- EXEC P_FPIncomeResultListPgm_FP수입수수료조회 '201811','ISR202','','C02','966120624982',76
***********************************************************************************/
create PROC [dbo].[P_FPIncomeResultListPgm_FP수입수수료조회_백업_20190513]
 @업적년월      VARCHAR(6)  = '',
 @보험사코드    VARCHAR(10) = '',
 @계약관리자    VARCHAR(30) = '',
 @계약구분정보  VARCHAR(10) = '',
 @증권번호      VARCHAR(30) = '',
 @납입회차      INT = 0
AS
SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON;
  
DECLARE  
     @보험사명 AS VARCHAR(100) = '',
	 @테이블명 AS VARCHAR(100) = '',
	 @SQL01    AS VARCHAR(MAX) = '',
     @SQL02    AS VARCHAR(MAX) = '',
     @SQL03    AS VARCHAR(MAX) = '',
     @SQL04    AS VARCHAR(MAX) = ''

BEGIN 
		 
   --***************************** 임시 테이블 *****************************
   CREATE TABLE #수입수수료(
    업적년월        VARCHAR(6),
    점포코드        VARCHAR(10),    
    항목구분코드    VARCHAR(10),
    항목코드        VARCHAR(10),
    증권번호        VARCHAR(20),
    회차            VARCHAR(10), --INT,
    계약관리자      VARCHAR(10),    
    계약구분정보    VARCHAR(20),    
    계약상세정보    VARCHAR(100),
    금액            NUMERIC(18,0) DEFAULT 0,
    지급율          NUMERIC(10,4) DEFAULT 0,  --수입수수료 항목별 지급율
    FP금액          NUMERIC(22,4) DEFAULT 0,  --FP수입수수료 금액 (수입수수료 * FP지급율)
    FP지급율        NUMERIC(10,4) DEFAULT 0,  --FP지급율
	비고            VARCHAR(100)  --원장명
   )
   --***************************** 임시 테이블 *****************************


   /************************************************************************
     보험사명이 실제 Target Table 명이 상이할 수 있으므로 조정작업(시작) 
   *************************************************************************/
    SELECT @보험사명 = LTRIM(RTRIM(STR_RELATION10)) FROM SY_HRCODE (NOLOCK) WHERE CL_CODE = 'IS01' AND CD_CODE = @보험사코드;
   
    SELECT @테이블명 = 'Pay_'+@보험사명;
   /************************************************************************
     보험사명이 실제 Target Table 명이 상이할 수 있으므로 조정작업(끝) 
   *************************************************************************/

 
   --1.보험사 자료 저장
   SELECT @SQL01 =  ' INSERT INTO #수입수수료(업적년월, 점포코드, 항목구분코드, 항목코드, 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 금액, 지급율, FP금액, FP지급율, 비고) '
   SELECT @SQL02 =  ' SELECT A.업적년월, A.점포코드, A.항목구분코드, A.항목코드, A.증권번호, A.회차, A.계약관리자, A.계약구분정보, A.계약상세정보, A.금액, A.지급율, A.FP금액, A.FP지급율, A.비고'   
   SELECT @SQL03 =  '   FROM '+@테이블명+' A (NOLOCK) '  
   SELECT @SQL04 =  '  WHERE A.업적년월 = '''+ @업적년월 +'''  '
   SELECT @SQL04 =  @SQL04 + ' AND REPLACE(A.증권번호,''-'','''') = '''+ @증권번호 +''' '
   SELECT @SQL04 =  @SQL04 + ' AND A.회차 = ' +Convert(varchar(5),@납입회차)
   SELECT @SQL04 =  @SQL04 + ' AND A.계약관리자 = '''+ @계약관리자 +''' '
   SELECT @SQL04 =  @SQL04 + ' AND A.계약구분정보 = '''+ @계약구분정보 +''' '
   SELECT @SQL04 =  @SQL04 + ' AND A.항목구분코드 <> ''C01'' '  --실적 제외

   --select(@SQL01+@SQL02+@SQL03+@SQL04);
   EXEC(@SQL01+@SQL02+@SQL03+@SQL04);

   --2.최종결과 조회
   SELECT A.업적년월, A.점포코드, A.항목구분코드, A.항목코드, A.증권번호, A.회차, A.계약관리자, A.계약구분정보, A.계약상세정보, A.금액, A.지급율, A.FP금액, A.FP지급율, A.비고,
          B.INITEMNM AS 항목구분명, C.NM_CODE AS 계약구분명,
		  D.사원명, D.점포명, D.본부, D.본부명, D.지사, D.지사명, D.지점, D.지점명, D.팀, D.팀명
     FROM #수입수수료 A
	      INNER JOIN IS_INCOMEITEMCODE B (NOLOCK) ON A.항목구분코드 = B.INITEMGBCD AND A.항목코드 = B.INITEMCD AND ISRCORPCD = @보험사코드
		  INNER JOIN SY_HRCODE C (NOLOCK) ON A.계약구분정보 = C.CD_CODE AND CL_CODE = 'IS74'
		  LEFT OUTER JOIN 사원점포변경이력_시점별V D (NOLOCK) ON A.계약관리자 = D.사원코드 AND A.업적년월 BETWEEN LEFT(D.시작년월,6) AND LEFT(D.종료년월,6)
    WHERE A.회차 = @납입회차
    ORDER BY A.업적년월, A.항목구분코드, A.항목코드
END

