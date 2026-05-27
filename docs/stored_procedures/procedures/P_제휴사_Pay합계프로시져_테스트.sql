

-- EXEC P_제휴사_Pay합계프로시져_테스트 '한화생명','202110'   
CREATE PROCEDURE [dbo].[P_제휴사_Pay합계프로시져_테스트]
	@테이블명	 VARCHAR(100)=''
	,@마감일자   varchar(10) =''
AS
BEGIN


	DECLARE @본문 VARCHAR(MAX), @파라메터 VARCHAR(2000), @필드명 VARCHAR(1000)

   
	SELECT @본문 = 'SELECT COUNT(*) CNT, '

	-- 테이블의 필드명
	--※ MEGA GA 사용 : 지급용_XXXXXX : 수입수수료는 제외(지급에서만 사용됨)
	DECLARE BB CURSOR FOR 
	SELECT 'SUM(['+A.NAME+']) '+A.NAME+','
	  FROM SYS.COLUMNS A, SYSOBJECTS B
	 WHERE A.OBJECT_ID = B.ID
	   AND A.USER_TYPE_ID = 108  -- 필드타입 NUMERIC 인것만
	   AND B.NAME = 'PAY_'+@테이블명  
	   AND A.NAME NOT IN ('보험료','환산보험료','일련번호','효율성적','DGAP') 
	   AND A.NAME NOT LIKE '지급용%'

	OPEN BB;
	     		  
	FETCH BB INTO  @필드명;
	     
	WHILE @@FETCH_STATUS <> -1
	BEGIN

	   SELECT @본문 = @본문 + @필드명;
	   FETCH BB INTO  @필드명;
	     
	END
	     
	CLOSE BB;
	DEALLOCATE BB;  	   


	SELECT @본문 = LEFT(@본문, LEN(@본문)-1)+' FROM PAY_'+@테이블명+'(NOLOCK) WHERE 업적년월 = '+@마감일자

	PRINT @본문
	--SELECT @본문   
	EXEC(@본문)



END 
