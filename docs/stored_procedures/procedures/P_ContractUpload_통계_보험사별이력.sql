-- =============================================
-- Author:		 
-- Create date: 2020.01.08
-- Description:	계약업로드 보험사별 일자별 이력 조회
 
-- exec P_ContractUpload_통계_보험사별이력 '신계약'  ,'ISR104' , '접수'
-- exec P_ContractUpload_통계_보험사별이력 '보유계약', 'ISR112', ''
--  작업구분=신계약 계약구분=접수 보험사코드=ISR104
-- =============================================ㅁ
CREATE PROCEDURE [dbo].[P_ContractUpload_통계_보험사별이력]( 
	 @작업구분	    VARCHAR(10)	= '' 
	,@보험사코드	VARCHAR(10)	= '' 
	,@계약구분      varchar(10) = ''	
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	
	declare @n접수상태 varchar(10),
	        @작업기준일자 varchar(8) = convert(varchar(8),dateadd(d,-20 , getdate()),112)  -- 최근 40일까지만...


	IF @작업구분 = '신계약'
	BEGIN
		 
			SELECT	작업일자,  COUNT(*) AS 건수
			FROM	신계약마스터_업로드 AS A(nolock)
			 WHERE	작업일자 >= @작업기준일자 
			 and    보험사코드 = @보험사코드 
			 AND	접수상태   = @계약구분 
			GROUP BY 작업일자 
			order by 작업일자 desc
		 
	END
	

	IF @작업구분 = '보유계약'
	BEGIN 
		SELECT	작업일자,     COUNT(*) AS 건수
		FROM	계약_장기보유계약업로드 AS A(nolock)
		where   작업일자 >=@작업기준일자
		  AND	보험사코드 = @보험사코드 
		GROUP BY 작업일자 
		order by 작업일자 desc
	END
	 
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END

