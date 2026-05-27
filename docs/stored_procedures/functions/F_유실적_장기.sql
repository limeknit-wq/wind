-- Type: SQL_INLINE_TABLE_VALUED_FUNCTION
 
CREATE FUNCTION [dbo].[F_유실적_장기]
/*========================================================*/
-- 작성일	:	2016.10.14
-- 작성자	:	
-- 설명		:	기간별 유실적 현황 조회(장기)
-- 변경이력	:	 
-- SELECT U.* FROM  DBO.F_유실적_장기('20160101','20160331', '%')	U
 
/*========================================================*/
(	
 @시작일자				AS	NVARCHAR(8)
,@종료일자				AS	NVARCHAR(8)

,@실적기준			    AS	NVARCHAR(10) -- %:접수, S:정산, A:미정산 
)

RETURNS TABLE
AS
 
	RETURN
--당시 소속으로
	--유실적  
	SELECT	NR.CD_BRANCH				AS CD_DEPT           -- 점포코드
	,		NR.BR_TEAMCODE				AS BR_TEAMCODE       -- 팀코드
	,		NR.NO_EMP					AS NO_EMP            -- 사원코드
	,		MAX(CASE WHEN BR.실적포함여부 = 'F'	THEN 'F' ELSE BR.점포영업유무 END)	AS YN_LEASEDISPLAY	-- 영업여부	--영업중인 점포만 보이게 2012.11.14	박종규 차장님

	,		SUM(NR.TOT_REC)				AS TOT_REC           -- 전체건수
	,		SUM(NR.TOT_MON_CNT)				AS TOT_MON_CNT   -- 월납건수
	,		SUM(NR.TOT_MON)				AS TOT_MON           -- 월납P

	,		SUM(NR.LIFE_REC)			AS LIFE_REC          -- 생보 건수
	,		SUM(NR.FIRE_REC)			AS FIRE_REC          -- 손보 건수
	,		SUM(NR.LIFE_MON)			AS LIFE_MON          -- 생보 월납P
	,		SUM(NR.FIRE_MON)			AS FIRE_MON          -- 손보 월납P
	
	FROM	(
			--장기
			SELECT	HM.지점 			    AS CD_BRANCH
			,		HM.팀				    AS BR_TEAMCODE
			,		NR.모집인사원코드		AS NO_EMP			-- NULL나오는것은 장기신계약업로드에 모집인코드가 없어서 NULL나옴..

			,		TOT_REC		=	SUM(CASE WHEN LEFT(NR.보험사코드, 3) = 'ISR' THEN 1 ELSE 0 END)
			,		TOT_MON_CNT =	SUM(CASE WHEN LEFT(NR.보험사코드, 3) = 'ISR' AND NR.납입방법 = '월납' THEN 1 ELSE 0 END)
			,		TOT_MON		=	SUM(CASE WHEN LEFT(NR.보험사코드, 3) = 'ISR' AND NR.납입방법 = '월납' THEN NR.월납P ELSE 0 END)

			,		LIFE_REC	=	SUM(CASE WHEN LEFT(NR.보험사코드, 4) = 'ISR1' THEN 1 ELSE 0 END)
			,		FIRE_REC	=	SUM(CASE WHEN LEFT(NR.보험사코드, 4) = 'ISR2' THEN 1 ELSE 0 END) 
			,		LIFE_MON	=	SUM(CASE WHEN LEFT(NR.보험사코드, 4) = 'ISR1' AND NR.납입방법 = '월납' THEN NR.월납P ELSE 0 END) 
			,		FIRE_MON	=	SUM(CASE WHEN LEFT(NR.보험사코드, 4) = 'ISR2' AND NR.납입방법 = '월납' THEN NR.월납P ELSE 0 END)

	    	FROM	계약_장기신계약업로드_시점별조직V  NR(NOLOCK)						
					LEFT OUTER JOIN 사원마스터		   HM(NOLOCK)	ON NR.모집인사원코드 = HM.사원코드

			WHERE	CASE WHEN LEFT(NR.보험사코드, 4) = 'ISR2' AND NR.보종코드 = '일반' THEN '0' ELSE '1' END   -- 장기에 있는 일반건 제외하기위해...
				=	CASE WHEN LEFT(NR.보험사코드, 4) = 'ISR2' AND NR.보종코드 = '일반' THEN '1' ELSE '1' END

			AND		NR.계약일자 BETWEEN @시작일자 AND @종료일자
			AND		NR.접수상태  LIKE @실적기준+'%'
			
			GROUP BY HM.지점, HM.팀,NR.모집인사원코드
			)									NR	
			
			LEFT OUTER JOIN 점포마스터			BR	ON	NR.CD_BRANCH = BR.점포코드

	GROUP BY NR.CD_BRANCH, NR.BR_TEAMCODE, NR.NO_EMP
