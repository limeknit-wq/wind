-- =============================================
-- Author:		오원준
-- Create date: 2020.08.04
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractUpload_수금_보험사별이력]
	@보험사코드 VARCHAR(10) = ''
AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE @작업일자 varchar(8) = convert(varchar(8),dateadd(d,-20 , getdate()),112)  -- 최근 40일까지만...

	select	수금반영일자 AS 작업일자
			 --,  COUNT(*) AS 건수
			 , sum(case when 계약반영여부 ='Y' then 1 else 0 end) 건수
			 --, sum(case when 계약반영여부 ='Y' then 0 else 1 end) 계약미반영
	from	계약_수금업로드
	WHERE   수금반영일자 >= @작업일자 
	and     보험사코드 = @보험사코드
	GROUP BY 수금반영일자 
	order by 수금반영일자 desc


	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
