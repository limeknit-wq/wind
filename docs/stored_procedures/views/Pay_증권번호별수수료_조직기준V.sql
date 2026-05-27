



/**************************************************************************
             MEGA GA : 수수료건별리스트(표준)_조직기준

 1.화면 : 수수료 > 지급수수료 > 지급수수료정산 > 수수료건별리스트(표준)_조직기준
                      (PayContractDetailList_STD_NEW.xfdl)
           화면에서 사용하는 View 임

 2.설명 : Pay_증권번호별수수료 테이블에서 모집조직(사원)/수금조직(사원)별로 조회 
 
 8.변경이력

 9.생성일자 : 2020.08.06 백성흠
***************************************************************************/

CREATE VIEW [dbo].[Pay_증권번호별수수료_조직기준V]
AS
SELECT  A.업적년월, A.제휴사 AS 보험사코드, G.NM_CODE AS 보험사명
        ,(CASE WHEN A.제휴사 LIKE 'ISR1%' THEN '생보' ELSE '손보' END) AS 보험사구분
		,A.증권번호, A.계약코드, A.모집사원, A.수금사원, A.구분, A.상세구분, A.상태
        ,A.상품구분
		,(CASE WHEN A.상품명 IN ('','장기','자동차','일반') 
		      THEN (SELECT TOP 1 상품명 
			          FROM 계약마스터 (NOLOCK) 
					 WHERE 증권번호 = A.증권번호 AND 제휴사 = A.제휴사) 
			  ELSE A.상품명 END) AS 상품명
		,A.납입회차, A.조직명, A.계약일자, A.계약자명, A.납입방법, A.차량번호, A.최종납입일
		,ISNULL(A.보험료,0) AS 보험료
		,ISNULL(A.환산보험료,0) AS 환산보험료
		,ISNULL(A.초회수수료,0) AS 초회수수료
		,ISNULL(A.유지수수료,0) AS 유지수수료
		,ISNULL(A.환수수수료,0) AS 환수수수료
		--20230609 나진화부장님 요청...기타수수료 무조건 기타수수료로.
	--	(CASE WHEN a.구분 = '정상'  THEN a.기타수수료 ELSE 0 END) AS OA수수료,
	--	(CASE WHEN a.구분 <> '정상' THEN a.기타수수료 ELSE 0 END) AS 기타수수료, 
		,0 AS OA수수료
		,a.기타수수료
		,ISNULL(A.설계사수수료,0) AS 설계사수수료
		,ISNULL(A.관리자수수료,0) AS 관리자수수료
		,ISNULL(A.유치자수수료,0) AS 유치자수수료
		
		,A.사원코드, A.수령사원코드         --모집자기준 조직
		,ISNULL(A.본부코드,'') AS 본부코드  
		,ISNULL(A.지사코드,'') AS 지사코드
		,ISNULL(A.지점코드,'') AS 지점코드
		,ISNULL(A.센터코드,'') AS 센터코드
		,ISNULL(A.팀코드,'') AS 팀코드   

		,A.비고, A.등록자, A.시스템일자, A.분담금반영

		,ISNULL(A.자동차비례수수료,0) AS 자동차비례수수료
		,ISNULL(A.자동차성과수수료,0) AS 자동차성과수수료
		,ISNULL(A.수금수수료,0) AS 수금수수료
		,ISNULL(A.보종,'') AS 보종
		,ISNULL(A.OA환산,0) AS OA환산

		--수금자 기준 조직
		,ISNULL(A.수금사원코드,'') AS 수금사원코드
		,ISNULL(A.수금본부코드,'') AS 수금본부코드
		,ISNULL(A.수금지사코드,'') AS 수금지사코드
		,ISNULL(A.수금지점코드,'') AS 수금지점코드
		,ISNULL(A.수금센터코드,'') AS 수금센터코드
		,ISNULL(A.수금팀코드,'')   AS 수금팀코드  
  FROM Pay_증권번호별수수료 AS A WITH (NOLOCK)
       LEFT OUTER JOIN SY_HRCODE  AS G WITH (NOLOCK) ON A.제휴사 = G.CD_CODE AND G.CL_CODE = 'IS01' AND G.CD_CODE <> '*'
