-- =============================================
-- Author:		S.H.J
-- Create date: 2016.07.19
-- Description:	시스템 권한 등록 저장
-- DROP  PROCEDURE [dbo].[P_AuthRegPgm_시스템권한등록_저장]
-- =============================================
CREATE PROCEDURE [dbo].[P_AuthRegPgm_권한등록_저장]
@MOD			AS NVARCHAR(1)
, @권한코드		AS VARCHAR(5)
, @권한명		AS VARCHAR(50)
, @권한분류		AS VARCHAR(10)
, @조직권한레벨 AS VARCHAR(10)
, @권한조회명칭 as varchar(50)
, @사용여부		AS VARCHAR(1)
, @순서			AS BIGINT
, @구분1        as varchar(50)
, @구분1_순서   as int 
, @구분2        as varchar(50) 
, @구분2_순서   as int
, @등록사원코드 AS NVARCHAR(10)
 
AS
BEGIN

	SET NOCOUNT ON;

	IF @MOD = 'I'
	BEGIN
		INSERT INTO SY_권한관리(
					  권한코드
					, 권한명
					, 권한분류
					, 조직권한레벨
					, 권한조회명칭
					, 사용여부
					, 순서
					, 구분1
					, 구분1_순서
					, 구분2
					, 구분2_순서
					, 등록사원코드
					, 등록일자
					, 수정사원코드
					, 수정일자
					)
			VALUES	(
					  @권한코드
					, @권한명
					, @권한분류
					, @조직권한레벨
					, @권한조회명칭
					,(case when @사용여부 = 1 then 'T' else 'F' end)
					, @순서
					, @구분1
					, @구분1_순서
					, @구분2
					, @구분2_순서
					, @등록사원코드
					, GETDATE()
					, @등록사원코드
					, GETDATE()
					)	
	END
	
	ELSE IF @MOD = 'U'
	BEGIN
		UPDATE	SY_권한관리
		
		SET		  권한명		= @권한명
				, 권한분류		= @권한분류
				, 조직권한레벨	= @조직권한레벨
				, 권한조회명칭  = @권한조회명칭
				, 사용여부		= (case when @사용여부 = 1 then 'T' else 'F' end)
				, 순서			= @순서
				, 구분1         = @구분1 
				, 구분1_순서    = @구분1_순서
				, 구분2         = @구분2
				, 구분2_순서    = @구분2_순서
				, 수정사원코드	= @등록사원코드
				, 수정일자		= GETDATE() 
		
		WHERE	 권한코드		= @권한코드
	END

	ELSE IF @MOD = 'D'
	BEGIN
		DELETE FROM SY_권한관리
		WHERE		권한코드	= @권한코드
	END
END
