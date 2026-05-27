

CREATE PROC [dbo].[P_EduBoardRequest_교육신청자조회]
/*========================================================*/
-- 작성일	:	2013.01.14
-- 작성자	:	OH.J.S
-- 설명		:	교육신청 - 신청자 리스트
-- 변경이력	:	2019/03/15 김진영 : 직상점포코드 이용, 본부지점팀 통합
-- SELECT * from IS_EDUCATION_REQUEST
-- SELECT * from IS_EDUCATION_MAIN
-- EXEC P_EduBoardRequest_교육신청자조회 '0000000001','','4'
/*========================================================*/
 @점포코드			AS	NVARCHAR(10)
 --@CD_REGION		AS	NVARCHAR(10)
--,@CD_DIVISION		AS	NVARCHAR(10)
--,@CD_BRANCH		AS	NVARCHAR(10)
--,@CD_TEAM			AS	NVARCHAR(10)
,@NO_EMP			AS	NVARCHAR(10)

,@EDU_IDX			AS  NVARCHAR(20)
AS

BEGIN
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON

		
		
		DECLARE @본부코드	NVARCHAR(10)	=	''
		DECLARE @지사코드	NVARCHAR(10)	=	''
		DECLARE @지점코드	NVARCHAR(10)	=	''
		DECLARE @팀코드		NVARCHAR(10)	=	''
		DECLARE @점포레벨	NVARCHAR(1)	=	''

		select @NO_EMP = isnull(@NO_EMP, '')
		select @EDU_IDX = isnull(@EDU_IDX, '')

		SELECT @점포레벨 = 점포레벨 FROM 점포마스터 WHERE 점포코드 = @점포코드

--		IF @점포레벨 = '2'
--			BEGIN
--				SET @본부코드 = @점포코드
--				SET @지사코드 = ''
--				SET @지점코드 = ''
--				SET @팀코드   = ''
--			END
--		ELSE IF @점포레벨 = '4'
--			BEGIN
--				SELECT @본부코드 = 직상점포코드 FROM 점포마스터 WHERE 점포코드 = @점포코드
--				SET @지사코드 = @점포코드
--				SET @지점코드 = ''
--				SET @팀코드   = ''
--			END
--		ELSE IF @점포레벨 = '5'
--			BEGIN
--				SELECT @지사코드 = 직상점포코드 FROM 점포마스터 WHERE 점포코드 = @점포코드
--				SELECT @본부코드 = 직상점포코드 FROM 점포마스터 WHERE 점포코드 = @지사코드
--				SET @지점코드 = @점포코드
--				SET @팀코드   = ''
--			END
--		ELSE IF @점포레벨 = '6'
--			BEGIN
--				SELECT @지점코드 = 직상점포코드 FROM 점포마스터 WHERE 점포코드 = @점포코드
--				SELECT @지사코드 = 직상점포코드 FROM 점포마스터 WHERE 점포코드 = @지점코드
--				SELECT @본부코드 = 직상점포코드 FROM 점포마스터 WHERE 점포코드 = @지사코드
--				SET @팀코드 = @점포코드
--			END

	SELECT	--RG.점포코드		AS CD_REGION
			RG.점포명		AS NM_REGION
	,		DV.점포코드		AS CD_DIVISION
	,		DV.점포명		AS NM_DIVISION
		--	BR.점포코드		AS CD_BRANCH
	,		BR.점포명		AS NM_BRANCH
	
	,		ER.NO_EMP
	,		HU.사원명		AS NM_KORNAME
	,		HU.본부			AS CD_REGION
	,		HU.지점			AS CD_BRANCH
	,		S1.NM_CODE		AS NM_JOBRES
	
	,		ER.SEQNO
	,		ER.EDU_IDX
	--,		ER.NO_EMP
	,		ER.NO_HP
	,		ER.DT_REQUEST
	,		ER.YN_APPLY
	,		ER.YN_ATTEND
	,		ER.BIGO

	,		EM.EDU_CURRICULUM
	,		HU.직상점포코드

	FROM	IS_EDUCATION_REQUEST				ER
			LEFT OUTER JOIN 사원마스터V			HU	ON	ER.NO_EMP = HU.사원코드
			--LEFT OUTER JOIN OG_BRANCH_TEAMGROUP	TG	ON	TG.BR_TEAMCODE = HU.BR_TEAMCODE
			LEFT OUTER JOIN 점포마스터			BR	ON	HU.점포코드 = BR.점포코드			--지점
			LEFT OUTER JOIN 점포마스터			DV	ON	BR.직상점포코드 = DV.점포코드		--지사
			LEFT OUTER JOIN 점포마스터			RG	ON	DV.직상점포코드 = RG.점포코드		--지역(본부)

			LEFT OUTER JOIN IS_EDUCATION_MAIN	EM	ON	ER.EDU_IDX = EM.EDU_SEQ
			LEFT OUTER JOIN SY_HRCODE			S1	ON	S1.CL_CODE = 'IS10' AND HU.직책코드 = S1.CD_CODE
			INNER JOIN F_ORG_TOPDOWN(@점포코드) C	ON C.점포코드 = HU.직상점포코드
			
	WHERE	1=1
	AND		ER.EDU_IDX = @EDU_IDX

	--AND		(len(@본부코드)=0 OR RG.점포코드 = @본부코드)
	--
	--AND		(len(@지사코드)=0 OR DV.점포코드 = @지사코드)
	--
	--AND		(len(@지점코드)=0 OR BR.점포코드 = @지점코드)
	--
	--AND		(len(@팀코드)=0 OR HU.팀 = @팀코드)

	AND		(len(@NO_EMP)=0 OR ER.NO_EMP = @NO_EMP)

	ORDER BY ER.DT_REQUEST
	;
 
END


