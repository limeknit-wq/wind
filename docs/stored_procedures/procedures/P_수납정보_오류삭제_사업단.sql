
-- select * from 수납정보_사업단

CREATE proc [dbo].[P_수납정보_오류삭제_사업단]
 @수납일자     varchar(8)  = '',
 @보험사코드   varchar(20) = '',
 @사원코드     varchar(20) = '',
 @수납번호     varchar(10) ='',
 @증권번호     varchar(50) =''
 as
 
     -- 오늘 작업분 
	 --select * from 수납정보_사업단 where 수납일자 = '20141128' and 보험사 = '00022' and 사원코드 ='51007' order by 증권번호
	 -- 보험사,증번추출
	 -- drop table #tmp
  create table #tmp(
     보험사    varchar(20) null,
	 증권번호  varchar(50) null,
	 납입회차  int
  )
  if @증권번호 <> '' 
     insert into #tmp 
     select distinct 보험사,증권번호,납입회차 from 수납정보_사업단 where 수납일자 = @수납일자 and 보험사 = @보험사코드 and 증권번호 = @증권번호 and 수납번호 = @수납번호 --and 사원코드 = @사원코드 
  else
     insert into #tmp 
	 select distinct 보험사,증권번호,납입회차 from 수납정보_사업단 where 수납일자 = @수납일자 and 보험사 = @보험사코드  and 수납번호 = @수납번호

 CREATE NONCLUSTERED INDEX [tmp_idx_#tmp] ON #tmp
(
	보험사 ASC,
	증권번호 asc ,
	납입회차 asc
)

/*  
	  insert into #tmp 
	  select distinct 보험사,증권번호 ,납입회차
	  --select * into #bb 
	  from 수납정보_사업단 where 수납일자 = '20141107' and 보험사 = '00013' and 사원코드 = '130001' and 수납번호 = 66
     insert into 수납정보_사업단
	     select * from #bb
	  */   
	 -- 2.마지막 이전거 가져오기.
	  select distinct a.보험사,a.증권번호,a.납입회차,a.납입월도,a.납입일자,a.이체일자 
	    into #delete_list  -- drop table #delete_list
	    from 수납정보_사업단 a, #tmp b 
	   where a.증권번호 = b.증권번호
	     and a.납입월도 = ( select max(납입월도) from 수납정보_사업단 where 수납일자 <= @수납일자 
		                                         and 보험사   =  @보험사코드 
												 and 증권번호 = a.증권번호												 
												 and 납입회차 < b.납입회차												 )
	     and a.보험사 =   @보험사코드
		 and a.수납일자 <=   @수납일자

      if Exists(select 'X' from #delete_list) begin  -- 이전 수납 작업자료가 있을경우...
 			 -- 3. 최종상태로 변경
			 update b 
				set 납입회차 = a.납입회차,
					최종납입월도 = a.납입월도,
					최종납입일자 = a.납입일자 
			  from #delete_list a, 계약마스터_GA b
			  where a.보험사 = b.제휴사
				and a.증권번호 = b.증권번호
		 
			 -- 4. 잘못올리거 삭제
			  delete 수납정보_사업단
				from #delete_list a , 수납정보_사업단 b
			   where a.보험사 = b.보험사
				 and a.증권번호 = b.증권번호
				 and b.수납일자 = @수납일자
				 and b.수납번호 = @수납번호

              delete a 
			     from #tmp a, #delete_list b
			    where a.보험사 = b.보험사
				  and a.증권번호 = b.증권번호

			 -- 1.계약마스터에 상태정보 모두 = '' 초기화...
			 update b 
				set 납입회차     = '',
					최종납입월도 = '',
					최종납입일자 = '' 
			  from #tmp a, 계약마스터_GA b
			  where a.보험사 = b.제휴사
				and a.증권번호 = b.증권번호

		   -- 4. 잘못올리거 삭제
			  delete 수납정보_사업단
				from #tmp a , 수납정보_사업단 b
			   where a.보험사   = b.보험사
				 and a.증권번호 = b.증권번호
				 and b.수납일자 = @수납일자
				 and b.수납번호 = @수납번호
	   end
	   else begin
	         
			 -- 1.계약마스터에 상태정보 모두 = '' 초기화...
			 update b 
				set 납입회차     = '',
					최종납입월도 = '',
					최종납입일자 = '' 
			  from #tmp a, 계약마스터_GA b
			  where a.보험사 = b.제휴사
				and a.증권번호 = b.증권번호

		   -- 4. 잘못올리거 삭제
			  delete 수납정보_사업단
				from #tmp a , 수납정보_사업단 b
			   where a.보험사   = b.보험사
				 and a.증권번호 = b.증권번호
				 and b.수납일자 = @수납일자
				 and b.수납번호 = @수납번호

	   end