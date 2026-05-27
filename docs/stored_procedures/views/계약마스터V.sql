







 

CREATE VIEW [dbo].[계약마스터V]
AS
	SELECT	A.보험사코드, G.NM_CODE as 보험사명  -- DBO.UFN_GET_NMCODE('IS01', A.보험사코드) AS 보험사명
			,A.증권번호, A.단체증권번호, A.차량번호, A.계약일자, A.보험개시일자, A.보험종기일자 --, A.계약구분
			,isnull(H.STR_RELATION1,'') as 계약구분
			,A.보종코드, A.보종상세
			, isnull(H.STR_RELATION5,'') as 상품종류
			, isnull(H.STR_RELATION4,'') as 소분류
			,A.상품코드, A.상품군, A.상품명
			,A.납입주기, A.수금방법, A.납기코드, A.납기명, A.납입기간종류, A.보험기간, A.보험기간종류, A.만기일자, A.만기일자2, A.소멸일자, A.도래회차, A.최종납입회차, A.최종납입일, A.최종납입월도
			,A.보험가입금액, A.초회보험료, A.원보험료, A.실보험료, A.월납P, A.월납환산P
			,A.보험사환산P_1차년도, A.보험사환산P_2차년도, A.보험사환산P_3차년도, A.환산P_1차년도, A.환산P_2차년도, A.환산P_3차년도
			,A.MC_1차년도, A.MC_2차년도, A.MC_3차년도, A.총환산P
			,A.계약자구분, A.계약자명, A.계약자주민번호, A.계약자외국인구분
			,A.계약자전화번호, A.계약자전화번호2, A.계약자전화번호3, A.계약자휴대폰번호, A.계약자휴대폰번호2, A.계약자휴대폰번호3
			,A.계약자이메일, A.계약자우편번호, A.계약자주소1, A.계약자주소2, A.계약자직업
			,A.주피보험자구분, A.주피보험자명, A.주피보험자주민번호, A.주피보험자외국인구분
			,A.주피보험자전화번호, A.주피보험자전화번호2, A.주피보험자전화번호3, A.주피보험자휴대폰번호, A.주피보험자휴대폰번호2, A.주피보험자휴대폰번호3
			,A.주피보험자이메일, A.주피보험자우편번호, A.주피보험자주소, A.주피보험자상세주소, A.주피보험자직업
			,A.계약자와관계, A.이체희망일자, A.이체일자, A.은행명, A.계좌번호, A.예금주, A.예금주주민번호, A.가상계좌
			,A.계약이관구분, A.배서구분, A.접수상태, A.수금상태
			,A.조정율, A.상품별환산율
			,A.익월수수료적용여부, A.선납여부, A.선납개월수, A.본인계약정보, A.갱신여부, A.모바일계약여부
			,A.계약상태, DBO.UFN_GET_NMCODE('IS139', A.계약상태) AS 계약상태명, A.계약상태_원수사, A.계약상태_지사, '' AS 지사_계약상태명, A.계약상세상태
			,A.반송사유, '' AS 반송사유명
			/*,(CASE	WHEN A.계약상태 IN ('정상', 'C01', '') AND ISNULL(납입주기, '') NOT IN ('일시납') AND ISDATE(A.최종납입월도 + '01') = 1 
					THEN
						(CASE	WHEN DATEDIFF(MONTH, LEFT((CASE WHEN ISDATE(A.최종납입월도 + '01') = 0 THEN A.계약일자 ELSE A.최종납입월도 END), 6) + '01', CONVERT(VARCHAR(10), GETDATE(), 112)) = 2
								THEN '연체' 
								WHEN DATEDIFF(MONTH, LEFT((CASE WHEN ISDATE(A.최종납입월도 + '01') = 0 THEN A.계약일자 ELSE A.최종납입월도 END), 6) + '01', CONVERT(VARCHAR(10), GETDATE(), 112)) > 2
								THEN '실효'
								ELSE
									(CASE WHEN ISNULL(A.계약상태, '') = '' THEN '정상' ELSE DBO.UFN_GET_NMCODE('IS139', A.계약상태) END)
								END)
					ELSE
						DBO.UFN_GET_NMCODE('IS139', A.계약상태)
					END) AS 수납상태
					*/
			 , case when  a.계약상태 in ('C01') 
					and isnull(계약구분,'') not in ('자동차','일반') 
					and isnull(납입주기,'') = '월납'  -- not in ('일시납','년납','12개월납','12회분납','2개월납','3개월납','6개월납') 
					AND ISDATE(A.최종납입월도 + '01') = 1 
				    and (계약일자 is null or 계약일자 <> '') 
		            and isnull(계약상세상태,'') not in ('05','07','08','09','10','11','14','16','17','18','19','20','21','22')
					-- 05: 납입면제, 07: 납입완료, 08: 선납, 09: 만기, 10: 사고소멸, 11: 사망종료, 14: 전손, 16: 기타만기, 17: 만기경과, 18: 만기미환급, 19: 만기소멸, 20: 사고,  21: 사망감소, 22: 이재소멸
					then      
							case when (a.최종납입월도 is null or  a.최종납입월도='000000' or  a.최종납입월도='') then  
									case when datediff(month, left(a.계약일자,6)+'01', convert(varchar(10),getdate(),112))  = 2 then '연체' 
									     when datediff(month, left(a.계약일자,6)+'01', convert(varchar(10),getdate(),112))  = 3 then '실효예정'
									     when datediff(month, left(a.계약일자,6)+'01', convert(varchar(10),getdate(),112))  > 3 then '실효'
									     else '정상' end
								 else
									case when a.보험사코드 in ('ISR116','ISR212') then  -- NH생명, 농협손보   select * from 보험사코드 
											  case when datediff(month, left(isnull(a.최종납입월도,a.계약일자),6)+'01', convert(varchar(10),getdate(),112))  = 3 then '연체'  
												   when datediff(month, left(isnull(a.최종납입월도,a.계약일자),6)+'01', convert(varchar(10),getdate(),112))  = 4 then '실효예정'
												   when datediff(month, left(isnull(a.최종납입월도,a.계약일자),6)+'01', convert(varchar(10),getdate(),112))  > 4 then '실효'
												   else '정상' end
									   
										 else 
											  case when datediff(month, left(isnull(a.최종납입월도,a.계약일자),6)+'01', convert(varchar(10),getdate(),112))   = 2 then '연체' 
												   when datediff(month, left(isnull(a.최종납입월도,a.계약일자),6)+'01', convert(varchar(10),getdate(),112))   = 3 then '실효예정'
												   when datediff(month, left(isnull(a.최종납입월도,a.계약일자),6)+'01', convert(varchar(10),getdate(),112))   > 3 then '실효'
												   else '정상' end
									end    
						    end		 
					else case when a.계약상태 = '' then '정상' else st.NM_CODE end 
			   end as 수납상태 
         
			-- 모집자 정보
			,A.모집사용인코드, A.모집사원코드, B.사원명 AS 모집_사원명, B.휴대폰 AS 모집_휴대폰
			,B.점포코드 AS 모집_점포코드, B.점포명 AS 모집_점포명
			,B.회사코드 AS 모집_회사코드, B.사업단 as 모집_사업단,     B.본부 AS 모집_본부,     B.지점 AS 모집_지점,    B.센터 AS 모집_센터,     B.팀 as 모집_팀
			,B.회사명   AS 모집_회사명,   B.사업단명 as 모집_사업단명, B.본부명 AS 모집_본부명, B.지점명 AS 모집_지점명,B.센터명 as 모집_센터명, B.팀명 AS 모집_팀명
			,B.직상점포코드 AS 모집_직상점포

			-- 관리자 정보
			--,A.관리인사용인코드, A.관리사원코드, C.사원명 AS 관리_사원명, C.휴대폰 AS 관리_휴대폰
			--,C.점포코드 AS 관리_점포코드, C.점포명 AS 관리_점포명
			--,C.회사코드 AS 관리_회사코드, C.사업단 as 관리_사업단,     C.본부 AS 관리_본부,     C.지점 AS 관리_지점,    C.센터 AS 관리_센터 ,   C.팀 as 관리_팀
			--,C.회사명 AS 관리_회사명,     C.사업단명 as 관리_사업단명, C.본부명 AS 관리_본부명, C.지점명 AS 관리_지점명,C.센터명 AS 관리_센터명,C.팀명 as 관리_팀명
			--,C.직상점포코드 AS 관리_직상점포

			-- 수금자 정보
			,A.수금사용인코드, A.수금사원코드, D.사원명 AS 수금_사원명, D.휴대폰 AS 수금_휴대폰
			,D.점포코드 AS 수금_점포코드, D.점포명 AS 수금_점포명
			,D.회사코드 AS 수금_회사코드, D.사업단 as 수금_사업단,    D.본부 AS 수금_본부,     D.지점 AS 수금_지점,    D.센터 AS 수금_센터,     D.팀 as 수금_팀    
			,D.회사명 AS 수금_회사명,     D.사업단명 as 수금_사업단명, D.본부명 AS 수금_본부명, D.지점명 AS 수금_지점명,D.센터명 as 수금_센터명, D.팀명 AS 수금_팀명
			,D.직상점포코드 AS 수금_직상점포
			,A.개인정보동의ID
			,A.원수사수금사용인코드
			,A.비고, A.등록사원코드, A.수정사원코드, A.등록일자, A.수정일자, E2.사원명 AS 최종등록사원명, E.사원명 AS 최종수정사원명
			,A.상태변경일자 
	FROM	계약마스터 AS A (NOLOCK) 
	LEFT OUTER JOIN
			사원마스터V AS B (NOLOCK)
	ON		A.모집사원코드 = B.사원코드
	--LEFT OUTER JOIN
	--		사원마스터V AS C (NOLOCK)
	--ON		A.관리사원코드 = C.사원코드
	LEFT OUTER JOIN
			사원마스터V AS D (NOLOCK)
	ON		A.수금사원코드 = D.사원코드
	LEFT OUTER JOIN
			사원마스터 AS E (NOLOCK)
	ON		A.수정사원코드 = E.사원코드
	LEFT OUTER JOIN
			사원마스터 AS E2 (NOLOCK)
	ON		A.등록사원코드 = E2.사원코드
	left outer join 
			SY_HRCODE H(nolock) 
	on		A.보종코드 = H.CD_CODE 
	and		H.CL_CODE = 'IS22' 
	LEFT OUTER JOIN 
			SY_HRCODE  AS st(NOLOCK) 
	ON		A.계약상태 = st.CD_CODE 
	AND		st.CL_CODE ='IS139'
	left outer join SY_HRCODE G(nolock) on A.보험사코드 = G.CD_CODE and G.CL_CODE ='IS01'  and G.YN_USE = 'T'  -- 보험사.
