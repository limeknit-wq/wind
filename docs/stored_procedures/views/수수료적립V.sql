


-- 신전산 MegaNet 반영 완료

CREATE view [dbo].[수수료적립V]
as

	SELECT	a.적립일자,a.사원코드
            ,a.본부코드 as 적립_본부코드
            ,b.사원명, 

			b.사업단 AS 본부코드, ISNULL(b.사업단명,'') AS 본부명, 
			b.본부   AS 지사코드, ISNULL(b.본부명,'') AS 지사명, 
			b.지점   AS 지점코드, ISNULL(b.지점명,'') AS 지점명, 
			b.센터     AS 팀코드,   ISNULL(b.센터명,'')   AS 팀명,

			a.적립구분, 
			isnull((select sum(금액) from 수수료적립 (nolock) where 사원코드 = a.사원코드 and 적립일자 < a.적립일자),0) as 전월잔액,  
			a.금액,
			isnull((select sum(금액) from 수수료적립 (nolock) where 사원코드 = a.사원코드 and 적립일자 < a.적립일자),0) + a.금액 as 당월잔액,
			a.재지급일,a.등록자,a.비고,a.시스템일자
	FROM	수수료적립 a (nolock)
	        LEFT OUTER JOIN 사원마스터V B (NOLOCK) ON A.사원코드 = B.사원코드
   WHERE A.본부코드 <> '0000004683' --메가에프 제외 (※2021.10.13 백성흠 추가)

	UNION ALL  --메가에프 (※2021.10.13 백성흠 추가)
	SELECT	A.적립일자,A.사원코드
            ,A.본부코드 AS 적립_본부코드
            ,B.사원명, 

			B.사업단 AS 본부코드, ISNULL(B.사업단명,'') AS 본부명, 
			B.본부   AS 지사코드, ISNULL(B.본부명,'') AS 지사명, 
			B.지점   AS 지점코드, ISNULL(B.지점명,'') AS 지점명, 
			B.센터     AS 팀코드,   ISNULL(B.센터명,'')   AS 팀명,

			A.적립구분, 
			ISNULL((SELECT SUM(금액) FROM 수수료적립_메가에프 (NOLOCK) WHERE 사원코드 = A.사원코드 AND 적립일자 < A.적립일자),0) AS 전월잔액,  
			A.금액,
			ISNULL((SELECT SUM(금액) FROM 수수료적립_메가에프 (NOLOCK) WHERE 사원코드 = A.사원코드 AND 적립일자 < A.적립일자),0) + A.금액 AS 당월잔액,
			A.재지급일,A.등록자,A.비고,A.시스템일자
	FROM	수수료적립_메가에프 A (NOLOCK)
	        LEFT OUTER JOIN 사원마스터V B (NOLOCK) ON A.사원코드 = B.사원코드

