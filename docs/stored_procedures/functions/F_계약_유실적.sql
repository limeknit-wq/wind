-- Type: SQL_INLINE_TABLE_VALUED_FUNCTION
 
CREATE FUNCTION [dbo].[F_계약_유실적]
/*========================================================*/
-- 작성일	:	2016.10.14
-- 작성자	:	
-- 설명		:	기간별 유실적 현황 조회(장기)
-- 변경이력	:	 
-- SELECT U.* FROM  DBO.F_계약_유실적('20191101','20191110','접수', '')	U
 
/*========================================================*/
(	
	@시작일자		AS NVARCHAR(8)
	,@종료일자		AS NVARCHAR(8)
	,@실적기준		AS NVARCHAR(10) -- '':접수, 정산:정산, 정산:미정산
	,@보험사구분	AS NVARCHAR(10) -- L : 생보, F : 손보
)

RETURNS TABLE
AS
	RETURN
	
	--당시 소속으로
	--유실적  
	SELECT	 NR.사업단
			,NR.본부
			,NR.지점
			,NR.센터 
			,NR.팀
			,NR.사원코드
			,MAX(CASE WHEN BR.실적포함여부 = 'F' THEN 'F' ELSE BR.점포영업유무 END)	AS 점포영업유무 -- 영업여부 --영업중인 점포만 보이게 2012.11.14 박종규 차장님
			,(CASE WHEN SUM(NR.전체건수) > 0 THEN 1 ELSE 0 END)						AS 유실적건수
			,SUM(NR.전체건수)														AS 전체건수
			,SUM(NR.전체_월납건수)													AS 월납건수
			,SUM(NR.전체_월납P)														AS 월납P
			,SUM(NR.전체_보험료)													AS 보험료
			,SUM(NR.전체_월납환산P)													AS 월납환산P
	FROM	(
				--장기
				SELECT   HM.사업단 
						,HM.본부 
						,HM.지점
						,HM.센터 
						,HM.팀
						,NR.모집인사원코드 AS 사원코드

						,전체건수		= SUM(1)
						,전체_월납건수	= SUM(CASE WHEN NR.납입방법 = '월납' THEN 1 ELSE 0 END)
						,전체_월납P		= SUM(CASE WHEN NR.납입방법 = '월납' THEN NR.월납P ELSE 0 END)
						,전체_보험료	= SUM(ISNULL(NR.원보험료, 0))
						,전체_월납환산P	= SUM(CASE WHEN 납입방법 = '월납' THEN ISNULL(월납P, 0) ELSE ISNULL(월납환산P, 0) END)
	    		FROM	신계약마스터_시점별조직V AS NR (NOLOCK)
				LEFT OUTER JOIN
						사원마스터v AS HM (NOLOCK)
				ON		NR.모집인사원코드 = HM.사원코드
				WHERE	LEFT(NR.보험사코드, 4)
				=		(CASE WHEN @보험사구분 = 'L' THEN 'ISR1' ELSE 'ISR2' END)
				AND		NR.계약일자 BETWEEN @시작일자 AND @종료일자
				--AND		NR.접수상태  LIKE @실적기준+'%'
				GROUP BY HM.사업단,HM.본부,HM.지점,HM.센터, HM.팀,NR.모집인사원코드
			) AS NR
	LEFT OUTER JOIN 점포마스터 AS BR(nolock)
	ON		NR.지점 = BR.점포코드
	GROUP BY NR.사업단,NR.본부,NR.지점,NR.센터, NR.팀, NR.사원코드