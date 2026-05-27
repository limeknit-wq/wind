-- =============================================
-- Author:		JY.CH
-- Create date: 
-- Description:	출석현황관리_사원별출석일

-- EXEC P_SY_MySchedule_Admin_출석현황관리_출석일 'F','2016-11-01',null,'0000000986'
-- EXEC P_SY_MySchedule_Admin_출석현황관리_출석일 'A','20161101','ADMIN','0000000001' 
-- =============================================
CREATE PROCEDURE [dbo].[P_SY_MySchedule_Admin_출석현황관리_출석일]
 @MOD			AS NVARCHAR(1) = ''
,@DateToday		AS DATETIME		= ''
,@NO_EMP		AS NVARCHAR(10) = '' 
,@점포코드		AS NVARCHAR(10) = ''


AS

DECLARE @DateFirst DATETIME
DECLARE @DateLast  DATETIME
DECLARE @DayCount int
DECLARE @DayPercentage int
DECLARE @DayLogin int

 

BEGIN

	
	SET NOCOUNT ON;

	set @DateFirst = (SELECT DATENAME(YEAR,@DateToday)+'-'+DATENAME(MONTH,@DateToday)+'-'+'01') -- 첫째날짜
	set @DateLast = (SELECT DATEADD(mm,DATEDIFF(mm,-1,@DateToday),-1)) -- 마지막 날짜
	-- SELECT DATEPART(day,DATEADD(d, -DATEPART(day,@DateToday),DATEADD(m,1,@DateToday))) -- 월별 일수

 
	-- 점포별 사원출석 통계
	SELECT	출석일자, count(출석일자) as 출석인원, (CASE WHEN SUBSTRING(출석일자,7,1) = '0' THEN RIGHT(출석일자,1) ELSE RIGHT(출석일자,2) END) AS 일자
	FROM	SY_출석관리 a
			left outer join 사원마스터v b on a.사원번호 = b.사원코드
			inner join F_ORG_TopDown_현시점(@점포코드) c on b.직상점포코드=c.점포코드
	WHERE 출석일자 BETWEEN REPLACE(convert(varchar(10),@DateFirst,112),'-','') AND REPLACE(convert(varchar(10),@DateLast,112),'-','') group by 출석일자

	 
	
	IF @MOD = 'T' -- 사원별 출석일
	BEGIN
		--select CONVERT(INT, SUBSTRING(출석일자,7,2)) 출석일자 from GaSysII..SY_출석관리 where 사원번호 = '120006' AND convert(int, convert(char(10), 시스템일자,112)) BETWEEN REPLACE(convert(varchar(10),@DateFirst,112),'-','') AND REPLACE(convert(varchar(10),@DateLast,112),'-','')
		set @DayLogin = (select count(CONVERT(INT, SUBSTRING(출석일자,7,2))) from SY_출석관리 where 사원번호 = @NO_EMP AND convert(int, convert(char(10), 출석일자,112)) BETWEEN REPLACE(convert(varchar(10),@DateFirst,112),'-','') AND REPLACE(convert(varchar(10),@DateLast,112),'-',''))
		set @DayCount = DATEPART(day,DATEADD(d, -DATEPART(day,@DateToday),DATEADD(m,1,@DateToday)))

		

		SELECT	@DayLogin								AS 출석일수
		,		@DayCount								AS 최종일자
		,		CONVERT(INT, SUBSTRING(출석일자,7,2))	AS 출석일자 
		FROM	SY_출석관리 

		WHERE 사원번호 = @NO_EMP 
		AND convert(int, convert(char(10), 출석일자,112)) BETWEEN REPLACE(convert(varchar(10),@DateFirst,112),'-','') 
		AND REPLACE(convert(varchar(10),@DateLast,112),'-','') -- 출첵한날
	END
 
END

