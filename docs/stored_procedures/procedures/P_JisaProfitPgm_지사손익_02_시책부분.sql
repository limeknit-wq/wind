
/*
  -- 설명 : 지사손익 - 2.시책부분 자동 계산.
  -- 작성자 : IC,kim
  -- 작성일 : 2016.09.05

 exec P_JisaProfitPgm_지사손익_02_시책부분 'I','201609','0000000210','203898'
*/
CREATE proc [dbo].[P_JisaProfitPgm_지사손익_02_시책부분]
@처리구분  varchar(1) = 'S',
@업적년월  varchar(6) = '',
@지사코드  varchar(10) = '', 
@작업사원  varchar(10) = 'ADMIN',
@지사율    varchar(5) = '97.5',
@지점율    varchar(5) = '95'
as

 set nocount on;

 declare @업적년월_전월 varchar(6)=''  
 select @업적년월_전월 = convert(varchar(6),DATEADD(MONTH,-1,@업적년월+'01'),112) 
  
 declare @지사지급율 numeric(18,3)=0,
         @지점지급율 numeric(18,3)=0  

 if (isnull(@지점율,'') = '') set @지점지급율=95*0.01
 else set @지점지급율 = convert(numeric(18,3),@지점율)* 0.01 
 
 if (isnull(@지사율,'') = '') 
    set @지사지급율= 97.5 * 0.01
 else set @지사지급율= convert(numeric(18,3),@지사율) * 0.01 
   

 if @작업사원 is null set @작업사원 ='ADMIN'

 if @처리구분 ='S' begin
     
   -- 최종결과...
   select b.점포명,a.* from 지사손익_시책 a
     inner join 점포마스터 b on a.지점 = b.점포코드
   where a.업적년월 =@업적년월
     and a.지사 = @지사코드 
	 order by b.순서3

 end
 else begin
-- 2.시책부분 /////////////////////////////////////////////////////////////////////////////
		-- drop table #tmp_지사손익_시책
		create table #tmp_지사손익_시책(
		 업적년월                 nvarchar(8)  not null,
		 --지사                     nvarchar(10) not null, 
		 지점                     nvarchar(10) not null, 
		 지점명                   nvarchar(80) not null,
		 시책총금액               numeric(13,0) default 0, 
		 지사시상                 numeric(13,0) default 0,
		 지사수령액               numeric(13,0) default 0, 
		 		 
		 지점지급율               numeric(6,2) default 0,
		 지점수령액               numeric(13,0) default 0, 

		 지역시상                 numeric(13,0) default 0,
		 FP시상                   numeric(13,0) default 0,
		  
		 지점지급총액             numeric(13,0) default 0,
		 기지급액                 numeric(13,0) default 0, -- 수기입력
		 최종지급액               numeric(13,0) default 0,      

		 등록사원코드               varchar(10) not null default 'ADMIN',
		 등록일자                   datetime    not null default getdate(),
		 수정사원코드               varchar(10) not null default 'ADMIN',
		 수정일자                   datetime    not null default getdate(),
		 primary key (업적년월, 지점)
		)

      -- declare @지점지급율 numeric(5,2) = 0.95,@지사지급율 numeric(5,3) = 0.975 ,@지점율    varchar(5) = '95'


if not exists( select 'x' from BR_BRANCH_PROMOTION_ACCOUNT where ACCYYMM = @업적년월 and  CD_DIVISION=@지사코드) begin
   -- 지점수수료내역총괄에 해당월의 자료가 생성되어 있지 않을경우..처리
   exec P_JijumPayListMasterViewPoint_지점수수료내역총괄_생성 @업적년월,@지사코드,'1',@작업사원

end
 
-- 강남지사, 본사수령수수료 끌고오기.
  delete #tmp_지사손익_시책
  insert into #tmp_지사손익_시책(업적년월,지점,지점명,시책총금액,지사시상,지점지급율,
                                지역시상,FP시상)
 select @업적년월, AC.지점, AC.지점명,  
       SUM(isnull(A.BF_PREMIUM_TOTAL,0)) 시책총금액,
	   sum(isnull(DV_PROMOTION1,0)+isnull(DV_PROMOTION2,0)) as 지사시상, 
	   
	  -- floor(sum(isnull(DV_PROMOTION1,0)+isnull(DV_PROMOTION2,0)) * @지사지급율) as 지사수령액,
	   @지점율 as 지점지급율, 
	   sum(isnull(BR_PROMOTION1,0)) as 지역시상,
	   sum(isnull(FP_PROMOTION1,0)) as fp시상 	    
   from BR_BRANCH_PROMOTION_ACCOUNT A
        INNER JOIN F_ORG_TopDown_과거시점조직연동(@지사코드, @업적년월)	AC	ON	A.CD_COMPANY = AC.점포코드	 
  where ACCYYMM =  @업적년월
	group by  AC.지점,AC.지점명
		  

      -- declare @지점지급율 numeric(5,2) = 0.95,@지사지급율 numeric(5,3) = 0.975 ,@지점율    varchar(5) = '95'

    -- 1.지사수령액
	update a 
	    set 지사수령액  =  floor(지사시상 * @지사지급율)
	   from #tmp_지사손익_시책 a
	 where 지사시상 > 0 

    -- 2.지점수령액 
	 update a 
	    set 지점수령액  =  floor(지사수령액 * @지점지급율)
	   from #tmp_지사손익_시책 a
	 where 지사수령액 > 0 


	 -- 3.지점지급총액 ,최종지급액 
	 update a 
	    set 지점지급총액  =  지점수령액 + 지역시상 + FP시상,
		    최종지급액    =  (지점수령액 + 지역시상 + FP시상)-기지급액 
	   from #tmp_지사손익_시책 a
     
      /*
	  -- 6.세후지급액
	  update a 
	    set 세후지급액 = 지점지급총액  - floor(지점지급총액 * 0.033)
	   from #tmp_지사손익_시책 a
      -- 7. 기지급액 : 수기등록.  지사 -> 지점으로 내려가는거, 지사에서 선지급관리하고 있음..
	  */
	  -- 8.최종지급액 
	  

    delete 지사손익_시책 where 업적년월 = @업적년월 and 지사 = @지사코드 

    insert into 지사손익_시책(업적년월, 지사, 지점, 시책총금액, 지사시상, 지사수령액, 지점지급율, 
	                          지점수령액,지역시상,FP시상 ,지점지급총액,기지급액,최종지급액,
							  등록사원코드,수정사원코드)

    select @업적년월, @지사코드, 지점, 시책총금액, 지사시상, 지사수령액,지점지급율, 
	       지점수령액,지역시상,FP시상,지점지급총액,기지급액,최종지급액,
	       @작업사원,@작업사원
	 from #tmp_지사손익_시책

	 -- 최종결과...
   select b.점포명,a.* from 지사손익_시책 a
     inner join 점포마스터 b on a.지점 = b.점포코드
   where a.업적년월 =@업적년월
     and a.지사 = @지사코드 
	 order by b.순서3

end

/*	
-- drop table 지사손익_시책
create table 지사손익_시책(
 업적년월                 nvarchar(8)  not null,
 지사                     nvarchar(10) not null, 
 지점                     nvarchar(10) not null, 
 시책총금액               numeric(13,0) default 0, 
 지사시상                 numeric(13,0) default 0,
 지사수령액               numeric(13,0) default 0, 
 지점지급율               numeric(6,2) default 0,
 지점수령액               numeric(13,0) default 0, 

 지역시상                 numeric(13,0) default 0, 
 FP시상                   numeric(13,0) default 0, 
 지점지급총액             numeric(13,0) default 0,
 기지급액                 numeric(13,0) default 0,
 최종지급액               numeric(13,0) default 0,      
 비고                     nvarchar(500) null,
 등록사원코드               varchar(10) not null default 'ADMIN',
 등록일자                   datetime    not null default getdate(),
 수정사원코드               varchar(10) not null default 'ADMIN',
 수정일자                   datetime    not null default getdate(),
 primary key (업적년월, 지사, 지점)
)
*/
