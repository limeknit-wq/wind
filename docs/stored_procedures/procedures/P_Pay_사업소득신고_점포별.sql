/* 
   사업소득신고 생성 및 조회
   ic,Kim
   2017.10.20

   2번에 지사장은 제외함, 결과 확인 20180605 김선영과장 (P_Pay_사업소득신고_점포별_테스트_지사장)

*/
 
/*
-- drop table Pay_사업소득신고
 create table Pay_사업소득신고(
    업적년월      varchar(8) not null,
	사원코드      varchar(10) not null,
	본부          varchar(10) null,
	지사          varchar(10) null, 
	지점          varchar(10) null,
	주민번호      varchar(20) null,
	소득액        numeric(18,0) default 0 ,
	소득세        numeric(18,0) default 0 ,
	지방소득세    numeric(18,0) default 0 , 
	차인지급액    numeric(18,0) default 0 ,

	등록사원코드  varchar(10) not null,
	등록일자      datetime not null default getdate(),
	수정사원코드  varchar(10) not null,
	수정일자      datetime not null default getdate(),
	primary key(업적년월,사원코드)
	)
*/
 
 -- P_Pay_사업소득신고_점포별 '201711','0000000089','ADMIN' 
 -- select * from Pay_사업소득신고
CREATE PROCEDURE [dbo].[P_Pay_사업소득신고_점포별](
	  @업적년월		varchar(6)	= ''
	, @점포코드		varchar(10)	= ''
	, @등록사원코드	varchar(10)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;
  
	declare @MSG varchar(100);
    
	-- 사업소득 생성.  -----------------------------------------------------------------------------------------------------
	

	    -- 사업소득신고 마감 체크
	    if exists(select 1 from 마감마스터 where 업적년월 =@업적년월 and 사업소득신고마감 = 'T')
		begin
			select @MSG = '[' + @업적년월 +  '] 해당월의 사업소득신고가 마감되었습니다. !! ';

			RAISERROR(@MSG, 16, -1)
			RETURN
		end
		-- 계좌이체 자료생성 체크..
		if not exists(select 1 from Pay_수수료계좌이체 (nolock) where 업적년월 =@업적년월)
		begin
			select @MSG = '[' + @업적년월 +  '] 해당월의 계좌이체 자료생성이 되지 않았습니다. !! ';

			RAISERROR(@MSG, 16, -1)
			RETURN
		end
		-- 해당점포의 사업소득신고 마감여부 체크
		if exists(select 1 from 수수료마감 a(nolock) where 업적월 = @업적년월  and 점포코드 = @점포코드 and 사업소득마감 ='T' ) 
		begin
		    select @MSG = '[' + @업적년월 +  '] 해당월 점포의 사업소득신고 마감 되었습니다. !! ';

			RAISERROR(@MSG, 16, -1)
			RETURN
		end


		-- 집계용임시테이블   
		-- drop table #tmp_Pay_사업소득신고
		create table #tmp_Pay_사업소득신고(
			업적년월	varchar(8)		NOT NULL
			, 사원코드	varchar(10)		NOT NULL
			, 소득액	numeric(18, 0)	NULL		DEFAULT 0
		)
		
		
		-- 1.수수료에서 가져오기------------------
		insert into #tmp_Pay_사업소득신고(업적년월, 사원코드, 소득액)
		select	a.업적년월, a.사원코드  ,a.세전지급액 as 소득액 --  ,a.세전지급액 + a.기타지급세전물품 as 소득액  2018.04.04 변경
		  from	수수료집계_사원v as a (nolock)
				left outer join Pay_수수료계좌이체 as c (nolock)		--소득이 없어도 신고는 들어가야 함
				on a.업적년월 = c.업적년월 and a.사원코드 = c.사원코드 and c.본사보류 not in ('1')
				inner join F_ORG_TopDown(@점포코드) e on e.점포코드 = a.직상점포코드 
		where	a.업적년월 = @업적년월
		and		a.세전지급액 > 0		--a.실지급액 > 0
        
		 --2. 실지급액 = 0 이고, 지사에서 수기등록한건 추가작업...---------------
	    insert into #tmp_Pay_사업소득신고(업적년월, 사원코드, 소득액)
	     select a.업적년월, a.사원코드, sum(수수료계) 과표
		   from 수수료지급_지사상세 a
		   inner join 사원마스터v b on a.사원코드 = b.사원코드 
		   inner join F_ORG_TopDown(@점포코드) e on e.점포코드 = b.직상점포코드 
		   left outer join Pay_보류자관리 f on a.사원코드 = f.사원코드 and convert(varchar(8),getdate(),112) between 보류시작일 and 보류종료일 and isnull(f.보류여부,'') not in ('T')
		   left outer join 점포_수수료지사장이력 d (nolock) 
							on b.지사 = d.점포코드 
							and @업적년월 between d.시작년월 and d.종료년월
							and b.사원코드 = d.사원코드
	  	 where a.업적년월 = @업적년월		  
		  and not exists(select 1 from #tmp_Pay_사업소득신고 where 업적년월 = @업적년월 and 사원코드 = a.사원코드 ) 
		  and d.사원코드 is null
		 group by a.업적년월, a.사원코드
		 having sum(수수료계) > 0 		  

		
		-- 3. 급여시 지급되는 시책 가져오기 ==>  지사장은, 수수료지급_지사집계의 과표를 가져와서 쓴다., 최종분임..
	      select a.업적년월, a.사원코드, a.과표
		    into #tmp_지사장과표		  
		  from  수수료지급_지사집계 a
		  inner join 사원마스터v b on a.사원코드 = b.사원코드 
		  inner join F_ORG_TopDown(@점포코드) e on e.점포코드 = b.직상점포코드 
		   where a.업적년월 = @업적년월
		     and a.과표 > 0

	      delete a from #tmp_Pay_사업소득신고 a
		     inner join #tmp_지사장과표 b on a.사원코드 = b.사원코드 
          
		  insert into #tmp_Pay_사업소득신고(업적년월, 사원코드, 소득액)
		  select 업적년월, 사원코드, 과표 from #tmp_지사장과표

         
		-- 4.시책에서 가져오기--------------------------------
		insert into #tmp_Pay_사업소득신고(업적년월, 사원코드, 소득액)
		select	a.업적년월, a.사원코드, 합계
		from	Pay_예외처리_시책 a(nolock)
		   inner join 사원마스터v b(nolock) on a.사원코드 = b.사원코드
		   inner join F_ORG_TopDown(@점포코드) e on e.점포코드 = b.직상점포코드 
		where	업적년월	= @업적년월
		-- and	실지급액	> 0

      ---------------------------------------------------------------------------------------------------------------
	  
		-- 해당 업적년의 사업소득신고 내역 삭제
		delete a from Pay_사업소득신고 a
		  inner join 사원마스터v b on a.사원코드 = b.사원코드 
		  inner join F_ORG_TopDown(@점포코드) e on e.점포코드 = b.직상점포코드 
		 where 업적년월 = @업적년월 
			
		select	사원코드, sum(a.소득액) as 소득액
				, 소득세 = FLOOR(sum(a.소득액) * 1.0 * 3 / 1000) * 10
				, 주민세 = FLOOR(sum(a.소득액) * 1.0 * 3 / 10000) * 10
		into	#RST
		from	#tmp_Pay_사업소득신고 as a
		group by 사원코드

		update	a
		set		소득세	= 0
		,		주민세	= 0
		from	#RST as a
		where	소득세	< 1000

		-- 최종 사업소득결과 등록
		insert into Pay_사업소득신고(업적년월, 사원코드, 본부, 지사, 지점, 주민번호
				, 소득액, 소득세, 지방소득세, 차인지급액, 등록사원코드, 수정사원코드)
		select	@업적년월 업적년월, a.사원코드, b.본부,  b.지사, b.지점, b.주민번호
				, a.소득액, a.소득세, a.주민세 as 지방소득세, (a.소득액 - a.소득세 - a.주민세) as 차인지급액, 'ADMIN', 'ADMIN'
		from	#RST as a
				inner join 사원마스터V as b (nolock)
				on a.사원코드 = b.사원코드 --and @업적년월 between b.시작년월 and b.종료년월
	     
		  


END