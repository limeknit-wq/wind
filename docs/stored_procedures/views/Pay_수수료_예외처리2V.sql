

 -- 신전산 MegaNet 반영 완료

CREATE view [dbo].[Pay_수수료_예외처리2V]
as 
	select 
            a.업적년월,a.일련번호,a.예외처리구분,a.수금사원,b.사원명 as 수금사원명,a.지사장코드,d.사원명 as 지사장명,
            isnull(a.지급액,0) as 지급액,isnull(a.공제액,0) as 공제액,upper(a.과표여부) 과표여부,
            upper(a.기지급공제여부) 기지급공제여부,
            upper(a.원천세공제여부) 원천세공제여부,
            upper(a.지급_공제항목) 지급_공제항목 ,a.비고,
            upper(a.해당사원직접반영) 해당사원직접반영,
            upper(a.분담금반영여부) 분담금반영여부,
            upper(a.시책여부) 시책여부,
            a.증권번호,
			a.보험사코드, LTRIM(RTRIM(c.NM_CODE)) AS 보험사명, 
			(CASE WHEN a.보험사코드 LIKE 'ISR1%' THEN '생보' ELSE '손보' END) AS 보험사구분, 
			a.수정일자,a.등록사원코드,
            
			b.사업단 AS 본부코드, b.사업단명 AS 본부명,  --수금사원에 대한 조직 정보
			b.본부 AS 지사코드, ISNULL(b.본부명,'') AS 지사명,
			b.지점 AS 지점코드, ISNULL(b.지점명,'') AS 지점명,
			b.센터 AS 센터코드, ISNULL(b.센터명,'') AS 센터명,
			b.팀 AS 팀코드, ISNULL(b.팀명,'') AS 팀명
	from	Pay_수수료_예외처리2 a(nolock)
	LEFT OUTER JOIN 
			사원마스터v AS b WITH (nolock) 
	ON		a.수금사원 = b.사원코드
	LEFT OUTER JOIN 
			SY_HRCODE  AS c WITH (nolock) ON A.보험사코드 = C.CD_CODE AND C.CL_CODE = 'IS01' AND C.CD_CODE <> '*'
	LEFT OUTER JOIN 
			사원마스터 AS D WITH (NOLOCK) ON A.지사장코드 = D.사원코드	        

