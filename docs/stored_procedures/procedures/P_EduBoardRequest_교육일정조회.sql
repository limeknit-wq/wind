
 
CREATE PROC [dbo].[P_EduBoardRequest_교육일정조회]
/*========================================================*/
-- 작성일	:	2016.06.09
-- 작성자	:	 
-- 설명		:	교육신청 - 교육일정 리스트 조회
-- 변경이력	:	20190313 - 교육일자를 교육시작일과 교육종료일로 나누고 변경.
--select * from IS_EDUCATION_MAIN
-- EXEC P_EduBoardRequest_교육일정조회 '20160609','20160809'
/*========================================================*/
 @EDU_SDT			AS	NVARCHAR(8)	-- 교육시작일자범위
,@EDU_EDT			AS	NVARCHAR(8)	-- 교육시작일자범위
AS

BEGIN
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON


	SELECT	EM.EDU_SEQ
	,		EM.EDU_ISRCD
	,		EM.EDU_SDT
	,		EM.EDU_EDT
	,		EM.EDU_DT
	,		EM.EDU_STM
	,		EM.EDU_ETM
	,		EM.EDU_CURRICULUM
	,		EM.EDU_COURSEDETAIL
	,		EM.EDU_PLACE
	,		EM.TIMELIMIT_SDT
	,		EM.TIMELIMIT_EDT
	,		EM.MAX_PERSON
	--신청등록 가능여부 조사
	,		CASE WHEN ER.PERSON_CNT >= EM.MAX_PERSON
			THEN	'F'
			ELSE	CASE WHEN CONVERT(NVARCHAR(8), GETDATE(), 112) BETWEEN TIMELIMIT_SDT AND TIMELIMIT_EDT
					THEN 'T'
					ELSE 'F'
					END
			END					AS CAN_REQUEST
			
	
	,		EM.EDU_BIGO
	FROM	IS_EDUCATION_MAIN	EM
			LEFT OUTER JOIN (
							SELECT	EDU_IDX
							,		COUNT(*)	AS PERSON_CNT
							FROM	IS_EDUCATION_REQUEST
							WHERE	1=1
							--2014.04.28 박종규
							AND		YN_APPLY = 'T'
							GROUP BY EDU_IDX
							)	ER
				ON	EM.EDU_SEQ = ER.EDU_IDX
	WHERE	1=1
	AND		EM.EDU_SDT BETWEEN @EDU_SDT AND @EDU_EDT
	ORDER BY EM.EDU_SDT DESC, EM.EDU_SEQ
	;
	
END

