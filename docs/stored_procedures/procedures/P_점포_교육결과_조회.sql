-- =============================================
-- Author:		손혜진
-- Create date: 2020.05.12
-- Description:	교육과정이수현황 - 교육일정 리스트
-- exec P_점포_교육결과_조회 '0000000000','3'
-- =============================================
CREATE PROCEDURE [dbo].[P_점포_교육결과_조회]
 @점포코드	VARCHAR(10) = ''
,@교육번호	BIGINT = 0
AS
BEGIN

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE @교육대상 VARCHAR(2)
	SELECT @교육대상 = 교육대상 FROM 점포_교육일정 WHERE 교육번호 = @교육번호

	IF @교육대상 = '01' BEGIN
	
	SELECT	 A.교육번호,C.교육과정명,A.점포코드,B.사업단명,B.본부명,B.지점명
			,A.진행상태
			,A.사원코드, A.교육완료일
			,A.재적인원,A.교육수료인원
			, CASE WHEN A.재적인원 <> 0 THEN round((convert(float,A.교육수료인원)/convert(float,A.재적인원)*100),1) 
			ELSE 0
			END AS 교육이수율
			,A.파일명,A.비고
			, 0 AS CHK
			, A.본사승인일자
	FROM	점포_교육결과 A
	INNER JOIN
			F_ORG_TopDown(@점포코드) B
	ON		A.점포코드 = B.점포코드
	INNER JOIN
			점포_교육일정 C
	ON		A.교육번호 = C.교육번호
	AND		C.교육번호 = @교육번호
	
	ORDER BY 순서3

	END 

	ELSE IF @교육대상 <> '01' BEGIN

	SELECT	 A.교육번호,C.교육과정명,A.점포코드
			,A.진행상태
			,A.사원코드, A.교육완료일, B.사원명
			,B.재직구분
			,B.사업단명, B.본부명, B.지점명
			,A.파일명,A.비고
			,B.재직구분명
			, 0 AS CHK
			, A.본사승인일자
	FROM	점포_교육결과 A
	INNER JOIN
			사원마스터V B
	ON		A.사원코드 = B.사원코드
	INNER JOIN
			F_ORG_TopDown(@점포코드) CM
	ON		B.직상점포코드 = CM.점포코드
	INNER JOIN
			점포_교육일정 C
	ON		A.교육번호 = C.교육번호
	AND		C.교육번호 = @교육번호
	
	ORDER BY B.점포코드

	END
	
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

END
