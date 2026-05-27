
-- =============================================
-- Author:		김인철
-- Create date: 2020.12.29
-- Description:	모집자수금자상이

-- select * from 리스크_모집자수금자상이 
-- exec [dbo].[P_리스크_모집자수금자상이_생성]  '202011', 'admin' 
-- =============================================
CREATE PROCEDURE [dbo].[P_리스크_모집자수금자상이_생성] 
 @기준년월      varchar(6) ='', 
 @작업사원코드  varchar(10) = ''
 as 
 begin

	set nocount on;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	-- 1.기자료 삭제.
	delete from 리스크_모집자수금자상이 where 기준년월 = @기준년월
	
	select  @기준년월 as 기준년월 
		    , a.수금사원코드 as 관련사원코드 
			, a.보험사코드  
			, a.증권번호
			, a.보종코드 as 보종
			, a.실보험료 as 보험료
			, a.최종납입회차 as 회차
			, a.계약자명 as 계약자
			, a.모집사원코드 
			, a.수금사원코드 
			, a.계약일자
			, a.계약상태  
			, c.상품명 
			, c.등록일자   
	 into #tmp
	from 계약마스터_통계V a 
	inner join	계약마스터 c(nolock) on	a.증권번호 = c.증권번호
	where a.계약상태 = 'C01'
	and a.최종납입회차 between 1 and 12 
    and a.수금사원코드 <> a.모집사원코드 
	-- and a.증권번호 ='LA20192041836000'
	 
	  
	    -- 상태까지 중복건 처리  
		  delete tbl -- select *  
		     from (
			SELECT 증권번호, 
			  ROW_NUMBER() OVER (PARTITION BY  증권번호 
			  ORDER BY 등록일자 desc  ) AS ROWNUM 
				from #tmp  
		   ) as TBL where tbl.ROWNUM > 1
		-- 중복건
		
		
	 
       insert into 리스크_모집자수금자상이( 기준년월, 관련사원코드, 보험사코드, 증권번호, 보종, 보험료, 회차, 계약자
	                                    , 모집사원코드, 수금사원코드, 계약일자, 계약상태, 상품명, 등록사원코드)
	    select 기준년월 
		   , a.관련사원코드 
			, a.보험사코드  
			, a.증권번호
			, a.보종
			, a.보험료
			, a.회차
			, a.계약자
			, a.모집사원코드 
			, a.수금사원코드 
			, a.계약일자
			, a.계약상태  
			, a.상품명 
			, @작업사원코드
	    from #tmp a
	 
	  
/*
	  -- 납입회차기준...

	 select convert(varchar(8), dateadd(m,-12,'202009'+'01'),112) 
	 20190901

	 select convert(varchar(8), dateadd(d,-1,'202009'+'01'),112) 
	 20200831

	 수금자 기준 13회차 이내 보유계약 중 이라는 조건을 만족하는지 확인

	 
[모집자수금자상이] :
	 202009 기준 조회시 => 20190901 부터 20200831  이렇게 조회하고 있음
	  => 맞는지 확인해주세요
	  */


	SET TRANSACTION ISOLATION LEVEL READ COMMITTED

end
/*
create table 리스크_모집자수금자상이(
기준년월            varchar(6) not null,
관련사원코드        varchar(8) not null,
보험사코드          varchar(10) not null,
증권번호            varchar(50) not null,
보종                varchar(50) null,
보험료              numeric(18,0) default 0,
회차                int,
계약자              varchar(50) null,
모집사원코드        varchar(10) null,
수금사원코드        varchar(10) null,
계약일자            varchar(50) null,
계약상태            varchar(50) null,
상품명              varchar(150) null,

등록사원코드        varchar(10) not null,
등록일자            datetime default getdate(),
primary key(기준년월, 관련사원코드,보험사코드,증권번호)
)
*/