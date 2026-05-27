/*
  -- 지사손익, 항목별 상세보기
  -- IC,Kim
  -- 작성일 : 2016.09.07
*/

-- P_JisaProfitPgm_지사손익_항목상세 '2_시책총금액','201605','0000000286'
CREATE proc [dbo].[P_JisaProfitPgm_지사손익_항목상세]
@항목구분     varchar(30)='',
@업적년월     varchar(6)='',
@지점코드     varchar(10)=''
as

set nocount on;

if (@항목구분 = '1_수수료') begin

/*  select CT.ACCYYMM 업적년월, C.NM_CODE 보험사명, ISNULL(PAYTOTAL,0) 지급총액, ISNULL(INCOMEAMT,0) 수입금액 , ISNULL(RETURNAMT,0) 환수액 
     FROM IS_INCOMETOTAL CT(NOLOCK)
		  INNER JOIN F_ORG_TopDown_과거시점조직연동(@지점코드, @업적년월)	AC	ON	CT.CD_COMPANY = AC.점포코드	 
		  LEFT OUTER JOIN SY_HRCODE C ON CT.ISRCORPCD = C.CD_CODE AND C.CL_CODE = 'IS01'
	WHERE CT.ACCYYMM = @업적년월
	  and PAYTOTAL <> 0
	  order by CT.ISRCORPCD
	  */
 select  BC.CD_CODE 보험사코드,BC.NM_CODE 보험사,  
       --ISNULL(SUM(CASE WHEN LEFT(A.ISRCORPCD, 3) <> 'CAR'  THEN ISNULL(A.BF_PREMIUM_TOTAL,0) ELSE 0 END), 0) 본사수령수수료 
	   --ISNULL(SUM(CASE WHEN LEFT(A.ISRCORPCD, 3) = 'CAR'  THEN ISNULL(A.BF_PREMIUM_TOTAL,0) ELSE 0 END), 0) 지사자동차수수료 ,
	   -- 신계약건수  NEWREC_CNT
	   ISNULL(SUM(CASE WHEN LEFT(A.ISRCORPCD, 3) <> 'CAR'  THEN ISNULL(A.NEWREC_CNT,0) ELSE 0 END), 0) 신계약건수,
	   -- 신계약월P   NEWREC_MNP
	   ISNULL(SUM(CASE WHEN LEFT(A.ISRCORPCD, 3) <> 'CAR'  THEN ISNULL(A.NEWREC_MNP,0) ELSE 0 END), 0) 신계약월P,
	   -- 성과수수료  S_AMOUNT
	   ISNULL(SUM(CASE WHEN LEFT(A.ISRCORPCD, 3) <> 'CAR'  THEN ISNULL(A.S_AMOUNT,0) ELSE 0 END), 0) 성과수수료,
	   -- 모집+유지   M_AMOUNT + U_AMOUNT
	   ISNULL(SUM(CASE WHEN LEFT(A.ISRCORPCD, 3) <> 'CAR'  THEN ISNULL(A.M_AMOUNT + A.U_AMOUNT,0) ELSE 0 END), 0) 모집유지수수료,
	   -- 기타        E_AMOUNT
	   ISNULL(SUM(CASE WHEN LEFT(A.ISRCORPCD, 3) <> 'CAR'  THEN ISNULL(A.E_AMOUNT,0) ELSE 0 END), 0) 기타수수료,
	   -- 수수료환수  RETURN_AMOUNT
	   ISNULL(SUM(CASE WHEN LEFT(A.ISRCORPCD, 3) <> 'CAR'  THEN ISNULL(A.RETURN_AMOUNT,0) ELSE 0 END), 0) 수수료환수,
	   -- 수수료합계  BF_PREMIUM_TOTAL
	   ISNULL(SUM(CASE WHEN LEFT(A.ISRCORPCD, 3) <> 'CAR'  THEN ISNULL(A.BF_PREMIUM_TOTAL,0) ELSE 0 END), 0) 수수료합계
   into #tmp_본사수령수수료
   from BR_BRANCH_LONGPREMIUM_ACCOUNT A 
		inner join SY_HRCODE    BC  on  A.ISRCORPCD = BC.CD_CODE and BC.CL_CODE ='IS01' 
  where A.ACCYYMM = @업적년월
    and A.CD_COMPANY = @지점코드
	and A.BF_PREMIUM_TOTAL > 0
	and LEFT(A.ISRCORPCD, 3) <> 'CAR'
	group by  BC.CD_CODE, BC.NM_CODE
	
   select 보험사,신계약건수,신계약월P,성과수수료,모집유지수수료,기타수수료,수수료환수,수수료합계 
    from #tmp_본사수령수수료 
	order by 보험사코드 




end
if (@항목구분 = '1_기타경비1') begin  -- 기타공제1

   select a.업적년월,AC.점포명,b.공제항목명,a.공제금액
     from 지사공제_기타공제내역_상세 a 
          INNER JOIN F_ORG_TopDown_과거시점조직연동(@지점코드, @업적년월)	AC	ON	a.점포코드 = AC.점포코드
		  inner join 지사공제_기타공제_항목관리 b on a.공제_항목코드 = b.공제_항목코드 and b.공제_상세코드 = '*'
    where a.업적년월 = @업적년월
	  and a.공제구분 = '1' 

end

if (@항목구분 = '1_기타경비2') begin  -- 기타공제2

   select a.업적년월, AC.점포명,b.공제항목명,a.공제금액
     from 지사공제_기타공제내역_상세 a 
          INNER JOIN F_ORG_TopDown_과거시점조직연동(@지점코드, @업적년월)	AC	ON	a.점포코드 = AC.점포코드
		  inner join 지사공제_기타공제_항목관리 b on a.공제_항목코드 = b.공제_항목코드 and b.공제_상세코드 = '*'
    where a.업적년월 = @업적년월
	  and a.공제구분 = '2' 

end
--/////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
if (@항목구분 = '2_시책총금액') begin  
 /*
    SELECT B.점포명 ,C.NM_CODE 보험사,SUM(A.INCOMEAMT) AS 총시책수수료 
	  /*   case when INITEMCD = '118' then isnull(INCOMEAMT,0) else 0 end  as 본사시책,
		  case when INITEMCD = '128' then isnull(INCOMEAMT,0) else 0 end  as 지역시상,
		  case when INITEMCD = '127' then isnull(INCOMEAMT,0) else 0 end  as FP시상 ,
		   case when INITEMCD = '126' then isnull(INCOMEAMT,0) else 0 end  as 지사시상	
		*/   
	  FROM IS_INCOMEDETAIL A
	     INNER JOIN F_ORG_TopDown_과거시점조직연동(@지점코드,@업적년월) B ON A.CD_COMPANY = B.점포코드
		 LEFT OUTER JOIN SY_HRCODE C ON A.ISRCORPCD = C.CD_CODE AND C.CL_CODE = 'IS01' 
	 WHERE ACCYYMM=@업적년월
	   AND INITEMGBCD = 'C02' 
	   AND INITEMCD IN ('118','126','127','128')  
	   AND INCOMEAMT <> 0 
	 GROUP BY B.점포명 ,C.NM_CODE
*/
 select BC.CD_CODE 보험사코드,BC.NM_CODE 보험사,
       SUM(isnull(A.BF_PREMIUM_TOTAL,0)) 시책총금액 
	  -- sum(isnull(BR_PROMOTION1,0)) as 지역시상,
	  -- sum(isnull(FP_PROMOTION1,0)) as fp시상 
   into #tmp_시책총금액	  	    
   from BR_BRANCH_PROMOTION_ACCOUNT A
        left outer join SY_HRCODE    BC  on  A.ISRCORPCD = BC.CD_CODE and BC.CL_CODE ='IS01' 
  where A.ACCYYMM =  @업적년월
    and A.CD_COMPANY = @지점코드
	group by  BC.CD_CODE ,BC.NM_CODE 

	select 보험사, 시책총금액 from #tmp_시책총금액 where 시책총금액 <> 0 order by 보험사코드 


end

if (@항목구분 = '2_지사시상') begin 
 
 select BC.CD_CODE 보험사코드,BC.NM_CODE 보험사,
       
	    sum(isnull(DV_PROMOTION1,0)) as 지사_지점시상1,
	    sum(isnull(DV_PROMOTION2,0)) as 지사_지점시상2,
		sum(isnull(DV_PROMOTION1,0)) + sum(isnull(DV_PROMOTION2,0)) as 지사시상 
   into #tmp_지사시상	  	    
   from BR_BRANCH_PROMOTION_ACCOUNT A
        left outer join SY_HRCODE    BC  on  A.ISRCORPCD = BC.CD_CODE and BC.CL_CODE ='IS01' 
  where A.ACCYYMM =  @업적년월
    and A.CD_COMPANY = @지점코드
	group by  BC.CD_CODE ,BC.NM_CODE 

	select 보험사, 지사_지점시상1,지사_지점시상2,지사시상 
	   from #tmp_지사시상 where 지사시상 <> 0 order by 보험사코드 

end
if (@항목구분 = '2_FP시책비') begin   
 
   
 select BC.CD_CODE 보험사코드,BC.NM_CODE 보험사,
       
	    sum(isnull(FP_PROMOTION1,0)) as FP시상 
   into #tmp_fp시상	  	    
   from BR_BRANCH_PROMOTION_ACCOUNT A
        left outer join SY_HRCODE    BC  on  A.ISRCORPCD = BC.CD_CODE and BC.CL_CODE ='IS01' 
  where A.ACCYYMM =  @업적년월
    and A.CD_COMPANY = @지점코드
	group by  BC.CD_CODE ,BC.NM_CODE 

	select 보험사, FP시상 
	   from #tmp_fp시상 where FP시상 <> 0 order by 보험사코드 

end

if (@항목구분 = '2_지역시상') begin   
 
   
 select BC.CD_CODE 보험사코드,BC.NM_CODE 보험사,
       
	    sum(isnull(BR_PROMOTION1,0)) as 지역시상 
   into #tmp_지역시상	  	    
   from BR_BRANCH_PROMOTION_ACCOUNT A
        left outer join SY_HRCODE    BC  on  A.ISRCORPCD = BC.CD_CODE and BC.CL_CODE ='IS01' 
  where A.ACCYYMM =  @업적년월
    and A.CD_COMPANY = @지점코드
	group by  BC.CD_CODE ,BC.NM_CODE 

	select 보험사, 지역시상 
	   from #tmp_지역시상 where 지역시상 <> 0 order by 보험사코드 

end
--///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
if (@항목구분 = '3_FP수수료') begin  -- 3_FP수수료

  	 select BC.CD_CODE 보험사코드,BC.NM_CODE 보험사,
	        sum(isnull(A.BF_PREMIUM_TOTAL,0)) FP수수료 
       into #tmp_fp수수료
	   from BR_BRANCH_LONGPREMIUM_ACCOUNT A 
	   LEFT OUTER JOIN SY_HRCODE BC ON A.ISRCORPCD = BC.CD_CODE AND BC.CL_CODE = 'IS01'
	where A.ACCYYMM = @업적년월
	  and A.CD_COMPANY = @지점코드
	  and A.BF_PREMIUM_TOTAL <> 0 
	 group by BC.CD_CODE ,BC.NM_CODE
	   
	select 보험사, FP수수료 
	   from #tmp_fp수수료 
	  where FP수수료 <> 0 order by 보험사코드 
	   
end 
 
if (@항목구분 = '3_FP시책수수료') begin  -- 3_FP수수료
/*
  	 select A.ACCYYMM 업적년월, C.NM_CODE 보험사명,A.BF_PREMIUM_TOTAL FP수수료 
	   from BR_BRANCH_PROMOTION_ACCOUNT	 A
	   INNER JOIN F_ORG_TopDown_과거시점조직연동(@지점코드, @업적년월) B ON A.CD_BRANCH = B.점포코드 
	   LEFT OUTER JOIN SY_HRCODE C ON A.ISRCORPCD = C.CD_CODE AND C.CL_CODE = 'IS01'
	where A.ACCYYMM = @업적년월
	  and A.BF_PREMIUM_TOTAL <> 0 
	  order by A.ISRCORPCD
*/

 select BC.CD_CODE 보험사코드,BC.NM_CODE 보험사, 
	   sum(isnull(BR_PROMOTION1,0)) as 지역시상,
	   sum(isnull(FP_PROMOTION1,0)) as fp시상,
	   sum(isnull(BR_PROMOTION1,0)) + sum(isnull(FP_PROMOTION1,0)) as fp시책수수료
   into #tmp_fp시책수수료 	    
   from BR_BRANCH_PROMOTION_ACCOUNT A
        LEFT OUTER JOIN SY_HRCODE BC ON A.ISRCORPCD = BC.CD_CODE AND BC.CL_CODE = 'IS01' 
  where ACCYYMM =  @업적년월
    and A.CD_COMPANY = @지점코드
	group by  BC.CD_CODE,BC.NM_CODE

  select 보험사, 지역시상, fp시상, fp시책수수료 as 합계 from #tmp_fp시책수수료
     where fp시책수수료 <> 0 
	 order by 보험사코드
end
 
