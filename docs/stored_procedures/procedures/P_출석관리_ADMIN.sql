CREATE proc [dbo].[P_출석관리_ADMIN]
	@DateToday datetime ='',
	@NO_EMP  varchar(20) = ''
as

--set @DateToday = convert(DATETIME,@DateToday)
DECLARE @DateFirst DATETIME
DECLARE @DateLast  DATETIME
DECLARE @DayCount int
DECLARE @DayPercentage int
DECLARE @DayLogin int
-- set @DateToday = GETDATE()
set @DateFirst = (SELECT DATENAME(YEAR,@DateToday)+'-'+DATENAME(MONTH,@DateToday)+'-'+'01') -- 첫째날짜
set @DateLast = (SELECT DATEADD(mm,DATEDIFF(mm,-1,@DateToday),-1)) -- 마지막 날짜
-- SELECT DATEPART(day,DATEADD(d, -DATEPART(day,@DateToday),DATEADD(m,1,@DateToday))) -- 월별 일수

--select CONVERT(INT, SUBSTRING(출석일자,7,2)) 출석일자 from GaSysII..SY_출석관리 where 사원번호 = '120006' AND convert(int, convert(char(10), 시스템일자,112)) BETWEEN REPLACE(convert(varchar(10),@DateFirst,112),'-','') AND REPLACE(convert(varchar(10),@DateLast,112),'-','')
set @DayLogin = (select count(CONVERT(INT, SUBSTRING(출석일자,7,2))) from GaSysII..SY_출석관리 where 사원번호 = @NO_EMP AND convert(int, convert(char(10), 출석일자,112)) BETWEEN REPLACE(convert(varchar(10),@DateFirst,112),'-','') AND REPLACE(convert(varchar(10),@DateLast,112),'-',''))
set @DayCount = DATEPART(day,DATEADD(d, -DATEPART(day,@DateToday),DATEADD(m,1,@DateToday)))
select @DayLogin 출석일수, @DayCount 최종일자, CONVERT(INT, SUBSTRING(출석일자,7,2)) 출석일자 from GaSysII..SY_출석관리 where 사원번호 = @NO_EMP AND convert(int, convert(char(10), 출석일자,112)) BETWEEN REPLACE(convert(varchar(10),@DateFirst,112),'-','') AND REPLACE(convert(varchar(10),@DateLast,112),'-','') -- 출첵한날
