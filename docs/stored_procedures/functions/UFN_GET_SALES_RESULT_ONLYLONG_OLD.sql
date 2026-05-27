-- Type: SQL_INLINE_TABLE_VALUED_FUNCTION

 
CREATE FUNCTION [dbo].[UFN_GET_SALES_RESULT_ONLYLONG_OLD]
/*========================================================*/
-- 작성일	:	2016.06.29
-- 작성자	:	
-- 설명		:	기간별 유실적 현황 조회(장기 월납만)
-- 변경이력	:	2016.10.12 S.H.J 계약_장기계약업로드 => 계약_장기신계약업로드로 테이블 이름 변경
-- SELECT U.* FROM  DBO.[UFN_GET_SALES_RESULT_ONLYLONG]('20160601','20160630', '')	U
 
/*========================================================*/
(	
 @CUR_MON_S				AS	NVARCHAR(8)
,@CUR_MON_E				AS	NVARCHAR(8)

,@RECEIVE_STS			AS	NVARCHAR(10)
)

RETURNS TABLE
AS
 
	RETURN

	--당시 소속으로
	--유실적 (장기 + 일반 + 자동차)
	SELECT	NR.CD_BRANCH				AS CD_DEPT
	,		NR.BR_TEAMCODE				AS BR_TEAMCODE
	,		NR.NO_EMP					AS NO_EMP
	,		MAX(CASE 
				WHEN BR.점포코드 IN ('0000000019','0000000020',
									 '0000000023','0000000024',
									 '0000000025','0000000033',
									 '0000000034','0000000895',
									 '0000000896','0000000897',
									 '0000000910','0000000911',
									 '0000000912','0000000913',
									 '0000000914','0000000915',
									 '0000000916','0000000917',
									 '0000000920','0000000921',
									 '0000000922')		--		select * from 점포마스터 where LEFT(과거조직코드, 3) = 'A90' 		
				THEN 'F'
				ELSE AC.점포영업유무
				END)					AS YN_LEASEDISPLAY		--영업중인 점포만 보이게 2012.11.14	박종규 차장님

	,		SUM(NR.TOT_REC)				AS TOT_REC
	,		SUM(NR.TOT_MON)				AS TOT_MON

	,		SUM(NR.LIFE_REC)			AS LIFE_REC
	,		SUM(NR.FIRE_REC)			AS FIRE_REC
	,		SUM(NR.LIFE_MON)			AS LIFE_MON
	,		SUM(NR.FIRE_MON)			AS FIRE_MON
	
	FROM	(
			--장기
			SELECT	DV.점포코드				AS CD_BRANCH
			,		BR.점포코드				AS BR_TEAMCODE
			,		NR.모집인사원코드		AS NO_EMP

			,		TOT_REC		=	SUM(CASE WHEN LEFT(NR.보험사코드, 3) = 'ISR' THEN 1 ELSE 0 END)
			,		TOT_MON		=	SUM(CASE WHEN LEFT(NR.보험사코드, 3) = 'ISR' AND OC.납입주기 = '월납' THEN NR.월납P ELSE 0 END)

			,		LIFE_REC	=	SUM(CASE WHEN LEFT(NR.보험사코드, 4) = 'ISR1' THEN 1 ELSE 0 END)
			,		FIRE_REC	=	SUM(CASE WHEN LEFT(NR.보험사코드, 4) = 'ISR2' THEN 1 ELSE 0 END)
			--,		LIFE_MON	=	SUM(CASE WHEN LEFT(NR.ISRCORPCD, 4) = 'ISR1' THEN OC.MONNAPAMT ELSE 0 END)
			,		LIFE_MON	=	SUM(CASE WHEN LEFT(NR.보험사코드, 4) = 'ISR1' AND OC.납입주기 = '월납' THEN NR.월납P ELSE 0 END)
			--,		FIRE_MON	=	SUM(CASE WHEN LEFT(NR.ISRCORPCD, 4) = 'ISR2' THEN OC.MONNAPAMT ELSE 0 END)
			,		FIRE_MON	=	SUM(CASE WHEN LEFT(NR.보험사코드, 4) = 'ISR2' AND OC.납입주기 = '월납' THEN NR.월납P ELSE 0 END)

			FROM	계약_장기신계약업로드			NR		-- IS_NEWRECEIPTION_DATA	select * from 계약_장기계약업로드
					LEFT OUTER JOIN	사원마스터			HU	ON	HU.사원코드 = NR.모집인사원코드
					LEFT OUTER JOIN 점포마스터			BR	ON	BR.점포코드 = HU.점포코드
					LEFT OUTER JOIN 점포마스터			DV	ON	BR.직상점포코드 = DV.점포코드
					LEFT OUTER JOIN 계약마스터			OC	ON	NR.보험사코드 = OC.보험사코드 AND NR.증권번호 = OC.증권번호		--IS_ORIGINCONTACT select top 1 * from 계약마스터
			
			WHERE	BR.점포코드 = '0000000010'

			AND		NR.계약일자 BETWEEN @CUR_MON_S AND @CUR_MON_E

			AND		CASE WHEN LEFT(NR.보험사코드, 4) = 'ISR2' AND OC.보종코드 = '일반' THEN '0' ELSE '1' END
				=	CASE WHEN LEFT(NR.보험사코드, 4) = 'ISR2' AND OC.보종코드 = '일반' THEN '1' ELSE '1' END

			AND		(CASE WHEN @RECEIVE_STS = '' OR @RECEIVE_STS = '%' THEN '1' ELSE NR.접수상태 END)
				=	(CASE WHEN @RECEIVE_STS = '' OR @RECEIVE_STS = '%' THEN '1' ELSE @RECEIVE_STS END) 
			
			GROUP BY DV.점포코드, BR.점포코드, NR.모집인사원코드
			)									NR	
			LEFT OUTER JOIN 점포마스터			BR	ON	NR.CD_BRANCH = BR.점포코드
			LEFT OUTER JOIN 점포마스터			AC	ON	BR.직상점포코드 = AC.점포코드
	
	WHERE	1=1

	GROUP BY NR.CD_BRANCH, NR.BR_TEAMCODE, NR.NO_EMP


