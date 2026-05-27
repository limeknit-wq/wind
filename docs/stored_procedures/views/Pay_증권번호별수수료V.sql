






-- 신전산 MegaNet 반영 완료

CREATE VIEW [dbo].[Pay_증권번호별수수료V]
AS
SELECT  a.업적년월, a.제휴사, g.NM_CODE AS 제휴사명, 
        (CASE WHEN a.제휴사 LIKE 'ISR1%' THEN '생보' ELSE '손보' END) AS 제휴사구분, 
		a.증권번호, a.계약코드, a.모집사원, a.수금사원, a.구분, a.상세구분, a.상태, 
        a.상품구분, 		
		(case when a.상품명 in ('','장기','자동차','일반') then (select top 1 상품명 from 계약마스터 (nolock) where 증권번호 = a.증권번호 and 제휴사 = a.제휴사) else a.상품명 end) as 상품명,
		a.납입회차, a.조직명, a.계약일자, a.계약자명, a.납입방법, a.차량번호, a.보험료, a.환산보험료, a.최종납입일, 
		a.초회수수료, a.유지수수료, a.환수수수료, 
		--20230609 나진화부장님 요청...기타수수료 무조건 기타수수료로.
	--	(CASE WHEN a.구분 = '정상'  THEN a.기타수수료 ELSE 0 END) AS OA수수료,
	--	(CASE WHEN a.구분 <> '정상' THEN a.기타수수료 ELSE 0 END) AS 기타수수료, 
		0 AS OA수수료,
		a.기타수수료, 
		a.설계사수수료, a.관리자수수료, a.유치자수수료, 
		a.사원코드, a.수령사원코드, b.사원명 AS 수령사원명, 
		a.본부코드, c.점포명 AS 본부명, 
		a.지사코드, ISNULL(d.점포명,'') AS 지사명, 
		a.지점코드, ISNULL(e.점포명,'') AS 지점명, 
		a.센터코드, ISNULL(f.점포명,'') AS 센터명, 
		a.팀코드,   ISNULL(h.점포명,'') AS 팀명, 

		a.비고, a.등록자, a.시스템일자,a.분담금반영, 
		isnull(a.자동차비례수수료,0) as 자동차비례수수료, isnull(a.자동차성과수수료,0) as 자동차성과수수료,
		isnull(a.수금수수료,0) as 수금수수료,
		ISNULL(a.보종,'') AS 보종,
		ISNULL(a.OA환산,0) AS OA환산
  FROM Pay_증권번호별수수료 AS a WITH (nolock) 
       LEFT OUTER JOIN 사원마스터 AS b WITH (nolock) ON a.수령사원코드 = b.사원코드
       LEFT OUTER JOIN 점포마스터 AS c WITH (nolock) ON a.본부코드 = c.점포코드
       LEFT OUTER JOIN 점포마스터 AS d WITH (nolock) ON a.지사코드 = d.점포코드
       LEFT OUTER JOIN 점포마스터 AS e WITH (nolock) ON a.지점코드 = e.점포코드
       LEFT OUTER JOIN 점포마스터 AS f WITH (nolock) ON a.센터코드 = f.점포코드
	   LEFT OUTER JOIN 점포마스터 AS h WITH (nolock) ON a.팀코드 = h.점포코드
       LEFT OUTER JOIN SY_HRCODE  AS G WITH (NOLOCK) ON A.제휴사 = G.CD_CODE AND G.CL_CODE = 'IS01' AND G.CD_CODE <> '*'


