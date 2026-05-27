-- =============================================
-- Author:		오종민
-- Create date: 2019.05.27
-- Description:	성적 및 유지율 데이터 산출월 기준 전체 집계

/*

    
	EXEC P_ScoreKeepRatePer_성적및유지율_전체_집계 '201907'
	-- 16분

	EXEC P_ScoreKeepRatePer_성적및유지율_전체_집계 '201905'

	EXEC P_ScoreKeepRatePer_성적및유지율_전체_집계 '201804'
	EXEC P_ScoreKeepRatePer_성적및유지율_전체_집계 '201803'
	EXEC P_ScoreKeepRatePer_성적및유지율_전체_집계 '201802'
	EXEC P_ScoreKeepRatePer_성적및유지율_전체_집계 '201801'
	EXEC P_ScoreKeepRatePer_성적및유지율_전체_집계 '201712'
	EXEC P_ScoreKeepRatePer_성적및유지율_전체_집계 '201711'
	EXEC P_ScoreKeepRatePer_성적및유지율_전체_집계 '201710'
	EXEC P_ScoreKeepRatePer_성적및유지율_전체_집계 '201709'
	EXEC P_ScoreKeepRatePer_성적및유지율_전체_집계 '201708'
	EXEC P_ScoreKeepRatePer_성적및유지율_전체_집계 '201707'
	EXEC P_ScoreKeepRatePer_성적및유지율_전체_집계 '201706'
	EXEC P_ScoreKeepRatePer_성적및유지율_전체_집계 '201705'
	EXEC P_ScoreKeepRatePer_성적및유지율_전체_집계 '201704'
	EXEC P_ScoreKeepRatePer_성적및유지율_전체_집계 '201703'
	EXEC P_ScoreKeepRatePer_성적및유지율_전체_집계 '201702'
	EXEC P_ScoreKeepRatePer_성적및유지율_전체_집계 '201701'
	EXEC P_ScoreKeepRatePer_성적및유지율_전체_집계 '201612'
	EXEC P_ScoreKeepRatePer_성적및유지율_전체_집계 '201611'
	EXEC P_ScoreKeepRatePer_성적및유지율_전체_집계 '201610'
	EXEC P_ScoreKeepRatePer_성적및유지율_전체_집계 '201609'
	EXEC P_ScoreKeepRatePer_성적및유지율_전체_집계 '201608'
	EXEC P_ScoreKeepRatePer_성적및유지율_전체_집계 '201607'
	EXEC P_ScoreKeepRatePer_성적및유지율_전체_집계 '201606'
*/
-- =============================================
CREATE PROCEDURE [dbo].[P_ScoreKeepRatePer_성적및유지율_전체_집계](
	@산출년월 VARCHAR(6) = ''
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	-- 생성할 데이터의 산출년월 + 1해서 실행
	SET @산출년월 = CONVERT(VARCHAR(6), DATEADD(MONTH, 1, @산출년월 + '01'), 112)

	--1.생보 집계
	EXEC P_ScoreKeepRatePer_성적및유지율_집계 'I', @산출년월, 'ISR101', ''
	EXEC P_ScoreKeepRatePer_성적및유지율_집계 'I', @산출년월, 'ISR107', ''
	EXEC P_ScoreKeepRatePer_성적및유지율_집계 'I', @산출년월, 'ISR103', ''
	EXEC P_ScoreKeepRatePer_성적및유지율_집계 'I', @산출년월, 'ISR108', ''
	EXEC P_ScoreKeepRatePer_성적및유지율_집계 'I', @산출년월, 'ISR106', ''
	EXEC P_ScoreKeepRatePer_성적및유지율_집계 'I', @산출년월, 'ISR121', ''
	EXEC P_ScoreKeepRatePer_성적및유지율_집계 'I', @산출년월, 'ISR112', ''

	--2.손보 집계
	EXEC P_ScoreKeepRatePer_성적및유지율_집계 'I', @산출년월, 'ISR201', ''  --KB손보
	EXEC P_ScoreKeepRatePer_성적및유지율_집계 'I', @산출년월, 'ISR202', ''  --DB손보
	EXEC P_ScoreKeepRatePer_성적및유지율_집계 'I', @산출년월, 'ISR205', ''  --메리츠화재
	EXEC P_ScoreKeepRatePer_성적및유지율_집계 'I', @산출년월, 'ISR206', ''  --한화손보
	EXEC P_ScoreKeepRatePer_성적및유지율_집계 'I', @산출년월, 'ISR207', ''  --현대해상
	EXEC P_ScoreKeepRatePer_성적및유지율_집계 'I', @산출년월, 'ISR210', ''  --삼성화재

	-- 3. 계약랭킹 성적 재마감
	exec P_ScoreKeepRatePer_계약_랭킹성적재마감 @산출년월

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
