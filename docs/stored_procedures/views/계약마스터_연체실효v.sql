



  CREATE view [dbo].[계약마스터_연체실효v]
  as
  select a.보험사코드,e.NM_CODE as 보험사명, a.증권번호,a.최종납입월도,a.계약상태_지사,a.계약상태, a.계약일자,a.상품명,a.계약자명,a.원보험료,a.최종납입일, a.최종납입회차,

		 case when  a.계약상태 in ('C01') 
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


         -- case when datediff(month, left( (case when isdate(a.최종납입월도+'01')=0 then a.계약일자 else a.최종납입월도 end),6)+'01', convert(varchar(10),getdate(),112)) = 2 then '연체' else '실효' end
		  --as 수납상태, 
		 ,A.수금사원코드, D.사원명 수금_사원명,d.점포코드 as 수금_점포코드,d.직상점포 수금_직상점포
   from 계약마스터 as a(nolock)  
	   LEFT OUTER JOIN 사원마스터V AS d (nolock) ON a.수금사원코드 = d.사원코드 
	   left outer join SY_HRCODE as e (nolock) on a.보험사코드 = e.CD_CODE and e.CL_CODE ='IS01'
	   LEFT OUTER JOIN SY_HRCODE  AS st(NOLOCK) ON A.계약상태 = st.CD_CODE AND st.CL_CODE ='IS139'
  where isnull(a.계약상태,'') in ('C01','','C07' )  -- 정상
    and isnull(납입주기,'') not in ('일시납')
	and isdate(a.최종납입월도+'01')=1
	and isdate(a.계약일자) =1
	and datediff(month, left( (case when isdate(a.최종납입월도+'01')=0 then a.계약일자 else a.최종납입월도 end),6)+'01', convert(varchar(10),getdate(),112)) >= 2
	--and (isnull(소멸일자,'') > convert(varchar(8),getdate(),112) or isnull(납입만기일자,'') > convert(varchar(8),getdate(),112))  -- 소멸일자, 납입만기일자가 지난건 제외
	
