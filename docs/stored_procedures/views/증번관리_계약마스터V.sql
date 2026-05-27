

 

CREATE VIEW [dbo].[증번관리_계약마스터V]
AS
	SELECT	A.보험사코드, G.NM_CODE as 보험사명  
			,A.증권번호,   A.계약일자  
			,isnull(H.STR_RELATION1,'') as 계약구분
			--,A.보종코드, A.보종상세
			, isnull(H.STR_RELATION5,'') as 상품종류
			--, isnull(H.STR_RELATION4,'') as 소분류
			,A.상품코드, A.상품군, A.상품명
			,A.납입주기, A.수금방법, A.납기코드, A.납기명, A.납입기간종류, A.보험기간, A.보험기간종류, A.만기일자,  A.소멸일자, A.도래회차
			,A.최종납입회차, A.최종납입일, A.최종납입월도
			,A.보험가입금액, A.초회보험료, A.원보험료, A.실보험료 , A.월납P, A.월납환산P
			,A.환산P_1차년도 , A.총환산P  
			,A.계약이관구분 
			-- 01:전입인데, 에이젼시가 02 로 사용함.  01=>02로 표현해준다.
			, case when isnull(A.계약이관구분,'') ='01' then '02' else '00' end as 계약이관구분명
			,A.조정율, A.상품별환산율 
			--,A.계약상태, DBO.UFN_GET_NMCODE('IS139', A.계약상태) AS 계약상태명, A.계약상태_원수사,  A.계약상세상태
		    ,A.계약자명 
			-- 수금자 정보
			,A.수금사용인코드, A.수금사원코드, D.사원명 AS 수금_사원명 
			--,D.점포코드 AS 수금_점포코드, D.점포명 AS 수금_점포명
			--,D.회사코드 AS 수금_회사코드, D.사업단 as 수금_사업단,    D.본부 AS 수금_본부,     D.지점 AS 수금_지점,    D.센터 AS 수금_센터,     D.팀 as 수금_팀    
			--,D.회사명 AS 수금_회사명,     D.사업단명 as 수금_사업단명, D.본부명 AS 수금_본부명, D.지점명 AS 수금_지점명,D.센터명 as 수금_센터명, D.팀명 AS 수금_팀명
			,D.직상점포코드 AS 수금_직상점포 

			/*,A.원수사수금사용인코드
			,A.비고, A.등록사원코드, A.수정사원코드
			, convert(varchar(8),A.등록일자,112) as 등록일자
			, convert(varchar(8),A.수정일자,112) as 수정일자
			, E.사원명 AS 최종수정사원명, E.사업단명 as 변경소속
			,A.상태변경일자 
			*/
	FROM	계약마스터 AS A (NOLOCK)  
	LEFT OUTER JOIN
			사원마스터V AS D (NOLOCK)
	ON		A.수금사원코드 = D.사원코드
	--LEFT OUTER JOIN
	--		사원마스터v AS E (NOLOCK)
	--ON		A.수정사원코드 = E.사원코드 
	left outer join 
			SY_HRCODE H(nolock) 
	on		A.보종코드 = H.CD_CODE 
	and		H.CL_CODE = 'IS22' 
	LEFT OUTER JOIN 
			SY_HRCODE  AS st(NOLOCK) 
	ON		A.계약상태 = st.CD_CODE 
	AND		st.CL_CODE ='IS139'
	left outer join SY_HRCODE G(nolock) on A.보험사코드 = G.CD_CODE and G.CL_CODE ='IS01'  and G.YN_USE = 'T'  -- 보험사.
	--left outer join SY_HRCODE G2(nolock) on A.계약이관구분 = G2.CD_CODE and G2.CL_CODE ='IS185'  and G2.YN_USE = 'T'  -- 보험사.
