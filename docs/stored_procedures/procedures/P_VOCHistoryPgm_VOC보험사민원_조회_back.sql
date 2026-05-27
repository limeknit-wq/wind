-- =============================================
-- Author:		김정기
-- Create date: 2019.04.12
-- Description:	보험사민원_조회

-- EXEC P_VOCHistoryPgm_보험사민원_조회 '','','20151101','20160602'
-- SELECT * FROM 리스크_VOC민원 where 접수일자 in ('20160601','20160602')
-- select * from 점포마스터


-- =============================================
CREATE PROCEDURE [dbo].[P_VOCHistoryPgm_VOC보험사민원_조회]
	@보험사코드			VARCHAR(10)	= ''					
	,@수금_사원코드		VARCHAR(10)	= ''					
	,@시작일자			VARCHAR(8)	= ''					
	,@종료일자			VARCHAR(8)	= ''					
	,@점포코드			VARCHAR(10)	= ''					
	,@민원구분			VARCHAR(3)	= ''					
	,@민원유형_중분류	VARCHAR(3)	= ''					
															
AS
BEGIN

	SET NOCOUNT ON;

	SELECT	0 AS 순서
			, VC.접수일자
			, VC.수금_사원코드
			, VC.일련번호
			, VC.수금_본부코드
			, (SELECT 점포명 FROM 점포마스터 (NOLOCK) WHERE 점포코드 = VC.수금_본부코드)	AS 수금_본부명
			, VC.수금_지점코드
			, (SELECT 점포명 FROM 점포마스터 (NOLOCK) WHERE 점포코드 = VC.수금_지점코드)	AS 수금_지점명
			, VC.수금_팀코드
			, (SELECT 점포명 FROM 점포마스터 (NOLOCK) WHERE 점포코드 = VC.수금_팀코드)	AS 수금_팀명
			, VC.수금_사원명
			, VC.처리구분
			, VC.민원구분
			, VC.민원유형_중분류
			, VC.민원유형_소분류
			, VC.민원내용
			, CONVERT(VARCHAR(500), '') AS 민원유형_소분류명
			, VC.환수대상금액
			, VC.보험사코드
			, VC.증권번호
			, VC.민원인성명
			, VC.보험시작일_계약일
			, VC.상품명
			, VC.월보험료_합계보험료
			, VC.납입월분_최종월도
			, VC.최종납입회차
			, VC.계약상태
			, VC.모집인_본부코드
			, (SELECT 점포명 FROM 점포마스터 (NOLOCK) WHERE 점포코드 = VC.모집인_본부코드)	AS 모집인_본부명
			, VC.모집인_지점코드
			, (SELECT 점포명 FROM 점포마스터 (NOLOCK) WHERE 점포코드 = VC.모집인_지점코드)	AS 모집인_지점명
			, VC.모집인_팀코드
			, (SELECT 점포명 FROM 점포마스터 (NOLOCK) WHERE 점포코드 = VC.모집인_팀코드)	AS 모집인_팀명
			, VC.모집인_사원코드
			, VC.모집인_사원명
			, VC.민원처리_당사
			, VC.민원처리_당사처리일자
			, VC.민원처리_보험사
			, VC.민원처리_보험사처리일자
			, VC.접수자 
			, B.사원명 AS 접수자명
			, VC.수용여부
			, VC.기타
			, VC.모집경위서_파일명
			, VC.모집경위서_경로

			, CASE WHEN VC.수금_팀코드 <> '' THEN VC.수금_팀코드
				   WHEN VC.수금_지점코드 <> '' AND VC.수금_팀코드 = '' THEN VC.수금_지점코드
				   WHEN VC.수금_본부코드 <> '' AND VC.수금_지점코드 = '' AND VC.수금_팀코드 = '' THEN VC.수금_본부코드
			  END AS 직상점포코드
	INTO	#결과
	FROM	리스크_보험사민원 AS VC (NOLOCK)
	INNER JOIN
			사원마스터V AS SA
	ON		VC.수금_사원코드 = SA.사원코드
	LEFT OUTER JOIN
			사원마스터V AS B
	ON		VC.접수자 = B.사원코드
	WHERE	VC.접수일자 BETWEEN @시작일자 AND @종료일자
	AND		ISNULL(VC.수금_사원코드,'')		LIKE @수금_사원코드 +'%'
	AND		ISNULL(VC.보험사코드,'')		LIKE @보험사코드 +'%'
	AND		ISNULL(VC.민원구분,'')			LIKE @민원구분 +'%'
	AND		ISNULL(VC.민원유형_중분류,'')	LIKE @민원유형_중분류 +'%'

	
	--- 민원사유명 생성하기
	select  AA.일련번호, CC.nm_code as 민원유형_소분류명
	into #tmp_민원유형_소분류명
	 from #결과 AA
	left outer join 리스크_보험사민원_민원사유코드 BB on AA.일련번호 = BB.일련번호 
	inner join sy_hrcode CC on BB.민원유형_소분류코드 = CC.CD_CODE and CC.CL_CODE = 'is212'
	 
		SELECT idx,max(isnull(item1,''))
			   +(case when isnull(max(item2),'') <> '' then ',' else '' end)+max(isnull(item2,''))
			   +(case when isnull(max(item3),'') <> '' then ',' else '' end)+max(isnull(item3,''))
			   +(case when isnull(max(item4),'') <> '' then ',' else '' end)+max(isnull(item4,''))
			   +(case when isnull(max(item5),'') <> '' then ',' else '' end)+max(isnull(item5,''))
			   +(case when isnull(max(item6),'') <> '' then ',' else '' end)+max(isnull(item6,''))
			   +(case when isnull(max(item7),'') <> '' then ',' else '' end)+max(isnull(item7,''))
			   +(case when isnull(max(item8),'') <> '' then ',' else '' end)+max(isnull(item8,''))
			   +(case when isnull(max(item9),'') <> '' then ',' else '' end)+max(isnull(item9,''))
			   +(case when isnull(max(item10),'') <> '' then ',' else '' end)+max(isnull(item10,''))
			   +(case when isnull(max(item11),'') <> '' then ',' else '' end)+max(isnull(item11,'')) 
			   as item 
			   into #tmp_민원사유명결과
		FROM (

		 SELECT idx 
		 ,case when seq = 1  then item end item1
		 ,case when seq = 2  then item else '' end item2
		 ,case when seq = 3  then item else '' end item3
		 ,case when seq = 4  then item else '' end item4
		 ,case when seq = 5  then item else '' end item5
		 ,case when seq = 6  then item else '' end item6
		 ,case when seq = 7  then item else '' end item7
		 ,case when seq = 8  then item else '' end item8
		 ,case when seq = 9  then item else '' end item9
		 ,case when seq = 10 then item else '' end item10
		 ,case when seq = 11 then item else '' end item11 
		 FROM (
		 SELECT 일련번호 as idx, 민원유형_소분류명 as item,row_number() over(partition by 일련번호 order by 일련번호) seq
		 FROM #tmp_민원유형_소분류명 ) as a 
 
		 )as b
		GROUP BY idx    

    update a
	  set 민원유형_소분류명 = item
	 from #결과 a
	  inner join #tmp_민원사유명결과 b on a.일련번호 = b.idx 
	   
	   -----------------------------------------------
	    
	SELECT	VC.*
	FROM	#결과 AS VC
	INNER JOIN
			F_ORG_TopDown(@점포코드) AS TD
	ON		VC.직상점포코드 = TD.점포코드
	ORDER BY VC.접수일자, VC.수금_사원코드

END

