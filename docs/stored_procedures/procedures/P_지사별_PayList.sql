 
  --  exec P_지사별_PayList '201911',N'0000000003',N'',N'',NULL,NULL
 -- 지사별 수수료 조회
 CREATE proc  [dbo].[P_지사별_PayList]
   @업적년월  varchar(10)='',
   @본부코드  varchar(15)='',
   @지사코드  varchar(15)='',
   @지점코드  varchar(15)='',
   @보험사구분  varchar(10)='',
   @구분      varchar(10)=''
 as       
		---------------------------------------------------------------------------------------//시작
        select  제휴사구분,제휴사명,제휴사,
              (case when left(계약일자,6) = left(@업적년월,6) then '초회' else '유지' end) 구분,
              isnull(보험료,0) 보험료,isnull(환산보험료,0) 환산보험료,
              isnull(초회수수료,0)+ISNULL(유지수수료,0) as 수수료 
         into #tmp_rst
          from Pay_증권번호별수수료v 
         where 업적년월 = @업적년월
		   and (본부코드 like @본부코드+'%' and 본부코드 <> '')
           and 지사코드 like @지사코드+'%' 
           and 지점코드 like @지점코드+'%'  
           and 구분 = '정상'
       union all    --분담금 미반영분 반영(예외처리 등록건) (※2016.02.11 백성흠 작업)
          select 보험사구분, 보험사명, 보험사코드, '예외' AS 구분, 0 AS 보험료, 0 AS 환산보험료, (isnull(지급액,0)) - (isnull(공제액,0)) AS 수수료
              from pay_수수료_예외처리2v   
         where 업적년월 = @업적년월
          and (본부코드 like @본부코드+'%' and 본부코드 <> '')
          and 지사코드 like @지사코드+'%' 
          and 지점코드 like @지점코드+'%'  
		  and isnull(보험사코드,'') <> ''   --보험사 없는 자료 제외
		  and 예외처리구분 = '수입'
          and 분담금반영여부 not in ('Y') and 과표여부 = 'Y'
          and isnull(지급액,0) - isnull(공제액,0) <> 0
       ---------------------------------------------------------------------------------------//끝
	   
	   --2.제휴사별 SUM     
       select case when 제휴사구분 = 'L' then '생보' else '손보' end as 보험사구분
			  ,제휴사명 as 보험사명,제휴사 as 보험사코드,구분,
              COUNT(*) as 건수,
              sum(isnull(보험료,0)) 월보험료,sum(isnull(환산보험료,0)) 환산,
              sum(convert(numeric(13,0),isnull(수수료,0))) as 수수료 
         into #tmp_result
         from #tmp_rst 
       group by 제휴사구분,구분,제휴사명,제휴사
       order by 제휴사구분,제휴사명, 구분 desc
         
   if isnull(@보험사구분,'') = '' and isnull(@구분,'') = ''  
      select * from #tmp_result order by 보험사구분,보험사명,구분
   else
      select * from #tmp_result where 보험사구분 = @보험사구분 and 구분 = @구분 order by 보험사구분,보험사명,구분