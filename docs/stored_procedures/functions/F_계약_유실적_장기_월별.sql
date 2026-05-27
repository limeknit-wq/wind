-- Type: SQL_INLINE_TABLE_VALUED_FUNCTION
 
CREATE FUNCTION [dbo].[F_계약_유실적_장기_월별]
/*========================================================*/
-- 작성일	:	2016.10.14
-- 작성자	:	
-- 설명		:	기간별 유실적 현황 월별 조회(장기)
-- 변경이력	:	 
-- SELECT U.* FROM  DBO.F_계약_유실적_장기_월별('20161201','20161221', '%')	U
 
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
	SELECT	NR.본부
	,       NR.지사	
	,       NR.지점            -- 점포코드
	,		NR.팀			    
	,		NR.사원코드
	,		NR.계약월

	,		MAX(CASE WHEN BR.실적포함여부 = 'F'	THEN 'F' ELSE BR.점포영업유무 END)	AS 점포영업유무	-- 영업여부	--영업중인 점포만 보이게 2012.11.14	박종규 차장님
	,		CASE WHEN SUM(NR.건체건수) > 0 THEN 1 ELSE 0 END AS 유실적건수
	,		SUM(NR.건체건수)				AS  전체건수
	,		SUM(NR.전체_월납건수)			AS  월납건수    
	,		SUM(NR.전체_월납P)				AS  월납P    
	,		SUM(NR.전체_보험료)				AS  보험료  

	,		SUM(NR.생보건수)			AS 생보건수           
	,		SUM(NR.손보건수)			AS 손보건수           
	,		SUM(NR.생보월납P)			AS 생보월납P          
	,		SUM(NR.손보월납P)			AS 손보월납P           
	
	FROM	(
			--장기
			SELECT	HM.본부
			,       HM.지사 
			,       HM.지점 			    
			,		HM.팀				    
			,		NR.모집인사원코드		AS 사원코드			-- NULL나오는것은 장기신계약업로드에 모집인코드가 없어서 NULL나옴..
			,		LEFT(NR.계약일자,6)		AS 계약월	
			,		건체건수		=	SUM(CASE WHEN LEFT(NR.보험사코드, 3) = 'ISR' THEN 1 ELSE 0 END)
			,		전체_월납건수   =	SUM(CASE WHEN LEFT(NR.보험사코드, 3) = 'ISR' AND NR.납입방법 = '월납' THEN 1 ELSE 0 END)
			,		전체_월납P		=	SUM(CASE WHEN LEFT(NR.보험사코드, 3) = 'ISR' AND NR.납입방법 = '월납' THEN NR.월납P ELSE 0 END)
			,       전체_보험료     =   SUM(CASE WHEN LEFT(NR.보험사코드, 3) = 'ISR' THEN NR.원보험료 ELSE 0 END) 

			,		생보건수	=	SUM(CASE WHEN LEFT(NR.보험사코드, 4) = 'ISR1' THEN 1 ELSE 0 END)
			,		손보건수	=	SUM(CASE WHEN LEFT(NR.보험사코드, 4) = 'ISR2' THEN 1 ELSE 0 END) 
			,		생보월납P	=	SUM(CASE WHEN LEFT(NR.보험사코드, 4) = 'ISR1' AND NR.납입방법 = '월납' THEN NR.월납P ELSE 0 END) 
			,		손보월납P	=	SUM(CASE WHEN LEFT(NR.보험사코드, 4) = 'ISR2' AND NR.납입방법 = '월납' THEN NR.월납P ELSE 0 END)

	    	FROM	계약_장기신계약업로드_시점별조직V  NR(NOLOCK)						
					LEFT OUTER JOIN 사원마스터		   HM(NOLOCK)	ON NR.모집인사원코드 = HM.사원코드

			WHERE	CASE WHEN LEFT(NR.보험사코드, 4) = 'ISR2' AND NR.보종코드 = '일반' THEN '0' ELSE '1' END   -- 장기에 있는 일반건 제외하기위해...
				=	CASE WHEN LEFT(NR.보험사코드, 4) = 'ISR2' AND NR.보종코드 = '일반' THEN '1' ELSE '1' END

			AND		NR.계약일자 BETWEEN @시작일자 AND @종료일자
			AND		NR.접수상태  LIKE @실적기준+'%'
			
			GROUP BY HM.본부,HM.지사,HM.지점, HM.팀,NR.모집인사원코드, NR.계약일자
			)									NR	
			
			LEFT OUTER JOIN 점포마스터			BR	ON	NR.지점 = BR.점포코드

	GROUP BY NR.본부,NR.지사,NR.지점, NR.팀, NR.사원코드, NR.계약월
