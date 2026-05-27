-- Type: SQL_SCALAR_FUNCTION

-- SELECT dbo.[F_공휴일제외_날자함수]('20190201', 3, 'Y') --포함
-- SELECT dbo.[F_공휴일제외_날자함수]('20190201', 3, 'N') --미포함
-- SELECT dbo.[F_공휴일제외_날자함수]('20190201', -3, 'Y') --포함
-- SELECT dbo.[F_공휴일제외_날자함수]('20190201', -3, 'N') --미포함

-- SELECT dbo.[F_공휴일제외_날자함수]('20190201', 5, 'Y') --포함
-- SELECT dbo.[F_공휴일제외_날자함수]('20190201', 5, 'N') --미포함
-- SELECT dbo.[F_공휴일제외_날자함수]('20190201', -5, 'Y') --포함
-- SELECT dbo.[F_공휴일제외_날자함수]('20190201', -5, 'N') --미포함


CREATE FUNCTION [dbo].[F_공휴일제외_날자함수_TEST] 
(	
  @일자				AS	VARCHAR(8)
  ,@일수			AS	INT
  ,@당일포함여부	AS VARCHAR(1)
)

RETURNS VARCHAR(10)
AS

BEGIN
	
	DECLARE @TBLCALENDAR TABLE (일자 DATETIME NOT NULL, 공휴일여부 VARCHAR(1) NOT NULL)  -- 임시테이블 NOT NULL 속성값으로 @tblCalendar 생성
	DECLARE  @CYMD VARCHAR(10)


	DECLARE @RCNT INT
			, @CCNT INT
			, @flag INT
			, @결과 varchar(10)
	
		SET @RCNT = 0
		SET @CCNT = 0

	IF @일수 >= 0 
	BEGIN
		
		SET @flag = 1   -- 입력한 날짜에서 (추가된숫자 )  X 2 를 하여 임시테이블에 여유있게 공휴일수를 미리 확보해놓기 위함
		INSERT INTO @TBLCALENDAR SELECT 일자, 공휴일여부 FROM 달력 with(nolock) 
		WHERE 일자 >= @일자 AND 일자 <= DATEADD(dd, @일수 *2 , @일자);
	
	END ELSE
	BEGIN
		
		SET @flag = 1
		INSERT INTO @TBLCALENDAR SELECT 일자, 공휴일여부 FROM 달력 with(nolock) 
		WHERE 일자 >= DATEADD(dd, @일수 *2 , @일자) AND 일자 < @일자 ;
	
	END

	IF @일수 < 0
	BEGIN

		WHILE @CCNT >  @일수  
		BEGIN
		
			IF @당일포함여부 = 'Y'
			BEGIN
				
				IF  (DATEPART ( dw, DATEADD(dd, @CCNT*@flag, @일자)) = 1-- 일요일 체크 여부
				OR DATEPART ( dw, DATEADD(dd, @CCNT*@flag, @일자)) = 7) -- 토요일 체크 여부 
				OR exists ( SELECT 일자 FROM @TBLCALENDAR WHERE 일자  = DATEADD ( dd, @CCNT * @flag, @일자) AND 공휴일여부 = 'Y')   -- 공휴일
				BEGIN
					SET @일수 = @일수 - 1     -- 추가일수
				END
				SET @CCNT = @CCNT - 1       -- 지정일까지 돌리기
				SET @RCNT  = @RCNT - 1

			END ELSE
			BEGIN
			
				SET @CCNT = @CCNT - 1       -- 지정일까지 돌리기

				IF  (DATEPART ( dw, DATEADD(dd, @CCNT*@flag, @일자)) = 1-- 일요일 체크 여부
				OR DATEPART ( dw, DATEADD(dd, @CCNT*@flag, @일자)) = 7) -- 토요일 체크 여부 
				OR exists ( SELECT 일자 FROM @TBLCALENDAR WHERE 일자  = DATEADD ( dd, @CCNT * @flag, @일자) AND 공휴일여부 = 'Y')   -- 공휴일
				BEGIN
					SET @일수 = @일수 - 1     -- 추가일수
				END
				SET @RCNT  = @RCNT - 1	
			END
		
		END
	END ELSE
	BEGIN
		WHILE @일수 >  @CCNT
		BEGIN

			IF @당일포함여부 = 'Y'
			BEGIN
				
				IF  (DATEPART ( dw, DATEADD(dd, @CCNT*@flag, @일자)) = 1  -- 일요일 체크 여부
				OR DATEPART ( dw, DATEADD(dd, @CCNT*@flag, @일자)) = 7) -- 토요일 체크 여부 
				OR exists ( SELECT 일자 FROM @TBLCALENDAR WHERE 일자  = DATEADD ( dd, @CCNT * @flag, @일자) AND 공휴일여부 = 'Y')   -- 공휴일
				BEGIN
					SET @일수 = @일수 + 1     -- 추가일수
				END
				SET @CCNT = @CCNT + 1       -- 지정일까지 돌리기
				SET @RCNT  = @RCNT + 1

			END ELSE
			BEGIN
				
				SET @CCNT = @CCNT + 1       -- 지정일까지 돌리기

				IF  (DATEPART ( dw, DATEADD(dd, @CCNT*@flag, @일자)) = 1  -- 일요일 체크 여부
				OR DATEPART ( dw, DATEADD(dd, @CCNT*@flag, @일자)) = 7) -- 토요일 체크 여부 
				OR exists ( SELECT 일자 FROM @TBLCALENDAR WHERE 일자  = DATEADD ( dd, @CCNT * @flag, @일자) AND 공휴일여부 = 'Y')   -- 공휴일
				BEGIN
					SET @일수 = @일수 + 1     -- 추가일수
				END
				
				SET @RCNT  = @RCNT + 1
			
			END
		END
	END
	
	SET @CYMD = CONVERT(VARCHAR(8), DATEADD(dd, @CCNT * @flag, @일자 ),112)

	IF @당일포함여부 = 'Y'
	BEGIN

		IF @일수 < 0 
		BEGIN
			SET @결과  = CONVERT(VARCHAR(8), DATEADD(dd, @CCNT * @flag +1, @일자 ),112)
		END ELSE
			SET @결과  = CONVERT(VARCHAR(8), DATEADD(dd, @CCNT * @flag -1, @일자 ),112)

	END ELSE
	BEGIN
		
		SET @결과  = CONVERT(VARCHAR(8), DATEADD(dd, @CCNT * @flag , @일자 ),112)

	END

	RETURN @결과
END