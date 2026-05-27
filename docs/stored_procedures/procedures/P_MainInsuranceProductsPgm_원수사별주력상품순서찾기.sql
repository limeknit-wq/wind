-- =============================================
-- Author:		S.H.J
-- Create date: 2016.09.29
-- Description:	원수사별주력상품순서찾기 (사용x)

-- exec P_MainInsuranceProductsPgm_원수사별주력상품순서찾기 '100010000'
-- =============================================
CREATE PROCEDURE [dbo].[P_MainInsuranceProductsPgm_원수사별주력상품순서찾기]
@표시순서 AS numeric(18, 0)

AS
BEGIN
 
	SET NOCOUNT ON;

	 if Exists(select 'x' from BO_주력상품리스트 WHERE 표시순서 = @표시순서 ) begin
	    SELECT 	MAX(표시순서) 표시순서 
	      FROM  BO_주력상품리스트
	     WHERE	표시순서 = @표시순서 
	 end
     else begin
        SELECT 	convert(numeric(18, 0),@표시순서) AS 표시순서
	      
     end
    
END


