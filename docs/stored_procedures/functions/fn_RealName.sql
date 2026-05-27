-- Type: SQL_SCALAR_FUNCTION

-----------------------------------------------------------------------------------------------------------  
--  한글 이름에서 뒤에 숫자와 영문을 제거하는 함수   
  
--  한글 중복 이름을 뒤에 숫자, 영문을 붙이는 경우 실제 이름을 가져오기 위해 사용  
--  예: SELECT 데이터베이스명.소유자명.fn_RealName('홍길동1') --> '홍길동'  
-----------------------------------------------------------------------------------------------------------  
create FUNCTION  [dbo].[fn_RealName]   
(  
    @iName  VARCHAR(50)   
)  
RETURNS  VARCHAR(50)   
AS  
BEGIN  
    DECLARE @iChar    VARCHAR(1)  
    DECLARE @iRealName  VARCHAR(50)  
  
    SELECT @iRealName = @iName  
  
    SELECT @iChar = SUBSTRING(@iName,LEN(@iName),1)  
    IF (@iChar BETWEEN '0' AND '9') OR (@iChar BETWEEN 'a' AND 'z') OR (@iChar BETWEEN 'A' AND 'Z')  
    BEGIN  
        SELECT @iRealName = SUBSTRING(@iName,1,LEN(@iName)-1)  
    END  
  
    RETURN  @iRealName  
END   
