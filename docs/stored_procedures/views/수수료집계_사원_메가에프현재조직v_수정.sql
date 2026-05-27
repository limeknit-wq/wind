







 -- 신전산 MegaNet 반영 완료


CREATE VIEW [dbo].[수수료집계_사원_메가에프현재조직v_수정]
AS
SELECT A.업적년월, A.사원코드, B.사원명, 

	   (CASE WHEN A.본부코드 <> B.사업단 THEN A.본부코드 ELSE B.사업단 END) AS 본부코드, 
	   (CASE WHEN A.본부코드 <> B.사업단 THEN C.점포명   ELSE B.사업단명 END) AS 본부명, 

	   (CASE WHEN A.본부코드 <> B.사업단 THEN A.지사코드 ELSE B.본부   END) AS 지사코드, 
	   (CASE WHEN A.본부코드 <> B.사업단 THEN D.점포명   ELSE B.본부명 END) AS 지사명, 

	   (CASE WHEN A.본부코드 <> B.사업단 THEN A.지점코드 ELSE B.지점 END) AS  지점코드,
	   (CASE WHEN A.본부코드 <> B.사업단 THEN E.점포명	ELSE B.지점명 END) AS  지점명, 

	   (CASE WHEN A.본부코드 <> B.사업단 THEN A.센터코드 ELSE B.센터 END) AS  센터코드,
	   (CASE WHEN A.본부코드 <> B.사업단 THEN G.점포명 ELSE B.센터명 END) AS  센터명,

	   (CASE WHEN A.본부코드 <> B.사업단 THEN A.팀코드 ELSE B.팀     END) AS  팀코드,
	   (CASE WHEN A.본부코드 <> B.사업단 THEN F.점포명 ELSE B.팀명 END) AS  팀명, 

	   A.지급구분,
       A.신계약건수,A.신계약보험료,A.유지계약건수,A.유지계약보험료,A.해약건수,A.지급수수료,A.환수수수료, A.기타지급공제세전건수,
       A.기타지급세전,A.기타공제세전,A.기타지급세전물품,A.세전지급액,A.소득세,A.주민세,A.부가세,A.세후지급액,A.기타지급공제세후건수,
       A.기타지급세후,A.기타공제세후,A.지급보류액,A.보류지급액,A.실지급액,A.전월미환수잔액,A.당월환수금액,A.당월미환수잔액,
	   ISNULL(B.직책,'') AS 직책,
       A.등록자,A.비고,A.시스템일자,
	   (case when isnull(b.재직여부,'재직') in ('재직','위촉') OR B.직책명_new = '후보자' then '재직' else '퇴직' end) as 재직구분
  FROM 수수료집계_사원_메가에프 A (NOLOCK) 
	   INNER JOIN 사원마스터V B (NOLOCK) ON A.사원코드 = B.사원코드
       LEFT OUTER JOIN 점포마스터 AS C WITH (NOLOCK) ON A.본부코드 = C.점포코드
       LEFT OUTER JOIN 점포마스터 AS D WITH (NOLOCK) ON A.지사코드 = D.점포코드
       LEFT OUTER JOIN 점포마스터 AS E WITH (NOLOCK) ON A.지점코드 = E.점포코드
	   LEFT OUTER JOIN 점포마스터 AS G WITH (NOLOCK) ON A.센터코드 = G.점포코드
       LEFT OUTER JOIN 점포마스터 AS F WITH (NOLOCK) ON A.팀코드   = F.점포코드
