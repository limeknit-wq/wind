-- Type: SQL_SCALAR_FUNCTION

/***************************************************************
-- 작성일	:	2016.03.21
-- 작성자	:	B.S.H
-- 설명		:	[원수사별소득정산항목_계산식] 테이블을 참조하여 SQL문 반환

-- 변경이력	:	
   1.한화생명(ISR107) 정산작업에서 [RAW_한화생명_환수수수료] 를 참조해서 계산할때 회차는  [RAW_한화생명_환수업적] 테이블의 회차를 반영해야 함
     (※2016.05.13 김선숙 대리 요청)

-- 참고사항	: 
   1.@구분 
        -.01 : 단순작업(조건절 포함 : 테이블 1개 이상 사용)
		-.05 : 테이블 없는 작업 (성적 * 지급율) -> 기존 자료를 이용해서 계산함.
		-.09 : SP실행

-- select dbo.UFN_소득정산항목_단순쿼리_TEST('ISR105', 'C01', '106', 4, '201602','0000000001')

-- Drop FUNCTION UFN_소득정산항목_단순쿼리_TEST
***************************************************************/

 CREATE FUNCTION [dbo].[UFN_소득정산항목_단순쿼리_TEST] (
 @보험사코드	AS  VARCHAR(10), 
 @항목구분코드	AS	VARCHAR(10),
 @항목코드		AS	VARCHAR(10),
 @일련번호      AS	bigint,
 @업적년월      AS	VARCHAR(6),
 @점포코드      AS	VARCHAR(10)
)
RETURNS VARCHAR(7000)

AS
 
BEGIN

DECLARE
 @ICNT              INT,
 @CRATE01           FLOAT,
 @CRATE02           FLOAT,
 @CRATE03           FLOAT,
 @CRATE04           FLOAT,
 @적용지급율01      VARCHAR(10),  --지급율01
 @적용지급율02      VARCHAR(10),  --지급율02
 @적용지급율03      VARCHAR(10),  --지급율03
 @적용지급율04      VARCHAR(10),  --지급율04 (원수사별 고정 지급율)
			        
 @칼럼01            VARCHAR(1000) = '', --1번 SQL 
 @칼럼부호          VARCHAR(1),   --부호
 @테이블명          VARCHAR(100), 
 @원장명            VARCHAR(100), 
 @조건01            VARCHAR(1000) = '', 
 @조건02            VARCHAR(1000) = '',
 @계산식            VARCHAR(1000) = '',
 @SP명              VARCHAR(1000) = '',

 @SEL00             VARCHAR(1000) = '',
 @SEL01             VARCHAR(1000) = '',
 @SEL02             VARCHAR(1000) = '',
 @SEL03             VARCHAR(1000) = '',
 @TBL01             VARCHAR(1000) = '',
 @WHERE01           VARCHAR(1000) = '',
 @WHERE02           VARCHAR(1000) = '',
 @WHERE03           VARCHAR(1000) = ''

    --0.DEFAULT VALUE
    SELECT @CRATE01 = 1, @CRATE02 = 1, @CRATE03 = 1, @CRATE04 = 1

    --1.계산식 조회
	----------------------------------------------------------------------//시작
    SELECT @칼럼01       = LTRIM(RTRIM(칼럼01)), 
	       @적용지급율01 = LTRIM(RTRIM(적용지급율01)), 
		   @적용지급율02 = LTRIM(RTRIM(적용지급율02)), 
		   @적용지급율03 = LTRIM(RTRIM(적용지급율03)),
		   @적용지급율04 = LTRIM(RTRIM(적용지급율04)),
	       @칼럼부호     = LTRIM(RTRIM(칼럼부호)), 
	       @테이블명     = LTRIM(RTRIM(테이블명)), 
           @조건01       = LTRIM(RTRIM(조건01)), 
	       @조건02       = LTRIM(RTRIM(조건02)), 
           @계산식       = LTRIM(RTRIM(계산식)),
	       @SP명         = LTRIM(RTRIM(SP명))
      FROM 원수사별소득정산항목_계산식 (NOLOCK)
     WHERE 보험사코드   = @보험사코드
       AND 항목구분코드 = @항목구분코드 
       AND 항목코드     = @항목코드       
	   AND 일련번호     = @일련번호
    ----------------------------------------------------------------------//끝

	--1-1.테이블명에서 실제 원장명 조회
	-- TABLE NAMING RULE : RAW_보험사명_원장명
	----------------------------------------------------------------------//시작
	--DEFAULT VALUE
	SET @원장명 = @테이블명;

	--원장명 설정
	SELECT @원장명 = VAL1 FROM dbo.FN_SPLIT(@테이블명,'_') WHERE POS = 3
	----------------------------------------------------------------------//끝

    --2.지급율 설정 및 계산
    ----------------------------------------------------------------------//시작
    IF @적용지급율01 <> ''
    BEGIN                
		 IF EXISTS( SELECT	'X'
                      FROM	IS_INCOMERESULT (NOLOCK)
                     WHERE	ACCYYMM		= @업적년월
                       AND	CD_COMPANY	= '0000000001'
                       AND	ISRCORPCD	= @보험사코드
                       AND	INITEMGBCD	= 'C01'
                       AND	INITEMCD	= SUBSTRING(@적용지급율01,4,3))
         BEGIN
              SELECT @CRATE01 = ISNULL(CONTACTAMT, 0)
                FROM IS_INCOMERESULT (NOLOCK)
               WHERE ACCYYMM	= @업적년월
                 AND CD_COMPANY	= '0000000001'
                 AND ISRCORPCD	= @보험사코드
                 AND INITEMGBCD	= 'C01'
                 AND INITEMCD	= SUBSTRING(@적용지급율01,4,3)
		 END
		 ELSE
		 BEGIN
		      SET @CRATE01 = 0
		 END             
    END
    IF @적용지급율02 <> ''
    BEGIN                
		 IF EXISTS( SELECT	'X'
                      FROM	IS_INCOMERESULT (NOLOCK)
                     WHERE	ACCYYMM		= @업적년월
                       AND	CD_COMPANY	= '0000000001'
                       AND	ISRCORPCD	= @보험사코드
                       AND	INITEMGBCD	= 'C01'
                       AND	INITEMCD	= SUBSTRING(@적용지급율02,4,3))
         BEGIN
              SELECT @CRATE02 = ISNULL(CONTACTAMT, 0)
                FROM IS_INCOMERESULT (NOLOCK)
               WHERE ACCYYMM	= @업적년월
                 AND CD_COMPANY	= '0000000001'
                 AND ISRCORPCD	= @보험사코드
                 AND INITEMGBCD	= 'C01'
                 AND INITEMCD	= SUBSTRING(@적용지급율02,4,3)
		 END
		 ELSE
		 BEGIN
		      SET @CRATE02 = 0
		 END               
    END
    IF @적용지급율03 <> ''
    BEGIN                
		 IF EXISTS( SELECT	'X'
                      FROM	IS_INCOMERESULT (NOLOCK)
                     WHERE	ACCYYMM		= @업적년월
                       AND	CD_COMPANY	= '0000000001'
                       AND	ISRCORPCD	= @보험사코드
                       AND	INITEMGBCD	= 'C01'
                       AND	INITEMCD	= SUBSTRING(@적용지급율03,4,3))
         BEGIN
              SELECT @CRATE03 = ISNULL(CONTACTAMT, 0)
                FROM IS_INCOMERESULT (NOLOCK)
               WHERE ACCYYMM	= @업적년월
                 AND CD_COMPANY	= '0000000001'
                 AND ISRCORPCD	= @보험사코드
                 AND INITEMGBCD	= 'C01'
                 AND INITEMCD	= SUBSTRING(@적용지급율03,4,3)
		 END
		 ELSE
		 BEGIN
		      SET @CRATE03 = 0
		 END            
    END
    IF @적용지급율04 <> ''  --(원수사별 고정 지급율)
    BEGIN                
         SELECT	@CRATE04 = CONVERT(INT, @적용지급율04) /100.            
    END
    ----------------------------------------------------------------------//끝

    --3.쿼리문 생성
    --1.한화생명(ISR107) 정산작업에서 [RAW_한화생명_환수수수료] 를 참조해서 계산할때 회차는  [RAW_한화생명_환수업적] 테이블의 회차를 반영해야 함
    --     (※2016.05.13 김선숙 대리 요청)
	----------------------------------------------------------------------//시작
	IF (@테이블명 <> 'RAW_한화생명_환수수수료')
	BEGIN
  	     SET @SEL00   = 'INSERT #임시 (점포코드, 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 비고, 금액) '  --공통값           
  	     SET @SEL01   = 'SELECT 점포코드, ISNULL(증권번호,''''), ISNULL(회차,0), ISNULL(계약관리자,''''), ISNULL(계약구분정보,''''), ISNULL(계약상세정보,''''), ' + ''''+ @원장명 + ''', '
		 --SET @SEL02   =  (CASE WHEN @칼럼01 <> '' THEN @칼럼01 ELSE '0' END) + (CASE WHEN @칼럼부호 = '-' THEN '* -1' ELSE '* 1' END)
  	     SET @SEL02   =  (CASE WHEN @칼럼01 <> '' THEN 'FLOOR(' +@칼럼01 +')' ELSE '0' END) + (CASE WHEN @칼럼부호 = '-' THEN '* -1' ELSE '* 1' END)
	     IF (@CRATE01 <> 1)  SET @SEL02 = @SEL02 + '*' + '(' + CONVERT(VARCHAR(20),@CRATE01) + ')'  --지급율1
         IF (@CRATE02 <> 1)  SET @SEL02 = @SEL02 + '*' + '(' + CONVERT(VARCHAR(20),@CRATE02) + ')'  --지급율2
	     IF (@CRATE03 <> 1)  SET @SEL02 = @SEL02 + '*' + '(' + CONVERT(VARCHAR(20),@CRATE03) + ')'  --지급율3
	     IF (@CRATE04 <> 1)  SET @SEL02 = @SEL02 + '*' + '(' + CONVERT(VARCHAR(20),@CRATE04) + ')'  --지급율4
	     
         SET @TBL01   = '  FROM ' + @테이블명 + ' (NOLOCK)'
  	     SET @WHERE01 = ' WHERE 업적년월 = '''+@업적년월 +'''' 
  	     SET @WHERE01 = @WHERE01 + ' AND 증권번호 <> ''합계''' 
	     SET @WHERE01 = @WHERE01 + ' AND 증권번호 <> ''계''' 
	     
  	     IF (@점포코드 <> 'AAAA') AND (@점포코드 <> '0000000001')
  	       SET @WHERE01 = @WHERE01 + ' AND 점포코드 = '''+@점포코드+''''
  	     
  	     --조건절 추가
  	     SET @WHERE02  =  (CASE WHEN @조건01 <> '' THEN ' AND '+ '( '+ @조건01 +' )' ELSE ' ' END) 
  	     SET @WHERE03  =  (CASE WHEN @조건02 <> '' then ' AND '+ '( '+ @조건02 +' )' ELSE ' ' END)
	END
	ELSE IF (@테이블명 = 'RAW_한화생명_환수수수료')
	BEGIN
  	     SET @SEL00   = 'INSERT #임시 (점포코드, 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 비고, 금액) '  --공통값           
  	     SET @SEL01   = 'SELECT AA.점포코드, ISNULL(AA.증권번호,''''), ISNULL(BB.회차,0), ISNULL(AA.계약관리자,''''), ISNULL(AA.계약구분정보,''''), ISNULL(AA.계약상세정보,''''), ' + ''''+ @원장명 + ''', '
  	     --SET @SEL02   =  (CASE WHEN @칼럼01 <> '' THEN @칼럼01 ELSE '0' END) + (CASE WHEN @칼럼부호 = '-' THEN '* -1' ELSE '* 1' END)
		 SET @SEL02   =  (CASE WHEN @칼럼01 <> '' THEN 'FLOOR(' + @칼럼01 +')' ELSE '0' END) + (CASE WHEN @칼럼부호 = '-' THEN '* -1' ELSE '* 1' END)
	     IF (@CRATE01 <> 1)  SET @SEL02 = @SEL02 + '*' + '(' + CONVERT(VARCHAR(20),@CRATE01) + ')'  --지급율1
         IF (@CRATE02 <> 1)  SET @SEL02 = @SEL02 + '*' + '(' + CONVERT(VARCHAR(20),@CRATE02) + ')'  --지급율2
	     IF (@CRATE03 <> 1)  SET @SEL02 = @SEL02 + '*' + '(' + CONVERT(VARCHAR(20),@CRATE03) + ')'  --지급율3
	     IF (@CRATE04 <> 1)  SET @SEL02 = @SEL02 + '*' + '(' + CONVERT(VARCHAR(20),@CRATE04) + ')'  --지급율4
	     
         SET @TBL01   =         '  FROM ' + @테이블명 + ' AA (NOLOCK)'
		 SET @TBL01   = @TBL01+ '  LEFT OUTER JOIN RAW_한화생명_환수업적 BB (NOLOCK) ON AA.업적년월 = BB.업적년월 and AA.증권번호 = BB.증권번호 '
  	     SET @WHERE01 = ' WHERE AA.업적년월 = '''+@업적년월 +'''' 
  	     SET @WHERE01 = @WHERE01 + ' AND AA.증권번호 <> ''합계''' 
	     SET @WHERE01 = @WHERE01 + ' AND AA.증권번호 <> ''계''' 
	     
  	     IF (@점포코드 <> 'AAAA') AND (@점포코드 <> '0000000001')
  	       SET @WHERE01 = @WHERE01 + ' AND AA.점포코드 = '''+@점포코드+''''
  	     
  	     --조건절 추가
  	     SET @WHERE02  =  (CASE WHEN @조건01 <> '' THEN ' AND '+ '( '+ REPLACE(REPLACE(@조건01,'감소구분코드','AA.감소구분코드'),'선지급여부','AA.선지급여부') +' )' ELSE ' ' END) 
  	     SET @WHERE03  =  (CASE WHEN @조건02 <> '' then ' AND '+ '( '+ REPLACE(REPLACE(@조건02,'감소구분코드','AA.감소구분코드'),'선지급여부','AA.선지급여부') +' )' ELSE ' ' END)
	END
	----------------------------------------------------------------------//끝

    RETURN (@SEL00+@SEL01+@SEL02+@TBL01+@WHERE01+@WHERE02+@WHERE03);

END


