
-- =============================================
-- Author:		S.H.J
-- Create date: 2016.05.13
-- Description:	상품코드관리 저장

-- select * from 상품보험사별

-- exec P_ItemCodePgm_상품코드관리_저장 'IU','ISR101','1234','상품명','*','없음','T','205541' 
-- =============================================
CREATE PROCEDURE [dbo].[P_ItemCodePgm_상품코드관리_저장]
 @MOD				AS	NVARCHAR(2)
,@보험사코드		AS NVARCHAR(10)
,@보험상품코드		AS NVARCHAR(10)
,@보험상품명		AS NVARCHAR(100)
,@상품군코드		AS NVARCHAR(10)
,@보종코드			AS NVARCHAR(10)
,@보종상세코드		AS NVARCHAR(10)
,@사용유무			AS	NVARCHAR(1)

,@등록자			AS	NVARCHAR(10)
,@보험사보종명      as  nvarchar(50) =''
,@KGA보종코드       as  nvarchar(20) =''
AS
BEGIN
	SET NOCOUNT ON;

	IF @MOD = 'IU'
		BEGIN
			IF EXISTS	(
					SELECT	*
					FROM	상품보험사별
					WHERE	보험사코드 = @보험사코드--'ISR101'
					AND		보험상품코드 = @보험상품코드 --'1234'
					)
		
				UPDATE	상품보험사별
				SET		보험상품명		= @보험상품명
				,		보종코드		= @보종코드
				,		보종상세코드 = @보종상세코드
				,		수정사원코드	= @등록자
				,		수정일자		= GETDATE()
				,       보험사보종명    = @보험사보종명
				,       KGA보종코드     = @KGA보종코드
				WHERE	보험사코드		= @보험사코드
				AND		보험상품코드	= @보험상품코드
				;
		
		ELSE
			
				--신규등록
				INSERT INTO 상품보험사별( 
							보험사코드
						,	보험상품코드
						,	보험상품명
						,	상품군코드
						,	보종코드
						,	보종상세코드
						,	사용유무
						,   보험사보종명
						,   KGA보종코드 
						,	등록사원코드
						,	등록일자
						,	수정사원코드
						,	수정일자
				 ) VALUES ( 
							@보험사코드
						,	@보험상품코드
						,	@보험상품명
						,	@상품군코드
						,	@보종코드
						,	@보종상세코드
						,	@사용유무
						,   @보험사보종명
						,   @KGA보종코드
						,	@등록자
						,	GETDATE()
						,	@등록자
						,	GETDATE()
				 ) 
			
		END

	IF @MOD = 'D'
		BEGIN
			DELETE FROM 상품보험사별
			WHERE		보험사코드		= @보험사코드
			AND			보험상품코드	= @보험상품코드
		END

END

