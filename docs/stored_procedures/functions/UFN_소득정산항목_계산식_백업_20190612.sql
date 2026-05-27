-- Type: SQL_SCALAR_FUNCTION


/***************************************************************
-- 작성일	:	2016.03.21
-- 작성자	:	B.S.H
-- 설명		:	[원수사별소득정산항목_계산식] 테이블을 참조하여 SQL문 반환

-- 변경이력	:	
-- 참고사항	: 
   1.@구분 
        -.01 : 단순작업(조건절 포함 : 테이블 1개 이상 사용)
		-.05 : 테이블 없는 작업 (성적 * 지급율) -> 기존 자료를 이용해서 계산함.
		-.09 : SP실행

-- select dbo.UFN_소득정산항목_계산식_백업_20190612('ISR105', 'KDB생명', 'C01', '111', '+','201610','0000000001','C02', '306', 45)

-- Drop FUNCTION UFN_소득정산항목_계산식_백업_20190612
***************************************************************/

 CREATE FUNCTION [dbo].[UFN_소득정산항목_계산식_백업_20190612] (
 @보험사코드	    AS  VARCHAR(10), 
 @보험사명	        AS  VARCHAR(20), 
 @작업항목구분코드	AS	VARCHAR(10),  --계산식에 포함된 항목구분코드
 @작업항목코드		AS	VARCHAR(10),  --계산식에 포함된 항목코드 
 @칼럼부호          AS	VARCHAR(1),   --계산식에 포함된 부호
 @업적년월          AS	VARCHAR(6),
 @점포코드          AS	VARCHAR(10), 
 @항목구분코드	    AS	VARCHAR(10),  --실제 계산해야 하는 항목구분코드(지급율 참고용)
 @항목코드		    AS	VARCHAR(10),  --실제 계산해야 하는 항목코드(지급율 참고용)
 @일련번호          AS	bigint        --실제 계산해야 하는 항목코드(지급율 참고용)
)
RETURNS VARCHAR(7000)

AS
 
BEGIN

DECLARE
 @ICNT              INT,
 @CRATE01           FLOAT = 0,
 @CRATE02           FLOAT = 0,
 @CRATE03           FLOAT = 0,
 @CRATE04           FLOAT = 0,
 @적용지급율01      VARCHAR(10),  --지급율01
 @적용지급율02      VARCHAR(10),  --지급율02
 @적용지급율03      VARCHAR(10),  --지급율03
 @적용지급율04      VARCHAR(10),  --지급율04 (원수사별 고정 지급율)
 		        
 @칼럼01            VARCHAR(1000) = '', --1번 SQL 
 --@칼럼부호          VARCHAR(1),         --부호
 @테이블명          VARCHAR(100), 
 @조건01            VARCHAR(1000) = '', 
 @조건02            VARCHAR(1000) = '',
 @계산식            VARCHAR(1000) = '',
 @SP명              VARCHAR(1000) = '',

 @SEL00             VARCHAR(1000) = '',
 @SEL01             VARCHAR(1000) = '',
 @SEL02             VARCHAR(1000) = '',
 @TBL01             VARCHAR(100)  = '',
 @WHERE01           VARCHAR(1000) = '',
 @WHERE02           VARCHAR(1000) = '',
 @WHERE03           VARCHAR(1000) = ''

    --0.DEFAULT VALUE
    SELECT @CRATE01 = 1, @CRATE02 = 1, @CRATE03 = 1, @CRATE04 = 1

    --1.계산식 조회
	----------------------------------------------------------------------//시작
    SELECT @적용지급율01 = LTRIM(RTRIM(적용지급율01)), 
		   @적용지급율02 = LTRIM(RTRIM(적용지급율02)), 
		   @적용지급율03 = LTRIM(RTRIM(적용지급율03)),
		   @적용지급율04 = LTRIM(RTRIM(적용지급율04)),
           @계산식       = LTRIM(RTRIM(계산식))
      FROM 원수사별소득정산항목_계산식 (NOLOCK)
     WHERE 보험사코드   = @보험사코드
       AND 항목구분코드 = @항목구분코드 
       AND 항목코드     = @항목코드       
	   AND 일련번호     = @일련번호
    ----------------------------------------------------------------------//끝

    --2.지급율 설정 및 계산
    ----------------------------------------------------------------------//시작
    IF @적용지급율01 <> ''
    BEGIN      
		 IF EXISTS( SELECT	'X'
                      FROM	IS_INCOMERESULT (NOLOCK)
                     WHERE	ACCYYMM		= @업적년월		
                       AND	CD_COMPANY	= @점포코드--'0000000001'
                       AND	ISRCORPCD	= @보험사코드
                       AND	INITEMGBCD	= 'C01'
                       AND	INITEMCD	= SUBSTRING(@적용지급율01,4,3))
         BEGIN
              SELECT @CRATE01 = ISNULL(CONTACTAMT, 0)
                FROM IS_INCOMERESULT (NOLOCK)
               WHERE ACCYYMM	= @업적년월		
                 AND CD_COMPANY	= @점포코드--IN ('AAAA','0000000001')
                 AND ISRCORPCD	= @보험사코드
                 AND INITEMGBCD	= 'C01'
                 AND INITEMCD	= SUBSTRING(@적용지급율01,4,3)
		 END
		 ELSE
		 BEGIN
		      --SET @CRATE01 = 0
              SELECT @CRATE01 = ISNULL(CONTACTAMT, 0)
                FROM IS_INCOMERESULT (NOLOCK)
               WHERE ACCYYMM	= @업적년월		
                 AND CD_COMPANY	= '0000000001'
                 AND ISRCORPCD	= @보험사코드
                 AND INITEMGBCD	= 'C01'
                 AND INITEMCD	= SUBSTRING(@적용지급율01,4,3)
		 END
    END

    IF @적용지급율02 <> ''
    BEGIN
		 IF EXISTS( SELECT	'X'
                      FROM	IS_INCOMERESULT (NOLOCK)
                     WHERE	ACCYYMM		= @업적년월		
                       AND	CD_COMPANY	= @점포코드 --'0000000001'
                       AND	ISRCORPCD	= @보험사코드
                       AND	INITEMGBCD	= 'C01'
                       AND	INITEMCD	= SUBSTRING(@적용지급율02,4,3))
         BEGIN
              SELECT @CRATE02 = ISNULL(CONTACTAMT, 0)
                FROM IS_INCOMERESULT (NOLOCK)
               WHERE ACCYYMM	= @업적년월		
                 AND CD_COMPANY	= @점포코드 --'0000000001'
                 AND ISRCORPCD	= @보험사코드
                 AND INITEMGBCD	= 'C01'
                 AND INITEMCD	= SUBSTRING(@적용지급율02,4,3)
		 END
		 ELSE
		 BEGIN
		      --SET @CRATE02 = 0
              SELECT @CRATE02 = ISNULL(CONTACTAMT, 0)
                FROM IS_INCOMERESULT (NOLOCK)
               WHERE ACCYYMM	= @업적년월		
                 AND CD_COMPANY	= '0000000001'
                 AND ISRCORPCD	= @보험사코드
                 AND INITEMGBCD	= 'C01'
                 AND INITEMCD	= SUBSTRING(@적용지급율02,4,3)
		 END
    END

    IF @적용지급율03 <> ''
    BEGIN  
		 IF EXISTS( SELECT	'X'
                      FROM	IS_INCOMERESULT (NOLOCK)
                     WHERE	ACCYYMM		= @업적년월		
                       AND	CD_COMPANY	= @점포코드 --'0000000001'
                       AND	ISRCORPCD	= @보험사코드
                       AND	INITEMGBCD	= 'C01'
                       AND	INITEMCD	= SUBSTRING(@적용지급율03,4,3))
         BEGIN
              SELECT @CRATE03 = ISNULL(CONTACTAMT, 0)
                FROM IS_INCOMERESULT (NOLOCK)
               WHERE ACCYYMM	= @업적년월		
                 AND CD_COMPANY	= @점포코드 --'0000000001'
                 AND ISRCORPCD	= @보험사코드
                 AND INITEMGBCD	= 'C01'
                 AND INITEMCD	= SUBSTRING(@적용지급율03,4,3)
		 END
		 ELSE
		 BEGIN
		      --SET @CRATE03 = 0
              SELECT @CRATE03 = ISNULL(CONTACTAMT, 0)
                FROM IS_INCOMERESULT (NOLOCK)
               WHERE ACCYYMM	= @업적년월		
                 AND CD_COMPANY	= '0000000001'
                 AND ISRCORPCD	= @보험사코드
                 AND INITEMGBCD	= 'C01'
                 AND INITEMCD	= SUBSTRING(@적용지급율03,4,3)
		 END
    END
    IF @적용지급율04 <> ''  --(원수사별 고정 지급율)
    BEGIN                
         SELECT	@CRATE04 = CONVERT(INT, @적용지급율04) /100.            
    END
    ----------------------------------------------------------------------//끝
			   	   
    --3.쿼리문 생성
	----------------------------------------------------------------------//시작
  	SET @SEL00   = 'INSERT #임시 (점포코드, 증권번호, 회차, 계약관리자, 계약구분정보, 계약상세정보, 비고, 금액) '  --공통값           
  	SET @SEL01   = 'SELECT 점포코드, 증권번호, ISNULL(회차,0), ISNULL(계약관리자,''''), ISNULL(계약구분정보,''''), ISNULL(계약상세정보,''''), ISNULL(비고,''''), '   
	SET @SEL02   =        '금액 ' + (CASE WHEN @칼럼부호 = '-' THEN '* -1' ELSE '* 1' END) 	
	
	IF (@CRATE01 <> 1) SET @SEL02   =  @SEL02 + '*' + '(' + CONVERT(VARCHAR(20),@CRATE01) + ')'  --지급율1
    IF (@CRATE01 <> 1) SET @SEL02   =  @SEL02 + '*' + '(' + CONVERT(VARCHAR(20),@CRATE02) + ')'  --지급율2
	IF (@CRATE01 <> 1) SET @SEL02   =  @SEL02 + '*' + '(' + CONVERT(VARCHAR(20),@CRATE03) + ')'  --지급율3
	IF (@CRATE04 <> 1) SET @SEL02   =  @SEL02 + '*' + '(' + CONVERT(VARCHAR(20),@CRATE04) + ')'  --지급율4

	--보험사별/수수료항목별 절사처리
	------------------------------------------------------------------------------------------------------------//시작
	--1.천단위절사
	--2.백단위절사
	--3.십단위절사

	--4.원단위절사
	SET @SEL02 = 'ROUND(' + @SEL02 + ',0,1)'	
	------------------------------------------------------------------------------------------------------------//끝

	--TABLE NAME
  	SET @테이블명 = 'Pay_'+@보험사명 +' (NOLOCK) '
    SET @TBL01   = '  FROM ' + @테이블명	
  	SET @WHERE01 = ' WHERE 업적년월 = '''+@업적년월 +'''' 
  	
  	IF (@점포코드 <> 'AAAA') AND (@점포코드 <> '0000000001')
  	  SET @WHERE01 = @WHERE01 + ' AND 점포코드 = '''+@점포코드+''''
  	
	SET @WHERE01 = @WHERE01 + ' AND 항목구분코드 = ''' + @작업항목구분코드 + ''''
	SET @WHERE01 = @WHERE01 + ' AND 항목코드     = ''' + @작업항목코드 + ''''

  	--조건절 추가
  	SET @WHERE02  =  (CASE WHEN @조건01 <> '' THEN ' AND '+ @조건01 ELSE ' ' END) 
  	SET @WHERE03  =  (CASE WHEN @조건02 <> '' then ' AND '+ @조건02 ELSE ' ' END)
	----------------------------------------------------------------------//끝

    RETURN (@SEL00+@SEL01+@SEL02+@TBL01+@WHERE01+@WHERE02+@WHERE03);

END



