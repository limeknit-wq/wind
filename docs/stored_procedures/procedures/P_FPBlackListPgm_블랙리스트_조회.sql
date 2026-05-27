-- =============================================
-- Author:		S.H.J
-- Create date: 2016.06.03
-- Description:	FP블랙리스트 조회

-- EXEC P_FPBlackListPgm_블랙리스트_조회 '0000000001','',''
-- DELETE FROM 사원_블랙_사고자리스트 WHERE 일련번호 = 72
-- =============================================
CREATE PROCEDURE [dbo].[P_FPBlackListPgm_블랙리스트_조회]
@사원코드		AS VARCHAR(10)
,@주민번호		AS VARCHAR(13)
,@성명			AS VARCHAR(50)

AS
BEGIN
	
	SET NOCOUNT ON;
	
	SELECT	BL.일련번호
			, CONVERT(NVARCHAR(8), BL.등록일자, 112)	AS 신청일자
			
			, BL.사원번호
			, BL.성명
			, BL.주민등록번호
			, HM.단축본부명		AS 본부명
			, HM.지사명 
			, HM.지점명 
			
			, BL.사건사고구분
			, BL.사건사고내용
			, BL.조치내용


	FROM	사원_블랙_사고자리스트				BL
			LEFT OUTER JOIN	사원마스터V			HM	ON BL.사원번호 = HM.사원코드
			--INNER JOIN F_ORG_TopDown(@점포코드)	CD	ON HM.지점 = CD.점포코드
	
	WHERE	BL.주민등록번호 LIKE @주민번호 +'%'
	AND		BL.사원번호		LIKE @사원코드 +'%'	
	AND		BL.성명			LIKE @성명 +'%'	

	ORDER BY BL.일련번호 


END

