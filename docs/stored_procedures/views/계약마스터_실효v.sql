



  CREATE view [dbo].[계약마스터_실효v]
  as
  select a.보험사코드,a.증권번호,a.최종납입월도,a.계약상태_지사,a.계약상태, a.계약일자,'실효' 수납상태, 
		 A.수금사원코드, D.사원명 수금_사원명,d.점포코드 as 수금_점포코드,d.직상점포 수금_직상점포
   from 계약마스터 as a(nolock)  
	   LEFT OUTER JOIN 사원마스터V AS d (nolock) ON a.수금사원코드 = d.사원코드 
  where isnull(a.계약상태,'') in ('C01','','C07')
    and 납입주기 not in ('일시납')
	and isdate(a.최종납입월도+'01')=1
	and isdate(a.계약일자) =1
	and datediff(month, left( (case when isdate(a.최종납입월도+'01')=0 then a.계약일자 else a.최종납입월도 end),6)+'01', convert(varchar(10),getdate(),112)) > 2
	--and (isnull(소멸일자,'') > convert(varchar(8),getdate(),112) or isnull(납입만기일자,'') > convert(varchar(8),getdate(),112))  -- 소멸일자, 납입만기일자가 지난건 제외




