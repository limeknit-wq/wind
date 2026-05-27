






CREATE view [dbo].[지급_환수규정_메가에프V]
as

SELECT 
	   A.본부, ISNULL(C.점포명,'') AS 본부명
	  ,A.지사, ISNULL(D.점포명,'') AS 지사명
	  ,A.지점, ISNULL(E.점포명,'') AS 지점명
	  ,A.센터, ISNULL(h.점포명,'') AS 센터명
	  ,A.팀, ISNULL(G.점포명,'') AS 팀명
       ,a.보험사코드, B.NM_CODE AS 보험사명, (CASE WHEN LTRIM(RTRIM(B.STR_RELATION2)) = 'L' THEN '생보' ELSE '손보' END) AS 보험사구분
	   ,a.규정타입, ISNULL(Y.NM_CODE,'') AS 규정타입명,a.규정타입적용
       ,a.상품구분 ,a.직급, isnull(f.NM_CODE,'') AS 직급명 ,a.시작일자, a.종료일자, a.지급구분, a.SEQ 
       ,round(isnull(a.환수율2,0),2) 환수율1
	   ,round(isnull(a.환수율2,0),2) 환수율2
	   ,round(isnull(a.환수율3,0),2) 환수율3
	   ,round(isnull(a.환수율4,0),2) 환수율4
	   ,round(isnull(a.환수율5,0),2) 환수율5
	   ,round(isnull(a.환수율6,0),2) 환수율6
	   ,round(isnull(a.환수율7,0),2) 환수율7
	   ,round(isnull(a.환수율8,0),2) 환수율8
	   ,round(isnull(a.환수율9,0),2) 환수율9
	   ,round(isnull(a.환수율10,0),2) 환수율10
	   ,round(isnull(a.환수율11,0),2) 환수율11
	   ,round(isnull(a.환수율12,0),2) 환수율12
	   ,round(isnull(a.환수율13,0),2) 환수율13
	   ,round(isnull(a.환수율14,0),2) 환수율14 
       ,round(isnull(a.환수율15,0),2) 환수율15
	   ,round(isnull(a.환수율16,0),2) 환수율16
	   ,round(isnull(a.환수율17,0),2) 환수율17
	   ,round(isnull(a.환수율18,0),2) 환수율18
	   ,round(isnull(a.환수율19,0),2) 환수율19
	   ,round(isnull(a.환수율20,0),2) 환수율20
	   ,round(isnull(a.환수율21,0),2) 환수율21
	   ,round(isnull(a.환수율22,0),2) 환수율22
	   ,round(isnull(a.환수율23,0),2) 환수율23
	   ,round(isnull(a.환수율24,0),2) 환수율24
	   ,round(isnull(a.환수율25,0),2) AS 환수율25

	   ,round(isnull(a.승환율,0),2) AS 승환율
	   ,a.비고,a.종료구분,a.등록자,a.시스템일자
FROM  [dbo].[지급_환수규정_메가에프] a(nolock)
      LEFT OUTER JOIN SY_HRCODE	AS B (NOLOCK) ON A.보험사코드 = B.CD_CODE AND B.CL_CODE = 'IS01'
	  LEFT OUTER JOIN 점포마스터 AS C (NOLOCK) ON A.본부 = C.점포코드
	  LEFT OUTER JOIN 점포마스터 AS D (NOLOCK) ON A.지사 = D.점포코드
	  LEFT OUTER JOIN 점포마스터 AS E (NOLOCK) ON A.지점 = E.점포코드
	  LEFT OUTER JOIN 점포마스터 AS h (NOLOCK) ON A.센터 = h.점포코드
	  LEFT OUTER JOIN 점포마스터 AS G (NOLOCK) ON A.팀 = G.점포코드
	  LEFT OUTER JOIN  SY_HRCODE AS F(NOLOCK)  ON A.직급 = F.CD_CODE AND F.CL_CODE = 'IS10' AND F.CD_CODE <> '*'
	  LEFT OUTER JOIN SY_HRCODE	AS Y (NOLOCK) ON A.규정타입 = Y.CD_CODE and Y.CL_CODE = 'IS501' --건별예외규정(FP환수규정)

