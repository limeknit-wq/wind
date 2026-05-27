CREATE proc [dbo].[P_출석관리]

@사원번호 varchar(12) = '',
@출석일자 varchar(8) = '',
@MOD      int = 0
as
 set nocount on;

IF @MOD = 0 BEGIN
IF NOT EXISTS	(
	SELECT	1
	FROM	SY_출석관리
	WHERE   사원번호 = @사원번호
	AND	  출석일자 = @출석일자
)
insert into SY_출석관리 (
	사원번호,
	출석일자
)
VALUES (
	@사원번호,
	@출석일자
)
END
ELSE IF @MOD = 1 BEGIN
 select 사원번호, 출석일자 from SY_출석관리 where 사원번호 = @사원번호 AND SUBSTRING(출석일자,1,6) =  SUBSTRING(@출석일자,1,6) order by 출석일자 asc
END

  
