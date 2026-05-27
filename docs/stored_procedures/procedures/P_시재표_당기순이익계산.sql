
-- 사업단별 당기순이익 계산
-- 2018.05.24
-- IC,Kim
-- 마감마스터_통장시재표에 본사마감 ='T' 인것만 처리되게

 -- P_시재표_당기순이익계산 'S','201912','','201810','201912' 
 -- P_시재표_당기순이익계산 'B','201804','','','adm1n'

CREATE proc [dbo].[P_시재표_당기순이익계산]
@구분                   varchar(1) = 'S',
@업적년월               varchar(6) = '',
@점포코드               varchar(10) = '',
@시작년월               varchar(6) = '',
@종료년월               varchar(6) = '',
@작업사원코드           varchar(10) = '',

@이전자금               numeric(18,0) = 0,
@현금시상               numeric(18,0) = 0,
@물품					numeric(18,0) = 0,
@사업소득				numeric(18,0) = 0,
@사업소득_비율		    numeric(18,1) = 0,
@근로소득				numeric(18,0) = 0,
@근로소득_비율		    numeric(18,1) = 0,
@판매관리비			    numeric(18,0) = 0,
@판매관리비_비율		numeric(18,1) = 0,
@영업외손익			    numeric(18,0) = 0,
@당기순이익			    numeric(18,0) = 0

as
  set nocount on;
  declare @msg varchar(100);

 if (@점포코드 is null or @점포코드 = '0000000000')
    set @점포코드 = ''

 -- 0. 마감여부 체크
 if @구분 in ('B','I') begin

    -- 본사마감 체크
	    if exists(select 1 from 마감마스터_통장시재표 where 마감년월 =@업적년월 and 시재구분='순익' and 당기순익집계마감 = 'T')
		begin
			select @MSG = '[' + @업적년월 +  '] 해당월의 [당기순이익] 집계작업이 마감되었습니다. !! ';
		 
			RAISERROR(@MSG, 16, -1)
			RETURN
		end
 end

 if @구분 = 'B' begin   -- 집계작업

        -- 이전자금 가져오기.... 사용안함.
        -- exec P_시재표_당기순이익계산_이전자금 @업적년월 , @작업사원코드

		-- 1.시재표에서 끌고오기 , 본사마감 = 'T' 인것만 처리되게.
		select a.점포코드,c.STR_RELATION1 계정과목,sum(isnull(출금액,0)) 출금액,sum(isnull(입금액,0)) 입금액
		  into #tmp_RST  -- drop table #tmp_RST
		  from 시재표_은행거래내역 a 
		 -- 마감관련 은 임시로 막아놓음....
		 -- inner join 마감마스터_통장시재표 b on a.시재년월 = b.마감년월 and b.점포코드 = a.점포코드 -- and b.본사마감 = 'T'
		 inner join SY_HRCODE c on a.계정과목 = c.CD_CODE and c.CL_CODE ='IS1431' and c.STR_RELATION1 in ('판매관리비','영업외손익')
		 where a.시재년월 = @업적년월
		 group by a.점포코드,c.STR_RELATION1
        
		 -- select * from mega.mega.dbo.공용코드 where 대표코드 ='06101'

		-- select 점포코드, 계정과목,  case when 계정과목 ='영업외손익' then 입금액 - 출금액 else 출금액 - 입금액 end 금액
		-- from #tmp_RST

		-- 2.기타시재표에서 끌고오기
		select a.점포코드,c.STR_RELATION1 계정과목,sum(isnull(사용금액,0)) 금액
		  into #tmp_RST2   -- drop table #tmp_RST2
		  from 시재표_기타거래내역 a 
		 --inner join 마감마스터_통장시재표 b on a.결재년월 = b.마감년월 and b.점포코드 = a.점포코드 and b.본사마감  = 'T'
		  inner join SY_HRCODE c on a.계정과목 = c.CD_CODE and c.CL_CODE ='IS1431' and c.STR_RELATION1 in ('판매관리비','영업외손익')
		 where a.결재년월 = @업적년월
		 group by a.점포코드,c.STR_RELATION1
 
		-- 3. 합치기
		 select 점포코드, 계정과목, sum(금액) 금액 
		  into #tmp_결과
		  from (
		  select 점포코드, 계정과목,  case when 계정과목 ='영업외손익' then 입금액 - 출금액 else 출금액 - 입금액 end 금액
		  from #tmp_RST
		  union all
		 select * from #tmp_RST2
		 ) A
		 group by A.점포코드, A.계정과목 

		 create table #tmp_점포별결과(
		 점포코드        varchar(10),
		 판매관리비      numeric(18,0) default 0,
		 영업외손익      numeric(18,0) default 0
		 )
 
		 insert into #tmp_점포별결과(점포코드)
		 select distinct 점포코드 from #tmp_결과 a

		  update a set 판매관리비 = b.금액 from #tmp_점포별결과 a
		   inner join #tmp_결과 b on a.점포코드 = b.점포코드 and b.계정과목 ='판매관리비'
    
		  update a set 영업외손익 = b.금액 from #tmp_점포별결과 a
		   inner join #tmp_결과 b on a.점포코드 = b.점포코드 and b.계정과목 ='영업외손익'

		  -- 4. 결과 반영
			-- 4-1.있으면 판관비와 영업외손익만 업데이트 
			--/*
			  update b 
			     set 판매관리비 = a.판매관리비, 
				     판매관리비_비율 = case when b.사업소득 <> 0 then (a.판매관리비 / b.사업소득 ) *100 else 0 end ,
				     영업외손익 = a.영업외손익,  
					 당기순이익 = ( b.이전자금+b.현금시상+b.물품) - b.사업소득 - b.근로소득 - a.판매관리비 + a.영업외손익,
			         수정사원코드 = @작업사원코드, 수정일자=getdate()
				from #tmp_점포별결과 a
			   left outer join 시재표_당기순이익 b on a.점포코드 = b.점포코드 and b.업적년월 =@업적년월
			   where b.점포코드 is not null
           -- */
		--	delete 시재표_당기순이익 where 업적년월 = @업적년월 

			-- 4-2.없는거 인서트
			  insert into 시재표_당기순이익(업적년월, 점포코드, 판매관리비,영업외손익, 당기순이익, 등록사원코드, 수정사원코드)
			  select @업적년월,a.점포코드, a.판매관리비, a.영업외손익, (a.영업외손익 - a.판매관리비) , @작업사원코드,@작업사원코드
			    from #tmp_점포별결과 a
				left outer join 시재표_당기순이익 b on a.점포코드 = b.점포코드 and b.업적년월 =@업적년월
			  where b.점포코드 is null
 
  end
  
  if @구분 = 'I' begin  -- 등록, 수정
     
	   if not exists(select 'x' from 시재표_당기순이익 where 업적년월 = @업적년월 and 점포코드 = @점포코드 ) begin
	      insert into 시재표_당기순이익( 업적년월, 점포코드, 이전자금, 현금시상, 물품, 사업소득, 사업소득_비율, 근로소득, 근로소득_비율
                                         , 판매관리비, 판매관리비_비율, 영업외손익, 당기순이익, 등록사원코드, 수정사원코드)
		  select  @업적년월, @점포코드, @이전자금, @현금시상, @물품, @사업소득, @사업소득_비율, @근로소득, @근로소득_비율
                 , @판매관리비, @판매관리비_비율, @영업외손익, @당기순이익, @작업사원코드, @작업사원코드 

	   end

	   else begin  -- update 
	     
		 update a
		   set
		      이전자금        = @이전자금
			, 현금시상        = @현금시상
			, 물품            = @물품
			, 사업소득        = @사업소득
			, 사업소득_비율   = @사업소득_비율
			, 근로소득        = @근로소득
			, 근로소득_비율   = @근로소득_비율
			--, 판매관리비      = @판매관리비
			, 판매관리비_비율 = @판매관리비_비율
			--, 영업외손익      = @영업외손익
			, 당기순이익      = @당기순이익
			, 수정사원코드    = @작업사원코드
			, 수정일자        = getdate()
         from 시재표_당기순이익 a
		where 업적년월 = @업적년월
		  and 점포코드 = @점포코드 

	   end
  end
  
  if @구분 = 'D'    -- 건별 삭제.
    delete from 시재표_당기순이익
     where 업적년월 = @업적년월 
	   and 점포코드 = @점포코드
 
   if @구분 = 'E'    -- 업적월전체 삭제.
    delete from 시재표_당기순이익
     where 업적년월 = @업적년월  

  if @구분 = 'S'    -- 조회
   select b.점포명 as 본부명,(이전자금+현금시상+물품) as 합계,a.* 
    from 시재표_당기순이익 a
     inner join 점포마스터 b on a.점포코드 = b.점포코드 
     where a.업적년월 between @시작년월 and @종료년월
	   and a.점포코드 like @점포코드+'%'
	 



/*
-- 사업단별 당기순이익 집계
select * from 마감마스터_통장시재표 

-- drop table 시재표_당기순이익
create table 시재표_당기순이익(
 업적년월          varchar(6) not null,
 점포코드          varchar(10) not null,
 이전자금          numeric(18,0) default 0,
 현금시상          numeric(18,0) default 0,
 물품              numeric(18,0) default 0,
 사업소득          numeric(18,0) default 0,
 사업소득_비율     numeric(18,1) default 0,
 근로소득          numeric(18,0) default 0,
 근로소득_비율     numeric(18,1) default 0,
 판매관리비        numeric(18,0) default 0,
 판매관리비_비율   numeric(18,1) default 0,
 영업외손익        numeric(18,0) default 0,
 당기순이익        numeric(18,0) default 0,
 등록사원코드      varchar(10) NOT NULL,
 등록일자          datetime NOT NULL DEFAULT (getdate()),
 수정사원코드      varchar(10) NOT NULL,
 수정일자          datetime NOT NULL DEFAULT (getdate()),
 primary key(업적년월,점포코드)
)

select * from 시재표_당기순이익
*/