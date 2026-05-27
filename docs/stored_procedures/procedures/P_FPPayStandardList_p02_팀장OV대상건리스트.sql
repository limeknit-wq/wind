-- =============================================
-- Author:		BSPARK
-- Create date: 2016.09.12
-- Description:	FP수수료 산출(본사) - 팀장OV 대상건 리스트

-- EXEC P_FPPayStandardList_p02_팀장OV대상건리스트 '213392','201605'
-- =============================================
CREATE PROCEDURE [dbo].[P_FPPayStandardList_p02_팀장OV대상건리스트]
 @NO_EMP			AS	NVARCHAR(10) 
,@ACCYYMM			AS	NVARCHAR(6)


AS
BEGIN

DECLARE @DEPT_NO		AS NVARCHAR(20)

SELECT @DEPT_NO = 점포코드 FROM 사원마스터 WHERE 사원코드 = @NO_EMP -- 0000000234
	
	SET NOCOUNT ON;

		--팀원 상세 내역
		SELECT	업적년월
				,DT.점포명		AS 점포명
				,수수료항목코드
				,사원번호
				,HU.사원명		AS 기여자명
				,S1.NM_CODE		AS 보험사명
				,증권번호
				,회차
				,환산수정P
				,K율*100		AS K율
				,K환산
				,S2.NM_CODE		AS 팀장등급
				,지급율
				,지급금액
				,계약상태
				,K환산조직합

		FROM	FAV5_OV_PAYHIS		PH
				LEFT OUTER JOIN SY_HRCODE	S1	ON	S1.CL_CODE = 'IS01' AND PH.보험사코드 = S1.CD_CODE
				LEFT OUTER JOIN 점포마스터  DT  ON  DT.점포코드 = PH.점포코드
				LEFT OUTER JOIN 사원마스터  HU  ON  HU.사원코드 = PH.기여자번호
				LEFT OUTER JOIN SY_HRCODE   S2  ON  S2.CL_CODE = 'IS892' AND PH.등급타입 = S2.CD_CODE

		WHERE	업적년월 = @ACCYYMM
		AND		사원번호 = @NO_EMP

		ORDER BY S1.NO_SORT, PH.보험사코드;

		
		--팀장 팀정보
		SELECT	사원명
				,DT.지점명
				,DT.팀명
		FROM 사원마스터 HU
			LEFT OUTER JOIN (select * from F_ORG_TopDown_과거시점조직연동(@DEPT_NO,@ACCYYMM))  DT  ON  HU.팀 = DT.팀
		WHERE DT.팀명 IS NOT NULL
		AND 사원코드 = @NO_EMP;


END

