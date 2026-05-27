

-- =============================================
-- Author:		김진영
-- Create date: <2019-01-25>
-- Description:	<Description,,>
-- SELECT * from 사원_의무교육관리 where 직상점포코드 = '0000000001'
-- select top 100 * from 사원마스터v 
-- delete from 사원_의무교육관리 
-- exec P_CompulsoryEducationMag_사원_의무교육관리_디테일저장 '', '01', '0000000340'
-- insert into 사원_의무교육관리(대상년도, 대상분기, 교육과정, 대상사원코드) values ('2019', '2', '01', '000506')
-- =============================================
CREATE PROCEDURE [dbo].[P_CompulsoryEducationMag_사원_의무교육관리_디테일저장]
@MOD			AS VARCHAR(2)	= '',
@사원코드		varchar(10)='',
@교육구분		varchar(2)='',
@대상년도		varchar(4) ='',
@대상분기		varchar(1) ='',
@수료여부		varchar(1) = '',
@수료일자		varchar(8) = '',
@등록수정사번	varchar(10)=''

AS
BEGIN

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	IF @MOD = 'U'
		BEGIN
			IF @수료여부 = 'N'

			DELETE FROM 사원_의무교육관리
			WHERE	대상사원코드		= @사원코드
			AND		대상년도			= @대상년도
			AND		교육구분			= @교육구분

			ELSE IF NOT EXISTS	(
									SELECT	1
									FROM	사원_의무교육관리
									WHERE	대상년도 = @대상년도
									AND		대상분기 = @대상분기
									AND		대상사원코드 = @사원코드
									AND		교육구분 = @교육구분
							)
	
				INSERT INTO	사원_의무교육관리(
								대상년도
								, 대상분기
								, 교육구분
								, 대상사원코드
								
								, 수료여부	
								, 수료일자
					
								, 등록사원코드
								, 등록일자
								, 수정사원코드
								, 수정일자
							) 
	
					VALUES ( 
							  @대상년도
							, @대상분기
							, @교육구분
							, @사원코드
						
							, @수료여부	
							, @수료일자
	
							, @등록수정사번
							, GETDATE()
							, @등록수정사번
							, GETDATE()
							)
			
		
			ELSE IF @수료여부 <> 'N'
				
				UPDATE	사원_의무교육관리

				SET		--대상년도		= @대상년도
			---	,		대상분기		= @대상분기
			---	,		교육구분		= @교육구분

						수료여부		= @수료여부
				,		수료일자		= @수료일자
					
				,		수정사원코드	= @등록수정사번
				,		수정일자		= GETDATE()
			
				WHERE	대상사원코드	= @사원코드
				AND		대상년도		= @대상년도
				AND		대상분기		= @대상분기
				AND		교육구분		= @교육구분
		END

	IF @MOD = 'D'
		BEGIN
			DELETE FROM 사원_의무교육관리
			WHERE	대상사원코드		= @사원코드
			AND		대상년도			= @대상년도
			AND		교육구분			= @교육구분
	--		AND		대상분기			= @대상분기
		END
	
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;



END
