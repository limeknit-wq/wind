

CREATE VIEW [dbo].[지급_관리자규정_메가에프V]
as
SELECT	a.SEQ
	    ,A.본부, ISNULL(C.점포명,'') AS 본부명
	    ,A.지사, ISNULL(D.점포명,'') AS 지사명
	    ,A.지점, ISNULL(E.점포명,'') AS 지점명
        ,a.수수료명, a.시작일자, a.종료일자
		,a.상품구분
		,a.보험사코드, G.NM_CODE AS 보험사명, (CASE WHEN LTRIM(RTRIM(G.STR_RELATION2)) = 'L' THEN '생보' ELSE '손보' END) AS 보험사구분
		, a.직급코드, isnull(f.NM_CODE,'') AS 직급명
		,a.구분,  a.인원시작, a.인원종료, a.입사시작, a.입사종료, a.시작구간, a.종료구간, a.지급구분
        ,a.수수료율
		,a.추가수수료율
		,a.본인계약포함여부
		,a.비고, a.종료구분, a.등록자, a.시스템일자, (select 사원명 from 사원마스터 (nolock) where 사원코드 = a.등록자) 등록자명
FROM	[dbo].[지급_관리자규정_메가에프] a(nolock)
	  LEFT OUTER JOIN 점포마스터 C (NOLOCK) ON A.본부 = C.점포코드
	  LEFT OUTER JOIN 점포마스터 D (NOLOCK) ON A.지사 = D.점포코드
	  LEFT OUTER JOIN 점포마스터 E (NOLOCK) ON A.지점 = E.점포코드
	  LEFT OUTER JOIN  SY_HRCODE F(NOLOCK)	 ON A.직급코드 = F.CD_CODE AND F.CL_CODE = 'IS10' AND F.CD_CODE <> '*'
	  LEFT OUTER JOIN SY_HRCODE	AS G (NOLOCK) ON A.보험사코드 = G.CD_CODE AND G.CL_CODE = 'IS01'
