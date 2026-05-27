-- =============================================
-- Author:		박지영
-- Create date: 2020.03.16
-- Description:	FC인사양식_업로드 삭제

-- select * from 사원_보험사별위촉서류 
-- =============================================

CREATE PROCEDURE [dbo].[P_사원_보험사별위촉서류]
(
@GBN            varchar(1) = 'i',
@일련번호       int = 0
)
AS
BEGIN
	SET NOCOUNT ON;
	
	if @GBN = 'd' 
	begin

		delete A
	    from 사원_보험사별위촉서류 A
	    WHERE 일련번호 = convert(int,@일련번호) 

   end

END