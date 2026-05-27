-- Type: SQL_INLINE_TABLE_VALUED_FUNCTION

 
CREATE FUNCTION [dbo].[UFN_GET_유실적자월납P총계_FROMTO]
/*========================================================*/
-- 작성일	:	2014.05.29
-- 작성자	:	OH.J.S
-- 설명		:	원수사 등록 FP코드로 위촉인 조회
--				위촉인이란 재적과 관계없이 위촉코드가 등록된 자
-- 변경이력	:	
-- 기존 TAMS - SELECT N.* FROM  DBO.[UFN_GET_FPSALE_NEWCONTRACT_FROMTO]('20140101','20140131', '')	N
/*========================================================*/
(	
 @CUR_MON_S				AS	NVARCHAR(8)
,@CUR_MON_E				AS	NVARCHAR(8)

,@RECEIVE_STS			AS	NVARCHAR(10)
)

RETURNS TABLE
AS
 
	RETURN

	--유실적자 월납P 총계
	SELECT	NR.모집인사원코드				AS NO_EMP
	,		MAX(OC.모집_점포코드)			AS CD_DEPT
	,		MAX(OC.모집_팀)					AS BR_TEAMCODE
	
	/*,		MAX(CASE 
				WHEN LEFT(BR.CD_DEPT, 3) = 'A90'
				THEN 'F'
				ELSE AC.YN_LEASEDISPLAY
				END)					AS YN_LEASEDISPLAY		--영업중인 점포만 보이게 2012.11.14	박종규 차장님  */

	,		MAX(CASE 
				WHEN ISNULL(BR.실적포함여부, 'F') = 'F' THEN 'F'
				ELSE BR.실적포함여부 END)					AS YN_LEASEDISPLAY		--영업중인 점포만 보이게 2012.11.14	박종규 차장님

	,		SUM(NR.월납P)			AS MONNAP_AMT

	FROM	계약_장기신계약업로드				NR	WITH(NOLOCK)--WITH(NOLOCK INDEX=IX_IS_NEWRECEIPTION_DATA1)
			LEFT OUTER JOIN 계약마스터V			OC	WITH(NOLOCK) ON	NR.보험사코드 = OC.보험사코드 AND NR.증권번호 = OC.증권번호
			LEFT OUTER JOIN 점포마스터			BR	ON	OC.모집_점포코드 = BR.점포코드
		--	LEFT OUTER JOIN IS_ACCCOMPANY		AC	ON	BR.CD_DEPT = AC.CD_DEPT
	WHERE	1=1
	--AND		OC.BOJONG_CODE IN ('없음','생종','생보','생연','생저','생단','손보','손연','손저','일시','기타')
	--AND		NR.CON_COMPANY = 'AAKG'
	AND		NR.계약일자 BETWEEN @CUR_MON_S AND @CUR_MON_E

	AND		LEFT(NR.보험사코드, 3) = 'ISR'
	AND		CASE WHEN LEFT(NR.보험사코드, 4) = 'ISR2' AND OC.보종코드 = '일반' THEN '0' ELSE '1' END
		=	CASE WHEN LEFT(NR.보험사코드, 4) = 'ISR2' AND OC.보종코드 = '일반' THEN '1' ELSE '1' END

	AND		CASE WHEN @RECEIVE_STS = '' THEN '1' ELSE NR.접수상태 END
		=	CASE WHEN @RECEIVE_STS = '' THEN '1' ELSE @RECEIVE_STS END

	GROUP BY NR.모집인사원코드


