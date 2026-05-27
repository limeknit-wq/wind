/*========================================================*/
-- 작성일	:	2017.02.06
-- 작성자	:	서정배
-- 설명		:	교육신청 - 교육과정 리스트 조회
-- 변경이력	:	
-- EXEC P_EducationRequest_교육과정조회 '20170101','20170206'
/*========================================================*/
CREATE PROCEDURE [dbo].[P_EducationRequest_교육과정조회]
 @EDU_SDT			AS	NVARCHAR(8)	-- 교육시작일자범위
,@EDU_EDT			AS	NVARCHAR(8)	-- 교육시작일자범위
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	SELECT	 일련번호
			,교육주체
			,교육과정
			,교육내용
			,신청대상
			,등록사원
			,등록일자
			,수정사원
			,수정일자
	FROM	IS_교육과정	EM
	WHERE	1=1
	ORDER BY 등록일자 DESC
	;
END

