

CREATE PROC [dbo].[P_ContractManagerModify_계약관리자_전체일치]
/*========================================================*/
-- 작성일	:	2014.12.08
-- 작성자	:	OH.J.S
-- 설명		:	계약관리자 변경 - 수금인 = 관린 모두 일치 시킴
-- 변경이력	:	원수사별 업데이트
--				본사 대표코드 제외
-- EXEC USP_ContractManagerModify_Batch01
-- SELECT * FROM IS_ORIGINCONTACT WHERE CD_COMPANY <> 'AAKG'
-- SELECT * FROM OG_DEPT WHERE NM_DEPT LIKE '%서부산%'
/*========================================================*/
 @보험사코드				AS	NVARCHAR(10)
,@NO_REGIST				AS	NVARCHAR(10)
AS

BEGIN

SET NOCOUNT ON

		--계약정보 변경 이력
		INSERT INTO CR_CONTRACT_HISTORY
				(	MODIFY_YYMM
				,	CONTACTNO
				,	ISRCORPCD
				
				,	BF_NO_EMP_M
				,	BF_NM_KORNAME_M
				,	BF_NO_EMP_S
				,	BF_NM_KORNAME_S
				,	BF_NO_EMP_O
				--,	BF_NM_KORNAME_O

				,	AF_NO_EMP_M
				,	AF_NM_KORNAME_M
				,	AF_NO_EMP_S
				,	AF_NM_KORNAME_S
				,	AF_NO_EMP_O
				--,	AF_NM_KORNAME_O
				
				,	MODIFY_MEMO
				
				,	NO_REGIST
				,	DT_REGIST
				,	NO_MODIFY
				,	DT_MODIFY
				)
		SELECT	CONVERT(NVARCHAR(6), GETDATE(), 112)
		,		OC.증권번호
		,		OC.보험사코드

		,		''
		,		''
		,		''
		,		''
		,		OC.관리사원코드
		--,		OC.ORIGINEMPNM

		,		''
		,		''
		,		''
		,		''
		,		OC.수금사원코드
		--,		OC.RCVEMPNM

		,		'일괄변경'
				
		,		@NO_REGIST
		,		GETDATE()
		,		@NO_REGIST
		,		GETDATE()
		FROM	계약마스터	OC
				LEFT OUTER JOIN	(
								SELECT	보험사코드
								,		사용인코드
								FROM	사원_사용인코드
								WHERE	사원코드 = '203739'		--본사전용임시사번
								)	JC
					ON	OC.보험사코드 = JC.보험사코드 AND OC.수금사용인코드 = JC.사용인코드
				LEFT OUTER JOIN 사원마스터	HU	ON	OC.관리사원코드 = HU.사원코드
				LEFT OUTER JOIN 점포마스터	BR	ON	HU.점포코드 = BR.점포코드

		WHERE	JC.사용인코드 IS NULL
		AND		(
				OC.관리인사용인코드 <> OC.수금사용인코드	--수금인과 계약관리자 상이건만
		OR		OC.관리사원코드	<> OC.수금사원코드
				)
		AND		OC.보험사코드 = @보험사코드

		--2014.12.18 제외소속
		AND		BR.과거조직코드 NOT IN ('A901001','A901002','A901003')
		;


		-- 장기/일반 계약
		UPDATE	OC
		SET		OC.관리인사용인코드		= 수금사용인코드
		,		OC.관리사원코드			= 수금사원코드
		--,		OC.ORIGINEMPNM			= RCVEMPNM
	
		,		OC.수정사원코드			= @NO_REGIST
		,		OC.수정일자				= GETDATE()

		FROM	계약마스터	OC
				LEFT OUTER JOIN	(
								SELECT	보험사코드
								,		사용인코드
								FROM	사원_사용인코드
								WHERE	사원코드 = '203739'		--본사전용임시사번
								)	JC
					ON	OC.보험사코드 = JC.보험사코드 AND OC.수금사용인코드 = JC.사용인코드
				LEFT OUTER JOIN 사원마스터	HU	ON	OC.관리사원코드 = HU.사원코드
				LEFT OUTER JOIN 점포마스터	BR	ON	HU.점포코드 = BR.점포코드

		WHERE	JC.사용인코드 IS NULL
		AND		(
				OC.관리인사용인코드 <> OC.수금사용인코드	--수금인과 계약관리자 상이건만
		OR		OC.관리사원코드	<> OC.수금사원코드
				)
		AND		OC.보험사코드 = @보험사코드

		--2014.12.18 제외소속
		AND		BR.과거조직코드 NOT IN ('A901001','A901002','A901003')
		;
	
END

