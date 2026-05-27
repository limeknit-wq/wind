



-- 신전산 MegaNet 반영 완료


CREATE VIEW [dbo].[Pay_증권번호별수수료_2018_V]
AS
SELECT  a.업적년월
       ,a.제휴사,LTRIM(RTRIM( g.NM_CODE)) AS 제휴사명
	   ,(CASE WHEN a.제휴사 LIKE 'ISR1%' THEN '생보' ELSE '손보' END) AS 제휴사구분

	   ,a.증권번호, a.계약코드, a.모집사원, a.수금사원, a.구분, a.상세구분, a.상태, 
        a.상품구분, 		
		(case when a.상품명 in ('','장기','자동차','일반') 
		      then (select 상품명 from 계약마스터 (nolock) where 증권번호 = a.증권번호 and 보험사코드 = a.제휴사) 
			  else a.상품명 end) as 상품명,
		a.납입회차, a.조직명, a.계약일자, a.계약자명, a.납입방법, a.차량번호, a.보험료, a.환산보험료, a.최종납입일, 
		a.초회수수료, a.유지수수료, a.환수수수료, 
		(CASE WHEN a.구분 = '정상'  THEN a.기타수수료 ELSE 0 END) AS OA수수료,
		(CASE WHEN a.구분 <> '정상' THEN a.기타수수료 ELSE 0 END) AS 기타수수료, 
		a.설계사수수료, a.관리자수수료, a.유치자수수료, 
		a.사원코드, a.수령사원코드, b.사원명 AS 수령사원명, 
		
		A.본부코드, C.점포명 AS 본부명, 
		A.지사코드, ISNULL(D.점포명,'') AS 지사명, 
		A.지점코드, ISNULL(E.점포명,'') AS 지점명, 
		A.센터코드, ISNULL(F.점포명,'') AS 센터명, 
		A.팀코드,   ISNULL(H.점포명,'') AS 팀명, 
		
		a.비고, a.등록자, a.시스템일자,a.분담금반영, 
		isnull(a.자동차비례수수료,0) as 자동차비례수수료, isnull(a.자동차성과수수료,0) as 자동차성과수수료,
		isnull(a.수금수수료,0) as 수금수수료,
		ISNULL(a.보종,'') AS 보종,
		ISNULL(a.OA환산,0) AS OA환산
  FROM Pay_증권번호별수수료_2018  AS A WITH (NOLOCK) 
       LEFT OUTER JOIN 사원마스터 AS B WITH (NOLOCK) ON A.수령사원코드 = B.사원코드
       LEFT OUTER JOIN 점포마스터 AS C WITH (NOLOCK) ON A.본부코드 = C.점포코드
       LEFT OUTER JOIN 점포마스터 AS D WITH (NOLOCK) ON A.지사코드 = D.점포코드
       LEFT OUTER JOIN 점포마스터 AS E WITH (NOLOCK) ON A.지점코드 = E.점포코드
       LEFT OUTER JOIN 점포마스터 AS F WITH (NOLOCK) ON A.센터코드 = F.점포코드
	   LEFT OUTER JOIN 점포마스터 AS H WITH (NOLOCK) ON A.팀코드 = H.점포코드
       LEFT OUTER JOIN SY_HRCODE  AS G WITH (NOLOCK) ON A.제휴사 = G.CD_CODE AND G.CL_CODE = 'IS01' AND G.CD_CODE <> '*'

