



 CREATE view [dbo].[계약마스터_연체V]
  as
  select a.보험사코드,a.증권번호,a.최종납입월도,a.계약상태_지사,a.계약상태, a.계약일자,'연체' 수납상태,
		 /* ( case when (a.계약상태 in ('정상','C01') or a.계약상태_지사 = 'C01') and 납입주기 not in ('일시납') and 최종납입월도 <> '000000' then
		        case when datediff(month, left( (case when isdate(a.최종납입월도+'01')=0 then a.계약일자 else a.최종납입월도 end),6)+'01', convert(varchar(10),getdate(),112)) = 2 then '연체' 
			         when datediff(month, left( (case when isdate(a.최종납입월도+'01')=0 then a.계약일자 else a.최종납입월도 end),6)+'01', convert(varchar(10),getdate(),112)) > 2 then '실효'
		        else case when isnull(a.계약상태,'')='' then '정상' else a.계약상태 end
			 end
		   else ''
		   end) as 수납상태,         		 */
		 A.수금사원코드, D.사원명 수금_사원명,d.점포코드 as 수금_점포코드,d.직상점포 수금_직상점포
   from 계약마스터 as a(nolock)  
	   LEFT OUTER JOIN 사원마스터V AS d (nolock) ON a.수금사원코드 = d.사원코드 
  where isnull(a.계약상태,'') in ('C01','','C07')
    and 납입주기 not in ('일시납')
	and 접수상태 not in ('A')
	and isdate(a.최종납입월도+'01')=1
	and isdate(a.계약일자) =1
	and datediff(month, left( (case when isdate(a.최종납입월도+'01')=0 then a.계약일자 else a.최종납입월도 end),6)+'01', convert(varchar(10),getdate(),112)) = 2
	--and (isnull(소멸일자,'') > convert(varchar(8),getdate(),112) or isnull(납입만기일자,'') > convert(varchar(8),getdate(),112))  -- 소멸일자, 납입만기일자가 지난건 제외
	and isnull(소멸일자,'') in ('','99991231')
	  




