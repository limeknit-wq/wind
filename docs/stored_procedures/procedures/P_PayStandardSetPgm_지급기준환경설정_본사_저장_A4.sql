-- =============================================
-- Author:		BSPARK
-- Create date: 2016.08.26
-- Description:	지급기준 환경 설정(본사) 저장 _지사별 수수료정의
-- =============================================
CREATE PROCEDURE [dbo].[P_PayStandardSetPgm_지급기준환경설정_본사_저장_A4] 
@CD_DEPT			AS	NVARCHAR(10)
,@ACCITEMCODE		AS	NVARCHAR(10)
,@APPLY_YN			AS	NVARCHAR(1)

,@NO_REGIST			AS	NVARCHAR(10)
AS
BEGIN

		SET NOCOUNT ON;
	
		IF NOT EXISTS ( 
						SELECT	1
						FROM	FAV5_ACCOUNT_ITEM_DEFINE
						WHERE	CD_DEPT	=	@CD_DEPT
						AND		ACCITEMCODE = @ACCITEMCODE )

		INSERT INTO FAV5_ACCOUNT_ITEM_DEFINE
				(	CD_DEPT
				,	ACCITEMCODE
				,	APPLY_YN
									
				,	NO_REGIST
				,	DT_REGIST
				,	NO_MODIFY
				,	DT_MODIFY
				)
		VALUES	(	@CD_DEPT
				,	@ACCITEMCODE
				,	@APPLY_YN
					
				,	@NO_REGIST
				,	GETDATE()
				,	@NO_REGIST
				,	GETDATE()
				)				
		ELSE
			UPDATE	FAV5_ACCOUNT_ITEM_DEFINE
			SET		APPLY_YN		= @APPLY_YN
			
			,		NO_MODIFY		= @NO_REGIST
			,		DT_MODIFY		= GETDATE()
			WHERE	CD_DEPT = @CD_DEPT
			AND		ACCITEMCODE = @ACCITEMCODE

		--2014.12.18
		--회사전체 설정인 경우 지사 모두에 반영		
		IF @CD_DEPT = '0000000001' AND @ACCITEMCODE NOT IN ('F0208','F3015','F4001','F4002')		--F0208 표준FP수수료,F3015 표준FP수수료 환수,F4001 정착지원수수료,F4002 도입양성수수료
		BEGIN
			IF NOT EXISTS ( 
						SELECT	1
						FROM	FAV5_ACCOUNT_ITEM_DEFINE
						WHERE	CD_DEPT	=	@CD_DEPT
						AND		ACCITEMCODE = @ACCITEMCODE )
				BEGIN
					--지사 전체에 신규 생성
					INSERT INTO FAV5_ACCOUNT_ITEM_DEFINE
					SELECT	B.점포코드
					,		A.ACCITEMCODE
					,		A.APPLY_YN
		
					,		@NO_REGIST
					,		GETDATE()
					,		@NO_REGIST
					,		GETDATE()

					FROM	FAV5_ACCOUNT_ITEM_DEFINE	A,
							(
							SELECT	점포코드
							FROM	점포마스터
							WHERE	점포레벨 = '5'
							)	B

					WHERE	A.CD_DEPT = '0000000001'
					AND		A.ACCITEMCODE = @ACCITEMCODE
					;
				END
		ELSE
			BEGIN
				UPDATE	FAV5_ACCOUNT_ITEM_DEFINE
				SET		APPLY_YN		= @APPLY_YN
			
				,		NO_MODIFY		= @NO_REGIST
				,		DT_MODIFY		= GETDATE()
				WHERE	CD_DEPT <> '0000000001'
				AND		ACCITEMCODE = @ACCITEMCODE
				;
			END
		END
END

