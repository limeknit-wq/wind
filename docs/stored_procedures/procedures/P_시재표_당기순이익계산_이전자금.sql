 

-- exec P_시재표_당기순이익계산_이전자금 '201804','adm1n' 

create proc [dbo].[P_시재표_당기순이익계산_이전자금] 
 @업적년월        varchar(6)   ='', 
 @작업사원코드    varchar(10) = ''   
as 
SET NOCOUNT ON;  
   
   declare @마감일자 varchar(8)
     
-- drop table  #tbl_수수료정산
create table #tbl_수수료정산(
구분        varchar(20) null,
본부코드    varchar(10) null,
항목명      varchar(50) null,
항목상세    varchar(100) null,
금액1        numeric(18,0) default 0 ,
금액2        numeric(18,0) default 0 
)
  
  select @마감일자 = convert(varchar(8),dateadd(month,1, @업적년월+'01') - day(@업적년월+'01'),112)
  
  select * into #pay_수수료_예외처리2
   from pay_수수료_예외처리2 where 업적년월 =  @업적년월
  
 -- if @예외처리구분 = 'Y' 
  --   delete #pay_수수료_예외처리2 where 예외처리구분 ='지급'
	   

  -- 수입수수료   
 insert into #tbl_수수료정산( 구분, 본부코드,항목명,항목상세, 금액1)
 select '',본부코드,'수입수수료','① 수입수수료', isnull(sum(isnull(초회수수료,0)+ISNULL(유지수수료,0)),0) as 수입수수료
   from Pay_증권번호별수수료v 
  where 업적년월 =  @마감일자   
  and 구분 = '정상'
  group by 본부코드

 -- 예외사항 분담금 처리  //////////////////////////////////////////////////////////////////
  insert into #tbl_수수료정산( 구분,본부코드, 항목명, 항목상세, 금액1)
 select '과표',본부코드,'분담금반영','② 분담금 반영',isnull(sum(isnull(지급액,0)),0) - isnull(sum(isnull(공제액,0)),0) 분담금반영  
   from #pay_수수료_예외처리2
  where 분담금반영여부 = 'Y' and 과표여부 = 'Y'
   and isnull(지급액,0) - isnull(공제액,0) <> 0 
   group by 본부코드

 insert into #tbl_수수료정산( 구분,본부코드, 항목명,항목상세, 금액1)
 select '과표',본부코드,'분담금반영_지급','          지급',isnull(sum(isnull(지급액,0)),0) 지급액  
   from #pay_수수료_예외처리2
  where 분담금반영여부 = 'Y' and 과표여부 = 'Y'
   and isnull(지급액,0) <> 0 
   group by 본부코드 
    

   insert into #tbl_수수료정산( 구분, 본부코드,항목명,항목상세, 금액1)
 select '과표',본부코드,'분담금반영_공제', '          공제',isnull(sum(isnull(공제액,0)),0) 공제액지급액 
   from #pay_수수료_예외처리2
  where  분담금반영여부 = 'Y' and 과표여부 = 'Y'
   and isnull(공제액,0) <> 0 
   group by 본부코드 

 -- 예외사항 분담금 미반영 처리  ///////////////////////////////////////////////////////////
  insert into #tbl_수수료정산( 구분, 본부코드,항목명, 항목상세,금액1)
 select '과표',본부코드,'분담금미반영','③ 분담금 미반영',isnull(sum(isnull(지급액,0)),0) - isnull(sum(isnull(공제액,0)),0)  
   from #pay_수수료_예외처리2
  where   분담금반영여부 not in ('Y') and 과표여부 = 'Y'
   and isnull(지급액,0) - isnull(공제액,0) <> 0 
   group by 본부코드 

  insert into #tbl_수수료정산( 구분,본부코드, 항목명, 항목상세,금액1)
 select '과표',본부코드,'분담금미반영_지급','          지급',isnull(sum(isnull(지급액,0)),0) 지급액 from #pay_수수료_예외처리2
  where  분담금반영여부 not in ('Y') and 과표여부 = 'Y'
   and isnull(지급액,0) <> 0 
   group by 본부코드 

  insert into #tbl_수수료정산( 구분, 본부코드,항목명, 항목상세,금액1)
 select '과표',본부코드,'분담금미반영_공제','          공제',isnull(sum(isnull(공제액,0)),0) 공제액 from #pay_수수료_예외처리2
  where  분담금반영여부 not in ('Y') and 과표여부 = 'Y'
   and isnull(공제액,0) <> 0 
   group by 본부코드 
----------------------------------------------------------------------------------------------


  -- 과표합계액
 insert into #tbl_수수료정산( 구분,본부코드, 항목명,항목상세, 금액1)
  select '',본부코드,'과표액합계','(①+②+③)④ 과표액 합계',sum(금액1) from #tbl_수수료정산 
   where 항목명 in ('수입수수료','분담금반영','분담금미반영','분담금여부미체크')
  group by 본부코드 

--##  세액계산.
 insert into #tbl_수수료정산( 구분, 본부코드,항목명,항목상세, 금액1, 금액2)
 select '세액',본부코드,'소득세_주민세','          ⑤ 세액' ,(FLOOR(isnull(금액1,0)*1.0*3/1000)*10) , (FLOOR(isnull(금액1,0)*1.0*3/10000)*10) 
 from #tbl_수수료정산 where 항목명 = '과표액합계'
-- 112544690

-- 기공제세액
 insert into #tbl_수수료정산( 구분,본부코드, 항목명, 항목상세,금액1, 금액2)
 select '세액',본부코드,'기공제_소득세_주민세', '       ⑥ (기)공제 세액',(FLOOR(isnull(sum(지급액),0)*1.0*3/1000)*10) , (FLOOR(isnull(sum(지급액),0)*1.0*3/10000)*10) 
    from #pay_수수료_예외처리2  
  where 기지급공제여부 = 'Y' and 과표여부 ='Y'  and 원천세공제여부 = 'Y'
   and isnull(지급액,0) <> 0 
   group by 본부코드 
 -- 135556592 * 3.3 = 4473350 

 -- 세후지급액
 insert into #tbl_수수료정산( 구분,본부코드, 항목명,항목상세, 금액1) 
 select '',본부코드,'세후지급액','(④-⑤+⑥)⑦ 세후지급액',
         sum(( case when  항목명 ='과표액합계' then (금액1) else 0 end)
			- ( case when 항목명 = '소득세_주민세' then (금액1+금액2) else 0 end )
			+ ( case when 항목명 = '기공제_소득세_주민세' then (금액1+금액2) else 0 end )
		 )
 from #tbl_수수료정산
 where 항목명 in ('과표액합계','소득세_주민세','기공제_소득세_주민세' )
 group by 본부코드  

 /*
 select '','세후지급액','(④-⑤+⑥)⑦ 세후지급액',(select 금액1 from #tbl_수수료정산 where 항목명 ='과표액합계')
        - (select (금액1+금액2) from #tbl_수수료정산 where  항목명 = '소득세_주민세')
        + (select (금액1+금액2) from #tbl_수수료정산 where  항목명 = '기공제_소득세_주민세')
*/
		 
-- 기지급정산
insert into #tbl_수수료정산( 구분,본부코드, 항목명,항목상세, 금액1)
 select  '세후',본부코드,'기지급정산금','⑧ (기)지급정산금',isnull(sum(isnull(지급액,0)),0) 지급액  from #pay_수수료_예외처리2  
  where   기지급공제여부 = 'Y' and 과표여부 ='Y' 
   and isnull(지급액,0) <> 0 
    group by 본부코드  
  -- 179896023

-- 최종세후지급액..
 insert into #tbl_수수료정산( 구분, 본부코드,항목명,항목상세, 금액1) 
 select '세후',본부코드,'최종세후지급액','(⑦-⑧)⑨ 최종세후지급액',
        sum(( case when 항목명 ='세후지급액' then 금액1 else 0 end) 
            - ( case when 항목명 ='기지급정산금' then 금액1 else 0 end)
		)
   from #tbl_수수료정산
   group by 본부코드
 /*
 select '세후',본부코드,'최종세후지급액','(⑦-⑧)⑨ 최종세후지급액',(select 금액1 from #tbl_수수료정산 where 항목명 ='세후지급액') 
         - (select 금액1 from #tbl_수수료정산 where 항목명 ='기지급정산금')
  */
-- 세후공제
insert into #tbl_수수료정산( 구분, 본부코드,항목명,항목상세, 금액1)
 select '세후',본부코드,'세후공제액','⑩ 세후공제액', isnull(sum(isnull(공제액,0)),0) - isnull(sum(isnull(지급액,0)),0)  
   from #pay_수수료_예외처리2  
  where  과표여부 not in ('Y')  
   and isnull(공제액,0) - isnull(지급액,0) <> 0 
   group by 본부코드 

-- 최종지급액
 insert into #tbl_수수료정산( 구분, 본부코드, 항목명, 항목상세,금액1)
  select '세후',본부코드, '최종지급액','(⑨-⑩)⑪ 최종지급액', 
        sum( ( case when 항목명 ='최종세후지급액' then 금액1 else 0 end )
             - ( case when 항목명 ='세후공제액' then 금액1 else 0 end )
		)
  from #tbl_수수료정산
   group by 본부코드

/*
 select '세후','최종지급액','(⑨-⑩)⑪ 최종지급액', (select 금액1 from #tbl_수수료정산 where 항목명 ='최종세후지급액' )
        - ( select 금액1 from #tbl_수수료정산 where 항목명 ='세후공제액')
*/
 
 -- 최종결과..
 /*select  본부코드, (isnull(금액1,0)+isnull(금액2,0)) 금액 
   from #tbl_수수료정산 
   where 항목명 = '최종지급액'
 */ 
      -- 4. 결과 반영
			-- 4-1.있으면 이전자금 과 사업소득_비율,근로소득_비율, 당기순이익 업데이트 
			  update b 
			     set 이전자금 = (isnull(a.금액1,0)+isnull(a.금액2,0)),
				     사업소득_비율 = case when ((isnull(a.금액1,0)+isnull(a.금액2,0))+b.현금시상+b.물품) <> 0 then (b.사업소득 / ((isnull(a.금액1,0)+isnull(a.금액2,0))+b.현금시상+b.물품) ) *100 else 0 end , 
					 근로소득_비율 = case when ((isnull(a.금액1,0)+isnull(a.금액2,0))+b.현금시상+b.물품) <> 0 then (b.근로소득 / ((isnull(a.금액1,0)+isnull(a.금액2,0))+b.현금시상+b.물품) ) *100 else 0 end , 
					 당기순이익 = ((isnull(a.금액1,0)+isnull(a.금액2,0))+b.현금시상+b.물품) - b.사업소득 - b.근로소득 - b.판매관리비 + b.영업외손익 
			         -- , 수정사원코드 = @작업사원코드, 수정일자=getdate()
				from #tbl_수수료정산 a
			   left outer join 시재표_당기순이익 b on a.본부코드 = b.점포코드 and b.업적년월 = @업적년월
			   where b.점포코드 is not null


			-- 4-2.없는거 인서트
			  insert into 시재표_당기순이익(업적년월, 점포코드, 이전자금, 등록사원코드, 수정사원코드)

			  select @업적년월,a.본부코드, (isnull(a.금액1,0)+isnull(a.금액2,0))  , @작업사원코드,@작업사원코드
			    from #tbl_수수료정산 a
				left outer join 시재표_당기순이익 b on a.본부코드 = b.점포코드 and b.업적년월 =  @업적년월
			  where b.점포코드 is null
			   and a.본부코드 is not null
			   and a.항목명 = '최종지급액'
  
   
