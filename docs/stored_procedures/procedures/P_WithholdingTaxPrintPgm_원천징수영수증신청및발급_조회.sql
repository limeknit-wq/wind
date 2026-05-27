-- =============================================
-- Author:		S.H.J
-- Create date: 2016.11.04
-- Description:	원천징수영수증 신청 및 발급
-- =============================================
CREATE PROCEDURE [dbo].[P_WithholdingTaxPrintPgm_원천징수영수증신청및발급_조회]
@TABINDEX			AS INT
, @점포코드			AS NVARCHAR(10)
, @신청사원코드		AS NVARCHAR(10)
, @시작일자			AS NVARCHAR(8)
, @종료일자			AS NVARCHAR(8)
, @상태				AS NVARCHAR(10)
AS
BEGIN
	  
	SET NOCOUNT ON;
	
	IF @TABINDEX = 0	-- 신청
	BEGIN
		SELECT	WT.신청번호
		,		WT.신청일자
		,		WT.발급상태
		,		HM.단축본부명 AS 본부명
		,		HM.지사명
		,		HM.지점명
		,		WT.사원코드
		,		HM.사원명
		,		HM.직책
		,		HM.주민번호
		,		WT.귀속년도
		,		WT.제출처
		,		WT.용도
		,		WT.비고
 
		,		WT.출력여부
		,		CONVERT(NVARCHAR(8),WT.출력일자,112)  AS 출력일자
		,		WT.불가사유
		,		CASE WHEN WT.주민번호비공개 = 'T' THEN 1 ELSE 0 END AS 주민번호비공개
		
		,		WT.승인여부
		,		CONVERT(NVARCHAR(8),WT.승인일자,112)  AS 승인일자
		,		WT.승인사원
		,		HM2.사원명		AS 승인_사원명
		,		HM2.소속조직명	AS 승인_조직명

		,		WT.등록사원코드
		,		WT.수정사원코드
				
		FROM	사원_원천징수영수증발급						WT
				LEFT OUTER JOIN 사원마스터V					HM WITH(NOLOCK) ON WT.사원코드 = HM.사원코드
				LEFT OUTER JOIN 사원마스터V					HM2 WITH(NOLOCK) ON WT.승인사원 = HM2.사원코드
				INNER JOIN F_ORG_TopDown_현시점(@점포코드)	CD ON HM.점포코드 = CD.점포코드

		WHERE	WT.신청일자	BETWEEN @시작일자 AND @종료일자
		AND		WT.발급상태	LIKE @상태 +'%'
		AND		WT.사원코드	LIKE @신청사원코드 +'%'
		
		ORDER BY WT.신청번호 DESC
	END

	ELSE IF @TABINDEX = 1	-- 승인
	BEGIN
		SELECT	WT.신청번호
		,		WT.신청일자
		,		WT.발급상태
		,		HM.단축본부명 AS 본부명
		,		HM.지사명
		,		HM.지점명
		,		WT.사원코드
		,		HM.사원명
		,		HM.직책
		,		HM.주민번호
		,		WT.귀속년도
		,		WT.제출처
		,		WT.용도
		,		WT.비고

		,		WT.출력여부
		,		CONVERT(NVARCHAR(8),WT.출력일자,112)  AS 출력일자
		,		WT.불가사유
		,		WT.주민번호비공개
				
		,		WT.승인여부
		,		CONVERT(NVARCHAR(8),WT.승인일자,112)  AS 승인일자 
		,		WT.승인사원
		,		HM2.사원명		AS 승인_사원명
		,		HM2.소속조직명	AS 승인_조직명

		,		WT.등록사원코드
		,		WT.수정사원코드
				
		FROM	사원_원천징수영수증발급						WT
				LEFT OUTER JOIN 사원마스터V					HM WITH(NOLOCK) ON WT.사원코드 = HM.사원코드
				LEFT OUTER JOIN 사원마스터V					HM2 WITH(NOLOCK) ON WT.승인사원 = HM2.사원코드
				INNER JOIN F_ORG_TopDown_현시점(@점포코드)	CD ON HM.점포코드 = CD.점포코드

		WHERE	WT.신청일자	BETWEEN @시작일자 AND @종료일자
		AND		WT.발급상태	= '01'
		AND		WT.사원코드	LIKE @신청사원코드 +'%'
		
		ORDER BY WT.신청번호 DESC
	END

	ELSE IF @TABINDEX = 2	-- 발급 내역
	BEGIN
		SELECT	WT.신청번호
		,		WT.신청일자
		,		WT.발급상태
		,		HM.단축본부명 AS 본부명
		,		HM.지사명
		,		HM.지점명
		,		WT.사원코드
		,		HM.사원명
		,		HM.직책
		,		HM.주민번호
		,		WT.귀속년도
		,		WT.제출처
		,		WT.용도
		,		WT.비고
 
		,		WT.출력여부
		,		CONVERT(NVARCHAR(8),WT.출력일자,112)  AS 출력일자 
		,		WT.불가사유
		,		WT.주민번호비공개
		
		,		WT.승인여부
		,		CONVERT(NVARCHAR(8),WT.승인일자,112)  AS 승인일자
		,		WT.승인사원
		,		HM2.사원명		AS 승인_사원명
		,		HM2.소속조직명	AS 승인_조직명
				
		FROM	사원_원천징수영수증발급						WT
				LEFT OUTER JOIN 사원마스터V					HM WITH(NOLOCK) ON WT.사원코드 = HM.사원코드
				LEFT OUTER JOIN 사원마스터V					HM2 WITH(NOLOCK) ON WT.승인사원 = HM2.사원코드
				INNER JOIN F_ORG_TopDown_현시점(@점포코드)	CD ON HM.점포코드 = CD.점포코드

		WHERE	WT.신청일자	BETWEEN @시작일자 AND @종료일자
		AND		WT.발급상태	= '03'
		AND		WT.사원코드	LIKE @신청사원코드 +'%'
		
		ORDER BY WT.신청번호 DESC
	END 

END

