-- =============================================
-- Author:		S.H.J
-- Create date: 2016.10.10
-- Description:	설문조사 결과 조회
-- EXEC P_QuestionInvestigationResult_설문조사결과_조회 'M',1,''
-- EXEC P_QuestionInvestigationResult_설문조사결과_조회 'L',1,''
-- =============================================
CREATE PROCEDURE [dbo].[P_QuestionInvestigationResult_설문조사결과_조회]
@MOD			AS NVARCHAR(1)
 
, @대분류		AS INT
, @제목			AS NVARCHAR(500)
 
AS
BEGIN
	 
	SET NOCOUNT ON;
	
	IF @MOD = 'M'
	BEGIN
		SELECT	QM.대분류, QM.제목, QM.부제, QM.사용여부
		FROM	SY_설문관리				QM		 
		WHERE	QM.중분류 = 0
		AND		QM.소분류 = 0
		AND		QM.제목 LIKE @제목 +'%'
	END

	ELSE IF @MOD = 'L'
	BEGIN
		SELECT	QM.대분류
		,		QM.중분류
		,		QM.소분류
		,		QM.모드 
		,		ISNULL(QM.제목,'')			AS 제목
		,		ISNULL(QM.문항,'')			AS 문항
		,		ISNULL(QM.답변,'')			AS 보기
		,		ISNULL(QI.답변,'')			AS 답변
		,		CASE WHEN QM.모드 = '보기' THEN QM.점수 ELSE NULL END			AS 점수
		
		,		ISNULL(QI.등록사원코드,'')	AS 사원코드
		,		ISNULL(HM.사원명,'')		AS 사원명
		,		ISNULL(HM.소속조직명,'')	AS 소속조직명	
		FROM	SY_설문관리							QM
				LEFT OUTER JOIN SY_설문결과			QI	ON QM.대분류 = QI.대분류 AND QM.중분류 = QI.중분류 AND QM.소분류 = QI.소분류
				LEFT OUTER JOIN 사원마스터V			HM (NOLOCK)	ON QI.등록사원코드 = HM.사원코드	
				 

		WHERE	QM.대분류 = @대분류
		--AND		QM.중분류 <> 0

		ORDER BY QM.대분류, QM.중분류, QM.소분류
	END
  
END

