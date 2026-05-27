
 CREATE proc [dbo].[P_지사별_Pay실지급액] 
 @업적년월   varchar(10)   ='',
 @본부코드   varchar(15)   ='',
 @지사코드   varchar(15)   ='',
 @지점코드   varchar(15)   ='',
 @구분       varchar(20)   ='',
 @상세       varchar(10)   =''
as 
SET NOCOUNT ON;   
if @본부코드 = '00000' 
    select @본부코드 = ''
if @지사코드 = '00000' 
    select @지사코드 = ''
if @지점코드 = '00000' 
    select @지점코드 = ''
    
 create table #tmp(
  구분   varchar(20) null,
  항목   varchar(50) null,
  상태   varchar(30) null,
  건수   int default  0,   
  금액1  numeric(13,0) default 0,  -- 세전금액, 세전지급액,세후금액,실지급액
  금액2  numeric(13,0) default 0,  -- 소득세
  금액3  numeric(13,0) default 0,  -- 주민세
  금액4  numeric(13,0) default 0 , -- 세후지급액  
  비고   varchar(100) null  ,
  분담금반영 varchar(1) null ,
  세전처리여부  varchar(1) null
 ) 
 
  
 -- 세전공제..
 insert into #tmp (구분,항목,상태,분담금반영,건수,금액1)

 select '세전',상세구분,상태,분담금반영,count(*) 건수,SUM(isnull(환수수수료,0) + isnull(기타수수료,0)) 
   from Pay_증권번호별수수료v 
  where 업적년월 =   @업적년월 
    and (본부코드 like @본부코드+'%' and 본부코드 <> '')
    and 지사코드 like @지사코드+'%' 
    and 지점코드 like @지점코드+'%'  
    and 구분 like '세전%'
	--and 상세구분 not like '%세금공제%'
    group by 상세구분,상태,분담금반영   -- 세전에 분담금 반영함.
    
	
 -- 세후공제   
 insert into #tmp (구분,항목,상태,건수,금액1)
 select '세후',상세구분,상태,count(*) 건수,SUM(isnull(환수수수료,0) + isnull(기타수수료,0))  
   from Pay_증권번호별수수료v 
  where 업적년월 = @업적년월 
    and (본부코드 like @본부코드+'%' and 본부코드 <> '')
    and 지사코드 like @지사코드+'%' 
    and 지점코드 like @지점코드+'%'  
    and 구분 like '세후%'
   group by 상세구분,상태
 
 -- 임시, 시책에 현금(세금공제) 부분처리 ( 시책지급시, 사전에 세금공제하고 보낸것 처리, 세전공제금액에서 차감해줘야함. 실지급액에 세금반영분을 더해주면됨...) 
   UPDATE #tmp 
      set 금액3 = 금액1 - (FLOOR(금액1*1.0*3/1000)*10 + FLOOR(금액1*1.0*3/10000)*10) ,
	      금액4 = (FLOOR(금액1*1.0*3/1000)*10 + FLOOR(금액1*1.0*3/10000)*10)*(case when 항목 like '%세금공제%' then -1 else 1 end ) 
    where --항목 = '현금(세금공제)'
	  --and 
	  상태 = '시책'
	
	 
 -- 세금
 insert into #tmp (구분,항목,금액1,금액2,금액3,금액4)
 select '세금','세금',(SUM(a.세전정상금액) - SUM(a.세전공제금액)*-1),
        FLOOR((SUM(a.세전정상금액) - SUM(a.세전공제금액)*-1)*1.0*3/1000)*10 as 소득세 ,
        FLOOR((SUM(a.세전정상금액) - SUM(a.세전공제금액)*-1)*1.0*3/10000)*10 as 주민세,

        (SUM(a.세전정상금액) - SUM(a.세전공제금액)*-1) - 
          (FLOOR((SUM(a.세전정상금액) - SUM(a.세전공제금액)*-1)*1.0*3/1000)*10 +
           FLOOR((SUM(a.세전정상금액) - SUM(a.세전공제금액)*-1)*1.0*3/10000)*10 
          ) 세후지급액
   from (
	 select SUM(isnull(초회수수료,0)+isnull(유지수수료,0)) 세전정상금액,0 세전공제금액 from Pay_증권번호별수수료v 
	  where 업적년월 = @업적년월  
	    and (본부코드 like @본부코드+'%' and 본부코드 <> '')
        and 지사코드 like @지사코드+'%' 
	    and 지점코드 like @지점코드+'%'  
		and 구분 = '정상'
	 union
	  -- select 0,SUM(ISNULL(환수수수료,0)+isnull(기타수수료,0)) 세전공제금액 
	  select 0, sum(case when 상태 = '시책' and 분담금반영<>'Y' then 0 else (ISNULL(환수수수료,0)+isnull(기타수수료,0)) end) 세전공제금액
	  from Pay_증권번호별수수료v 
	  where 업적년월 = @업적년월  
	    and (본부코드 like @본부코드+'%' and 본부코드 <> '')
        and 지사코드 like @지사코드+'%' 
	    and 지점코드 like @지점코드+'%'  
		and 구분 like '세전%'
		--and not (상태 ='시책' and 상세구분  like '%세금공제%')
		--and 상태 not in ('시책')  -- and 상세구분 = '현금(세금공제)')
		--and 상세구분 not like '%세금공제%'
		--and 분담금반영 <> 'Y'   
 ) a
 
-- 실지급액
 insert into #tmp (구분,항목,금액1) 
  select '실지급액','실지급액',(select sum(금액4) from #tmp where 구분='세금')
                                 - isnull((select sum(금액1) from #tmp where 구분='세후'),0) 
								 - isnull((select sum(금액4) from #tmp where 상태 = '시책' and 분담금반영='N'),0)
  
 -- 수수료 예외항목
insert into #tmp (구분,항목,금액1,상태,비고)  
select '예외항목',수수료명,지급액,제휴사명 as 보험사명,비고 from Pay_수수료_예외처리v 
  where 업적년월 = @업적년월  
	and (본부코드 like @본부코드+'%' and 본부코드 <> '')
    and 지사코드 like @지사코드+'%' 
    and 수수료여부 = 'Y' 
  
  update #tmp set 분담금반영 = 'Y' where 분담금반영 = 'y'
  update #tmp set 세전처리여부 = 'N' where (상태 ='시책' and 항목  like '%세금공제%')


  if @구분 = '' 
     select * from #tmp  
  else 
    begin
		 if @구분 = '시책' begin
			  select sum( case when 항목 like '%세금공제%' then 금액3 else 금액1 end) 시책비
			  from #tmp 
			  where 상태 = '시책' --and 항목 = '현금(세금공제)'
		 end
		 else begin
			 if @상세 = '상세' 
				select * from #tmp where 구분 = @구분   
			 else 
				select SUM(건수) 건수,SUM(금액1) 금액1,SUM(금액2) 금액2,SUM(금액3) 금액3,SUM(금액4) 금액4 
				  from #tmp 
				 where 구분 = @구분   
				group by 구분
		 end
    end


	-- P_지사별_Pay실지급액 '20141231','00001','00003','00000' 