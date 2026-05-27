
-- exec P_지사별_Pay실지급액2 '20141231','00001','00003',''

CREATE proc [dbo].[P_지사별_Pay실지급액2] 
 @업적년월   varchar(10)   ='',
 @본부코드   varchar(15)   ='',
 @지사코드   varchar(15)   ='',
 @지점코드   varchar(15)   ='',
 @예외처리구분 varchar(1) = '' 
 --@구분       varchar(20)   ='',
 --@상세       varchar(10)   =''
as 
SET NOCOUNT ON;   
if @본부코드 = '0000000000'     select @본부코드 = ''
if @지사코드 = '0000000000'     select @지사코드 = ''
if @지점코드 = '0000000000'     select @지점코드 = ''
     
-- drop table  #tbl_수수료정산
create table #tbl_수수료정산(
구분        varchar(20) null,
항목명      varchar(50) null,
항목상세    varchar(100) null,
금액1        numeric(18,0) default 0 ,
금액2        numeric(18,0) default 0 
)
  
  
  select * into #pay_수수료_예외처리2
   from pay_수수료_예외처리2 where 업적년월 =  @업적년월
  
  if @예외처리구분 = 'Y' 
     delete #pay_수수료_예외처리2 where 예외처리구분 ='지급'
	   

  -- 수입수수료   
 insert into #tbl_수수료정산( 구분, 항목명,항목상세, 금액1)
 select '','수입수수료','① 수입수수료', isnull(sum(isnull(초회수수료,0)+ISNULL(유지수수료,0)),0) as 수입수수료
   from Pay_증권번호별수수료 (NOLOCK)
  where 업적년월 =   @업적년월  
  and (본부코드 like @본부코드+'%' and 본부코드 <> '')
  and 지사코드 like @지사코드+'%' 
  and 지점코드 like @지점코드+'%'   
  and 구분 = '정상'

   -- 2018.12.04, 분담금 미반영분 반영(예외처리 등록건)
  update    a
  set       a.금액1 = a.금액1 + (
                                select ISNULL(SUM((ISNULL(지급액,0)) - (ISNULL(공제액,0))),0)
                                from pay_수수료_예외처리2v  (NOLOCK)  
                                where 업적년월 = @업적년월
                                  and (본부코드 like @본부코드+'%' and 본부코드 <> '')
                                  and 지사코드 like @지사코드+'%' 
                                  and 지점코드 like @지점코드+'%'  
		                          and isnull(보험사코드,'') <> ''   --보험사 없는 자료 제외
		                          and 예외처리구분 = '수입'
                                  and 분담금반영여부 not in ('Y') and 과표여부 = 'Y'
                                  and isnull(지급액,0) - isnull(공제액,0) <> 0
                           )
  from      #tbl_수수료정산 as a
  where     구분 = ''
  and       항목명 = '수입수수료'
  and       항목상세 = '① 수입수수료'

 -- 예외사항 분담금 처리  //////////////////////////////////////////////////////////////////
  insert into #tbl_수수료정산( 구분, 항목명, 항목상세, 금액1)
 select '과표','분담금반영','② 분담금 반영',isnull(sum(isnull(지급액,0)),0) - isnull(sum(isnull(공제액,0)),0) 분담금반영   from #pay_수수료_예외처리2
  where 업적년월 =   @업적년월 
   and (본부코드 like @본부코드+'%' and 본부코드 <> '')
   and 지사코드 like @지사코드+'%'  
   and 지점코드 like @지점코드+'%' 
   and 분담금반영여부 = 'Y' and 과표여부 = 'Y'
   and isnull(지급액,0) - isnull(공제액,0) <> 0 

 insert into #tbl_수수료정산( 구분, 항목명,항목상세, 금액1)
 select '과표','분담금반영_지급','          지급',isnull(sum(isnull(지급액,0)),0) 지급액  
   from #pay_수수료_예외처리2
  where 업적년월 =   @업적년월 
   and (본부코드 like @본부코드+'%' and 본부코드 <> '')
   and 지사코드 like @지사코드+'%' 
   and 지점코드 like @지점코드+'%' 
   and 분담금반영여부 = 'Y' and 과표여부 = 'Y'
   and isnull(지급액,0) <> 0 

   insert into #tbl_수수료정산( 구분, 항목명,항목상세, 금액1)
 select '과표','분담금반영_공제', '          공제',isnull(sum(isnull(공제액,0)),0) 공제액지급액 from #pay_수수료_예외처리2
  where 업적년월 =   @업적년월
   and (본부코드 like @본부코드+'%' and 본부코드 <> '')
   and 지사코드 like @지사코드+'%' 
   and 지점코드 like @지점코드+'%'  
   and 분담금반영여부 = 'Y' and 과표여부 = 'Y'
   and isnull(공제액,0) <> 0 

 -- 예외사항 분담금 미반영 처리  ///////////////////////////////////////////////////////////
  insert into #tbl_수수료정산( 구분, 항목명, 항목상세,금액1)
 select '과표','분담금미반영','③ 분담금 미반영',isnull(sum(isnull(지급액,0)),0) - isnull(sum(isnull(공제액,0)),0)  from #pay_수수료_예외처리2
  where 업적년월 =   @업적년월
   and (본부코드 like @본부코드+'%' and 본부코드 <> '')
   and 지사코드 like @지사코드+'%' 
   and 지점코드 like @지점코드+'%'  
   and 분담금반영여부 not in ('Y') and 과표여부 = 'Y'
   and isnull(지급액,0) - isnull(공제액,0) <> 0 

  insert into #tbl_수수료정산( 구분, 항목명, 항목상세,금액1)
 select '과표','분담금미반영_지급','          지급',isnull(sum(isnull(지급액,0)),0) 지급액 from #pay_수수료_예외처리2
  where 업적년월 =   @업적년월 
   and (본부코드 like @본부코드+'%' and 본부코드 <> '')
   and 지사코드 like @지사코드+'%' 
   and 지점코드 like @지점코드+'%' 
   and 분담금반영여부 not in ('Y') and 과표여부 = 'Y'
   and isnull(지급액,0) <> 0 

  insert into #tbl_수수료정산( 구분, 항목명, 항목상세,금액1)
 select '과표','분담금미반영_공제','          공제',isnull(sum(isnull(공제액,0)),0) 공제액 from #pay_수수료_예외처리2
  where 업적년월 =   @업적년월 
   and (본부코드 like @본부코드+'%' and 본부코드 <> '')
   and 지사코드 like @지사코드+'%' 
   and 지점코드 like @지점코드+'%' 
   and 분담금반영여부 not in ('Y') and 과표여부 = 'Y'
   and isnull(공제액,0) <> 0 

/*
-- 분담금 여부 미체크
if Exists( select 'x' from #pay_수수료_예외처리2 where 업적년월 = @업적년월 and (본부코드 like @본부코드+'%' and 본부코드 <> '') and 지사코드 like @지사코드+'%' 
           and 지점코드 like @지점코드+'%' and 분담금반영여부 = '' and 과표여부 = 'Y'  and 예외처리구분 like @예외처리구분+'%') begin
	 insert into #tbl_수수료정산( 구분, 항목명, 항목상세,금액1)
	 select '과표','분담금여부미체크', '분담금 여부 미체크',isnull(sum(isnull(지급액,0)),0) - isnull(sum(isnull(공제액,0)),0) 분담금미반영 from #pay_수수료_예외처리2
	  where 업적년월 =   @업적년월 
	   and (본부코드 like @본부코드+'%' and 본부코드 <> '')
	   and 지사코드 like @지사코드+'%' 
	   and 지점코드 like @지점코드+'%' 
	   and 분담금반영여부 = '' and 과표여부 = 'Y' 
	   and isnull(지급액,0) - isnull(공제액,0) <> 0 
 end
  -- 1278840
  */
  -- 과표합계액
 insert into #tbl_수수료정산( 구분, 항목명,항목상세, 금액1)
  select '','과표액합계','(①+②+③)④ 과표액 합계',sum(금액1) from #tbl_수수료정산 where 항목명 in ('수입수수료','분담금반영','분담금미반영','분담금여부미체크')

--##  세액계산.
 insert into #tbl_수수료정산( 구분, 항목명,항목상세, 금액1, 금액2)
 select '세액','소득세_주민세','          ⑤ 세액' ,(FLOOR(isnull(금액1,0)*1.0*3/1000)*10) , (FLOOR(isnull(금액1,0)*1.0*3/10000)*10) from #tbl_수수료정산 where 항목명 = '과표액합계'
-- 112544690

-- 기공제세액
 insert into #tbl_수수료정산( 구분, 항목명, 항목상세,금액1, 금액2)
 select '세액','기공제_소득세_주민세', '       ⑥ (기)공제 세액',(FLOOR(isnull(sum(지급액),0)*1.0*3/1000)*10) , (FLOOR(isnull(sum(지급액),0)*1.0*3/10000)*10)  from #pay_수수료_예외처리2  
  where 업적년월 =   @업적년월
   and (본부코드 like @본부코드+'%' and 본부코드 <> '')
   and 지사코드 like @지사코드+'%' 
   and 지점코드 like @지점코드+'%'  
   and 기지급공제여부 = 'Y' and 과표여부 ='Y'  and 원천세공제여부 = 'Y'
   and isnull(지급액,0) <> 0 
 -- 135556592 * 3.3 = 4473350 

 -- 세후지급액
 insert into #tbl_수수료정산( 구분, 항목명,항목상세, 금액1)
 select '','세후지급액','(④-⑤+⑥)⑦ 세후지급액',(select 금액1 from #tbl_수수료정산 where 항목명 ='과표액합계')
        - (select (금액1+금액2) from #tbl_수수료정산 where  항목명 = '소득세_주민세')
        + (select (금액1+금액2) from #tbl_수수료정산 where  항목명 = '기공제_소득세_주민세')

		 
-- 기지급정산
insert into #tbl_수수료정산( 구분, 항목명,항목상세, 금액1)
 select  '세후','기지급정산금','⑧ (기)지급정산금',isnull(sum(isnull(지급액,0)),0) 지급액  from #pay_수수료_예외처리2  
  where 업적년월 =   @업적년월 
   and (본부코드 like @본부코드+'%' and 본부코드 <> '')
   and 지사코드 like @지사코드+'%' 
   and 지점코드 like @지점코드+'%' 
   and 기지급공제여부 = 'Y' and 과표여부 ='Y' 
   and isnull(지급액,0) <> 0 
  -- 179896023

-- 최종세후지급액..
 insert into #tbl_수수료정산( 구분, 항목명,항목상세, 금액1)
 select '세후','최종세후지급액','(⑦-⑧)⑨ 최종세후지급액',(select 금액1 from #tbl_수수료정산 where 항목명 ='세후지급액') 
         - (select 금액1 from #tbl_수수료정산 where 항목명 ='기지급정산금')
  
-- 세후공제
insert into #tbl_수수료정산( 구분, 항목명,항목상세, 금액1)
 select '세후','세후공제액','⑩ 세후공제액', isnull(sum(isnull(공제액,0)),0) - isnull(sum(isnull(지급액,0)),0)  from #pay_수수료_예외처리2  
  where 업적년월 =   @업적년월
   and (본부코드 like @본부코드+'%' and 본부코드 <> '')
   and 지사코드 like @지사코드+'%' 
   and 지점코드 like @지점코드+'%'  
   and 과표여부 not in ('Y')  
   and isnull(공제액,0) - isnull(지급액,0) <> 0 

-- 최종지급액
 insert into #tbl_수수료정산( 구분, 항목명, 항목상세,금액1)
 select '세후','최종지급액','(⑨-⑩)⑪ 최종지급액', (select 금액1 from #tbl_수수료정산 where 항목명 ='최종세후지급액' )
        - ( select 금액1 from #tbl_수수료정산 where 항목명 ='세후공제액')

 
 -- 최종결과..
 select 구분,항목명,항목상세,(isnull(금액1,0)+isnull(금액2,0)) 금액 from #tbl_수수료정산 
  



   