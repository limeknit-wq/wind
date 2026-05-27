















 
 -- select * from 계약마스터_통계V where 계약일자 like '201911%'
 -- select * from 계약마스터V where 계약일자 like '201911%'

 -- 통계용 view 
CREATE VIEW [dbo].[계약마스터_통계V]
AS
	SELECT	case when left(A.보험사코드,4) = 'ISR1' then 'L' else 'N' end as 보험사구분
	  	    ,isnull(A.보험사코드,'') as 보험사코드,isnull(sy.NM_CODE,'') AS 보험사명
			,A.증권번호--, A.단체증권번호
			,A.차량번호, A.계약일자--, A.보험개시일자, A.보험종기일자
			--,A.계약구분
			, A.보종코드, A.보종상세 
			,isnull(hr.STR_RELATION1,'') as 계약구분
			,isnull(hr.STR_RELATION4,'') as 소분류
			,isnull(hr.STR_RELATION5,'') as 상품종류
			,A.상품코드, A.상품군 , A.상품명
			,A.납입주기, A.수금방법, A.납기코드, A.납기명 --, A.납입기간종류
			, A.보험기간 --, A.보험기간종류
			,A.만기일자,   A.소멸일자, A.도래회차
			,A.최종납입회차, A.최종납입일, A.최종납입월도
			,A.보험가입금액, A.초회보험료, A.원보험료, A.실보험료, A.월납P, A.월납환산P
			,A.보험사환산P_1차년도 
			,A.총환산P
			,A.계약자구분, A.계약자명 , A.계약자주민번호, A.계약자외국인구분 
			,A.주피보험자구분, A.주피보험자명 ,A.배서구분 --, A.접수상태, A.수금상태
			,A.조정율, A.상품별환산율
			--,A.익월수수료적용여부, A.선납여부, A.선납개월수, A.본인계약정보, A.갱신여부 
			,isnull(A.계약상태,'') as 계약상태, st.NM_CODE AS 계약상태명
			--,A.계약상태_원수사, A.계약상태_지사, '' AS 지사_계약상태명
			--,A.계약상세상태
			--,A.반송사유, DBO.UFN_GET_NMCODE('IS179', A.반송사유) AS 반송사유명 
			 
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
         

		 	--조정환산 사용하는 사업단 : 0000000008	미래라이프, 0000002202	메가제이케이
			,(case when D.사업단 IN ('0000000008')
				  -- then dbo.f_조정환산액_E(a.계약일자, a.보험사코드, SY.STR_RELATION2, hr.STR_RELATION5, a.상품명, a.환산P_1차년도, a.원보험료, a.납기코드, a.납입주기,  D.사업단, D.본부) 
                  then dbo.f_조정환산액_E(a.계약일자, a.보험사코드, SY.STR_RELATION2, hr.STR_RELATION5, a.상품명, a.환산P_1차년도, a.원보험료, (case when ISNUMERIC(a.납기코드) = 1 then a.납기코드 else 0 end), a.납입주기,  D.사업단, D.본부)  -- 납기코드 한글들어가는건 0처리
				  else 0 
				  end) AS 조정환산액

            ,CONVERT(NUMERIC(18,0),(CASE
                    WHEN ISNULL(A.납입주기,'') = '월납'            THEN A.원보험료
                    WHEN ISNULL(A.납입주기,'') = '2월납'           THEN (CASE WHEN ISNULL(원보험료,0) = 0 THEN 0 ELSE A.원보험료/2 END)
                    WHEN ISNULL(A.납입주기,'') = '6월납'           THEN (CASE WHEN ISNULL(원보험료,0) = 0 THEN 0 ELSE A.원보험료/6 END)
                    WHEN ISNULL(A.납입주기,'') IN ('연납', '년납') THEN (CASE WHEN ISNULL(원보험료,0) = 0 THEN 0 ELSE A.원보험료/12 END)
                    WHEN ISNULL(A.납입주기,'') = '일시납 '         THEN (CASE WHEN ISNULL(원보험료,0) = 0 THEN 0 ELSE A.원보험료/120 END)
                    ELSE 0
             END)) AS 월납화보험료 -- 2025-03-17 추가

			-- 모집자 정보
			,A.모집사용인코드, A.모집사원코드, B.사원명 AS 모집_사원명 
			,B.점포코드 AS 모집_점포코드, B.점포명 AS 모집_점포명
			,B.회사코드 AS 모집_회사코드, B.사업단 as 모집_사업단,     B.본부 AS 모집_본부,     B.지점 AS 모집_지점,    B.센터 AS 모집_센터,     B.팀 as 모집_팀
			,B.회사명   AS 모집_회사명,   B.사업단명 as 모집_사업단명, B.본부명 AS 모집_본부명, B.지점명 AS 모집_지점명,B.센터명 as 모집_센터명, B.팀명 AS 모집_팀명
			,B.직상점포코드 AS 모집_직상점포
			 
			-- 수금자 정보
			,A.수금사용인코드, isnull(A.수금사원코드,'') as 수금사원코드, D.사원명 AS 수금_사원명 ,D.재직구분
			,D.점포코드 AS 수금_점포코드, D.점포명 AS 수금_점포명
			,D.회사코드 AS 수금_회사코드, D.사업단 as 수금_사업단,    D.본부 AS 수금_본부,     D.지점 AS 수금_지점,    D.센터 AS 수금_센터,     D.팀 as 수금_팀    
			,D.회사명 AS 수금_회사명,     D.사업단명 as 수금_사업단명, D.본부명 AS 수금_본부명, D.지점명 AS 수금_지점명,D.센터명 as 수금_센터명, D.팀명 AS 수금_팀명
			,D.직상점포코드 AS 수금_직상점포 
			 
	FROM	계약마스터 AS A (NOLOCK)
	 inner join SY_HRCODE sy(nolock) on A.보험사코드 = sy.CD_CODE and sy.CL_CODE='IS01' and sy.YN_USE ='T'

	 LEFT OUTER JOIN 사원마스터V AS B (NOLOCK) ON	A.모집사원코드 = B.사원코드 
	 LEFT OUTER JOIN 사원마스터V AS D (NOLOCK) ON	A.수금사원코드 = D.사원코드
	 left outer join SY_HRCODE hr(nolock) on A.보종코드 = hr.CD_CODE   and hr.CL_CODE ='IS22'      
	 left outer join SY_HRCODE st(nolock) on A.계약상태 = st.CD_CODE   and st.CL_CODE ='IS139' 
