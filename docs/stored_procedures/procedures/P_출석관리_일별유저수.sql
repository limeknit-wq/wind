-- exec [P_출석관리_일별유저수] '2016-10-01','0000000986'
CREATE proc [dbo].[P_출석관리_일별유저수]
	@DateToday datetime =''
	,@점포코드  as nvarchar(10)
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


select 출석일자, count(출석일자) as 출석인원 
from SY_출석관리 a
left outer join 사원마스터 b on a.사원번호 = b.사원코드
inner join F_ORG_TopDown_현시점(@점포코드) c on b.점포코드=c.직상점포코드
where 출석일자 BETWEEN REPLACE(convert(varchar(10),@DateFirst,112),'-','') AND REPLACE(convert(varchar(10),@DateLast,112),'-','') group by 출석일자
 

 
