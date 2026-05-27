
/********************************************************************************
                 수수료규정등록(표준) 화면에서 사용하는 SP

--1.사용 화면 : 수수료규정등록(표준) : PayAdjRateRegF.xfdl
--2.내용      : 사업단별 LOCAL TABLE에 저장된 자료 조회 (초회지급율 계산)
--3.참고사항
			
-- exec P_보험사별지급율항목_초회지급율계산 '200001','0000000004','ISR101',N'구분1','FC'

declare @결과 NUMERIC(18,3) = 0 

 exec P_보험사별지급율항목_초회지급율계산 '200001','0000000004','ISR101','구분1','FC',@결과 OUTPUT

 select @결과
********************************************************************************/

CREATE procedure [dbo].[P_보험사별지급율항목_초회지급율계산]	
	@마감일자   VARCHAR(8)  = ''
	,@본부코드	VARCHAR(10) = ''	
	,@보험사코드	VARCHAR(10) = ''
	,@상품구분	VARCHAR(20) = ''
	,@구분	    VARCHAR(20) = ''   --FC/관리자
	 ,@결과		NUMERIC(18,3) = 0 OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

   DECLARE @테이블명     VARCHAR(50)   = '',
		   @n보험사명    VARCHAR(100)  = '',
		   @본문         VARCHAR(1000) = '',
		   @필드명       VARCHAR(1000) = '',
           @마감시작일자 VARCHAR(8)    = '',
		   @VI율         VARCHAR(50)   = '' --교보생명(isr101) VI
    
    CREATE TABLE #TMP_결과(
        결과값 NUMERIC(18,3)
    )

    --구분 : FC/관리자
    IF @구분 = 'null' SET @구분 = 'FC';

    --마감시작일자 계산
	SELECT @마감시작일자 = LEFT(@마감일자,6);

	--보험사코드로 보험사명 조회
	SELECT @n보험사명 = LTRIM(RTRIM(STR_RELATION5)) FROM sy_hrcode (NOLOCK) WHERE CD_CODE = @보험사코드 and CL_CODE = 'is01';
	
	--테이블명 설정(Ex. Pay_교보생명_지급율항목)
	SET @테이블명 = 'Pay_'+@n보험사명 + '_지급율항목';


	-----------------------------------------------------------------//시작
    SELECT @본문 = 'SELECT '

    -- 테이블의 필드명
    DECLARE BB CURSOR FOR 
    SELECT a.name
      FROM sys.columns a, sysobjects b
     WHERE a.object_id = b.id
       AND a.user_type_id = 108  -- 필드타입 numeric 인것만
       AND b.name = @테이블명  
       AND a.name not in ('업적년월','본부코드','상품구분','구분','등록자','시스템일자','수정자','수정일자') 
         
    OPEN BB;   	     		  
    FETCH BB INTO  @필드명;
	     
    WHILE @@fetch_status <> -1
    BEGIN  
	     IF (@필드명 <> 'VI')
		 BEGIN
		      IF (@보험사코드 = 'ISR101' AND @필드명 = '성과') --교보생명 : [성과]인 경우 (VI*성과)
			  BEGIN	              
		           SELECT @본문 = @본문 + (CASE WHEN @본문 = 'SELECT ' THEN '' ELSE '+' END) + '('+ @VI율 + '*' + 'ISNULL(['+@필드명+'],0)' +')'		          
              END         
		      ELSE
		      BEGIN--신한생명의 불판가삭감인 경우 + 가 되어야 되기 때문에 신한생명을 제외한 보험사 설정 ※2018.04.23 정경윤 추가 
	               IF (@보험사코드 <> 'ISR111' AND @필드명 LIKE '%가삭감%' OR @필드명 = 'PC불판율')  --KB생명 : [PC불판율]인 경우 (PC * PC불판율)
		              SELECT @본문 = @본문 + (CASE WHEN @본문 = 'SELECT ' THEN '' ELSE '*' END) + 'ISNULL([' + @필드명 +'],0)/100.0'
		           ELSE
		              SELECT @본문 = @본문 + (CASE WHEN @본문 = 'SELECT ' THEN '' ELSE '+' END) + 'ISNULL([' + @필드명 + '],0)'
		      END
		 END
		 ELSE  --교보생명(00007) VI율 임시저장
		 BEGIN
		      SELECT @VI율 = @필드명 + '/100.0';
		 END

         FETCH BB INTO  @필드명;
	END
    	     
    CLOSE BB;
    DEALLOCATE BB;  	   
	-----------------------------------------------------------------//끝
	
	SET @본문 = @본문 + ' AS 결과값'
	--결과
    SELECT @본문 = @본문+' FROM '+@테이블명+' (NOLOCK) WHERE 업적년월 = '''+@마감시작일자+''' AND 본부코드 = '''+@본부코드+''' AND 상품구분 = '''+@상품구분+''' AND 구분 = '''+@구분+'''  '

    -- 2017-10-24 수정, 결과집합 무조건 리턴
--    SELECT @본문   
 EXEC('INSERT INTO #TMP_결과(결과값) SELECT ISNULL(RES.결과값,0) AS 결과값 FROM ('+@본문+') AS RES');
 
 -- 결과가 없는 경우 0 처리, 데이터가 없는 경우 결과집합이 반환되지 않음
 IF @@ROWCOUNT = 0
 BEGIN
     SELECT @결과 = 0 
 END
 
 SELECT @결과 = 결과값 FROM #TMP_결과
END
