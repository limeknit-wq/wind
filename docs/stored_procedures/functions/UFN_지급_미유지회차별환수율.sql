-- Type: SQL_SCALAR_FUNCTION



/*************************************************************
                UFN_지급_미유지회차별환수율

 --내용 : 커미션 미유지 회차별 환수율 조회
 --1.2019.04.16 백성흠

 -- select dbo.UFN_지급_미유지회차별환수율('0000000001','ISR112','0012131682',23)
 *************************************************************/
CREATE FUNCTION [dbo].[UFN_지급_미유지회차별환수율](
  @회사코드		VARCHAR(10)
 ,@보험사코드   VARCHAR(10)
 ,@증권번호     VARCHAR(50)
 ,@회차         INT
 
)
RETURNS FLOAT
--RETURNS VARCHAR(100)  --검증할때 사용함
AS
BEGIN

	DECLARE @n환수율   FLOAT = 0
		   ,@계약일자  VARCHAR(8) = ''
		   ,@보종코드  VARCHAR(20) = ''

	/**********************************************************************************************
	                            1. 기초정보 설정 (시작)
	***********************************************************************************************/
	SELECT @계약일자 = 계약일자, @보종코드 = ISNULL(보종코드,'')
	  FROM 계약마스터 (NOLOCK) 
	 WHERE 증권번호 = @증권번호 AND 보험사코드 = @보험사코드;

    --보종코드 없을 경우 '생종' 설정
    IF ISNULL(@보종코드,'') = '' SET @보종코드 = '생종';
	/**********************************************************************************************
	                            1. 기초정보 설정 (끝)
	***********************************************************************************************/


	/**********************************************************************************************
	                            2. 미유지 회차별 환수율 설정 (시작)
	***********************************************************************************************/
   SELECT @n환수율 =  
				        (CASE @회차 + 1  
					    	  WHEN 1  THEN RATE01 WHEN 2  THEN RATE02 WHEN 3  THEN RATE03 WHEN 4  THEN RATE04 WHEN 5  THEN RATE05
					    	  WHEN 6  THEN RATE06 WHEN 7  THEN RATE07 WHEN 8  THEN RATE08 WHEN 9  THEN RATE09 WHEN 10 THEN RATE10
					    	  WHEN 11 THEN RATE11 WHEN 12 THEN RATE12 WHEN 13 THEN RATE13 WHEN 14 THEN RATE14 WHEN 15 THEN RATE15
					    	  WHEN 16 THEN RATE16 WHEN 17 THEN RATE17 WHEN 18 THEN RATE18 WHEN 19 THEN RATE19 WHEN 20 THEN RATE20
					    	  WHEN 21 THEN RATE21 WHEN 22 THEN RATE22 WHEN 23 THEN RATE23 WHEN 24 THEN RATE24 WHEN 25 THEN RATE25
					    	  WHEN 26 THEN RATE26 WHEN 27 THEN RATE27 WHEN 28 THEN RATE28 WHEN 29 THEN RATE29 WHEN 30 THEN RATE30
					    	  WHEN 31 THEN RATE31 WHEN 32 THEN RATE32 WHEN 33 THEN RATE33 WHEN 34 THEN RATE34 WHEN 35 THEN RATE35
					    	  WHEN 36 THEN RATE36
					    	  ELSE 0 
					          END)
	 FROM FAV5_RETURNRATE_TABLE_F30 (NOLOCK)
    WHERE CD_DEPT   = @회사코드	
	  AND ISRCORPCD = @보험사코드
	  AND 보종코드  = @보종코드
	  AND LEFT(@계약일자,6) BETWEEN 적용년월시작 AND 적용년월종료
	/**********************************************************************************************
	                            2. 미유지 회차별 환수율설정 (끝)
	***********************************************************************************************/

	/*
	--검증용
	return '2:'+'규정번호 : '+convert(varchar,@SEQ) + ' /총지급회차 : '+convert(varchar,@n총지급회차) + ' /선지급월 : '+convert(varchar,@n선지급월)
	           + ' /지급율 : '+convert(varchar,@n유지지급율)
    */
	

	RETURN @n환수율;
END


