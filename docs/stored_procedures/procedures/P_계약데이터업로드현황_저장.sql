-- =============================================
-- Author:		손혜진
-- Create date: 2020.12.03
-- Description:	계약데이터업로드현황 저장
-- =============================================
CREATE PROCEDURE [dbo].[P_계약데이터업로드현황_저장]
  @작업구분			AS VARCHAR(1)	= ''
, @보험사코드		AS VARCHAR(50)	= ''
, @수금반영일자		AS VARCHAR(10)	= ''
, @보유반영기준월	AS VARCHAR(10)	= ''
, @보유업로드일자	AS VARCHAR(10)	= ''
, @비고				AS VARCHAR(200)	= ''
, @등록자			AS VARCHAR(15)	= ''

AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	
	IF @작업구분 = 'I'
	BEGIN
		
		UPDATE	A
		SET		  수금반영일자		= @수금반영일자
				, 보유반영기준월	= @보유반영기준월
				, 보유업로드일자	= @보유업로드일자
				, 비고				= @비고
				, 수정자			= @등록자
				, 수정일자			= GETDATE()
		FROM	계약데이터업로드현황 A
		WHERE	보험사코드			= @보험사코드
		
		IF @@ROWCOUNT <>  0 RETURN;
		
		INSERT INTO 계약데이터업로드현황(
			보험사코드, 수금반영일자, 보유반영기준월, 보유업로드일자, 비고, 등록자
		)VALUES(
			@보험사코드, @수금반영일자, @보유반영기준월, @보유업로드일자, @비고, @등록자
		)
	END

	
	
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

END
