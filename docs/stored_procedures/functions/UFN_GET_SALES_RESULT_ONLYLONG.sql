-- Type: SQL_INLINE_TABLE_VALUED_FUNCTION

 
CREATE FUNCTION [dbo].[UFN_GET_SALES_RESULT_ONLYLONG]
/*========================================================*/
-- 작성일	:	2016.06.29
-- 작성자	:	
-- 설명		:	기간별 유실적 현황 조회(장기 월납만)
-- 변경이력	:	2016.10.12 S.H.J 계약_장기계약업로드 => 계약_장기신계약업로드로 테이블 이름 변경
-- SELECT U.* FROM  DBO.[UFN_GET_SALES_RESULT_ONLYLONG]('20150701','20150930', '%')	U
 
/*========================================================*/
(	
 @CUR_MON_S				AS	NVARCHAR(8)
,@CUR_MON_E				AS	NVARCHAR(8)

,@RECEIVE_STS			AS	NVARCHAR(10) -- %:접수, S:정산, A:미정산
)

RETURNS TABLE
AS
 
	RETURN
--당시 소속으로
	--유실적 (장기 + 일반 + 자동차)
	SELECT	NR.CD_BRANCH				AS CD_DEPT
	,		NR.BR_TEAMCODE				AS BR_TEAMCODE
	,		NR.NO_EMP					AS NO_EMP
	,		MAX(CASE WHEN BR.실적포함여부 = 'F'	THEN 'F' ELSE BR.점포영업유무 END)	AS YN_LEASEDISPLAY		--영업중인 점포만 보이게 2012.11.14	박종규 차장님

	,		SUM(NR.TOT_REC)				AS TOT_REC
	,		SUM(NR.TOT_MON)				AS TOT_MON

	,		SUM(NR.LIFE_REC)			AS LIFE_REC
	,		SUM(NR.FIRE_REC)			AS FIRE_REC
	,		SUM(NR.LIFE_MON)			AS LIFE_MON
	,		SUM(NR.FIRE_MON)			AS FIRE_MON
	
	FROM	(
			--장기
			SELECT	HM.점포코드			AS CD_BRANCH
			,		HM.팀				AS BR_TEAMCODE
			,		NR.모집인사원코드		AS NO_EMP			-- NULL나오는것은 장기신계약업로드에 모집인코드가 없어서 NULL나옴..

			,		TOT_REC		=	SUM(CASE WHEN LEFT(NR.보험사코드, 3) = 'ISR' THEN 1 ELSE 0 END)
			,		TOT_MON		=	SUM(CASE WHEN LEFT(NR.보험사코드, 3) = 'ISR' AND NR.납입방법 = '월납' THEN NR.월납P ELSE 0 END)

			,		LIFE_REC	=	SUM(CASE WHEN LEFT(NR.보험사코드, 4) = 'ISR1' THEN 1 ELSE 0 END)
			,		FIRE_REC	=	SUM(CASE WHEN LEFT(NR.보험사코드, 4) = 'ISR2' THEN 1 ELSE 0 END)
			--,		LIFE_MON	=	SUM(CASE WHEN LEFT(NR.ISRCORPCD, 4) = 'ISR1' THEN OC.MONNAPAMT ELSE 0 END)
			,		LIFE_MON	=	SUM(CASE WHEN LEFT(NR.보험사코드, 4) = 'ISR1' AND NR.납입방법 = '월납' THEN NR.월납P ELSE 0 END)
			--,		FIRE_MON	=	SUM(CASE WHEN LEFT(NR.ISRCORPCD, 4) = 'ISR2' THEN OC.MONNAPAMT ELSE 0 END)
			,		FIRE_MON	=	SUM(CASE WHEN LEFT(NR.보험사코드, 4) = 'ISR2' AND NR.납입방법 = '월납' THEN NR.월납P ELSE 0 END)

			FROM	계약_장기신계약업로드			NR(NOLOCK)		
				
					LEFT OUTER JOIN 사원마스터		HM(NOLOCK)	ON NR.모집인사원코드 = HM.사원코드

			WHERE	CASE WHEN LEFT(NR.보험사코드, 4) = 'ISR2' AND NR.보종코드 = '일반' THEN '0' ELSE '1' END
				=	CASE WHEN LEFT(NR.보험사코드, 4) = 'ISR2' AND NR.보종코드 = '일반' THEN '1' ELSE '1' END

			AND		NR.계약일자 BETWEEN @CUR_MON_S AND @CUR_MON_E
			AND		NR.접수상태  LIKE @RECEIVE_STS+'%'
			
			GROUP BY HM.점포코드, HM.팀,NR.모집인사원코드
			)									NR	
			
			LEFT OUTER JOIN 점포마스터			BR	ON	NR.CD_BRANCH = BR.점포코드

	GROUP BY NR.CD_BRANCH, NR.BR_TEAMCODE, NR.NO_EMP


	/*

	select * from 계약_장기신계약업로드 WHERE 계약일자 BETWEEN '20160101' AND '20161030' AND 접수상태 LIKE '%' AND 모집인사원코드 IS NULL

	SELECT	NR.모집인사원코드, OC.모집사원코드, NR.보험사코드 ,OC.보험사코드, NR.증권번호,OC.증권번호,* 
	FROM	계약_장기신계약업로드		NR(NOLOCK)
			LEFT OUTER JOIN 계약마스터	OC(NOLOCK)	ON NR.보험사코드 = OC.보험사코드 AND NR.증권번호 = OC.증권번호
	WHERE	NR.계약일자 BETWEEN '20150701' AND '20150930' AND NR.접수상태 LIKE '%'

	ORDER BY NR.모집인사원코드

	--select * from 계약_장기신계약업로드 WHERE 계약일자 BETWEEN '20150701' AND '20150930' AND 접수상태 LIKE '%' AND 모집인사원코드 IS NULL

	--select * from 계약마스터V WHERE 계약일자 BETWEEN '20150701' AND '20150930' AND 접수상태 LIKE '%' AND 모집사원코드 IS NULL

	--select * from 계약마스터 WHERE 계약일자 BETWEEN '20150701' AND '20150930' AND 접수상태 LIKE '%' AND 모집사원코드 IS NULL

	-- SELECT * FROM 계약_장기신계약업로드 WHERE 증권번호 ='171089045'

	-- SELECT * FROM 계약마스터 WHERE 증권번호 ='171089045'


	*/
