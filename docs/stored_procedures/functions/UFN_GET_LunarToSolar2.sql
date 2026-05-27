-- Type: SQL_SCALAR_FUNCTION


CREATE FUNCTION [dbo].[UFN_GET_LunarToSolar2]
/*******************************************************************
* TITLE         :  UFN_GET_LunarToSolar2
* DESCRIPTION   :  양음력 변환 
* 작성자        :  OH.J.S
* 일 자         :  2014.03.28
*
* USE Table     :  dbo.lunar2solar : 양음력 매핑 Table 
* 주요 코드     :  @SolarLunarFlag : 0  : 양력 ==> 음력
                                     1  : 음력 ==> 양력
                   @Current_day    : 20040802 형식의 Date
* USE           : SELECT dbo.UFN_GET_LunarToSolar2('19710529',0,0) -- : 음력 ==> 양력
                  SELECT dbo.UFN_GET_LunarToSolar2('19710721',1,0) -- : 양력 ==> 음력
-- 날짜 형식이 틀리면 NULL 을 리턴한다..(DB에 Data 가 없으므로..)
********************************************************************/
(
 @Current_day		AS	VARCHAR(8)
,@SolarLunarFlag	AS	INT
,@Yun				AS	INT
)
RETURNS VARCHAR(10)

AS
BEGIN

DECLARE @ReturnDate varchar(10);

	BEGIN

		IF @SolarLunarFlag = 0
		BEGIN
			SELECT	@ReturnDate = Convert(VarChar(10),(Convert(SmallDateTime,solar_date)),102)
			FROM	lunar2solar
			WHERE	lunar_date = CASE WHEN ISDATE(@Current_day) = 1 THEN @Current_day ELSE '' END
			AND		Yun = @Yun
			;
		END 
		ELSE
		BEGIN
			SELECT	@ReturnDate = Convert(VarChar(10),(Convert(SmallDateTime,lunar_date)),102)
			FROM	lunar2solar
			WHERE	solar_date = CASE WHEN ISDATE(@Current_day) = 1 THEN @Current_day ELSE '' END
			;
		END
	END
    
	Return @ReturnDate;

END


