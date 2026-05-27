
-- =============================================
-- Author:  
-- Create date: 2015.10.12
-- Description:	사원출근교육_엑셀데이터검증

--  exec P_엑셀데이터검증_사원출근교육_처리 'I', '20151012', '', '', '', '', '', '', '', ''
-- exec P_엑셀데이터검증_사원출근교육_처리 'D', '202002'
-- select * from 엑셀데이터검증

-- =============================================
CREATE PROCEDURE [dbo].[P_엑셀데이터검증_사원출근교육_처리](
	@구분			varchar(2) = 'I'
	, @작업일자		varchar(10) = ''
	
	, @검증항목1	varchar(50) = ''
	
	, @입력항목1	varchar(200) = ''
	, @입력항목2	varchar(200) = ''
	, @입력항목3	varchar(200) = ''
	, @입력항목4	varchar(200) = ''
	, @입력항목5	varchar(200) = ''
	, @입력항목6	varchar(200) = ''
	
	, @등록자		varchar(15) = ''
)
AS
BEGIN
	SET NOCOUNT ON;
	
	declare 
		@n작업일자 varchar(10)

	select @n작업일자 = convert(varchar(8),dateadd(dd,-1,dateadd(mm,1,left(@작업일자,6)+'01')),112)
	
	if @구분 = 'I'
	begin   
		-- 2020.10.07 손혜진 추가
		set @입력항목1 = left(replace(replace(replace(@입력항목1,'-',''),'.',''),'/',''),8);

		insert into 엑셀데이터검증(작업일자, 프로그램명, 검증항목1, 입력항목1, 입력항목2, 입력항목3, 입력항목4, 입력항목5, 입력항목6, 등록자)
		select @n작업일자, 'SawonWorkDayMng', @검증항목1, @입력항목1, @입력항목2, @입력항목3, @입력항목4, @입력항목5, @입력항목6, @등록자
	end
	
	if @구분 = 'D'
	begin
		delete a
		  from 엑셀데이터검증 a
		 where 작업일자 = @n작업일자
		   and 프로그램명 = 'SawonWorkDayMng'
	end
END