-- =============================================
-- Author:		S.H.J
-- Create date: 2016.05.10
-- Description:	상품보종관리 추가 수정 삭제
-- exec [P_InsuranceNM_상품보종관리_저장] 'IU','ISR101','기타','(2)','(2)테스트테스트','A01','205541'
-- =============================================
CREATE PROCEDURE [dbo].[P_InsuranceNM_상품보종관리_저장]
@MOD				AS NVARCHAR(1)  =''
,@보험사코드		AS NVARCHAR(10) =''
,@보종코드			AS NVARCHAR(10) = ''
,@보험사상품코드    AS NVARCHAR(20) = ''
,@상품명			AS NVARCHAR(100) = ''
,@상품명_ORG		AS NVARCHAR(100) = ''
,@보종상세코드		AS NVARCHAR(10) = ''

,@NO_EMP			AS NVARCHAR(10) = ''

 
AS
BEGIN

	SET NOCOUNT ON;
	declare @상품코드 varchar(30)	
		
	-- 상품코드 
	select @상품코드 =  convert(nvarchar(30),convert(numeric,Max(상품코드))+1)   from 상품보종마스터 

	-- select *         from 상품보종마스터 where 상품명 like 'test%'

		IF @MOD = 'I'
			BEGIN
				/*IF NOT EXISTS	(
									SELECT	*
									FROM	상품보종마스터
									WHERE	보험사코드	= @보험사코드 --'ISR101'--
									AND		상품명		= @상품명_ORG --'(2)테스트테스트'
									)*/

						INSERT INTO 상품보종마스터( 
									 보험사코드
									, 상품명
									, 상품코드
									, 보험사상품코드
									, 보종코드
									, 등록구분
									, 보종상세코드
									, 등록사원코드
									, 등록일자
									, 수정사원코드
									, 수정일자
						 ) VALUES ( 
									 @보험사코드
									,LTRIM(RTRIM(@상품명))
									, @상품코드 
									, @보험사상품코드 
									, @보종코드
									,'상품신규등록'
									, @보종상세코드
									, @NO_EMP
									, GETDATE()
									, @NO_EMP
									, GETDATE()
				
							 )
				END
		IF @MOD = 'U'
			BEGIN
				-- 'IU','ISR101','기타','(2)테스트테스트','(2)','A01','205541'
			
						UPDATE 
						 		상품보종마스터
						SET 
								 보험사코드		= @보험사코드--'ISR101'
								, 상품명		= LTRIM(RTRIM(@상품명)) --'(2)테스트테스트'))
								, 보험사상품코드= @보험사상품코드
								, 보종코드		= @보종코드 --'기타'
								, 보종상세코드	= @보종상세코드 --'A01'
								, 수정사원코드	= @NO_EMP --'205541'
								, 수정일자		= GETDATE()
						WHERE 
								보험사코드		= @보험사코드 --'ISR101'
								AND 상품명		= @상품명_ORG --'(2)'
			END

		IF @MOD = 'D'
			BEGIN
				DELETE FROM 상품보종마스터
				WHERE 
							보험사코드 = @보험사코드
							AND 상품명 = @상품명
			END

END

