-- =============================================
-- Author:		S.H.J
-- Create date: 2016.10.10
-- Description:	설문조사 결과 조회
-- EXEC P_QuestionInvestigation_설문조사결과_조회 'M',1
-- EXEC P_QuestionInvestigation_설문조사결과_조회 'L',1 
-- =============================================
CREATE PROCEDURE [dbo].[P_QuestionInvestigation_설문조사결과_조회]
@MOD			AS NVARCHAR(1)
, @대분류		AS INT
 
AS
BEGIN
	 
	SET NOCOUNT ON;
	
	IF @MOD = 'M'
	BEGIN
		SELECT	QM.대분류, QM.제목, QM.사용여부
		FROM	SY_설문관리				QM		 
		WHERE	QM.중분류 = 0
		AND		QM.소분류 = 0
	END

	ELSE IF @MOD = 'L'
	BEGIN
		SELECT	QM.대분류
		,		QM.중분류
		,		QM.소분류 
		,		QM.문항
		,		QM.답변		AS 보기
		,		QI.답변	
		,		QM.점수
		
		,		QI.등록사원코드
		,		HM.소속조직명
		FROM	SY_설문관리					QM
				LEFT OUTER JOIN SY_설문결과	QI	ON QM.대분류 = QI.대분류 AND QM.중분류 = QI.중분류 AND QM.소분류 = QI.소분류
				LEFT OUTER JOIN 사원마스터V	HM (NOLOCK)	ON QI.등록사원코드 = HM.사원코드	

		WHERE	QM.대분류 = @대분류
		AND		QM.중분류 <> 0

		ORDER BY QM.대분류, QM.중분류, QM.소분류
	END
 
	
	 
END

