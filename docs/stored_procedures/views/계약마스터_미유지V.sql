
CREATE view [dbo].[계약마스터_미유지V]
as

	select	a.보험사코드		as 보험사코드
			, c.NM_CODE			as 보험사명
			, a.증권번호		as 증권번호
			, a.최종납입월도	as 최종납입월도
			, a.계약상태_지사	as 계약상태_지사
			, a.계약상태		as 계약상태
			, a.계약일자		as 계약일자
           
			/*
			, case	when (datediff(month, left((case when isdate(a.최종납입월도 + '01') = 0 then a.계약일자 else a.최종납입월도 end), 6) + '01', convert(varchar(8), getdate(), 112)) = 2)
					then
						-- 최종납입월도가 날짜 타입이 아닌 경우 계약일자를 가져오고, 그 외에는 최종납입월도로 가져와서 현재년월도 - 최종납입월도 = 2 이면 "연체"
						'연체'
					else
						-- 그 외에
						case	when (보험사코드 = 'ISR116' and (datediff(month, left((case when isdate(a.최종납입월도 + '01') = 0 then a.계약일자 else a.최종납입월도 end), 6) + '01', convert(varchar(8), getdate(), 112)) = 3))
								then
									-- 농협생명의 경우는 최종납입월도가 날짜 타입이 아닌 경우 계약일자를 가져오고, 그 외에는 최종납입월도로 가져와서 현재년월도 - 최종납입월도 = 3 이면 "연체"
									'연체'
								else
									-- 그 외에는 "실효" 처리
									'실효'
								end
					end			as 수납상태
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
         

			, a.수금사원코드	as 수금사원코드
			, d.사원명			as 수금사원명
			, d.점포코드		as 수금_점포코드
			, d.직상점포코드	as 수금_직상점포
			, a.상품명			as 상품명
			, a.계약자명		as 계약자명
			, a.주피보험자명    AS 주피보험자명
			, (CASE WHEN ISNULL(b.공유율,0) <> 0 THEN a.원보험료 * (ISNULL(b.공유율,0)/100.0) ELSE 0 END) AS 원보험료
			, (CASE WHEN ISNULL(b.공유율,0) <> 0 THEN a.실보험료 * (ISNULL(b.공유율,0)/100.0) ELSE 0 END) AS 실보험료
			, a.최종납입회차	as 최종납입회차
			, a.납기명			as 납입기간
			, a.보험기간		as 보험기간
			, b.공유율						
			,DBO.UFN_GET_NMCODE('IS139', a.계약상태) AS 계약상태명

			,b.사원코드       AS 모집사원코드
			,SW.사원명        AS 모집사원명
			,SW.점포코드	  AS 모집_점포코드
			,SW.직상점포코드  AS 모집_직상점포
			,A.보종코드, IS22.NM_CODE AS 보종명
			,IS22.STR_RELATION4 as 소분류
			,IS22.STR_RELATION5 as 상품종류
	from	계약마스터 as a (nolock)
	        inner join 수수료공유자 as b (nolock) on a.증권번호 = b.증권번호 and a.보험사코드 = b.보험사코드
			left outer join 사원마스터V as d (nolock)  on a.수금사원코드 = d.사원코드  --수금사원
			LEFT OUTER JOIN 사원마스터V AS SW (NOLOCK) ON b.사원코드 = SW.사원코드     --모집사원
			left outer join SY_HRCODE as c (nolock)	on a.보험사코드 = c.CD_CODE	and c.CL_CODE = 'IS01'
			left outer join SY_HRCODE as IS22 (nolock)	on a.보종코드 = IS22.CD_CODE	and IS22.CL_CODE = 'IS22'
			left outer join SY_HRCODE st(nolock) on A.계약상태 = st.CD_CODE   and st.CL_CODE='IS139' 
	where	isnull(a.계약상태, '')	in ('C01', '', 'C07')
	and		isnull(납입주기, '')	not in ('일시납')
	and		(소멸일자 = '99991231' or isdate(소멸일자) = 0)
	and		isdate(a.최종납입월도 + '01')	= 1
	and		isdate(a.계약일자)				= 1
	--and     not (a.도래회차 = a.최종납입회차) 
	--and		datediff(month, left((case when isdate(a.최종납입월도 + '01') = 0 then a.계약일자 else a.최종납입월도 end), 6) + '01', convert(varchar(10), getdate(), 112)) >= 2
	--and		a.최종납입월도 >= convert(varchar(6), dateadd(m, -26, getdate()), 112)





