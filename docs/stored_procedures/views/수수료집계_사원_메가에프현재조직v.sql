







 -- 신전산 MegaNet 반영 완료


CREATE VIEW [dbo].[수수료집계_사원_메가에프현재조직v]
AS
SELECT a.업적년월, 
       a.사원코드, b.사원명, 
       
	   a.본부코드, 
	   ISNULL(C.점포명,'') AS 본부명, 
	   a.지사코드, 
	   ISNULL(D.점포명,'') AS 지사명, 
	   a.지점코드,
	   ISNULL(E.점포명,'') AS 지점명, 
	   a.센터코드,
	   ISNULL(G.점포명,'') AS 센터명, 
	   a.팀코드,
	   ISNULL(F.점포명,'') AS 팀명, 

	   a.지급구분,
       a.신계약건수,a.신계약보험료,a.유지계약건수,a.유지계약보험료,a.해약건수,a.지급수수료,a.환수수수료, a.기타지급공제세전건수,
       a.기타지급세전,a.기타공제세전,a.기타지급세전물품,a.세전지급액,a.소득세,a.주민세,a.부가세,a.세후지급액,a.기타지급공제세후건수,
       a.기타지급세후,a.기타공제세후,a.지급보류액,a.보류지급액,a.실지급액,a.전월미환수잔액,a.당월환수금액,a.당월미환수잔액,
	   ISNULL(B.직책,'') AS 직책,
       a.등록자,a.비고,a.시스템일자,
	   (CASE WHEN ISNULL(B.재직여부,'재직') IN ('재직','위촉') OR B.직책명_new = '후보자' THEN '재직' ELSE '퇴직' END) AS 재직구분    
  FROM 수수료집계_사원_메가에프 A (NOLOCK)
       INNER JOIN 사원마스터V B (NOLOCK)ON A.사원코드 = B.사원코드 
	   LEFT OUTER JOIN 점포마스터 AS C WITH (NOLOCK) ON A.본부코드 = C.점포코드
       LEFT OUTER JOIN 점포마스터 AS D WITH (NOLOCK) ON A.지사코드 = D.점포코드
       LEFT OUTER JOIN 점포마스터 AS E WITH (NOLOCK) ON A.지점코드 = E.점포코드
       LEFT OUTER JOIN 점포마스터 AS G WITH (NOLOCK) ON A.센터코드 = G.점포코드
	   LEFT OUTER JOIN 점포마스터 AS F WITH (NOLOCK) ON A.팀코드 = F.점포코드

