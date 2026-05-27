 
/*
  -- 설명 : 지사손익 - 수수료부분 자동 계산.
  -- 작성자 : IC,kim
  -- 작성일 : 2016.09.05
EXEC P_JisaProfitPgm_지사손익_00_BATCH 'i','201609','0000000210','ADMIN','0','97.5','8'

select * from 지사손익_수수료 where 업적년월='201609'

 exec P_JisaProfitPgm_지사손익_01_수수료부분 'S','201609','0000000210','203898','97.5','7'
*/
CREATE proc [dbo].[P_JisaProfitPgm_지사손익_01_수수료부분]
@처리구분   varchar(1) = 'S',
@업적년월   varchar(6) = '',
@지사코드   varchar(10) = '',
@작업사원   varchar(10) = 'ADMIN',
@지사율     varchar(5) = '97.5',
@지점율     varchar(5) = '5'
as
 
 set nocount on;

 declare @업적년월_전월 varchar(6)=''  
   select @업적년월_전월 = convert(varchar(6),DATEADD(MONTH,-1,@업적년월+'01'),112) 
 
-- declare @지사율     varchar(5) = '97.5'
 declare @지사지급율 numeric(18,3)=0,
         @지점공제율 numeric(18,3)=0 
		-- set @지사지급율= convert(numeric(18,3),@지사율) * 0.01
		-- select @지사지급율
 
 if @작업사원 is null set @작업사원 ='ADMIN'

 if (isnull(@지점율,'') = '') set @지점공제율=5
 else set @지점공제율 = convert(numeric(18,3),@지점율)
 
 if (isnull(@지사율,'') = '') 
    set @지사지급율= 97.5 * 0.01
 else set @지사지급율= convert(numeric(18,3),@지사율) * 0.01
    
 if @처리구분 ='S' begin
     
   -- 최종결과...
   select b.점포명,a.* from 지사손익_수수료 a
     inner join 점포마스터 b on a.지점 = b.점포코드
   where a.업적년월 =@업적년월
     and a.지사 = @지사코드 
	 order by b.순서3

 end

  
 else begin  --/////////////////////////////////  신규생성...
-- 지사 손익분석 자료...
-- drop table #tmp_수수료부분집계
create table #tmp_수수료부분집계(
 지사                nvarchar(10) not null,
 지사명              nvarchar(80) not null,
 지점                nvarchar(10) null,
 지점명              nvarchar(80) null,
 본사수령수수료      numeric(18,0) default 0,
 지사수령수수료      numeric(18,0) default 0,
 지사자동차수수료    numeric(18,0) default 0,
 지사소계            numeric(18,0) default 0,
 지점공제율          VARCHAR(10) default 0,
 지점공제액          numeric(18,0) default 0,
 지점기본공제액      numeric(18,0) default 0,
 지점공제소계        numeric(18,0) default 0,
 지점지급액          numeric(18,0) default 0,
 --실지급액            numeric(18,0) default 0,
 --지급액차이          numeric(18,0) default 0,
 기타경비1           numeric(18,0) default 0,
 세후금액            numeric(18,0) default 0,
 기타경비2           numeric(18,0) default 0,  
 최종지급수수료      numeric(18,0) default 0,
 임차                numeric(18,0) default 0, 
 직할여부            varchar(1) null
)

if not exists( select 'x' from BR_BRANCH_LONGPREMIUM_ACCOUNT where ACCYYMM = @업적년월 and  CD_DIVISION=@지사코드) begin
   -- 지점수수료내역총괄에 해당월의 자료가 생성되어 있지 않을경우..처리
   exec P_JijumPayListMasterViewPoint_지점수수료내역총괄_생성 @업적년월,@지사코드,'0',@작업사원

end


insert into #tmp_수수료부분집계(지사,지사명,지점,지점명,본사수령수수료,지사수령수수료,지사자동차수수료,직할여부)
--select * from BR_BRANCH_LONGPREMIUM_ACCOUNT where ACCYYMM='201609' and CD_DIVISION ='0000000210'

-- 강남지사, 본사수령수수료 끌고오기.
 select  AC.지사 ,AC.지사명,AC.지점,AC.지점명,  
       ISNULL(SUM(CASE WHEN LEFT(A.ISRCORPCD, 3) <> 'CAR'  THEN ISNULL(A.BF_PREMIUM_TOTAL,0) ELSE 0 END), 0) 본사수령수수료,
	   floor(ISNULL(SUM(CASE WHEN LEFT(A.ISRCORPCD, 3) <> 'CAR'  THEN ISNULL(A.BF_PREMIUM_TOTAL,0) ELSE 0 END), 0) * @지사지급율) 지사수령수수료,
	   ISNULL(SUM(CASE WHEN LEFT(A.ISRCORPCD, 3) = 'CAR'  THEN ISNULL(A.BF_PREMIUM_TOTAL,0) ELSE 0 END), 0) 지사자동차수수료 ,
	   Max(AC.직할여부) 직할여부
   from BR_BRANCH_LONGPREMIUM_ACCOUNT A
        INNER JOIN F_ORG_TopDown_과거시점조직연동(@지사코드, @업적년월)	AC	ON	A.CD_COMPANY = AC.점포코드	 
  where ACCYYMM = @업적년월
	group by AC.지사 ,AC.지사명,AC.지점,AC.지점명

/*
select AC.지사 ,AC.지사명,AC.지점,AC.지점명, 
       ISNULL(SUM(CASE WHEN LEFT(CT.ISRCORPCD, 3) <> 'CAR'  THEN ISNULL(CT.PAYTOTAL,0) ELSE 0 END), 0) 본사수령수수료,
	   floor(ISNULL(SUM(CASE WHEN LEFT(CT.ISRCORPCD, 3) <> 'CAR'  THEN ISNULL(CT.PAYTOTAL,0) ELSE 0 END), 0) * @지사지급율) 지사수령수수료,
	   ISNULL(SUM(CASE WHEN LEFT(CT.ISRCORPCD, 3) = 'CAR'  THEN ISNULL(CT.PAYTOTAL,0) ELSE 0 END), 0) 지사자동차수수료,
	   Max(AC.직할여부) 직할여부
	    	  
     FROM IS_INCOMETOTAL CT	WITH (NOLOCK)
		  INNER JOIN F_ORG_TopDown_과거시점조직연동(@지사코드, @업적년월)	AC	ON	CT.CD_COMPANY = AC.점포코드	 

	WHERE CT.ACCYYMM = @업적년월
	GROUP BY AC.지사 ,AC.지사명,AC.지점,AC.지점명  
	*/  
 

 -- 세부항목 계산...
 update a 
    set 지사소계   = 지사수령수수료 + 지사자동차수수료,
	    지점공제율 = case when 직할여부 = 'T' then 0 else @지점공제율 end,
		지점공제액 = case when 직할여부 = 'T' then 0  else (지사수령수수료 + 지사자동차수수료) * (@지점공제율* 0.01) end  -- 0.05
		-- 장기실적이 1000만원이상인경우, 10만원 공제 : 전월업적월기준.
   from #tmp_수수료부분집계 a
   

  -- select * from #tmp_수수료부분집계


   -- 장기실적이 1000만원이상인경우, 10만원 공제 : 전월업적월기준. 
   SELECT A.관리_지점,SUM(A.원보험료) 실적
     into #tmp_장기실적_공제
    FROM 계약마스터V A 
      INNER JOIN #tmp_수수료부분집계 B ON A.관리_지점 = B.지점
   WHERE A.계약일자 LIKE @업적년월_전월+'%' 
   AND  (A.계약구분 = '장기' or isnull(a.보종코드, '없음')  in ('없음','생단','생보','생연','생저','생종','손보','손실','손연','손재','손저', '일시','기타'))
   GROUP BY A.관리_지점
   --  SELECT DISTINCT 보종코드 FROM 계약마스터

  -- select * from #tmp_장기실적_공제
   
   -- update #tmp_수수료부분집계 set 지점기본공제액 = 0
   -- select *
    update a set 지점기본공제액 =  case when a.직할여부 = 'T' then 500000 else 100000 end  
     from #tmp_수수료부분집계 a, #tmp_장기실적_공제 b 
    where a.지점 = b.관리_지점
	  and b.실적 >= 10000000
	  --and isnull(a.직할여부,'') <> 'T'
    -------------------------------------------------------------------
   -- 지점공제소계
    update #tmp_수수료부분집계 
	   set 지점공제소계 = 지점공제액 + 지점기본공제액

   -- 지점지급액
    update #tmp_수수료부분집계 
	   set 지점지급액 = 지사소계 - 지점공제소계

   -- 기타경비1
   select a.점포코드,sum(a.공제금액) as 공제금액
     into #tmp_기타경비1  -- drop table #tmp_기타경비1
     from 지사공제_기타공제내역_상세 a 
          INNER JOIN F_ORG_TopDown_과거시점조직연동(@지사코드, @업적년월)	AC	ON	a.점포코드 = AC.점포코드	
    where a.업적년월 = @업적년월
	  and a.공제구분 = '1'
	group by a.점포코드 

	--select * from #tmp_기타경비1
   
    update a 
	   set 기타경비1 = b.공제금액
	 from #tmp_수수료부분집계 a, #tmp_기타경비1 b
	  where a.지점 = b.점포코드 
  
   -- 세후금액
    update #tmp_수수료부분집계
	   set 세후금액 = 지점지급액 - 기타경비1

   -- 기타경비2
   select a.점포코드,sum(a.공제금액) as 공제금액
     into #tmp_기타경비2  -- drop table #tmp_기타경비2
     from 지사공제_기타공제내역_상세 a 
          INNER JOIN F_ORG_TopDown_과거시점조직연동(@지사코드, @업적년월)	AC	ON	a.점포코드 = AC.점포코드	
    where a.업적년월 = @업적년월
	  and a.공제구분 = '2'
	group by a.점포코드 

	--select * from #tmp_기타경비2
	 
	 -- 있는건 업데이트
	update a 
	   set 기타경비2 = b.공제금액
	  from #tmp_수수료부분집계 a, #tmp_기타경비2 b
	 where a.지점 = b.점포코드 
	-- 없으면 등록,
	insert into #tmp_수수료부분집계(지사,지사명,지점,지점명,기타경비2)
	select AC.지사,AC.지사명, AC.점포코드,AC.점포명,a.공제금액 
	from #tmp_기타경비2 a
	   INNER JOIN F_ORG_TopDown_과거시점조직연동(@지사코드, @업적년월)	AC	ON	a.점포코드 = AC.점포코드
    where not Exists( select 'x' from #tmp_수수료부분집계 where 지점 = a.점포코드 )
   
   -- + 지점별 임차자료 등록... 보험사별 끌고올것.

   -- 최종지급수수료
   update #tmp_수수료부분집계
      set 최종지급수수료 = 세후금액  - (기타경비2)

   delete 지사손익_수수료 where 업적년월 =@업적년월 and 지사 = @지사코드

   insert into 지사손익_수수료(
   업적년월
   ,지사            
   ,지점            
   ,본사수령수수료  
   ,지사수령수수료  
   ,지사자동차수수료
   ,지사소계        
   ,지점공제율      
   ,지점공제액      
   ,지점기본공제액  
   ,지점공제소계    
   ,지점지급액  
   ,기타경비1       
   ,세후금액        
   ,기타경비2 
   ,최종지급수수료
   ,임차          
   ,등록사원코드
   ,수정사원코드)

   select
   @업적년월
   ,지사            
   ,지점            
   ,본사수령수수료  
   ,지사수령수수료  
   ,지사자동차수수료
   ,지사소계        
   ,지점공제율      
   ,지점공제액      
   ,지점기본공제액  
   ,지점공제소계    
   ,지점지급액  
   ,기타경비1       
   ,세후금액        
   ,기타경비2
   ,최종지급수수료
   ,임차          
   ,@작업사원
   ,@작업사원
   from #tmp_수수료부분집계
 
   -- 최종결과...
   select b.점포명,a.* from 지사손익_수수료 a
     inner join 점포마스터 b on a.지점 = b.점포코드
   where a.업적년월 =@업적년월
     and a.지사 = @지사코드 
	 order by b.순서3
 end

 -- 수수료 부분 완료 ///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
  


