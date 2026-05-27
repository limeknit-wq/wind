







-- 신전산 MegaNet 반영 완료


CREATE view [dbo].[수수료상세_사원_메가에프V]
AS

   SELECT	A.업적년월, A.사원코드,B.사원명, case when b.재직구분 in ('001','100') then '재직' else '퇴직' end as 재직여부,
			A.본부코드, ISNULL(C.점포명,'') AS 본부명, 
			A.지사코드, ISNULL(D.점포명,'') AS 지사명, 
			A.지점코드, ISNULL(E.점포명,'') AS 지점명, 
			A.센터코드,   ISNULL(I.점포명,'') AS 센터명,
			A.팀코드,   ISNULL(F.점포명,'') AS 팀명,

			A.수수료명,
			A.제휴사, G.NM_CODE AS 제휴사명, (CASE WHEN LTRIM(RTRIM(G.STR_RELATION2)) = 'L' THEN '생보' 
												   WHEN LTRIM(RTRIM(G.STR_RELATION2)) = 'N' THEN '손보'
												   ELSE '' END) AS 보험사구분,
			A.증권번호, 
   			ISNULL(A.상품종류,'') AS 상품종류, ISNULL(A.납입방법,'') AS 납입방법, A.상품명, A.회차, A.수수료구분, A.지급구분, 
   			A.납입보험료, A.환산보험료, A.지급율, A.지급액, A.기지급일, A.마감구분, 
			A.수금사원코드, H.사원명 AS 수금사원명,  A.계약자, A.계약일자, 
			ISNULL(A.상품보종,'') AS 상품보종,
			A.등록자, 	   
   			A.수수료집계구분, A.수수료구분명,
   			ISNULL(A.계약상태,'') AS 계약상태,
   			ISNULL(A.기본지급율,0) AS 기본지급율,
   			A.비고, A.시스템일자
    FROM	수수료상세_사원_메가에프 A (NOLOCK)
	LEFT OUTER JOIN 
			사원마스터 B (NOLOCK) 
	ON		A.사원코드 = B.사원코드 --수수료 발생후 사원마스터에서 자료가 삭제될 수 있으므로
    LEFT OUTER JOIN 
			점포마스터 AS C (NOLOCK) 
	ON		A.본부코드 = C.점포코드
    LEFT OUTER JOIN 
			점포마스터 AS D (NOLOCK) 
	ON		A.지사코드 = D.점포코드
    LEFT OUTER JOIN 
			점포마스터 AS E (NOLOCK) 
	ON		A.지점코드 = E.점포코드
    LEFT OUTER JOIN 
			점포마스터 AS I (NOLOCK) 
	ON		A.센터코드 = I.점포코드          
	LEFT OUTER JOIN 
			점포마스터 AS F (NOLOCK) 
	ON		A.팀코드 = F.점포코드   
	LEFT OUTER JOIN 
			SY_HRCODE  AS G (NOLOCK) 
	ON		A.제휴사 = G.CD_CODE 
	AND		G.CL_CODE = 'IS01' AND G.CD_CODE <> '*'
    LEFT OUTER JOIN 
			사원마스터 H (NOLOCK) 
	ON		A.수금사원코드 = H.사원코드
    
