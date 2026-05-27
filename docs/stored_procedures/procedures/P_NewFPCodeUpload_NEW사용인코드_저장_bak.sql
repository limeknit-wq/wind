-- =============================================
-- Author:		S.H.J
-- Create date: 2016.08.24
-- Description:	NEW사용인코드_저장
-- =============================================
CREATE PROCEDURE  [dbo].[P_NewFPCodeUpload_NEW사용인코드_저장]
 @MOD				AS	NVARCHAR(1)
,@EMP_JUMIN			AS	NVARCHAR(13)

,@CD_COMPANY		AS	NVARCHAR(10)
,@DELEGATEMPNO		AS	NVARCHAR(10)
,@SAWOONNAME		AS	NVARCHAR(50)

,@ISR101			AS	NVARCHAR(20)
,@ISR101_DT			AS	NVARCHAR(8)
,@ISR102			AS	NVARCHAR(20)
,@ISR102_DT			AS	NVARCHAR(8)
,@ISR103			AS	NVARCHAR(20)
,@ISR103_DT			AS	NVARCHAR(8)
,@ISR104			AS	NVARCHAR(20)
,@ISR104_DT			AS	NVARCHAR(8)
,@ISR105			AS	NVARCHAR(20)
,@ISR105_DT			AS	NVARCHAR(8)
,@ISR106			AS	NVARCHAR(20)
,@ISR106_DT			AS	NVARCHAR(8)
,@ISR107			AS	NVARCHAR(20)
,@ISR107_DT			AS	NVARCHAR(8)
,@ISR108			AS	NVARCHAR(20)
,@ISR108_DT			AS	NVARCHAR(8)
,@ISR109			AS	NVARCHAR(20)
,@ISR109_DT			AS	NVARCHAR(8)
,@ISR110			AS	NVARCHAR(20)
,@ISR110_DT			AS	NVARCHAR(8)
,@ISR111			AS	NVARCHAR(20)
,@ISR111_DT			AS	NVARCHAR(8)
,@ISR112			AS	NVARCHAR(20)
,@ISR112_DT			AS	NVARCHAR(8)
,@ISR113			AS	NVARCHAR(20)
,@ISR113_DT			AS	NVARCHAR(8)
,@ISR114			AS	NVARCHAR(20)
,@ISR114_DT			AS	NVARCHAR(8)
,@ISR115			AS	NVARCHAR(20)
,@ISR115_DT			AS	NVARCHAR(8)
,@ISR116			AS	NVARCHAR(20)
,@ISR116_DT			AS	NVARCHAR(8)
,@ISR117			AS	NVARCHAR(20)
,@ISR117_DT			AS	NVARCHAR(8)
,@ISR118			AS	NVARCHAR(20)
,@ISR118_DT			AS	NVARCHAR(8)
,@ISR119			AS	NVARCHAR(20)
,@ISR119_DT			AS	NVARCHAR(8)
-- 2017.01.04	처브라이프 추가
,@ISR120			AS	NVARCHAR(20)
,@ISR120_DT			AS	NVARCHAR(8)

,@ISR201			AS	NVARCHAR(20)
,@ISR201_DT			AS	NVARCHAR(8)
,@ISR202			AS	NVARCHAR(20)
,@ISR202_DT			AS	NVARCHAR(8)
,@ISR203			AS	NVARCHAR(20)
,@ISR203_DT			AS	NVARCHAR(8)
,@ISR204			AS	NVARCHAR(20)
,@ISR204_DT			AS	NVARCHAR(8)
,@ISR205			AS	NVARCHAR(20)
,@ISR205_DT			AS	NVARCHAR(8)
,@ISR206			AS	NVARCHAR(20)
,@ISR206_DT			AS	NVARCHAR(8)
,@ISR207			AS	NVARCHAR(20)
,@ISR207_DT			AS	NVARCHAR(8)
,@ISR208			AS	NVARCHAR(20)
,@ISR208_DT			AS	NVARCHAR(8)
,@ISR209			AS	NVARCHAR(20)
,@ISR209_DT			AS	NVARCHAR(8)
,@ISR210			AS	NVARCHAR(20)
,@ISR210_DT			AS	NVARCHAR(8)
,@ISR211			AS	NVARCHAR(20)
,@ISR211_DT			AS	NVARCHAR(8)
--2016.05.12  농협손보 추가
,@ISR212			AS	NVARCHAR(20)
,@ISR212_DT			AS	NVARCHAR(8)

,@등록사원코드			AS	NVARCHAR(10)
AS

 
BEGIN
	 
	SET NOCOUNT ON;
SET @ISR101 = LTRIM(RTRIM(@ISR101));
SET @ISR102 = LTRIM(RTRIM(@ISR102));
SET @ISR103 = LTRIM(RTRIM(@ISR103));
SET @ISR104 = LTRIM(RTRIM(@ISR104));
SET @ISR105 = LTRIM(RTRIM(@ISR105));
SET @ISR106 = LTRIM(RTRIM(@ISR106));
SET @ISR107 = LTRIM(RTRIM(@ISR107));
SET @ISR108 = LTRIM(RTRIM(@ISR108));
SET @ISR109 = LTRIM(RTRIM(@ISR109));
SET @ISR110 = LTRIM(RTRIM(@ISR110));
SET @ISR111 = LTRIM(RTRIM(@ISR111));
SET @ISR112 = LTRIM(RTRIM(@ISR112));
SET @ISR113 = LTRIM(RTRIM(@ISR113));
SET @ISR114 = LTRIM(RTRIM(@ISR114));
SET @ISR115 = LTRIM(RTRIM(@ISR115));
SET @ISR116 = LTRIM(RTRIM(@ISR116));
SET @ISR117 = LTRIM(RTRIM(@ISR117));
SET @ISR118 = LTRIM(RTRIM(@ISR118));
SET @ISR119 = LTRIM(RTRIM(@ISR119));

SET @ISR120 = LTRIM(RTRIM(@ISR120));

SET @ISR201 = LTRIM(RTRIM(@ISR201));
SET @ISR202 = LTRIM(RTRIM(@ISR202));
SET @ISR203 = LTRIM(RTRIM(@ISR203));
SET @ISR204 = LTRIM(RTRIM(@ISR204));
SET @ISR205 = LTRIM(RTRIM(@ISR205));
SET @ISR206 = LTRIM(RTRIM(@ISR206));
SET @ISR207 = LTRIM(RTRIM(@ISR207));
SET @ISR208 = LTRIM(RTRIM(@ISR208));
SET @ISR209 = LTRIM(RTRIM(@ISR209));
SET @ISR210 = LTRIM(RTRIM(@ISR210));
SET @ISR211 = LTRIM(RTRIM(@ISR211));
SET @ISR212 = LTRIM(RTRIM(@ISR212));

	IF @MOD = 'I'
		BEGIN
			--교보생명 FP코드 등록
			IF LTRIM(RTRIM(@ISR101)) <> ''
			BEGIN
				--등록할 FP코드가 없는 경우만 신규 등록
				IF	NOT EXISTS	(
								SELECT	사용인코드
								FROM	사원_사용인코드
								WHERE	보험사코드 = 'ISR101'
								AND		사용인코드 = @ISR101
								)
					BEGIN
						----이전 등록된 FP코드의 해촉일 등록
						--UPDATE	사원_사용인코드
						--SET		해촉일자 = @ISR101_DT			--CONVERT(NVARCHAR(8), GETDATE(), 112)
						--WHERE	사원코드 = @DELEGATEMPNO
						--AND		보험사코드 = 'ISR101'
						--AND		(해촉일자 IS NULL OR 해촉일자 = '')
						--;

						--신규 FP코드 등록
						INSERT INTO 사원_사용인코드
								(	보험사코드
								,	사용인코드
								,	사원코드
								,	정산점포코드
								,	위촉일자
								,	해촉일자

								,	등록사원코드
								,	등록일자
								,	수정사원코드
								,	수정일자
								)
						VALUES	(	'ISR101'
								,	@ISR101
								,	@DELEGATEMPNO
								,	'0000000010'
								,	CASE WHEN ISDATE(@ISR101_DT) = 1
									THEN @ISR101_DT
									ELSE CONVERT(NVARCHAR(8), GETDATE(), 112)
									END			--CONVERT(NVARCHAR(8), GETDATE(), 112)
								,	NULL

								,	@등록사원코드
								,	GETDATE()
								,	@등록사원코드
								,	GETDATE()
								)
						;
					END
				ELSE
					SET @ISR101 = '';
			END

			--동부생명 FP코드 등록
			IF LTRIM(RTRIM(@ISR102)) <> ''
			BEGIN
				--등록할 FP코드가 없는 경우만 신규 등록
				IF	NOT EXISTS	(
								SELECT	사용인코드
								FROM	사원_사용인코드
								WHERE	보험사코드 = 'ISR102'
								AND		사용인코드 = @ISR102
								)
					BEGIN
						----이전 등록된 FP코드의 해촉일 등록
						--UPDATE	사원_사용인코드
						--SET		해촉일자 = @ISR102_DT			--CONVERT(NVARCHAR(8), GETDATE(), 112)
						--WHERE	사원코드 = @DELEGATEMPNO
						--AND		보험사코드 = 'ISR102'
						--AND		(해촉일자 IS NULL OR 해촉일자 = '')
						--;

						--신규 FP코드 등록
						INSERT INTO 사원_사용인코드
								(	보험사코드
								,	사용인코드
								,	사원코드
								,	정산점포코드
								,	위촉일자
								,	해촉일자

								,	등록사원코드
								,	등록일자
								,	수정사원코드
								,	수정일자
								)
						VALUES	(	'ISR102'
								,	@ISR102
								,	@DELEGATEMPNO
								,	'0000000010'
								,	CASE WHEN ISDATE(@ISR102_DT) = 1
									THEN @ISR102_DT
									ELSE CONVERT(NVARCHAR(8), GETDATE(), 112)
									END			--CONVERT(NVARCHAR(8), GETDATE(), 112)
								,	NULL

								,	@등록사원코드
								,	GETDATE()
								,	@등록사원코드
								,	GETDATE()
								)
						;
					END
				ELSE
					SET @ISR102 = '';
			END

			--동양생명 FP코드 등록
			IF LTRIM(RTRIM(@ISR103)) <> ''
			BEGIN
				--등록할 FP코드가 없는 경우만 신규 등록
				IF	NOT EXISTS	(
								SELECT	사용인코드
								FROM	사원_사용인코드
								WHERE	보험사코드 = 'ISR103'
								AND		사용인코드 = @ISR103
								)
					BEGIN
						----이전 등록된 FP코드의 해촉일 등록
						--UPDATE	사원_사용인코드
						--SET		해촉일자 = @ISR103_DT			--CONVERT(NVARCHAR(8), GETDATE(), 112)
						--WHERE	사원코드 = @DELEGATEMPNO
						--AND		보험사코드 = 'ISR103'
						--AND		(해촉일자 IS NULL OR 해촉일자 = '')
						--;

						--신규 FP코드 등록
						INSERT INTO 사원_사용인코드
								(	보험사코드
								,	사용인코드
								,	사원코드
								,	정산점포코드
								,	위촉일자
								,	해촉일자

								,	등록사원코드
								,	등록일자
								,	수정사원코드
								,	수정일자
								)
						VALUES	(	'ISR103'
								,	@ISR103
								,	@DELEGATEMPNO
								,	'0000000010'
								,	CASE WHEN ISDATE(@ISR103_DT) = 1
									THEN @ISR103_DT
									ELSE CONVERT(NVARCHAR(8), GETDATE(), 112)
									END			--CONVERT(NVARCHAR(8), GETDATE(), 112)
								,	NULL

								,	@등록사원코드
								,	GETDATE()
								,	@등록사원코드
								,	GETDATE()
								)
						;
					END
				ELSE
					SET @ISR103 = '';
			END

			--흥국생명 FP코드 등록
			IF LTRIM(RTRIM(@ISR104)) <> ''
			BEGIN
				--등록할 FP코드가 없는 경우만 신규 등록
				IF	NOT EXISTS	(
								SELECT	사용인코드
								FROM	사원_사용인코드
								WHERE	보험사코드 = 'ISR104'
								AND		사용인코드 = @ISR104
								)
					BEGIN
						----이전 등록된 FP코드의 해촉일 등록
						--UPDATE	사원_사용인코드
						--SET		해촉일자 = @ISR104_DT			--CONVERT(NVARCHAR(8), GETDATE(), 112)
						--WHERE	사원코드 = @DELEGATEMPNO
						--AND		보험사코드 = 'ISR104'
						--AND		(해촉일자 IS NULL OR 해촉일자 = '')
						--;

						--신규 FP코드 등록
						INSERT INTO 사원_사용인코드
								(	보험사코드
								,	사용인코드
								,	사원코드
								,	정산점포코드
								,	위촉일자
								,	해촉일자

								,	등록사원코드
								,	등록일자
								,	수정사원코드
								,	수정일자
								)
						VALUES	(	'ISR104'
								,	@ISR104
								,	@DELEGATEMPNO
								,	'0000000010'
								,	CASE WHEN ISDATE(@ISR104_DT) = 1
									THEN @ISR104_DT
									ELSE CONVERT(NVARCHAR(8), GETDATE(), 112)
									END			--CONVERT(NVARCHAR(8), GETDATE(), 112)
								,	NULL

								,	@등록사원코드
								,	GETDATE()
								,	@등록사원코드
								,	GETDATE()
								)
						;
					END
				ELSE
					SET @ISR104 = '';
			END

			--금호생명 FP코드 등록
			IF LTRIM(RTRIM(@ISR105)) <> ''
			BEGIN
				--등록할 FP코드가 없는 경우만 신규 등록
				IF	NOT EXISTS	(
								SELECT	사용인코드
								FROM	사원_사용인코드
								WHERE	보험사코드 = 'ISR105'
								AND		사용인코드 = @ISR105
								)
					BEGIN
						----이전 등록된 FP코드의 해촉일 등록
						--UPDATE	사원_사용인코드
						--SET		해촉일자 = @ISR105_DT			--CONVERT(NVARCHAR(8), GETDATE(), 112)
						--WHERE	사원코드 = @DELEGATEMPNO
						--AND		보험사코드 = 'ISR105'
						--AND		(해촉일자 IS NULL OR 해촉일자 = '')
						--;

						--신규 FP코드 등록
						INSERT INTO 사원_사용인코드
								(	보험사코드
								,	사용인코드
								,	사원코드
								,	정산점포코드
								,	위촉일자
								,	해촉일자

								,	등록사원코드
								,	등록일자
								,	수정사원코드
								,	수정일자
								)
						VALUES	(	'ISR105'
								,	@ISR105
								,	@DELEGATEMPNO
								,	'AAKG'
								,	CASE WHEN ISDATE(@ISR105_DT) = 1
									THEN @ISR105_DT
									ELSE CONVERT(NVARCHAR(8), GETDATE(), 112)
									END			--CONVERT(NVARCHAR(8), GETDATE(), 112)
								,	NULL

								,	@등록사원코드
								,	GETDATE()
								,	@등록사원코드
								,	GETDATE()
								)
						;
					END
				ELSE
					SET @ISR105 = '';
			END

			--미래에셋 FP코드 등록
			IF LTRIM(RTRIM(@ISR106)) <> ''
			BEGIN
				--등록할 FP코드가 없는 경우만 신규 등록
				IF	NOT EXISTS	(
								SELECT	사용인코드
								FROM	사원_사용인코드
								WHERE	보험사코드 = 'ISR106'
								AND		사용인코드 = @ISR106
								)
					BEGIN
						----이전 등록된 FP코드의 해촉일 등록
						--UPDATE	사원_사용인코드
						--SET		해촉일자 = @ISR106_DT			--CONVERT(NVARCHAR(8), GETDATE(), 112)
						--WHERE	사원코드 = @DELEGATEMPNO
						--AND		보험사코드 = 'ISR106'
						--AND		(해촉일자 IS NULL OR 해촉일자 = '')
						--;

						--신규 FP코드 등록
						INSERT INTO 사원_사용인코드
								(	보험사코드
								,	사용인코드
								,	사원코드
								,	정산점포코드
								,	위촉일자
								,	해촉일자

								,	등록사원코드
								,	등록일자
								,	수정사원코드
								,	수정일자
								)
						VALUES	(	'ISR106'
								,	@ISR106
								,	@DELEGATEMPNO
								,	'0000000010'
								,	CASE WHEN ISDATE(@ISR106_DT) = 1
									THEN @ISR106_DT
									ELSE CONVERT(NVARCHAR(8), GETDATE(), 112)
									END			--CONVERT(NVARCHAR(8), GETDATE(), 112)
								,	NULL

								,	@등록사원코드
								,	GETDATE()
								,	@등록사원코드
								,	GETDATE()
								)
						;
					END
				ELSE
					SET @ISR106 = '';
			END

			--대한생명 FP코드 등록
			IF LTRIM(RTRIM(@ISR107)) <> ''
			BEGIN
				--등록할 FP코드가 없는 경우만 신규 등록
				IF	NOT EXISTS	(
								SELECT	사용인코드
								FROM	사원_사용인코드
								WHERE	보험사코드 = 'ISR107'
								AND		사용인코드 = @ISR107
								)
					BEGIN
						----이전 등록된 FP코드의 해촉일 등록
						--UPDATE	사원_사용인코드
						--SET		해촉일자 = @ISR107_DT			--CONVERT(NVARCHAR(8), GETDATE(), 112)
						--WHERE	사원코드 = @DELEGATEMPNO
						--AND		보험사코드 = 'ISR107'
						--AND		(해촉일자 IS NULL OR 해촉일자 = '')
						--;

						--신규 FP코드 등록
						INSERT INTO 사원_사용인코드
								(	보험사코드
								,	사용인코드
								,	사원코드
								,	정산점포코드
								,	위촉일자
								,	해촉일자

								,	등록사원코드
								,	등록일자
								,	수정사원코드
								,	수정일자
								)
						VALUES	(	'ISR107'
								,	@ISR107
								,	@DELEGATEMPNO
								,	'0000000010'
								,	CASE WHEN ISDATE(@ISR107_DT) = 1
									THEN @ISR107_DT
									ELSE CONVERT(NVARCHAR(8), GETDATE(), 112)
									END			--CONVERT(NVARCHAR(8), GETDATE(), 112)
								,	NULL

								,	@등록사원코드
								,	GETDATE()
								,	@등록사원코드
								,	GETDATE()
								)
						;
					END
				ELSE
					SET @ISR107 = '';
			END

			--삼성생명 FP코드 등록
			IF LTRIM(RTRIM(@ISR108)) <> ''
			BEGIN
				--등록할 FP코드가 없는 경우만 신규 등록
				IF	NOT EXISTS	(
								SELECT	사용인코드
								FROM	사원_사용인코드
								WHERE	보험사코드 = 'ISR108'
								AND		사용인코드 = @ISR108
								)
					BEGIN
						----이전 등록된 FP코드의 해촉일 등록
						--UPDATE	사원_사용인코드
						--SET		해촉일자 = @ISR108_DT			--CONVERT(NVARCHAR(8), GETDATE(), 112)
						--WHERE	사원코드 = @DELEGATEMPNO
						--AND		보험사코드 = 'ISR108'
						--AND		(해촉일자 IS NULL OR 해촉일자 = '')
						--;

						--신규 FP코드 등록
						INSERT INTO 사원_사용인코드
								(	보험사코드
								,	사용인코드
								,	사원코드
								,	정산점포코드
								,	위촉일자
								,	해촉일자

								,	등록사원코드
								,	등록일자
								,	수정사원코드
								,	수정일자
								)
						VALUES	(	'ISR108'
								,	@ISR108
								,	@DELEGATEMPNO
								,	'0000000010'
								,	CASE WHEN ISDATE(@ISR108_DT) = 1
									THEN @ISR108_DT
									ELSE CONVERT(NVARCHAR(8), GETDATE(), 112)
									END			--CONVERT(NVARCHAR(8), GETDATE(), 112)
								,	NULL

								,	@등록사원코드
								,	GETDATE()
								,	@등록사원코드
								,	GETDATE()
								)
						;
					END
				ELSE
					SET @ISR108 = '';
			END

			--AIA생명 FP코드 등록
			IF LTRIM(RTRIM(@ISR109)) <> ''
			BEGIN
				--등록할 FP코드가 없는 경우만 신규 등록
				IF	NOT EXISTS	(
								SELECT	사용인코드
								FROM	사원_사용인코드
								WHERE	보험사코드 = 'ISR109'
								AND		사용인코드 = @ISR109
								)
					BEGIN
						----이전 등록된 FP코드의 해촉일 등록
						--UPDATE	사원_사용인코드
						--SET		해촉일자 = @ISR109_DT			--CONVERT(NVARCHAR(8), GETDATE(), 112)
						--WHERE	사원코드 = @DELEGATEMPNO
						--AND		보험사코드 = 'ISR109'
						--AND		(해촉일자 IS NULL OR 해촉일자 = '')
						--;

						--신규 FP코드 등록
						INSERT INTO 사원_사용인코드
								(	보험사코드
								,	사용인코드
								,	사원코드
								,	정산점포코드
								,	위촉일자
								,	해촉일자

								,	등록사원코드
								,	등록일자
								,	수정사원코드
								,	수정일자
								)
						VALUES	(	'ISR109'
								,	@ISR109
								,	@DELEGATEMPNO
								,	'0000000010'
								,	CASE WHEN ISDATE(@ISR109_DT) = 1
									THEN @ISR109_DT
									ELSE CONVERT(NVARCHAR(8), GETDATE(), 112)
									END			--CONVERT(NVARCHAR(8), GETDATE(), 112)
								,	NULL

								,	@등록사원코드
								,	GETDATE()
								,	@등록사원코드
								,	GETDATE()
								)
						;
					END
				ELSE
					SET @ISR109 = '';
			END

			--PCA생명 FP코드 등록
			IF LTRIM(RTRIM(@ISR110)) <> ''
			BEGIN
				--등록할 FP코드가 없는 경우만 신규 등록
				IF	NOT EXISTS	(
								SELECT	사용인코드
								FROM	사원_사용인코드
								WHERE	보험사코드 = 'ISR110'
								AND		사용인코드 = @ISR110
								)
					BEGIN
						----이전 등록된 FP코드의 해촉일 등록
						--UPDATE	사원_사용인코드
						--SET		해촉일자 = @ISR110_DT			--CONVERT(NVARCHAR(8), GETDATE(), 112)
						--WHERE	사원코드 = @DELEGATEMPNO
						--AND		보험사코드 = 'ISR110'
						--AND		(해촉일자 IS NULL OR 해촉일자 = '')
						--;

						--신규 FP코드 등록
						INSERT INTO 사원_사용인코드
								(	보험사코드
								,	사용인코드
								,	사원코드
								,	정산점포코드
								,	위촉일자
								,	해촉일자

								,	등록사원코드
								,	등록일자
								,	수정사원코드
								,	수정일자
								)
						VALUES	(	'ISR110'
								,	@ISR110
								,	@DELEGATEMPNO
								,	'0000000010'
								,	CASE WHEN ISDATE(@ISR110_DT) = 1
									THEN @ISR110_DT
									ELSE CONVERT(NVARCHAR(8), GETDATE(), 112)
									END			--CONVERT(NVARCHAR(8), GETDATE(), 112)
								,	NULL

								,	@등록사원코드
								,	GETDATE()
								,	@등록사원코드
								,	GETDATE()
								)
						;
					END
				ELSE
					SET @ISR110 = '';
			END

			--신한생명 FP코드 등록
			IF LTRIM(RTRIM(@ISR111)) <> ''
			BEGIN
				--등록할 FP코드가 없는 경우만 신규 등록
				IF	NOT EXISTS	(
								SELECT	사용인코드
								FROM	사원_사용인코드
								WHERE	보험사코드 = 'ISR111'
								AND		사용인코드 = @ISR111
								)
					BEGIN
						----이전 등록된 FP코드의 해촉일 등록
						--UPDATE	사원_사용인코드
						--SET		해촉일자 = @ISR111_DT			--CONVERT(NVARCHAR(8), GETDATE(), 112)
						--WHERE	사원코드 = @DELEGATEMPNO
						--AND		보험사코드 = 'ISR111'
						--AND		(해촉일자 IS NULL OR 해촉일자 = '')
						--;

						--신규 FP코드 등록
						INSERT INTO 사원_사용인코드
								(	보험사코드
								,	사용인코드
								,	사원코드
								,	정산점포코드
								,	위촉일자
								,	해촉일자

								,	등록사원코드
								,	등록일자
								,	수정사원코드
								,	수정일자
								)
						VALUES	(	'ISR111'
								,	@ISR111
								,	@DELEGATEMPNO
								,	'0000000010'
								,	CASE WHEN ISDATE(@ISR111_DT) = 1
									THEN @ISR111_DT
									ELSE CONVERT(NVARCHAR(8), GETDATE(), 112)
									END			--CONVERT(NVARCHAR(8), GETDATE(), 112)
								,	NULL

								,	@등록사원코드
								,	GETDATE()
								,	@등록사원코드
								,	GETDATE()
								)
						;
					END
				ELSE
					SET @ISR111 = '';
			END

			--METLIFE FP코드 등록
			IF LTRIM(RTRIM(@ISR112)) <> ''
			BEGIN
				--등록할 FP코드가 없는 경우만 신규 등록
				IF	NOT EXISTS	(
								SELECT	사용인코드
								FROM	사원_사용인코드
								WHERE	보험사코드 = 'ISR112'
								AND		사용인코드 = @ISR112
								)
					BEGIN
						----이전 등록된 FP코드의 해촉일 등록
						--UPDATE	사원_사용인코드
						--SET		해촉일자 = @ISR112_DT			--CONVERT(NVARCHAR(8), GETDATE(), 112)
						--WHERE	사원코드 = @DELEGATEMPNO
						--AND		보험사코드 = 'ISR112'
						--AND		(해촉일자 IS NULL OR 해촉일자 = '')
						--;

						--신규 FP코드 등록
						INSERT INTO 사원_사용인코드
								(	보험사코드
								,	사용인코드
								,	사원코드
								,	정산점포코드
								,	위촉일자
								,	해촉일자

								,	등록사원코드
								,	등록일자
								,	수정사원코드
								,	수정일자
								)
						VALUES	(	'ISR112'
								,	@ISR112
								,	@DELEGATEMPNO
								,	'0000000010'
								,	CASE WHEN ISDATE(@ISR112_DT) = 1
									THEN @ISR112_DT
									ELSE CONVERT(NVARCHAR(8), GETDATE(), 112)
									END			--CONVERT(NVARCHAR(8), GETDATE(), 112)
								,	NULL

								,	@등록사원코드
								,	GETDATE()
								,	@등록사원코드
								,	GETDATE()
								)
						;
					END
				ELSE
					SET @ISR112 = '';
			END

			--우리아비바생명 FP코드 등록
			IF LTRIM(RTRIM(@ISR113)) <> ''
			BEGIN
				--등록할 FP코드가 없는 경우만 신규 등록
				IF	NOT EXISTS	(
								SELECT	사용인코드
								FROM	사원_사용인코드
								WHERE	보험사코드 = 'ISR113'
								AND		사용인코드 = @ISR113
								)
					BEGIN
						----이전 등록된 FP코드의 해촉일 등록
						--UPDATE	사원_사용인코드
						--SET		해촉일자 = @ISR113_DT			--CONVERT(NVARCHAR(8), GETDATE(), 112)
						--WHERE	사원코드 = @DELEGATEMPNO
						--AND		보험사코드 = 'ISR113'
						--AND		(해촉일자 IS NULL OR 해촉일자 = '')
						--;

						--신규 FP코드 등록
						INSERT INTO 사원_사용인코드
								(	보험사코드
								,	사용인코드
								,	사원코드
								,	정산점포코드
								,	위촉일자
								,	해촉일자

								,	등록사원코드
								,	등록일자
								,	수정사원코드
								,	수정일자
								)
						VALUES	(	'ISR113'
								,	@ISR113
								,	@DELEGATEMPNO
								,	'0000000010'
								,	CASE WHEN ISDATE(@ISR113_DT) = 1
									THEN @ISR113_DT
									ELSE CONVERT(NVARCHAR(8), GETDATE(), 112)
									END			--CONVERT(NVARCHAR(8), GETDATE(), 112)
								,	NULL

								,	@등록사원코드
								,	GETDATE()
								,	@등록사원코드
								,	GETDATE()
								)
						;
					END
				ELSE
					SET @ISR113 = '';
			END

			--라이나생명 FP코드 등록
			IF LTRIM(RTRIM(@ISR114)) <> ''
			BEGIN
				--등록할 FP코드가 없는 경우만 신규 등록
				IF	NOT EXISTS	(
								SELECT	사용인코드
								FROM	사원_사용인코드
								WHERE	보험사코드 = 'ISR114'
								AND		사용인코드 = @ISR114
								)
					BEGIN
						----이전 등록된 FP코드의 해촉일 등록
						--UPDATE	사원_사용인코드
						--SET		해촉일자 = @ISR114_DT			--CONVERT(NVARCHAR(8), GETDATE(), 112)
						--WHERE	사원코드 = @DELEGATEMPNO
						--AND		보험사코드 = 'ISR114'
						--AND		(해촉일자 IS NULL OR 해촉일자 = '')
						--;

						--신규 FP코드 등록
						INSERT INTO 사원_사용인코드
								(	보험사코드
								,	사용인코드
								,	사원코드
								,	정산점포코드
								,	위촉일자
								,	해촉일자

								,	등록사원코드
								,	등록일자
								,	수정사원코드
								,	수정일자
								)
						VALUES	(	'ISR114'
								,	@ISR114
								,	@DELEGATEMPNO
								,	'0000000010'
								,	CASE WHEN ISDATE(@ISR114_DT) = 1
									THEN @ISR114_DT
									ELSE CONVERT(NVARCHAR(8), GETDATE(), 112)
									END			--CONVERT(NVARCHAR(8), GETDATE(), 112)
								,	NULL

								,	@등록사원코드
								,	GETDATE()
								,	@등록사원코드
								,	GETDATE()
								)
						;
					END
				ELSE
					SET @ISR114 = '';
			END

			--PCA생명 FP코드 등록
			IF LTRIM(RTRIM(@ISR115)) <> ''
			BEGIN
				--등록할 FP코드가 없는 경우만 신규 등록
				IF	NOT EXISTS	(
								SELECT	사용인코드
								FROM	사원_사용인코드
								WHERE	보험사코드 = 'ISR115'
								AND		사용인코드 = @ISR115
								)
					BEGIN
						----이전 등록된 FP코드의 해촉일 등록
						--UPDATE	사원_사용인코드
						--SET		해촉일자 = @ISR115_DT			--CONVERT(NVARCHAR(8), GETDATE(), 112)
						--WHERE	사원코드 = @DELEGATEMPNO
						--AND		보험사코드 = 'ISR115'
						--AND		(해촉일자 IS NULL OR 해촉일자 = '')
						--;

						--신규 FP코드 등록
						INSERT INTO 사원_사용인코드
								(	보험사코드
								,	사용인코드
								,	사원코드
								,	정산점포코드
								,	위촉일자
								,	해촉일자

								,	등록사원코드
								,	등록일자
								,	수정사원코드
								,	수정일자
								)
						VALUES	(	'ISR115'
								,	@ISR115
								,	@DELEGATEMPNO
								,	'0000000010'
								,	CASE WHEN ISDATE(@ISR115_DT) = 1
									THEN @ISR115_DT
									ELSE CONVERT(NVARCHAR(8), GETDATE(), 112)
									END			--CONVERT(NVARCHAR(8), GETDATE(), 112)
								,	NULL

								,	@등록사원코드
								,	GETDATE()
								,	@등록사원코드
								,	GETDATE()
								)
						;
					END
				ELSE
					SET @ISR115 = '';
			END

			--농협생명 FP코드 등록
			IF LTRIM(RTRIM(@ISR116)) <> ''
			BEGIN
				--등록할 FP코드가 없는 경우만 신규 등록
				IF	NOT EXISTS	(
								SELECT	사용인코드
								FROM	사원_사용인코드
								WHERE	보험사코드 = 'ISR116'
								AND		사용인코드 = @ISR116
								)
					BEGIN
						----이전 등록된 FP코드의 해촉일 등록
						--UPDATE	사원_사용인코드
						--SET		해촉일자 = @ISR116_DT			--CONVERT(NVARCHAR(8), GETDATE(), 112)
						--WHERE	사원코드 = @DELEGATEMPNO
						--AND		보험사코드 = 'ISR116'
						--AND		(해촉일자 IS NULL OR 해촉일자 = '')
						--;

						--신규 FP코드 등록
						INSERT INTO 사원_사용인코드
								(	보험사코드
								,	사용인코드
								,	사원코드
								,	정산점포코드
								,	위촉일자
								,	해촉일자

								,	등록사원코드
								,	등록일자
								,	수정사원코드
								,	수정일자
								)
						VALUES	(	'ISR116'
								,	@ISR116
								,	@DELEGATEMPNO
								,	'0000000010'
								,	CASE WHEN ISDATE(@ISR116_DT) = 1
									THEN @ISR116_DT
									ELSE CONVERT(NVARCHAR(8), GETDATE(), 112)
									END			--CONVERT(NVARCHAR(8), GETDATE(), 112)
								,	NULL

								,	@등록사원코드
								,	GETDATE()
								,	@등록사원코드
								,	GETDATE()
								)
						;
					END
				ELSE
					SET @ISR116 = '';
			END

			--현대라이프생명 FP코드 등록
			IF LTRIM(RTRIM(@ISR117)) <> ''
			BEGIN
				--등록할 FP코드가 없는 경우만 신규 등록
				IF	NOT EXISTS	(
								SELECT	사용인코드
								FROM	사원_사용인코드
								WHERE	보험사코드 = 'ISR117'
								AND		사용인코드 = @ISR117
								)
					BEGIN
						----이전 등록된 FP코드의 해촉일 등록
						--UPDATE	사원_사용인코드
						--SET		해촉일자 = @ISR117_DT			--CONVERT(NVARCHAR(8), GETDATE(), 112)
						--WHERE	사원코드 = @DELEGATEMPNO
						--AND		보험사코드 = 'ISR117'
						--AND		(해촉일자 IS NULL OR 해촉일자 = '')
						--;

						--신규 FP코드 등록
						INSERT INTO 사원_사용인코드
								(	보험사코드
								,	사용인코드
								,	사원코드
								,	정산점포코드
								,	위촉일자
								,	해촉일자

								,	등록사원코드
								,	등록일자
								,	수정사원코드
								,	수정일자
								)
						VALUES	(	'ISR117'
								,	@ISR117
								,	@DELEGATEMPNO
								,	'0000000010'
								,	CASE WHEN ISDATE(@ISR117_DT) = 1
									THEN @ISR117_DT
									ELSE CONVERT(NVARCHAR(8), GETDATE(), 112)
									END			--CONVERT(NVARCHAR(8), GETDATE(), 112)
								,	NULL

								,	@등록사원코드
								,	GETDATE()
								,	@등록사원코드
								,	GETDATE()
								)
						;
					END
				ELSE
					SET @ISR117 = '';
			END

			--ING생명 FP코드 등록
			IF LTRIM(RTRIM(@ISR118)) <> ''
			BEGIN
				--등록할 FP코드가 없는 경우만 신규 등록
				IF	NOT EXISTS	(
								SELECT	사용인코드
								FROM	사원_사용인코드
								WHERE	보험사코드 = 'ISR118'
								AND		사용인코드 = @ISR118
								)
					BEGIN
						----이전 등록된 FP코드의 해촉일 등록
						--UPDATE	사원_사용인코드
						--SET		해촉일자 = @ISR118_DT			--CONVERT(NVARCHAR(8), GETDATE(), 112)
						--WHERE	사원코드 = @DELEGATEMPNO
						--AND		보험사코드 = 'ISR118'
						--AND		(해촉일자 IS NULL OR 해촉일자 = '')
						--;

						--신규 FP코드 등록
						INSERT INTO 사원_사용인코드
								(	보험사코드
								,	사용인코드
								,	사원코드
								,	정산점포코드
								,	위촉일자
								,	해촉일자

								,	등록사원코드
								,	등록일자
								,	수정사원코드
								,	수정일자
								)
						VALUES	(	'ISR118'
								,	@ISR118
								,	@DELEGATEMPNO
								,	'0000000010'
								,	CASE WHEN ISDATE(@ISR118_DT) = 1
									THEN @ISR118_DT
									ELSE CONVERT(NVARCHAR(8), GETDATE(), 112)
									END			--CONVERT(NVARCHAR(8), GETDATE(), 112)
								,	NULL

								,	@등록사원코드
								,	GETDATE()
								,	@등록사원코드
								,	GETDATE()
								)
						;
					END
				ELSE
					SET @ISR118 = '';
			END

			--KB생명 FP코드 등록
			IF LTRIM(RTRIM(@ISR119)) <> ''
			BEGIN
				--등록할 FP코드가 없는 경우만 신규 등록
				IF	NOT EXISTS	(
								SELECT	사용인코드
								FROM	사원_사용인코드
								WHERE	보험사코드 = 'ISR119'
								AND		사용인코드 = @ISR119
								)
					BEGIN
						----이전 등록된 FP코드의 해촉일 등록
						--UPDATE	사원_사용인코드
						--SET		해촉일자 = @ISR119_DT			--CONVERT(NVARCHAR(8), GETDATE(), 112)
						--WHERE	사원코드 = @DELEGATEMPNO
						--AND		보험사코드 = 'ISR119'
						--AND		(해촉일자 IS NULL OR 해촉일자 = '')
						--;

						--신규 FP코드 등록
						INSERT INTO 사원_사용인코드
								(	보험사코드
								,	사용인코드
								,	사원코드
								,	정산점포코드
								,	위촉일자
								,	해촉일자

								,	등록사원코드
								,	등록일자
								,	수정사원코드
								,	수정일자
								)
						VALUES	(	'ISR119'
								,	@ISR119
								,	@DELEGATEMPNO
								,	'0000000010'
								,	CASE WHEN ISDATE(@ISR119_DT) = 1
									THEN @ISR119_DT
									ELSE CONVERT(NVARCHAR(8), GETDATE(), 112)
									END			--CONVERT(NVARCHAR(8), GETDATE(), 112)
								,	NULL

								,	@등록사원코드
								,	GETDATE()
								,	@등록사원코드
								,	GETDATE()
								)
						;
					END
				ELSE
					SET @ISR119 = '';
			END

			-- 2017.01.04 처브라이프 FP코드 등록 추가
			IF LTRIM(RTRIM(@ISR120)) <> ''
			BEGIN
				--등록할 FP코드가 없는 경우만 신규 등록
				IF	NOT EXISTS	(
								SELECT	사용인코드
								FROM	사원_사용인코드
								WHERE	보험사코드 = 'ISR120'
								AND		사용인코드 = @ISR120
								)
					BEGIN
						----이전 등록된 FP코드의 해촉일 등록
						--UPDATE	사원_사용인코드
						--SET		해촉일자 = @ISR120_DT			--CONVERT(NVARCHAR(8), GETDATE(), 112)
						--WHERE	사원코드 = @DELEGATEMPNO
						--AND		보험사코드 = 'ISR120'
						--AND		(해촉일자 IS NULL OR 해촉일자 = '')
						--;

						--신규 FP코드 등록
						INSERT INTO 사원_사용인코드
								(	보험사코드
								,	사용인코드
								,	사원코드
								,	정산점포코드
								,	위촉일자
								,	해촉일자

								,	등록사원코드
								,	등록일자
								,	수정사원코드
								,	수정일자
								)
						VALUES	(	'ISR120'
								,	@ISR120
								,	@DELEGATEMPNO
								,	'0000000010'
								,	CASE WHEN ISDATE(@ISR120_DT) = 1
									THEN @ISR120_DT
									ELSE CONVERT(NVARCHAR(8), GETDATE(), 112)
									END			--CONVERT(NVARCHAR(8), GETDATE(), 112)
								,	NULL

								,	@등록사원코드
								,	GETDATE()
								,	@등록사원코드
								,	GETDATE()
								)
						;
					END
				ELSE
					SET @ISR120 = '';
			END


--손보
			--LIG손보 FP코드 등록
			IF LTRIM(RTRIM(@ISR201)) <> ''
			BEGIN
				--등록할 FP코드가 없는 경우만 신규 등록
				IF	NOT EXISTS	(
								SELECT	사용인코드
								FROM	사원_사용인코드
								WHERE	사용인코드 = @ISR201
								)
					BEGIN
						----이전 등록된 FP코드의 해촉일 등록
						--UPDATE	사원_사용인코드
						--SET		해촉일자 = @ISR201_DT			--CONVERT(NVARCHAR(8), GETDATE(), 112)
						--WHERE	사원코드 = @DELEGATEMPNO
						--AND		보험사코드 = 'ISR201'
						--AND		(해촉일자 IS NULL OR 해촉일자 = '')
						--;

						--신규 FP코드 등록
						INSERT INTO 사원_사용인코드
									(	사용인코드
									,	사원코드
									,	보험사코드
									,	정산점포코드
									,	위촉일자
									,	해촉일자

									,	등록사원코드
									,	등록일자
									,	수정사원코드
									,	수정일자
									)
							VALUES	(	@ISR201
									,	@DELEGATEMPNO
									,	'ISR201'
									,	'0000000010'
									,	CASE WHEN ISDATE(@ISR201_DT) = 1
										THEN @ISR201_DT
										ELSE CONVERT(NVARCHAR(8), GETDATE(), 112)
										END			--CONVERT(NVARCHAR(8), GETDATE(), 112)
									,	NULL

									,	@등록사원코드
									,	GETDATE()
									,	@등록사원코드
									,	GETDATE()
									)
						;
					END
				ELSE
					SET @ISR201 = '';
			END

			--동부화재 FP코드 등록
			IF LTRIM(RTRIM(@ISR202)) <> ''
			BEGIN
				--등록할 FP코드가 없는 경우만 신규 등록
				IF	NOT EXISTS	(
								SELECT	사용인코드
								FROM	사원_사용인코드
								WHERE	사용인코드 = @ISR202
								)
					BEGIN
						----이전 등록된 FP코드의 해촉일 등록
						--UPDATE	사원_사용인코드
						--SET		해촉일자 = @ISR202_DT			--CONVERT(NVARCHAR(8), GETDATE(), 112)
						--WHERE	사원코드 = @DELEGATEMPNO
						--AND		보험사코드 = 'ISR202'
						--AND		(해촉일자 IS NULL OR 해촉일자 = '')
						--;

						--신규 FP코드 등록
						INSERT INTO 사원_사용인코드
									(	사용인코드
									,	사원코드
									,	보험사코드
									,	정산점포코드
									,	위촉일자
									,	해촉일자

									,	등록사원코드
									,	등록일자
									,	수정사원코드
									,	수정일자
									)
							VALUES	(	@ISR202
									,	@DELEGATEMPNO
									,	'ISR202'
									,	'0000000010'
									,	CASE WHEN ISDATE(@ISR202_DT) = 1
										THEN @ISR202_DT
										ELSE CONVERT(NVARCHAR(8), GETDATE(), 112)
										END			--CONVERT(NVARCHAR(8), GETDATE(), 112)
									,	NULL

									,	@등록사원코드
									,	GETDATE()
									,	@등록사원코드
									,	GETDATE()
									)
						;
					END
				ELSE
					SET @ISR202 = '';
			END

			--그린손보 FP코드 등록
			IF LTRIM(RTRIM(@ISR203)) <> ''
			BEGIN
				--등록된 FP코드가 없는 경우만 신규 등록
				IF	NOT EXISTS	(
								SELECT	사용인코드
								FROM	사원_사용인코드
								WHERE	사용인코드 = @ISR203
								)
					BEGIN
						----이전 등록된 FP코드의 해촉일 등록
						--UPDATE	사원_사용인코드
						--SET		해촉일자 = @ISR203_DT			--CONVERT(NVARCHAR(8), GETDATE(), 112)
						--WHERE	사원코드 = @DELEGATEMPNO
						--AND		보험사코드 = 'ISR203'
						--AND		(해촉일자 IS NULL OR 해촉일자 = '')
						--;

						--신규 FP코드 등록
						INSERT INTO 사원_사용인코드
									(	사용인코드
									,	사원코드
									,	보험사코드
									,	정산점포코드
									,	위촉일자
									,	해촉일자

									,	등록사원코드
									,	등록일자
									,	수정사원코드
									,	수정일자
									)
							VALUES	(	@ISR203
									,	@DELEGATEMPNO
									,	'ISR203'
									,	'0000000010'
									,	CASE WHEN ISDATE(@ISR203_DT) = 1
										THEN @ISR203_DT
										ELSE CONVERT(NVARCHAR(8), GETDATE(), 112)
										END			--CONVERT(NVARCHAR(8), GETDATE(), 112)
									,	NULL

									,	@등록사원코드
									,	GETDATE()
									,	@등록사원코드
									,	GETDATE()
									)
						;
					END
				ELSE
					SET @ISR203 = '';
			END

			--AIG손보 FP코드 등록
			IF LTRIM(RTRIM(@ISR204)) <> ''
			BEGIN
				--등록된 FP코드가 없는 경우만 신규 등록
				IF	NOT EXISTS	(
								SELECT	사용인코드
								FROM	사원_사용인코드
								WHERE	사용인코드 = @ISR204
								)
					BEGIN
						----이전 등록된 FP코드의 해촉일 등록
						--UPDATE	사원_사용인코드
						--SET		해촉일자 = @ISR204_DT			--CONVERT(NVARCHAR(8), GETDATE(), 112)
						--WHERE	사원코드 = @DELEGATEMPNO
						--AND		보험사코드 = 'ISR204'
						--AND		(해촉일자 IS NULL OR 해촉일자 = '')
						--;

						--신규 FP코드 등록
						INSERT INTO 사원_사용인코드
									(	사용인코드
									,	사원코드
									,	보험사코드
									,	정산점포코드
									,	위촉일자
									,	해촉일자

									,	등록사원코드
									,	등록일자
									,	수정사원코드
									,	수정일자
									)
							VALUES	(	@ISR204
									,	@DELEGATEMPNO
									,	'ISR204'
									,	'0000000010'
									,	CASE WHEN ISDATE(@ISR204_DT) = 1
										THEN @ISR204_DT
										ELSE CONVERT(NVARCHAR(8), GETDATE(), 112)
										END			--CONVERT(NVARCHAR(8), GETDATE(), 112)
									,	NULL

									,	@등록사원코드
									,	GETDATE()
									,	@등록사원코드
									,	GETDATE()
									)
						;
					END
				ELSE
					SET @ISR204 = '';
			END

			--메리츠화재 FP코드 등록
			IF LTRIM(RTRIM(@ISR205)) <> ''
			BEGIN
				--등록된 FP코드가 없는 경우만 신규 등록
				IF	NOT EXISTS	(
								SELECT	사용인코드
								FROM	사원_사용인코드
								WHERE	사용인코드 = @ISR205
								)
					BEGIN
						----이전 등록된 FP코드의 해촉일 등록
						--UPDATE	사원_사용인코드
						--SET		해촉일자 = @ISR205_DT			--CONVERT(NVARCHAR(8), GETDATE(), 112)
						--WHERE	사원코드 = @DELEGATEMPNO
						--AND		보험사코드 = 'ISR205'
						--AND		(해촉일자 IS NULL OR 해촉일자 = '')
						--;

						--신규 FP코드 등록
						INSERT INTO 사원_사용인코드
									(	사용인코드
									,	사원코드
									,	보험사코드
									,	정산점포코드
									,	위촉일자
									,	해촉일자

									,	등록사원코드
									,	등록일자
									,	수정사원코드
									,	수정일자
									)
							VALUES	(	@ISR205
									,	@DELEGATEMPNO
									,	'ISR205'
									,	'0000000010'
									,	CASE WHEN ISDATE(@ISR205_DT) = 1
										THEN @ISR205_DT
										ELSE CONVERT(NVARCHAR(8), GETDATE(), 112)
										END			--CONVERT(NVARCHAR(8), GETDATE(), 112)
									,	NULL

									,	@등록사원코드
									,	GETDATE()
									,	@등록사원코드
									,	GETDATE()
									)
						;
					END
				ELSE
					SET @ISR205 = '';
			END

			--한화손보 FP코드 등록
			IF LTRIM(RTRIM(@ISR206)) <> ''
			BEGIN
				--등록된 FP코드가 없는 경우만 신규 등록
				IF	NOT EXISTS	(
								SELECT	사용인코드
								FROM	사원_사용인코드
								WHERE	사용인코드 = @ISR206
								)
					BEGIN
						----이전 등록된 FP코드의 해촉일 등록
						--UPDATE	사원_사용인코드
						--SET		해촉일자 = @ISR206_DT			--CONVERT(NVARCHAR(8), GETDATE(), 112)
						--WHERE	사원코드 = @DELEGATEMPNO
						--AND		보험사코드 = 'ISR206'
						--AND		(해촉일자 IS NULL OR 해촉일자 = '')
						--;

						--신규 FP코드 등록
						INSERT INTO 사원_사용인코드
									(	사용인코드
									,	사원코드
									,	보험사코드
									,	정산점포코드
									,	위촉일자
									,	해촉일자

									,	등록사원코드
									,	등록일자
									,	수정사원코드
									,	수정일자
									)
							VALUES	(	@ISR206
									,	@DELEGATEMPNO
									,	'ISR206'
									,	'0000000010'
									,	CASE WHEN ISDATE(@ISR206_DT) = 1
										THEN @ISR206_DT
										ELSE CONVERT(NVARCHAR(8), GETDATE(), 112)
										END			--CONVERT(NVARCHAR(8), GETDATE(), 112)
									,	NULL

									,	@등록사원코드
									,	GETDATE()
									,	@등록사원코드
									,	GETDATE()
									)
						;
					END
				ELSE
					SET @ISR206 = '';
			END

			--현대해상 FP코드 등록
			IF LTRIM(RTRIM(@ISR207)) <> ''
			BEGIN
				--등록된 FP코드가 없는 경우만 신규 등록
				IF	NOT EXISTS	(
								SELECT	사용인코드
								FROM	사원_사용인코드
								WHERE	사용인코드 = @ISR207
								)
					BEGIN
						----이전 등록된 FP코드의 해촉일 등록
						--UPDATE	사원_사용인코드
						--SET		해촉일자 = @ISR207_DT			--CONVERT(NVARCHAR(8), GETDATE(), 112)
						--WHERE	사원코드 = @DELEGATEMPNO
						--AND		보험사코드 = 'ISR207'
						--AND		(해촉일자 IS NULL OR 해촉일자 = '')
						--;

						--신규 FP코드 등록
						INSERT INTO 사원_사용인코드
									(	사용인코드
									,	사원코드
									,	보험사코드
									,	정산점포코드
									,	위촉일자
									,	해촉일자

									,	등록사원코드
									,	등록일자
									,	수정사원코드
									,	수정일자
									)
							VALUES	(	@ISR207
									,	@DELEGATEMPNO
									,	'ISR207'
									,	'0000000010'
									,	CASE WHEN ISDATE(@ISR207_DT) = 1
										THEN @ISR207_DT
										ELSE CONVERT(NVARCHAR(8), GETDATE(), 112)
										END			--CONVERT(NVARCHAR(8), GETDATE(), 112)
									,	NULL

									,	@등록사원코드
									,	GETDATE()
									,	@등록사원코드
									,	GETDATE()
									)
						;
					END
				ELSE
					SET @ISR207 = '';
			END

			--흥국쌍용 FP코드 등록
			IF LTRIM(RTRIM(@ISR208)) <> ''
			BEGIN
				--등록된 FP코드가 없는 경우만 신규 등록
				IF	NOT EXISTS	(
								SELECT	사용인코드
								FROM	사원_사용인코드
								WHERE	사용인코드 = @ISR208
								)
					BEGIN
						----이전 등록된 FP코드의 해촉일 등록
						--UPDATE	사원_사용인코드
						--SET		해촉일자 = @ISR208_DT			--CONVERT(NVARCHAR(8), GETDATE(), 112)
						--WHERE	사원코드 = @DELEGATEMPNO
						--AND		보험사코드 = 'ISR208'
						--AND		(해촉일자 IS NULL OR 해촉일자 = '')
						--;

						--신규 FP코드 등록
						INSERT INTO 사원_사용인코드
									(	사용인코드
									,	사원코드
									,	보험사코드
									,	정산점포코드
									,	위촉일자
									,	해촉일자

									,	등록사원코드
									,	등록일자
									,	수정사원코드
									,	수정일자
									)
							VALUES	(	@ISR208
									,	@DELEGATEMPNO
									,	'ISR208'
									,	'0000000010'
									,	CASE WHEN ISDATE(@ISR208_DT) = 1
										THEN @ISR208_DT
										ELSE CONVERT(NVARCHAR(8), GETDATE(), 112)
										END			--CONVERT(NVARCHAR(8), GETDATE(), 112)
									,	NULL

									,	@등록사원코드
									,	GETDATE()
									,	@등록사원코드
									,	GETDATE()
									)
						;
					END
				ELSE
					SET @ISR208 = '';
			END

			--롯데손보 FP코드 등록
			IF LTRIM(RTRIM(@ISR209)) <> ''
			BEGIN
				--등록된 FP코드가 없는 경우만 신규 등록
				IF	NOT EXISTS	(
								SELECT	사용인코드
								FROM	사원_사용인코드
								WHERE	사용인코드 = @ISR209
								)
					BEGIN
						----이전 등록된 FP코드의 해촉일 등록
						--UPDATE	사원_사용인코드
						--SET		해촉일자 = @ISR209_DT			--CONVERT(NVARCHAR(8), GETDATE(), 112)
						--WHERE	사원코드 = @DELEGATEMPNO
						--AND		보험사코드 = 'ISR209'
						--AND		(해촉일자 IS NULL OR 해촉일자 = '')
						--;

						--신규 FP코드 등록
						INSERT INTO 사원_사용인코드
									(	사용인코드
									,	사원코드
									,	보험사코드
									,	정산점포코드
									,	위촉일자
									,	해촉일자

									,	등록사원코드
									,	등록일자
									,	수정사원코드
									,	수정일자
									)
							VALUES	(	@ISR209
									,	@DELEGATEMPNO
									,	'ISR209'
									,	'0000000010'
									,	CASE WHEN ISDATE(@ISR209_DT) = 1
										THEN @ISR209_DT
										ELSE CONVERT(NVARCHAR(8), GETDATE(), 112)
										END			--CONVERT(NVARCHAR(8), GETDATE(), 112)
									,	NULL

									,	@등록사원코드
									,	GETDATE()
									,	@등록사원코드
									,	GETDATE()
									)
						;
					END
				ELSE
					SET @ISR209 = '';
			END

			--삼성화재 FP코드 등록
			IF LTRIM(RTRIM(@ISR210)) <> ''
			BEGIN
				--등록된 FP코드가 없는 경우만 신규 등록
				IF	NOT EXISTS	(
								SELECT	사용인코드
								FROM	사원_사용인코드
								WHERE	사용인코드 = @ISR210
								)
					BEGIN
						----이전 등록된 FP코드의 해촉일 등록
						--UPDATE	사원_사용인코드
						--SET		해촉일자 = @ISR210_DT			--CONVERT(NVARCHAR(8), GETDATE(), 112)
						--WHERE	사원코드 = @DELEGATEMPNO
						--AND		보험사코드 = 'ISR210'
						--AND		(해촉일자 IS NULL OR 해촉일자 = '')
						--;

						--신규 FP코드 등록
						INSERT INTO 사원_사용인코드
									(	사용인코드
									,	사원코드
									,	보험사코드
									,	정산점포코드
									,	위촉일자
									,	해촉일자

									,	등록사원코드
									,	등록일자
									,	수정사원코드
									,	수정일자
									)
							VALUES	(	@ISR210
									,	@DELEGATEMPNO
									,	'ISR210'
									,	'0000000010'
									,	CASE WHEN ISDATE(@ISR210_DT) = 1
										THEN @ISR210_DT
										ELSE CONVERT(NVARCHAR(8), GETDATE(), 112)
										END			--CONVERT(NVARCHAR(8), GETDATE(), 112)
									,	NULL

									,	@등록사원코드
									,	GETDATE()
									,	@등록사원코드
									,	GETDATE()
									)
						;
					END
				ELSE
					SET @ISR210 = '';
			END

			--제일화재 FP코드 등록
			IF LTRIM(RTRIM(@ISR211)) <> ''
			BEGIN
				--등록된 FP코드가 없는 경우만 신규 등록
				IF	NOT EXISTS	(
								SELECT	사용인코드
								FROM	사원_사용인코드
								WHERE	사용인코드 =@ISR211
								)
					BEGIN
						----이전 등록된 FP코드의 해촉일 등록
						--UPDATE	사원_사용인코드
						--SET		해촉일자 = @ISR211_DT			--CONVERT(NVARCHAR(8), GETDATE(), 112)
						--WHERE	사원코드 = @DELEGATEMPNO
						--AND		보험사코드 = 'ISR211'
						--AND		(해촉일자 IS NULL OR 해촉일자 = '')
						--;

						--신규 FP코드 등록
						INSERT INTO 사원_사용인코드
									(	사용인코드
									,	사원코드
									,	보험사코드
									,	정산점포코드
									,	위촉일자
									,	해촉일자

									,	등록사원코드
									,	등록일자
									,	수정사원코드
									,	수정일자
									)
							VALUES	(	@ISR211
									,	@DELEGATEMPNO
									,	'ISR211'
									,	'0000000010'
									,	CASE WHEN ISDATE(@ISR211_DT) = 1
										THEN @ISR211_DT
										ELSE CONVERT(NVARCHAR(8), GETDATE(), 112)
										END			--CONVERT(NVARCHAR(8), GETDATE(), 112)
									,	NULL

									,	@등록사원코드
									,	GETDATE()
									,	@등록사원코드
									,	GETDATE()
									)
						;
					END
				ELSE
					SET @ISR211 = '';
			END

			--2016.05.12  농협손보 추가
			--농협손보 FP코드 등록
			IF LTRIM(RTRIM(@ISR212)) <> ''
			BEGIN
				--등록된 FP코드가 없는 경우만 신규 등록
				IF	NOT EXISTS	(
								SELECT	사용인코드
								FROM	사원_사용인코드
								WHERE	사용인코드 =@ISR212
								)
					BEGIN
						----이전 등록된 FP코드의 해촉일 등록
						--UPDATE	사원_사용인코드
						--SET		해촉일자 = @ISR211_DT			--CONVERT(NVARCHAR(8), GETDATE(), 112)
						--WHERE	사원코드 = @DELEGATEMPNO
						--AND		보험사코드 = 'ISR211'
						--AND		(해촉일자 IS NULL OR 해촉일자 = '')
						--;

						--신규 FP코드 등록
						INSERT INTO 사원_사용인코드
									(	사용인코드
									,	사원코드
									,	보험사코드
									,	정산점포코드
									,	위촉일자
									,	해촉일자

									,	등록사원코드
									,	등록일자
									,	수정사원코드
									,	수정일자
									)
							VALUES	(	@ISR212
									,	@DELEGATEMPNO
									,	'ISR212'
									,	'0000000010'
									,	CASE WHEN ISDATE(@ISR212_DT) = 1
										THEN @ISR212_DT
										ELSE CONVERT(NVARCHAR(8), GETDATE(), 112)
										END			--CONVERT(NVARCHAR(8), GETDATE(), 112)
									,	NULL

									,	@등록사원코드
									,	GETDATE()
									,	@등록사원코드
									,	GETDATE()
									)
						;
					END
				ELSE
					SET @ISR212 = '';
			END
		

			--신규 FP코드 테이블에 등록
			IF NOT EXISTS	(
							SELECT	EMP_JUMIN
							FROM	사원_사용인코드_신규업로드
							WHERE	EMP_JUMIN = @EMP_JUMIN
							)
			BEGIN
				INSERT INTO 사원_사용인코드_신규업로드
							(	EMP_JUMIN

							,	CD_COMPANY
							,	DELEGATEMPNO
							,	SAWOONNAME

							,	ISR101
							,	ISR102
							,	ISR103
							,	ISR104
							,	ISR105
							,	ISR106
							,	ISR107
							,	ISR108
							,	ISR109
							,	ISR110
							,	ISR111
							,	ISR112
							,	ISR113
							,	ISR114
							,	ISR115
							,	ISR116
							,	ISR117
							,	ISR118
							,	ISR119
							,	ISR120 -- 2017.01.04 처브라이프 추가
							
							,	ISR201
							,	ISR202
							,	ISR203
							,	ISR204
							,	ISR205
							,	ISR206
							,	ISR207
							,	ISR208
							,	ISR209
							,	ISR210
							,	ISR211
							--2016.05.12  농협손보 추가
							,	ISR212

							,	NO_REGIST
							,	DT_REGIST
							,	NO_MODIFY
							,	DT_MODIFY
							)
					VALUES	(	@EMP_JUMIN

							,	@CD_COMPANY
							,	@DELEGATEMPNO
							,	@SAWOONNAME

							,	@ISR101
							,	@ISR102
							,	@ISR103
							,	@ISR104
							,	@ISR105
							,	@ISR106
							,	@ISR107
							,	@ISR108
							,	@ISR109
							,	@ISR110
							,	@ISR111
							,	@ISR112
							,	@ISR113
							,	@ISR114
							,	@ISR115
							,	@ISR116
							,	@ISR117
							,	@ISR118
							,	@ISR119
							,	@ISR120
							
							,	@ISR201
							,	@ISR202
							,	@ISR203
							,	@ISR204
							,	@ISR205
							,	@ISR206
							,	@ISR207
							,	@ISR208
							,	@ISR209
							,	@ISR210
							,	@ISR211
							--2016.05.12  농협손보 추가
							,	@ISR212

							,	@등록사원코드
							,	GETDATE()
							,	@등록사원코드
							,	GETDATE()
							)
				;
			END

			IF	(	ISNULL(@ISR101_DT,'') <> ''		OR ISNULL(@ISR102_DT,'') <> ''	OR ISNULL(@ISR103_DT,'') <> ''	OR ISNULL(@ISR104_DT,'') <> '' 
				OR	ISNULL(@ISR105_DT,'') <> ''		OR ISNULL(@ISR106_DT,'') <> ''	OR ISNULL(@ISR107_DT,'') <> ''	OR ISNULL(@ISR108_DT,'') <> '' 
				OR	ISNULL(@ISR109_DT,'') <> ''		OR ISNULL(@ISR110_DT,'') <> ''	OR ISNULL(@ISR111_DT,'') <> ''	OR ISNULL(@ISR112_DT,'') <> '' 
				OR	ISNULL(@ISR113_DT,'') <> ''		OR ISNULL(@ISR114_DT,'') <> ''	OR ISNULL(@ISR115_DT,'') <> ''	OR ISNULL(@ISR116_DT,'') <> '' 
				OR	ISNULL(@ISR117_DT,'') <> ''		OR ISNULL(@ISR118_DT,'') <> ''	OR ISNULL(@ISR119_DT,'') <> ''	OR ISNULL(@ISR120_DT,'') <> '' 
				OR	ISNULL(@ISR201_DT,'') <> ''		OR ISNULL(@ISR202_DT,'') <> ''	OR ISNULL(@ISR203_DT,'') <> ''	OR ISNULL(@ISR204_DT,'') <> '' 
				OR	ISNULL(@ISR205_DT,'') <> ''		OR ISNULL(@ISR206_DT,'') <> ''	OR ISNULL(@ISR207_DT,'') <> ''	OR ISNULL(@ISR208_DT,'') <> '' 
				OR	ISNULL(@ISR209_DT,'') <> ''		OR ISNULL(@ISR210_DT,'') <> ''	OR ISNULL(@ISR211_DT,'') <> ''	OR ISNULL(@ISR212_DT,'') <> '' )
			BEGIN
				
				declare @직책코드 varchar(10);

				set @직책코드 = (SELECT 직책코드 from 사원마스터 where 사원코드 = @DELEGATEMPNO)
				
				if @직책코드 = 'Z01'
				begin
					UPDATE	사원마스터$$
					SET		협회등록상태	= 'A'
					,			수정사원코드	= @등록사원코드
					,			수정일자		= GETDATE()
					
					WHERE	사원코드 = @DELEGATEMPNO
	
					UPDATE	SY_SYSUSER$$
					SET		CD_AUTHORITY		= '99001'
					,			CD_ORG_AUTHORITY	= '99'
					,			NO_MODIST			= @등록사원코드
					,			DT_MODIFY				= GETDATE()
					WHERE	NO_EMP					= @DELEGATEMPNO
				end
			END

		END

	ELSE IF @MOD = 'D'
	
	BEGIN
		--기준년월 소득정산 자료 전체 삭제
	DELETE	
	FROM	사원_사용인코드_신규업로드  

	END
END

