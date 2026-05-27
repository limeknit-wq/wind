-- =============================================
-- Author:		IC,Kim
-- Create date: 2017.11.29
-- Description:	인사마감관리 저장
 
-- =============================================
CREATE PROCEDURE [dbo].[P_CloseMasterPgm_인사관리_저장]
  @TAB_ID		AS NVARCHAR(20) 
, @MOD			AS NVARCHAR(2) 
, @입사신청		AS NVARCHAR(6)
, @조직이동		AS NVARCHAR(10)
, @비고		    AS NVARCHAR(100)

, @등록사원코드	AS NVARCHAR(10)
 
AS
BEGIN
	

	SET NOCOUNT ON;
	declare @MSG varchar(300)
 
	/************************************************************************************************************************************************************************************
	 insaClose. 2016.11.08 인사관리 마감 추가
	*************************************************************************************************************************************************************************************/

	IF @TAB_ID = 'insaClose'
	BEGIN
		IF @MOD = 'IU'
		BEGIN
			IF NOT EXISTS	(
							SELECT	1
							FROM	마감마스터_인사 						 
							) 

				INSERT INTO 마감마스터_인사
						( 입사신청서
						, 조직이동
						, 비고
						, 등록사원코드
						, 등록일자  
						, 수정사원코드
						, 수정일자
						)
				VALUES	(	@입사신청
						,	@조직이동
						,	@비고 
						,	@등록사원코드
						,	GETDATE()   
						,	@등록사원코드
						,	GETDATE()   
						)
			ELSE

				UPDATE	a				
				SET		입사신청서		= @입사신청
				,		조직이동    	= @조직이동
				,       비고            = @비고
				,		수정사원코드	= @등록사원코드
				,		수정일자		= GETDATE() 
				from    마감마스터_인사 a
				 
		END
		
		ELSE IF @MOD = 'D'
		BEGIN
			DELETE FROM 마감마스터_인사  
		END
	END


END

