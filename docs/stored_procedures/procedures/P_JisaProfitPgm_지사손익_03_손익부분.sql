 
/*
  -- 설명 : 지사손익 - 손익부분 자동 계산.
  -- 작성자 : IC,kim
  -- 작성일 : 2016.09.05

 exec P_JisaProfitPgm_지사손익_03_손익부분 'S','201605','0000000210','203898'
*/
CREATE proc [dbo].[P_JisaProfitPgm_지사손익_03_손익부분]
@처리구분  varchar(1) = 'S',
@업적년월  varchar(6) = '',
@지사코드  varchar(10) = '',
@작업사원  varchar(10) = 'ADMIN'
as

 set nocount on;

 declare @업적년월_전월 varchar(6)=''  
 select @업적년월_전월 = convert(varchar(6),DATEADD(MONTH,-1,@업적년월+'01'),112) 
   

 if @작업사원 is null set @작업사원 ='ADMIN'


 if @처리구분 ='S' begin
     
   -- 최종결과...
   select b.점포명,a.* from 지사손익_손익 a
     inner join 점포마스터 b on a.지점 = b.점포코드
   where a.업적년월 =@업적년월
     and a.지사 = @지사코드 
	 order by b.순서3

 end
 else begin


-- 3.손익부분 
-- drop table #tmp_지사손익_손익
create table #tmp_지사손익_손익(
 업적년월                   nvarchar(8)  not null,
 지사                       nvarchar(10)  not null,
 지점                       nvarchar(10)  not null,
 본사수령액                 numeric(13,0) default 0,
 지점지급액                 numeric(13,0) default 0, 
 수수료지점공제액           numeric(13,0) default 0,
 시책차익                   numeric(13,0) default 0,
 수입총액                   numeric(13,0) default 0,
 
 fp수수료                   numeric(13,0) default 0,
 fp시책수수료               numeric(13,0) default 0,
 fp자동차                   numeric(13,0) default 0,
 
 기타경비1                  numeric(13,0) default 0,
 지급총계                   numeric(13,0) default 0,
 지점1차수익                numeric(13,0) default 0,
 세후지급액                 numeric(13,0) default 0,
 기타경비2                  numeric(13,0) default 0,
 최종수익                   numeric(13,0) default 0,

 등록사원코드               varchar(10) not null default 'ADMIN',
 등록일자                   datetime    not null default getdate(),
 수정사원코드               varchar(10) not null default 'ADMIN',
 수정일자                   datetime    not null default getdate(),
 primary key (업적년월, 지사, 지점)
)

insert into #tmp_지사손익_손익(업적년월,지사, 지점,본사수령액,지점지급액,수수료지점공제액,세후지급액)
 select @업적년월,A.지사,A.지점,A.본사수령수수료,A.최종지급수수료,A.지점공제소계,A.세후금액 
  from 지사손익_수수료  A
        INNER JOIN F_ORG_TopDown_과거시점조직연동(@지사코드, @업적년월 )	AC	ON	A.지점 = AC.점포코드	
 where 업적년월 =@업적년월 

/*
select @업적년월,AC.지사 , AC.지점, 
       ISNULL(SUM(CASE WHEN LEFT(CT.ISRCORPCD, 3) <> 'CAR'  THEN ISNULL(CT.PAYTOTAL,0) ELSE 0 END), 0) 본사수령수수료,
	   floor(ISNULL(SUM(CASE WHEN LEFT(CT.ISRCORPCD, 3) <> 'CAR'  THEN ISNULL(CT.PAYTOTAL,0) ELSE 0 END), 0)*0.975) 지점지급액 
FROM	IS_INCOMETOTAL					CT	WITH (NOLOCK)
			INNER JOIN F_ORG_TopDown_과거시점조직연동(@지사코드, @업적년월)	AC	ON	CT.CD_COMPANY = AC.점포코드	 
			 left outer join 지사손익_수수료 B on A.지점 = B.지점 and B.업적년월 = A.업적년월
	WHERE	CT.ACCYYMM = @업적년월 
	GROUP BY AC.지사 ,AC.지점
*/



	-- 3. 수수료 지점공제액, 기타경비1, 세후지급액
/*	update A 
	   set 수수료지점공제액 = B.지점공제액, 기타경비1 = B.기타경비1 , 세후지급액 = b.세후금액
	  from #tmp_지사손익_손익 A
	  left outer join 지사손익_수수료 B on A.지점 = B.지점 and B.업적년월 = A.업적년월
*/
    -- 4. 시책차익
	update A 
	   set 시책차익 = B.지사수령액 - B.지점수령액 ,
	       fp시책수수료 = B.지역시상 + FP시상
	  from #tmp_지사손익_손익 A
	  left outer join 지사손익_시책 B on A.지점 = B.지점 and B.업적년월 = A.업적년월

    -- 5.수입총액 
	 update A
	   set 수입총액 = 지점지급액 + 수수료지점공제액 + 시책차익 
	  from #tmp_지사손익_손익 A

    -- 6.FP수수료 
    select A.CD_BRANCH 지점, sum(BF_PREMIUM_TOTAL) fp수수료
	  into #tmp_fp수수료
	  from BR_BRANCH_LONGPREMIUM_ACCOUNT A
	   INNER JOIN F_ORG_TopDown_과거시점조직연동(@지사코드, @업적년월) B ON A.CD_BRANCH = B.점포코드 
	where A.ACCYYMM =@업적년월
	group by A.CD_BRANCH 
	 
	update A 
	   set fp수수료 = B.fp수수료
	 from #tmp_지사손익_손익 A, #tmp_fp수수료 B
    where A.지점 = b.지점

/*
	  --7. fp시책
	select A.CD_BRANCH 지점, sum(BF_PREMIUM_TOTAL) 시책
	  into #tmp_시책  -- drop table #tmp_시책
	  from BR_BRANCH_PROMOTION_ACCOUNT A
	   INNER JOIN F_ORG_TopDown_과거시점조직연동(@지사코드, @업적년월) B ON A.CD_BRANCH = B.점포코드 
	where A.ACCYYMM =@업적년월
	group by A.CD_BRANCH 

	update A 
	   set fp시책수수료 = B.시책 
	 from #tmp_지사손익_손익 A, #tmp_시책 B
    where A.지점 = b.지점
	*/

	-- 8. fp자동차
	select A.CD_BRANCH 지점, sum(BF_PREMIUM_TOTAL) 자동차
	  into #tmp_자동차
	  from BR_BRANCH_CARPREMIUM_ACCOUNT A
	   INNER JOIN F_ORG_TopDown_과거시점조직연동(@지사코드, @업적년월) B ON A.CD_BRANCH = B.점포코드 
	where A.ACCYYMM =@업적년월
	group by A.CD_BRANCH
	
	update A 
	   set fp자동차 = B.자동차 
	 from #tmp_지사손익_손익 A, #tmp_자동차 B
    where A.지점 = b.지점
	 
    -- 10.지급총액 
	 update A 
	    set 지급총계 = fp수수료 + fp시책수수료 + fp자동차
	   from #tmp_지사손익_손익 A
    
	 -- 11. 지점 1차수익
	 update A 
	    set 지점1차수익 = 수입총액 - 지급총계
	   from #tmp_지사손익_손익 A

      -- 12.세후지급액 (위에서 처리)

	  -- 13.기타경비2 => 지점에서 업로드

      -- 14. 최종수익
	  update A 
		 set 최종수익 = 세후지급액 - 기타경비2 
	    from #tmp_지사손익_손익 A
  

    -- select * from #tmp_지사손익_손익




   delete 지사손익_손익 where 업적년월 =@업적년월 and 지사 = @지사코드

   insert into 지사손익_손익(
   업적년월        
   ,지사            
   ,지점            
   ,본사수령액      
   ,지점지급액      
   ,수수료지점공제액
   ,시책차익        
   ,수입총액        
   
   ,fp수수료        
   ,fp시책수수료    
   ,fp자동차        
   
   ,기타경비1       
   ,지급총계        
   ,지점1차수익     
   ,세후지급액      
   ,기타경비2       
   ,최종수익        

   ,등록사원코드
   ,수정사원코드)

   select
    @업적년월      
   ,지사            
   ,지점            
   ,본사수령액      
   ,지점지급액      
   ,수수료지점공제액
   ,시책차익        
   ,수입총액        
   
   ,fp수수료        
   ,fp시책수수료    
   ,fp자동차        
   
   ,기타경비1       
   ,지급총계        
   ,지점1차수익     
   ,세후지급액      
   ,기타경비2       
   ,최종수익 
     
   ,@작업사원
   ,@작업사원
   from #tmp_지사손익_손익

   -- 최종결과...
   select b.점포명,a.* from 지사손익_손익 a
     inner join 점포마스터 b on a.지점 = b.점포코드
   where a.업적년월 =@업적년월
     and a.지사 = @지사코드 
	 order by b.순서3
 end
 -- 손익 부분 완료 ///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
 /*
 create table 지사손익_손익(
 업적년월                   nvarchar(8)   not null,
 지사                       nvarchar(10)  not null,
 지점                       nvarchar(10)  not null,
 본사수령액                 numeric(13,0) default 0,
 지점지급액                 numeric(13,0) default 0, 
 수수료지점공제액           numeric(13,0) default 0,
 시책차익                   numeric(13,0) default 0,
 수입총액                   numeric(13,0) default 0,
 
 fp수수료                   numeric(13,0) default 0,
 fp시책수수료               numeric(13,0) default 0,
 fp자동차                   numeric(13,0) default 0,
 
 기타경비1                  numeric(13,0) default 0,
 지급총계                   numeric(13,0) default 0,
 지점1차수익                numeric(13,0) default 0,
 세후지급액                 numeric(13,0) default 0,
 기타경비2                  numeric(13,0) default 0,
 최종수익                   numeric(13,0) default 0,

 등록사원코드               varchar(10) not null default 'ADMIN',
 등록일자                   datetime    not null default getdate(),
 수정사원코드               varchar(10) not null default 'ADMIN',
 수정일자                   datetime    not null default getdate(),
 primary key (업적년월, 지사, 지점)
)
*/

