-- =============================================
-- Author:		BSPARK
-- Create date: 2016.09.06
-- Description:	지급기준 환경 설정(본사) - 저장(일반/일시납/영업월)
--	P_PayStandardSetPgm_지급기준환경설정_본사_저장_D2 'D','0000000008',NULL,80,80,80,80,NULL,80,80,'20170401','ADMIN'
-- =============================================
CREATE PROCEDURE [dbo].[P_PayStandardSetPgm_지급기준환경설정_본사_저장_D2]
@gbn				AS	NVARCHAR(10)
,@CD_DEPT			AS	NVARCHAR(10)
,@보험사코드		AS  VARCHAR(10)		= ''
,@GNR_RATE			AS	NUMERIC(10, 4)
,@GNR_RETURN_RATE	AS	NUMERIC(10, 4)
,@ONE_RATE			AS	NUMERIC(10, 4)
,@ONE_RETURN_RATE	AS	NUMERIC(10, 4)
,@자동차상세구분	AS  VARCHAR(10)		= ''
,@CAR_RATE			AS	NUMERIC(10, 4)
,@CAR_RETURN_RATE	AS	NUMERIC(10, 4)
,@APPLY_DATE		AS	NVARCHAR(8)

,@NO_REGIST			AS	NVARCHAR(10)

AS
BEGIN
	
	SET NOCOUNT ON;

	IF @보험사코드 is null SET @보험사코드 = '';
	IF @자동차상세구분 is null SET @자동차상세구분 = '';

	IF @gbn = 'IU'
	BEGIN
		IF NOT EXISTS	(
						SELECT	1
						FROM	FAV5_BRANCH_ETC_CONFIG
						WHERE	CD_DEPT = @CD_DEPT
						AND		ISNULL(보험사코드,'') = @보험사코드
						AND		ISNULL(자동차상세구분,'') = @자동차상세구분
						)
			BEGIN
				INSERT INTO FAV5_BRANCH_ETC_CONFIG
						(	CD_DEPT
						,	보험사코드
						,	GNR_RATE
						,	GNR_RETURN_RATE
						,	ONE_RATE
						,	ONE_RETURN_RATE
						,	자동차상세구분
						,	CAR_RATE
						,	CAR_RETURN_RATE
						,	APPLY_DATE
						
						,	NO_REGIST
						,	DT_REGIST
						,	NO_MODIFY
						,	DT_MODIFY
						)
				VALUES	(	@CD_DEPT
						,	@보험사코드
						,	@GNR_RATE / 100
						,	@GNR_RETURN_RATE / 100
						,	@ONE_RATE / 100
						,	@ONE_RETURN_RATE / 100
						,	@자동차상세구분
						,	@CAR_RATE / 100
						,	@CAR_RETURN_RATE / 100
						,	@APPLY_DATE
											
						,	@NO_REGIST
						,	GETDATE()
						,	@NO_REGIST
						,	GETDATE()
						)
				END
			ELSE
				BEGIN
					UPDATE	FAV5_BRANCH_ETC_CONFIG
					SET		GNR_RATE		= @GNR_RATE / 100
					,		GNR_RETURN_RATE	= @GNR_RETURN_RATE / 100
					,		ONE_RATE		= @ONE_RATE / 100
					,		ONE_RETURN_RATE	= @ONE_RETURN_RATE / 100
					,		CAR_RATE		= @CAR_RATE / 100
					,		CAR_RETURN_RATE	= @CAR_RETURN_RATE / 100
					,		APPLY_DATE		= @APPLY_DATE
						
					,		NO_MODIFY		= @NO_REGIST
					,		DT_MODIFY		= GETDATE()
					WHERE	CD_DEPT = @CD_DEPT
					AND		ISNULL(보험사코드,'') = @보험사코드
					AND		ISNULL(자동차상세구분,'') = @자동차상세구분
				END
	END
	ELSE IF @gbn = 'D'
	BEGIN
		DELETE
		FROM	FAV5_BRANCH_ETC_CONFIG
		WHERE	CD_DEPT = @CD_DEPT
		AND		ISNULL(보험사코드,'') = @보험사코드
		AND		ISNULL(자동차상세구분,'') = @자동차상세구분
	END

    
END

