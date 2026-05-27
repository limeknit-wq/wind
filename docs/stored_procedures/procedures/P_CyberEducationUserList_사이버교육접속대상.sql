-- =============================================
-- Author:		S.H.J
-- Create date: 2016.06.10
-- Description:	사이버교육 접속 대상

-- EXEC  P_CyberEducationUserList_사이버교육접속대상 '0000000001'
-- =============================================
CREATE PROCEDURE [dbo].[P_CyberEducationUserList_사이버교육접속대상]
@점포코드		AS NVARCHAR(10)

AS
BEGIN
	
	SET NOCOUNT ON;

    SELECT	HM.사원명
			, ''			AS	주민번호
			, HM.사원코드
			, ''			AS	이메일			--	HM.이메일
			, ''			AS	전화번호		--	HM.전화번호
			, ''			AS	휴대폰			--	HM.휴대폰
			, ''			AS	현주소우편번호	--	HM.현주소우편번호
			, ''			AS	현주소1			--	HM.현주소1
			, ''			AS	현주소2			--	HM.현주소2
			, HM.지점명
			, HM.직책
			, ''			AS	비밀번호
			, HM.입사일자
	
	FROM	사원마스터V				HM
			INNER JOIN	F_ORG_TopDown(@점포코드) CD ON HM.점포코드 = CD.점포코드
		--	INNER JOIN	점포마스터	CM	ON  HM.점포코드 = CM.점포코드
			INNER JOIN	SY_HRCODE	HR	ON	HR.CL_CODE = 'IS10' AND HM.직책코드 = HR.CD_CODE
	
	WHERE	HM.사원코드 NOT IN ('000000')
	AND		HM.직책코드 NOT IN ('G11','G12','G13','Z01')
	AND		ISNULL(HM.퇴직여부, 'F') = 'F'

	ORDER BY CD.순서2, HR.NO_SORT, HM.사원명

END

