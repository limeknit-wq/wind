-- Type: SQL_SCALAR_FUNCTION

/***************************************************************
-- 작성일	:	2016.02.25
-- 작성자	:	B.S.H
-- 설명		:	실제 테이블에서 사용하는 칼럼명을 반환

-- 변경이력	:	
-- 참고사항	: [보험사코드, 항목구분코드, 항목코드]값을 받아서
              실제 테이블에서 사용하는 칼럼명을 반환

-- EXEC
declare @칼럼명 varchar(100)
select @칼럼명 = dbo.UFN_칼럼명조회('ISR101', 'C02', '101')
select @칼럼명 칼럼명

-- Drop FUNCTION UFN_칼럼명조회
***************************************************************/

CREATE FUNCTION [dbo].[UFN_칼럼명조회]

(
 @보험사코드	AS  NVARCHAR(10), 
 @항목구분코드	AS	NVARCHAR(20),
 @항목코드		AS	NVARCHAR(20)
)
RETURNS VARCHAR(100)

AS
 
BEGIN

    DECLARE @RTN_VAL  AS VARCHAR(100) = '',
	        @보험사명 AS NVARCHAR(30) = '',
            @테이블명 AS NVARCHAR(30) = ''

    --보험사코드, 보험사명 설정
    ---------------------------------------------------------------------//START
    --1.보험사명 설정
    SET @보험사명 = (SELECT LTRIM(RTRIM(STR_RELATION10)) from SY_HRCODE WHERE CD_CODE <> '*' AND CL_CODE = 'IS01' AND CD_CODE = @보험사코드)
    
    --2.보험사별 테이블명 설정 (※명명규칙 = Pay_보험사명)
    SET @테이블명 = 'Pay_'+@보험사명;
    ---------------------------------------------------------------------//END
		
	--실제 테이블에서 사용하는 칼럼명 조회
    SELECT @RTN_VAL = LTRIM(RTRIM(a.name))
      FROM sys.columns a, sysobjects b 
     WHERE a.object_id = b.id         
       and b.name = @테이블명
       --and a.user_type_id = 108        
	   and SUBSTRING(a.name,1,3) = @항목구분코드
	   and SUBSTRING(a.name,5,3) = @항목코드
	   

    RETURN @RTN_VAL;

END



