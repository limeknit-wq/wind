/*========================================================*/
-- 작성일	:	2017.02.07
-- 작성자	:	서정배
-- 설명		:	교육신청 - 교육일정 리스트 조회
-- 변경이력	:	
-- EXEC P_EducationSchedule_교육일정조회 '20170101','20170206'
/*========================================================*/
CREATE PROCEDURE [dbo].[P_EducationSchedule_교육일정조회]
 @EDU_SEQ			AS  BIGINT
,@EDU_SDT			AS	NVARCHAR(8)	-- 교육시작일자범위
,@EDU_EDT			AS	NVARCHAR(8)	-- 교육시작일자범위
AS
BEGIN
	SET NOCOUNT ON;

	SELECT	 일련번호
			,과정_일련번호
			,교육일자
			,시작시간
			,종료시간
			,신청시작일자
			,신청종료일자
			,정원
			,장소
	FROM	IS_교육일정	ES
	WHERE	과정_일련번호 = @EDU_SEQ
	AND     교육일자 BETWEEN @EDU_SDT AND @EDU_EDT
	ORDER BY 교육일자 DESC
	;
END

