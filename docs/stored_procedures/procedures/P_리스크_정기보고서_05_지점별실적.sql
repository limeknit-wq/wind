
/*
   보고서 05 - 법인보험대리점 지점별 실적
   IC,Kim
   2020.10.26
   */
-- P_리스크_정기보고서_05_지점별실적  's','2020','3'
-- P_리스크_정기보고서_05_지점별실적  'i','2020','3','admin'  -- 1분34초
-- P_리스크_정기보고서_05_지점별실적  'g','','','admin'
  
CREATE proc [dbo].[P_리스크_정기보고서_05_지점별실적]   
@구분          varchar(1) = 'i',  -- i:생성, s:조회
@기준년도      varchar(4) = '',
@기준분기      varchar(1) = '',
@작업사원      varchar(10)=''

as 
  set nocount on;


 
 declare @분기종료일 varchar(8),
         @분기F  varchar(6),
		 @분기T  varchar(6)

  if @기준분기 = '1' begin
      set @분기종료일 = @기준년도+'0331' 
	  set @분기T = @기준년도 +'03'
  end
  if @기준분기 = '2' begin
       set @분기종료일 = @기준년도+'0631' 
	   set @분기T = @기준년도 +'06'
  end
  if @기준분기 = '3' begin
        set @분기종료일 = @기준년도+'0931' 
	    set @분기T = @기준년도 +'09'
  end
  if @기준분기 = '4' begin
       set @분기종료일 = @기준년도+'1231' 
	   set @분기T = @기준년도 +'12'
  end
  set @분기F = @기준년도 +'0101'

	 
	if (@구분 = 'g') begin --- max 집계년월 --------------------------------------------------

		  SELECT TOP 1 MAX(A.년도) AS 최종년도, MAX(기준분기) AS 최종분기
			FROM 리스크_정기보고서_05_지점별실적 AS B(nolock)
		   INNER JOIN
			(SELECT TOP 1 MAX(기준년도) AS 년도 FROM 리스크_정기보고서_05_지점별실적(nolock)) AS A
			ON A.년도 = B.기준년도

	 end
 	  
     if @구분 = 'i' begin  -- 생성
	  
	    
	     if not exists( select 'x' from Pay_증권번호별수수료 where 업적년월 = @분기T ) begin
	        RAISERROR('해당 기준년월 (수입)수수료 반영 작업전 입니다. (20일 이후에 추출하세요)', 16,1)
			RETURN;
	    end


        -- 대상 지점 가져오기...
         select @기준년도 as 기준년도, @기준분기 as 기준분기, 점포코드 , 점포명 as 지점명, 협회지점번호 as 지점코드 , 순서3  
		    into #tmp_법인보험대리점
			from 점포마스터v a
			left outer join SY_HRCODE b(nolock) on a.지역코드 = b.CD_CODE and b.CL_CODE ='IS20'
			where 점포분류 = '04'
			  and 협회등록유무 = 'T'
			  and ( isnull(a.협회폐쇄일,'') = '' or a.협회폐쇄일 >  @분기종료일 )
			order by 순서3
			-- 515

		 -- select * from #tmp_법인보험대리점  
          
	 select 사원코드, 본부코드, 지점코드, 상품구분 as 상품종류, 보험료 as 납입보험료, 제휴사 as 보험사코드, 증권번호 
       into #tmp_지점전체  -- drop table #tmp_지점전체
      from Pay_증권번호별수수료 a (nolock)
	 where a.업적년월  between @분기F and @분기T  
	   and left(a.계약일자,6) = a.업적년월  
	   --and 제휴사 like 'ISR2%'
    
	  /*
	   select 사원코드, 본부코드, 지점코드,회차, 상품종류, 납입보험료, 제휴사 as 보험사코드, 증권번호 
	    into #tmp_지점전체
	   from 수수료상세_사원v b (nolock)  
	   where  b.수수료명 like '초회수수료%'  
	      and b.업적년월  between  @분기F and @분기T
		  and b.수수료구분 = 'FC' 
		  and b.지급액 > 0
		 -- and b.제휴사 like 'ISR2%' 
		 -- and 상품종류 in ('장기','일반','자동차')

        --  '0000000767' -- 메가솔로몬은 모든자료를 초회에 등록을 하기 때문에, 회차를 보자. ( 아닌거 삭제 )
	     delete from #tmp_지점전체
		  where 본부코드 =  '0000000767' -- 메가솔로몬은 회차를 볼것.
		    and 회차 <> 1
			 */
		 
         select distinct b.점포코드,b.지점코드, a.상품종류,a.보험사코드, a.증권번호,  a.납입보험료 
		    into #tmp_점포별추출
		   from #tmp_지점전체 a
		   inner join #tmp_법인보험대리점 b on a.지점코드 = b.점포코드 

		   select 점포코드,지점코드,  상품종류, 보험사코드, 증권번호, sum(납입보험료) 초회보험료
		    into #tmp_집계  -- drop table #tmp_집계
		    from #tmp_점포별추출
		   group by 점포코드,지점코드,  상품종류, 보험사코드, 증권번호

		  
		   -- 기자료 삭제 
	        delete 리스크_정기보고서_05_지점별실적
		     where 기준년도 = @기준년도 
		       and 기준분기 = @기준분기 
   
           -- 신규등록
		   insert into 리스크_정기보고서_05_지점별실적(기준년도, 기준분기, 점포코드, 지점코드, 생보건수, 생보금액, 손보건수, 손보금액
		                                               , 일반건수,일반금액, 장기건수, 장기금액, 자차건수,자차금액
		                                               , 등록사원코드, 등록일자)

		   select @기준년도 기준년도, @기준분기 기준분기,
		          점포코드, 지점코드, 

				  sum(case when left(보험사코드,4)='ISR1'  then 1 else 0 end) as            생보_건수,
				  sum(case when left(보험사코드,4)='ISR1'  then 초회보험료 else 0 end) as   손보_금액,
				  sum(case when left(보험사코드,4)='ISR2' and 상품종류 in ('일반','장기','자동차') then 1 else 0 end) as            손보_건수,
				  sum(case when left(보험사코드,4)='ISR2' and 상품종류 in ('일반','장기','자동차') then 초회보험료 else 0 end) as   손보_금액,

		          sum(case when left(보험사코드,4)='ISR2' and 상품종류 ='일반' then 1 else 0 end) as            일반_건수,
				  sum(case when left(보험사코드,4)='ISR2' and 상품종류 ='일반' then 초회보험료 else 0 end) as   일반_금액,
				  sum(case when left(보험사코드,4)='ISR2' and 상품종류 ='장기' then 1 else 0 end) as            장기_건수,
				  sum(case when left(보험사코드,4)='ISR2' and 상품종류 ='장기' then 초회보험료 else 0 end) as   장기_금액,
				  sum(case when left(보험사코드,4)='ISR2' and 상품종류 ='자동차' then 1 else 0 end) as          자동차_건수,
				  sum(case when left(보험사코드,4)='ISR2' and 상품종류 ='자동차' then 초회보험료 else 0 end) as 자동차_금액 
				  ,'amdin' as 작업사원 , getdate()
		     from #tmp_집계 a  
			group by 점포코드, 지점코드
		 

			 

     end

	 if @구분 = 's' begin   -- 조회....
	     
		 declare @MSG varchar(100)
		 if not exists( select 1 from 리스크_정기보고서_05_지점별실적 (nolock)  where 기준년도 = @기준년도   and 기준분기 = @기준분기) 
			BEGIN
					SET @MSG = '[' + @기준년도 +  '-'+@기준분기+'분기] 아직 자료생성이 되지 않았습니다.';

					RAISERROR(@MSG,16,-1)
					RETURN
			END

	      select  b.사업단명,b.점포명 as 지점명, a.지점코드, a.생보건수, a.일반건수,a.장기건수, a.자차건수, a.손보건수,(a.생보건수+손보건수) 소계_건수
		         ,a.생보금액, a.일반금액, a.장기금액, a.자차금액, a.손보금액 ,(a.생보금액+손보금액) 소계_금액
		    from 리스크_정기보고서_05_지점별실적 a(nolock)
		    left outer join 점포마스터v b(nolock) on a.점포코드 = b.점포코드
		   where a.기준년도 = @기준년도 
		     and a.기준분기 = @기준분기
			 order by b.순서3

	 end
    
 /*
   -- drop table 리스크_정기보고서_05_지점별실적
  	create table 리스크_정기보고서_05_지점별실적( 
	기준년도            varchar(4) not null,
	기준분기			varchar(1) not null, 
	점포코드            varchar(10) not null,
	지점코드            varchar(30) null,

	생보건수            int default 0,
	생보금액            numeric(18,0) default 0,
	손보건수            int default 0,
	손보금액            numeric(18,0) default 0,

	일반건수            int default 0,
	일반금액            numeric(18,0) default 0,
	장기건수            int default 0,
	장기금액            numeric(18,0) default 0,
	자차건수            int default 0,
	자차금액            numeric(18,0) default 0,  
	등록사원코드        varchar(10) not null,
	등록일자            datetime default getdate(),
	primary key(기준년도, 기준분기, 점포코드 )
	)

	*/
