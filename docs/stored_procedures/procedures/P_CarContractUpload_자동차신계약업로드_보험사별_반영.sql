 
-- =============================================
-- Author:		오종민
-- Create date: 2016.08.25
-- Description:	업로드(자동차) - 자동차 보험사별 신계약 업로드 데이터 -> 자동차 신계약 업로드 데이터에 반영

-- exec P_CarContractUpload_자동차신계약업로드_보험사별_반영 '201706', 'ISR201', '210908'

 -- select * from 계약_자동차신계약_KB손보 where 업적년월='201707' and 보험사코드 = 'ISR201' 
 -- select * from 계약_자동차신계약업로드 where 업적년월='201611' and 보험사코드 = 'ISR201' 
-- =============================================
CREATE PROCEDURE [dbo].[P_CarContractUpload_자동차신계약업로드_보험사별_반영](
	@업적년월		varchar(6)	= ''
	, @보험사코드	varchar(10)	= ''
	, @등록사원코드	varchar(10)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	create table #계약_자동차신계약업로드(
		업적년월			varchar(6)
		, 보험사코드		varchar(10)
		, 증권번호			varchar(20)
		, 영수일자			varchar(8)
		, 일련번호			numeric(18, 0)
		, 처리일자			varchar(8)
		, 보험개시일자		varchar(8)
		, 보험종기일자		varchar(8)
		, 상품코드			varchar(20)
		, 상품명			varchar(100)
		, 나눔특약			varchar(20)
		, 물건구분			varchar(30)
		, 피보험자			varchar(80)
		, 피보험자주민번호	varchar(15)
		, 계약자			varchar(80)
		, 계약자주민번호	varchar(15)
		, 차량번호			varchar(30)
		, 차량종류			varchar(20)
		, 보험료			numeric(18, 0)	default 0
		, 책임보험료		numeric(18, 0)	default 0
		, 임의보험료		numeric(18, 0)	default 0
		, 비례수수료		numeric(18, 0)	default 0
		, 성과수수료		numeric(18, 0)	default 0
		, 수수료합계		numeric(18, 0)	default 0
		, 마일리지			varchar(100)
		, 배서구분코드		varchar(100)
		, 배서구분			varchar(30)
		, 계약구분			varchar(50)
		, 세부구분			varchar(100)
		, 인수구분			varchar(30)
		, 수수료차등		varchar(20)
		, 결제방법			varchar(30)
		, 납입방법			varchar(30)
		, 영수구분			varchar(30)
		, 납입회차			int				default 0
		, 전보험사명		varchar(50)
		, 할인할증			numeric(18, 3)	default 0.0
		, 모집사용인코드	varchar(20)
		, 모집사원코드		varchar(10)
		, 배서여부			varchar(1)
		, 계속보험료여부	varchar(1)
		, 보험종목			varchar(1)
	)

	create table #계약_자동차신계약업로드_GRP(
		업적년월			varchar(6)
		, 보험사코드		varchar(10)
		, 증권번호			varchar(20)
		, 영수일자			varchar(8)
		, 일련번호			numeric(18, 0)
		, 처리일자			varchar(8)
		, 보험개시일자		varchar(8)
		, 보험종기일자		varchar(8)
		, 상품코드			varchar(20)
		, 상품명			varchar(100)
		, 나눔특약			varchar(20)
		, 물건구분			varchar(30)
		, 피보험자			varchar(80)
		, 피보험자주민번호	varchar(15)
		, 계약자			varchar(80)
		, 계약자주민번호	varchar(15)
		, 차량번호			varchar(30)
		, 차량종류			varchar(20)
		, 보험료			numeric(18, 0)	default 0
		, 책임보험료		numeric(18, 0)	default 0
		, 임의보험료		numeric(18, 0)	default 0
		, 비례수수료		numeric(18, 0)	default 0
		, 성과수수료		numeric(18, 0)	default 0
		, 수수료합계		numeric(18, 0)	default 0
		, 마일리지			varchar(100)
		, 배서구분코드		varchar(100)
		, 배서구분			varchar(30)
		, 계약구분			varchar(50)
		, 세부구분			varchar(100)
		, 인수구분			varchar(30)
		, 수수료차등		varchar(20)
		, 결제방법			varchar(30)
		, 납입방법			varchar(30)
		, 영수구분			varchar(30)
		, 납입회차			int				default 0
		, 전보험사명		varchar(50)
		, 할인할증			numeric(18, 3)	default 0.0
		, 모집사용인코드	varchar(20)
		, 모집사원코드		varchar(10)
		, 처리구분			varchar(10)		default '정상'
		, 처리사유			varchar(500)
		, 배서여부			varchar(1)
		, 계속보험료여부	varchar(1)
		, 보험종목			varchar(10)
	)

  if @보험사코드 in ('ISR205','ISR208','ISR201') begin  -- 메리츠화재, 흥국화재,kb손보
	  -- 계약 업로드 테이블 모두 삭제 
		delete	a
		from	계약_자동차신계약업로드 as a
		where	업적년월	= @업적년월
		and		보험사코드	= @보험사코드 
		and     처리구분 not in ('정정')
  end
  else begin
		-- 계약 업로드 테이블 모두 삭제(에러 제외)
		delete	a
		from	계약_자동차신계약업로드 as a
		where	업적년월	= @업적년월
		and		보험사코드	= @보험사코드
		and		처리구분	= '정상'
		and		구분		<> '해지'
  end

	-- KB손보
	if @보험사코드 = 'ISR201'
	begin
		-- 대상 계약 기본 집계
		insert into #계약_자동차신계약업로드(업적년월, 보험사코드, 증권번호, 영수일자, 일련번호
				, 처리일자, 보험개시일자, 보험종기일자
				, 상품명, 피보험자, 피보험자주민번호, 차량번호, 보험료
				, 물건구분, 배서구분, 배서구분코드, 계약구분, 영수구분
				, 모집사용인코드, 모집사원코드
				, 배서여부, 계속보험료여부, 보험종목)
		select	업적년월, a.보험사코드, 증권번호, 영수일자, a.일련번호
				, 입력일, isnull(보험개시일자, '') as 보험개시일자, isnull(보험종기일자, '') as 보험종기일자
				, 상품명, 피보험자명, 주민번호, 차량번호, 보험료

				/* 물건구분 */
				-- 인수구분이 '공동'일 경우 '공동'으로 표시
				, case	when 인수유형 = '공동' then '공동' else '' end as 물건구분

				/* 배서구분 petra@one1 
				, case	when 계약변경코드 = '102'								then '차량번호변경'
						when 계약변경코드 = '103'								then '담보/가입금액'
						when 계약변경코드 = '104'								then '단기운전자'
						when 계약변경코드 = '105'								then '차량대체'
						when 계약변경코드 = '108'								then '보험관계자변경(질권)'
						when 계약변경코드 = '109'								then '차량사항변경'
						when 계약변경코드 = '208'								then '보험관계자정정'
						when 계약변경코드 = '209'								then '차량사항정정'
						when 계약변경코드 = '212'								then '적용요율정정'
						when 계약변경코드 between '301' and '324'				then '계약해지'
						when 계약변경코드 in ('401', '402')						then '계약취소'
						when 계약변경코드 in ('405', '410')						then '무효'
						when 계약변경코드 between '501' and '504'				then '환급'
						when 계약변경코드 in ('601', '602')						then '추징'
						when 계약변경코드 = '799'								then '분납'
						when 계약변경코드 in ('801', '802')						then '부활'
						else ''
						end as 배서구분
                 */
				, 구분 as 배서구분
				, isnull(계약변경코드, '') as 배서구분코드
				
				/* 계약구분 */
				, case	when 구분 in ('취소', '해약', '환추징')					then '배서'
						--when 인수유형 = '분납' or 계약변경코드 = '799'			then '유지'
						when 인수유형 = '분납'		                            then '유지'
						when 구분 = '정상' and isnull(계약변경코드, '') = ''	then '신계약'
						else ''
						end as 계약구분
				
				, isnull(인수유형, '') as 영수구분
				, a.사용인코드 as 모집사용인코드, isnull(jc2.사원코드, '203739') as 모집사원코드

				/* 배서여부 표시 */
				, case	when isnull(보험료, 0) < 0 or 계약변경코드 <> '799'
						then
							'Y'
						else
							'N'
						end as 배서여부

				/* 계속보험료여부 표시 */
				, case	when isnull(인수유형, '') = '분납' or 계약변경코드 = '799'
						then
							'Y'
						else
							'N'
						end as 계속보험료여부
				,case	when isnull(상품명,'') =''	--보종없음
						then ''
						when CHARINDEX('개인용',상품명) > 0	
						then 'G'
						when CHARINDEX('업무용',상품명) > 0	
						then 'U'
						when CHARINDEX('영업용',상품명) > 0	
						then 'Y'
						when CHARINDEX('이륜차',상품명) > 0	
						then 'E'
						when CHARINDEX('뉴비즈니스',상품명) > 0	
						then 'U'
						else 
							 'Z'
						end	as 보험종목

		from	계약_자동차신계약_KB손보 as a (nolock)
				left outer join 사원_사용인코드 as jc2 (nolock)
				on a.보험사코드 = jc2.보험사코드
				and a.사용인코드 = jc2.사용인코드
		where	업적년월		= @업적년월
		and		a.보험사코드	= @보험사코드
		--and		a.등록사원코드	= @등록사원코드
		order by a.일련번호


		-- 그룹 집계(특별히 합산하는 게 없으므로, 그냥 Insert)
		insert into #계약_자동차신계약업로드_GRP(업적년월, 보험사코드, 증권번호, 영수일자, 일련번호
				, 처리일자, 보험개시일자, 보험종기일자, 상품명, 피보험자, 피보험자주민번호, 차량번호, 보험료
				, 물건구분, 배서구분, 배서구분코드, 계약구분, 영수구분
				, 모집사용인코드, 모집사원코드
				, 배서여부, 계속보험료여부,보험종목)
		select	업적년월, 보험사코드, 증권번호, 영수일자, 일련번호
				, 처리일자, 보험개시일자, 보험종기일자, 상품명, 피보험자, 피보험자주민번호, 차량번호, 보험료
				, 물건구분, 배서구분, 배서구분코드, 계약구분, 영수구분
				, 모집사용인코드, 모집사원코드

				/* 배서여부 다시 설정 */
				-- 배서여부 'N', 계속보험료여부 'N'이면서 보험료가 10000원 이하인 경우 배서여부 'Y' 처리
				, case	when 배서여부 = 'N' and 계속보험료여부 = 'N' and 보험료 <= 10000
						then
							'Y'
						else
							배서여부
						end as 배서여부
				, 계속보험료여부
				,보험종목
		from	#계약_자동차신계약업로드


		-- 에러 판별 위한 데이터 그룹 집계
		/*
			동일 증권번호, 영수일자(회계일), 영수구분(인수유형), 계약구분(구분), 배서구분코드(계약변경코드), 보험개시일자(보험시작일), 보험종기일자(보험종료일), 보험료가
			2건 이상인 경우 '에러'로 처리
		*/
		select	업적년월, 보험사코드, 증권번호, 영수일자, 영수구분, 계약구분, 배서구분코드, 보험개시일자, 보험종기일자, 보험료
				, case when count(*) > 1 then '에러'		else '정상'	end as 처리구분
				, case when count(*) > 1 then '중복계약'	else ''		end as 처리사유
		into	#KB손보_자동차신계약_중복
		from	#계약_자동차신계약업로드_GRP
		group by 업적년월, 보험사코드, 증권번호, 영수일자, 영수구분, 계약구분, 배서구분코드, 보험개시일자, 보험종기일자, 보험료


		-- 에러처리건 추가 : 동일한 증권번호가 3개이상이고 "회계일"과 "구분"란이 동일한 경우 에러처리 
		select	업적년월, 보험사코드, 증권번호, 영수일자,  계약구분
				, case when count(*) > 2 then '에러'		else '정상'	end as 처리구분
				, case when count(*) > 2 then '중복계약'	else ''		end as 처리사유
		into	#KB손보_자동차신계약_중복3
		from	#계약_자동차신계약업로드_GRP
		group by 업적년월, 보험사코드, 증권번호, 영수일자, 계약구분
		having count(*) > 2


		-- 에러로 판명된건, 합산처리 안하고, 개별건에, 에러처리로 반영할것.
		update a set 처리구분='에러' , 처리사유='에러처리1' from #계약_자동차신계약업로드_GRP a 
		      where 증권번호 in ( select 증권번호 from #KB손보_자동차신계약_중복 where 처리구분 ='에러')
	
		update a set 처리구분='에러' , 처리사유='에러처리2' from #계약_자동차신계약업로드_GRP a 
		      where 증권번호 in ( select 증권번호 from #KB손보_자동차신계약_중복3 where 처리구분 ='에러')
		 
		
		select 증권번호, 영수일자, 계약구분, sum(보험료) 보험료, count(*) cnt , '    ' 물건구분
		  into #tmp_중복건체크  -- drop table #tmp_중복건체크
		 from #계약_자동차신계약업로드_GRP
		  where 처리구분 not in ('에러')
		group by 증권번호, 영수일자, 계약구분
		having count(*) > 1 

		 
		update a set 물건구분 ='공동'
		 from #tmp_중복건체크 a
		   left outer join #계약_자동차신계약업로드 b on a.증권번호 = b.증권번호 and a.영수일자 = b.영수일자 and a.계약구분 = b.계약구분 and b.영수구분 ='공동'
        where b.증권번호 is not null 

		 

      -- 중복, 공동건
	   select  b.업적년월, b.보험사코드,a.증권번호,a.영수일자,a.계약구분 --a.보험료,
		      ,b.일련번호, b.처리일자, b.보험개시일자, b.보험종기일자, b.상품명, b.피보험자, b.피보험자주민번호, b.차량번호, a.보험료
			  ,a.물건구분   			   
			  ,영수구분 
		    , 상품코드,   나눔특약
	        , 계약자, 계약자주민번호,  차량종류
			, 책임보험료, 임의보험료, 비례수수료, 성과수수료, 수수료합계
			, 마일리지, 배서구분코드, 배서구분, 세부구분, 인수구분, 수수료차등, 결제방법, 납입방법 
			, 납입회차, 전보험사명, 할인할증, 모집사용인코드, 모집사원코드,'중복' 처리사유
			, '실적' 처리구분, 배서여부, 계속보험료여부, 보험종목
	    into #tmp_중복_공동   -- drop table #tmp_중복_공동
		 from #tmp_중복건체크 a
		   left outer join #계약_자동차신계약업로드 b on a.증권번호 = b.증권번호 and a.영수일자 = b.영수일자 and a.계약구분 = b.계약구분 and b.영수구분 ='공동'
        where b.증권번호 is not null 
		  and a.물건구분 ='공동'
		  --   and b.증권번호='20155638372'
		  
       -- 중복, 공동외건
	    select  b.업적년월, b.보험사코드,a.증권번호,a.영수일자,a.계약구분 --a.보험료,
		      ,b.일련번호, b.처리일자, b.보험개시일자, b.보험종기일자, b.상품명, b.피보험자, b.피보험자주민번호, b.차량번호, a.보험료
			  ,a.물건구분   			   
			  ,영수구분 
		    , 상품코드,   나눔특약
	        , 계약자, 계약자주민번호,  차량종류
			, 책임보험료, 임의보험료, 비례수수료, 성과수수료, 수수료합계
			, 마일리지, 배서구분코드, 배서구분, 세부구분, 인수구분, 수수료차등, 결제방법, 납입방법 
			, 납입회차, 전보험사명, 할인할증, 모집사용인코드, 모집사원코드,'중복' 처리사유
			 ,'정상' 처리구분, 배서여부, 계속보험료여부, 보험종목
		 into #tmp_중복_공동제외  -- drop table #tmp_중복_공동제외
		 from #tmp_중복건체크 a
		   left outer join #계약_자동차신계약업로드 b on a.증권번호 = b.증권번호 and a.영수일자 = b.영수일자 
		       and b.일련번호 = (select max(일련번호) from #계약_자동차신계약업로드 where 증권번호 = b.증권번호 and a.계약구분 = b.계약구분 and 영수일자 = b.영수일자)
        where b.증권번호 is not null 
		  and a.물건구분 <>'공동'

       -- 삭제
        delete b from #tmp_중복_공동 a
		   inner join #계약_자동차신계약업로드_GRP b on a.증권번호 = b.증권번호 and a.영수일자 = b.영수일자 and a.계약구분 = b.계약구분
				        
        delete b   from #tmp_중복_공동제외 a
		   inner join #계약_자동차신계약업로드_GRP b on a.증권번호 = b.증권번호 and a.영수일자 = b.영수일자 and a.계약구분 = b.계약구분
     
	  
	   
	    -- 동일증번2이상, 영수일자, 구분 이 동일한 건 => 보험료을 합산으로 찍는데, 인수유형이 공동있으면, 인수구분 = '공동' 찍고 없으면, '' 란으로 처리..
		-- ///  보험료합산_인수유형공통처리 ////////////////////////////////////

		 select 증권번호, 영수일자, 배서구분,  count(*) 건수, sum(보험료) 보험료
		   into #tmp_보험료합산_인수유형공통처리 -- drop table #tmp_보험료합산_인수유형공통처리
		  from #계약_자동차신계약업로드_GRP 
		  where 처리구분 not in ('에러')
		    group by 증권번호, 영수일자, 배서구분
			having count(*) > 1

		
       -- 해당건 추출 
	     --select * from #tmp_보험료합산_인수유형공통처리 


		 select 업적년월, 보험사코드, a.증권번호, a.영수일자, 일련번호
				, 처리일자, 보험개시일자, 보험종기일자, 상품코드, 상품명, 나눔특약, 물건구분
				, 피보험자, 피보험자주민번호, 계약자, 계약자주민번호, 차량번호, 차량종류
				, a.보험료, 책임보험료, 임의보험료, 비례수수료, 성과수수료, 수수료합계
				, 마일리지, 배서구분코드, a.배서구분, 계약구분, 세부구분, 인수구분, 수수료차등, 결제방법, 납입방법, 영수구분
				, 납입회차, 전보험사명, 할인할증, 모집사용인코드, 모집사원코드
				, 처리구분, 처리사유, '실적' 구분, 배서여부, 계속보험료여부, 보험종목
		   into  #tmp_공통처리_1
		   from #tmp_보험료합산_인수유형공통처리 a
		 left outer join (   select b.*
		                       from #tmp_보험료합산_인수유형공통처리 a
		                      inner join #계약_자동차신계약업로드_GRP b on a.증권번호 = b.증권번호 and a.영수일자 = b.영수일자 and a.배서구분=b.배서구분 and 물건구분 ='공동'
						  ) bb on a.증권번호 = bb.증권번호 and a.영수일자 = bb.영수일자 and a.배서구분 = bb.배서구분
		  where bb.증권번호 is not null
		   		  		  
			-- 중복데이터 삭제... 
			   delete TBL from (
				SELECT 
				  ROW_NUMBER() OVER (PARTITION BY 증권번호, 영수일자, 배서구분
				  ORDER BY 증권번호) AS ROWNUM 
					from #tmp_공통처리_1 
			   ) as TBL where tbl.ROWNUM > 1


		  select 업적년월, 보험사코드, a.증권번호, a.영수일자, 일련번호
				, 처리일자, 보험개시일자, 보험종기일자, 상품코드, 상품명, 나눔특약, 물건구분
				, 피보험자, 피보험자주민번호, 계약자, 계약자주민번호, 차량번호, 차량종류
				, a.보험료, 책임보험료, 임의보험료, 비례수수료, 성과수수료, 수수료합계
				, 마일리지, 배서구분코드, a.배서구분, 계약구분, 세부구분, 인수구분, 수수료차등, 결제방법, 납입방법, 영수구분
				, 납입회차, 전보험사명, 할인할증, 모집사용인코드, 모집사원코드
				, 처리구분, 처리사유, '실적' 구분, 배서여부, 계속보험료여부,보험종목
           into #tmp_공통처리_2
		   from #tmp_보험료합산_인수유형공통처리 a
		 left outer join (   select b.*
		                       from #tmp_보험료합산_인수유형공통처리 a
		                      inner join #계약_자동차신계약업로드_GRP b on a.증권번호 = b.증권번호 and a.영수일자 = b.영수일자 and a.배서구분=b.배서구분 and 물건구분 <> '공동'
						  ) bb on a.증권번호 = bb.증권번호 and a.영수일자 = bb.영수일자 and a.배서구분 = bb.배서구분
		  where bb.증권번호 is not null 

		  -- 중복데이터 삭제... 
			   delete TBL from (
				SELECT 
				  ROW_NUMBER() OVER (PARTITION BY 증권번호, 영수일자, 배서구분
				  ORDER BY 증권번호) AS ROWNUM 
					from #tmp_공통처리_2
			   ) as TBL where tbl.ROWNUM > 1
		  
		  -- 물건구분이 공동이 있는것 남기고, 삭제
		    delete b from #tmp_공통처리_1 a 
			  inner join #tmp_공통처리_2 b on a.증권번호 = b.증권번호 and a.영수일자 = b.영수일자 and a.배서구분 = b.배서구분 
  
          -- 기존 자료 삭제
           delete b from #tmp_공통처리_1 a
		      inner join #계약_자동차신계약업로드_GRP b on  a.증권번호 = b.증권번호 and a.영수일자 = b.영수일자 and a.배서구분 = b.배서구분 

           delete b from #tmp_공통처리_2 a
		      inner join #계약_자동차신계약업로드_GRP b on  a.증권번호 = b.증권번호 and a.영수일자 = b.영수일자 and a.배서구분 = b.배서구분 

        --/// 완료 :  동일증번2이상, 영수일자, 구분 이 동일한 건 => 보험료을 합산으로 찍는데, 인수유형이 공동있으면, 인수구분 = '공동' 찍고 없으면, '' 란으로 처리..
			insert into 계약_자동차신계약업로드(업적년월, 보험사코드, 증권번호, 영수일자, 일련번호
			, 처리일자, 보험개시일자, 보험종기일자, 상품코드, 상품명, 나눔특약, 물건구분
			, 피보험자, 피보험자주민번호, 계약자, 계약자주민번호, 차량번호, 차량종류
			, 보험료, 책임보험료, 임의보험료, 비례수수료, 성과수수료, 수수료합계
			, 마일리지, 배서구분코드, 배서구분, 계약구분, 세부구분, 인수구분, 수수료차등, 결제방법, 납입방법, 영수구분
			, 납입회차, 전보험사명, 할인할증, 모집사용인코드, 모집사원코드
			, 처리구분, 처리사유, 구분, 배서여부, 계속보험료여부,보험종목
			, 등록사원코드, 수정사원코드)
            select *, @등록사원코드, @등록사원코드 from #tmp_공통처리_1 a 
		    union
		    select * , @등록사원코드, @등록사원코드 from #tmp_공통처리_2

	   

	insert into 계약_자동차신계약업로드(업적년월, 보험사코드, 증권번호, 영수일자, 일련번호
			, 처리일자, 보험개시일자, 보험종기일자, 상품코드, 상품명, 나눔특약, 물건구분
			, 피보험자, 피보험자주민번호, 계약자, 계약자주민번호, 차량번호, 차량종류
			, 보험료, 책임보험료, 임의보험료, 비례수수료, 성과수수료, 수수료합계
			, 마일리지, 배서구분코드, 배서구분, 계약구분, 세부구분, 인수구분, 수수료차등, 결제방법, 납입방법, 영수구분
			, 납입회차, 전보험사명, 할인할증, 모집사용인코드, 모집사원코드
			, 처리구분, 처리사유, 구분, 배서여부, 계속보험료여부, 보험종목
			, 등록사원코드, 수정사원코드)
	select	업적년월, 보험사코드, 증권번호, 영수일자, 일련번호
			, 처리일자, 보험개시일자, 보험종기일자, 상품코드, 상품명, 나눔특약, 물건구분
			, 피보험자, 피보험자주민번호, 계약자, 계약자주민번호, 차량번호, 차량종류
			, 보험료, 책임보험료, 임의보험료, 비례수수료, 성과수수료, 수수료합계
			, 마일리지, 배서구분코드, 배서구분, 계약구분, 세부구분, 인수구분, 수수료차등, 결제방법, 납입방법, 영수구분
			, 납입회차, 전보험사명, 할인할증, 모집사용인코드, 모집사원코드
			, 처리구분, 처리사유, '실적', 배서여부, 계속보험료여부, 보험종목
			 , @등록사원코드, @등록사원코드
	from	#tmp_중복_공동 a
	where not exists(select 'x' from 계약_자동차신계약업로드 where 업적년월 = a.업적년월 and 보험사코드 = a.보험사코드 and 증권번호 = a.증권번호  )
	order by 일련번호

	insert into 계약_자동차신계약업로드(업적년월, 보험사코드, 증권번호, 영수일자, 일련번호
			, 처리일자, 보험개시일자, 보험종기일자, 상품코드, 상품명, 나눔특약, 물건구분
			, 피보험자, 피보험자주민번호, 계약자, 계약자주민번호, 차량번호, 차량종류
			, 보험료, 책임보험료, 임의보험료, 비례수수료, 성과수수료, 수수료합계
			, 마일리지, 배서구분코드, 배서구분, 계약구분, 세부구분, 인수구분, 수수료차등, 결제방법, 납입방법, 영수구분
			, 납입회차, 전보험사명, 할인할증, 모집사용인코드, 모집사원코드
			, 처리구분, 처리사유, 구분, 배서여부, 계속보험료여부, 보험종목
			, 등록사원코드, 수정사원코드)
	select	업적년월, 보험사코드, 증권번호, 영수일자, 일련번호
			, 처리일자, 보험개시일자, 보험종기일자, 상품코드, 상품명, 나눔특약, 물건구분
			, 피보험자, 피보험자주민번호, 계약자, 계약자주민번호, 차량번호, 차량종류
			, 보험료, 책임보험료, 임의보험료, 비례수수료, 성과수수료, 수수료합계
			, 마일리지, 배서구분코드, 배서구분, 계약구분, 세부구분, 인수구분, 수수료차등, 결제방법, 납입방법, 영수구분
			, 납입회차, 전보험사명, 할인할증, 모집사용인코드, 모집사원코드
			, 처리구분, 처리사유, '실적', 배서여부, 계속보험료여부, 보험종목
			 , @등록사원코드, @등록사원코드
	from	#tmp_중복_공동제외 a
	where not exists(select 'x' from 계약_자동차신계약업로드 where 업적년월 = a.업적년월 and 보험사코드 = a.보험사코드 and 증권번호 = a.증권번호  )
	order by 일련번호

	-- 계약 업로드 테이블에 Insert (나머지..)
	insert into 계약_자동차신계약업로드(업적년월, 보험사코드, 증권번호, 영수일자, 일련번호
			, 처리일자, 보험개시일자, 보험종기일자, 상품코드, 상품명, 나눔특약, 물건구분
			, 피보험자, 피보험자주민번호, 계약자, 계약자주민번호, 차량번호, 차량종류
			, 보험료, 책임보험료, 임의보험료, 비례수수료, 성과수수료, 수수료합계
			, 마일리지, 배서구분코드, 배서구분, 계약구분, 세부구분, 인수구분, 수수료차등, 결제방법, 납입방법, 영수구분
			, 납입회차, 전보험사명, 할인할증, 모집사용인코드, 모집사원코드
			, 처리구분, 처리사유, 구분, 배서여부, 계속보험료여부,보험종목
			, 등록사원코드, 수정사원코드)
	select	업적년월, 보험사코드, 증권번호, 영수일자, 일련번호
			, 처리일자, 보험개시일자, 보험종기일자, 상품코드, 상품명, 나눔특약, 물건구분
			, 피보험자, 피보험자주민번호, 계약자, 계약자주민번호, 차량번호, 차량종류
			, 보험료, 책임보험료, 임의보험료, 비례수수료, 성과수수료, 수수료합계
			, 마일리지, 배서구분코드, 배서구분, 계약구분, 세부구분, 인수구분, 수수료차등, 결제방법, 납입방법, 영수구분
			, 납입회차, 전보험사명, 할인할증, 모집사용인코드, 모집사원코드
			, 처리구분, 처리사유, '실적', 배서여부, 계속보험료여부,보험종목
			, @등록사원코드, @등록사원코드
	from	#계약_자동차신계약업로드_GRP a
	where not exists(select 'x' from 계약_자동차신계약업로드 where 업적년월 = a.업적년월 and 보험사코드 = a.보험사코드 and 증권번호 = a.증권번호 and 영수일자 = a.영수일자 and 배서구분 = a.배서구분)
	order by 일련번호

		-- 에러처리구분 Update
		update	a
		set		처리구분	= b.처리구분
				, 처리사유	= b.처리사유
		from	#계약_자동차신계약업로드_GRP as a
				inner join #KB손보_자동차신계약_중복 as b
				on a.업적년월 = b.업적년월
				and a.보험사코드 = b.보험사코드
				and a.증권번호 = b.증권번호
				and a.영수일자 = b.영수일자
				and a.영수구분 = b.영수구분
				and a.계약구분 = b.계약구분
				and a.배서구분코드 = b.배서구분코드
				and a.보험개시일자 = b.보험개시일자
				and a.보험종기일자 = b.보험종기일자
           -- 증번, 영수일자,계약구분 3건이상시 에러처리.

		   update	a
			set		처리구분	= b.처리구분
					, 처리사유	= b.처리사유
			from	#계약_자동차신계약업로드_GRP as a
					inner join #KB손보_자동차신계약_중복3 as b
					on a.업적년월 = b.업적년월
					and a.보험사코드 = b.보험사코드
					and a.증권번호 = b.증권번호
					and a.영수일자 = b.영수일자 
					and a.계약구분 = b.계약구분 


		-- 에러 처리건들 다시 '정상'으로 Update 될 수 있게 처리
		update	a
		set		처리구분	= b.처리구분
				, 처리사유	= b.처리사유
		from	계약_자동차신계약업로드 as a
				inner join #계약_자동차신계약업로드_GRP as b
				on a.업적년월 = b.업적년월
				and a.보험사코드 = b.보험사코드
				and a.증권번호 = b.증권번호
				and a.영수일자 = b.영수일자
				and a.영수구분 = b.영수구분
				and a.계약구분 = b.계약구분
				and a.배서구분코드 = b.배서구분코드
				and a.보험개시일자 = b.보험개시일자
				and a.보험종기일자 = b.보험종기일자

		-- Update 매칭 처리한 건 삭제
		delete	a
		from	#계약_자동차신계약업로드_GRP as a
				inner join 계약_자동차신계약업로드 as b
				on a.업적년월 = b.업적년월
				and a.보험사코드 = b.보험사코드
				and a.증권번호 = b.증권번호
				and a.영수일자 = b.영수일자
				and a.영수구분 = b.영수구분
				and a.계약구분 = b.계약구분
				and a.배서구분코드 = b.배서구분코드
				and a.보험개시일자 = b.보험개시일자
				and a.보험종기일자 = b.보험종기일자

		-- 에러로 판명된건, 합산처리 안하고, 개별건에, 에러처리로 반영할것.
		update a set 처리구분='에러' , 처리사유='에러처리1' from #계약_자동차신계약업로드_GRP a 
		      where 증권번호 in ( select 증권번호 from #KB손보_자동차신계약_중복 where 처리구분 ='에러')
	
		update a set 처리구분='에러' , 처리사유='에러처리2' from #계약_자동차신계약업로드_GRP a 
		      where 증권번호 in ( select 증권번호 from #KB손보_자동차신계약_중복3 where 처리구분 ='에러')

	end -- end of if @보험사코드 : 'ISR201'




	-- 동부화재
	if @보험사코드 = 'ISR202'
	begin
		-- 대상 계약 기본 집계
		insert into #계약_자동차신계약업로드(업적년월, 보험사코드, 증권번호, 영수일자, 일련번호
				, 처리일자, 보험개시일자, 상품명, 물건구분, 계약자, 차량번호
				, 보험료, 책임보험료, 임의보험료
				, 계약구분, 세부구분, 납입방법, 납입회차
				, 모집사용인코드, 모집사원코드
				, 배서여부, 계속보험료여부,보험종목)
		select	업적년월, a.보험사코드, 증권번호, 영수일자, a.일련번호
				, 입력일자, 보험개시일자, 상품명

				/* 물건구분 */
				, case	when 상품명 in ('개인용공동', '업무용공동', '영업용공동', '이륜차공동')
						then
							'공동물건'
						else
							'일반물건'
						end as 물건구분

				, 계약자명, 차량번호
				, 보험료

				/* 책임보험료 */
				-- 세부구분이 '책임'이 포함된 보험료
				, case	when 세부구분 like '%책임%'
						then	
							보험료
						else
							0
						end as 책임보험료

				/* 임의보험료 */
				-- 세부구분이 '임의'가 포함되었거나, '자동차공동인수'인 보험료
				, case	when (replace(세부구분, ' ', '') = '자동차공동인수' or 세부구분 like '%임의%')
						then
							보험료
						else
							0
						end as 임의보험료

				/* 계약구분 */
				, case	when 상태 in ('추징', '추징/이체', '취소/환급', '취소/환급/이체', '해지', '해지/이체')
						then
							'배서'
						when 회차 >= 2 or 상태 = '계속' or 세부구분 like '%임의분할%'
						then
							'유지'
						else
							''
						end as 계약구분
				
				, 세부구분
				,case	when isnull(납입방법,'') =''	--보종없음
						then ''
						when CHARINDEX('일시납',납입방법) > 0	
						then '0'
						when CHARINDEX('2회분납',납입방법) > 0	
						then '2'
						when CHARINDEX('4회분납',납입방법) > 0	
						then '4'
						when CHARINDEX('6회분납',납입방법) > 0	
						then '6'
						when CHARINDEX('연속2회납',납입방법) > 0	
						then '2'
						when CHARINDEX('연속3회납',납입방법) > 0	
						then '3'
						when CHARINDEX('연속4회납',납입방법) > 0	
						then '4'
						when CHARINDEX('연속5회납',납입방법) > 0	
						then '5'
						when CHARINDEX('연속6회납',납입방법) > 0	
						then '6'
						when CHARINDEX('연속10회납',납입방법) > 0	
						then '10'
						when CHARINDEX('연속11회납',납입방법) > 0	
						then '11'
						when CHARINDEX('비연속2회',납입방법) > 0	
						then '1'
						when CHARINDEX('비연속4회',납입방법) > 0	
						then '24'
						when CHARINDEX('비연속6회',납입방법) > 0	
						then '26'
						else 
							 '0'
						end	as 납입방법

				, 회차 as 납입회차
				, a.사용인코드 as 모집사용인코드, isnull(jc2.사원코드, '203739') as 모집사원코드

				/* 배서여부 표시 */
				, case	when isnull(보험료, 0) < 0 or 상태 not in ('계속', '정상', '정상/이체')
						then
							'Y'
						else
							'N'
						end as 배서여부

				/* 계속보험료여부 표시 */
				, case	when 세부구분 = '자동차임의분할' or 회차 >= 2
						then
							'Y'
						else
							'N'
						end as 계속보험료여부

				,case	when isnull(상품명,'') =''	--보종없음
						then ''
						when CHARINDEX('개인용',상품명) > 0	
						then 'G'
						when CHARINDEX('업무용',상품명) > 0	
						then 'U'
						when CHARINDEX('영업용',상품명) > 0	
						then 'Y'
						when CHARINDEX('이륜차',상품명) > 0	
						then 'E'
						else 
							 'Z'
						end	as 보험종목
												
		from	계약_자동차신계약_동부화재 as a (nolock)
				left outer join 사원_사용인코드 as jc2 (nolock)
				on a.보험사코드 = jc2.보험사코드
				and a.사용인코드 = jc2.사용인코드
		where	업적년월		= @업적년월
		and		a.보험사코드	= @보험사코드
		and		a.등록사원코드	= @등록사원코드
		order by a.일련번호


		-- 그룹 집계
		insert into #계약_자동차신계약업로드_GRP(업적년월, 보험사코드, 증권번호, 영수일자, 일련번호
				, 처리일자, 보험개시일자, 상품명, 물건구분, 계약자, 차량번호
				, 보험료, 책임보험료, 임의보험료
				, 계약구분, 세부구분, 납입방법, 납입회차
				, 모집사용인코드, 모집사원코드
				, 배서여부, 계속보험료여부, 보험종목)
		select	업적년월, 보험사코드, 증권번호, 영수일자, 0 as 일련번호
				, '' as 처리일자, 보험개시일자, '' as 상품명, '' as 물건구분, '' as 계약자, '' as 차량번호
				, sum(보험료) as 보험료, sum(책임보험료) as 책임보험료, sum(임의보험료) as 임의보험료
				, 계약구분, '' as 세부구분, '' as 납입방법, 납입회차
				, '' as 모집사용인코드, '' as 모집사원코드
				, '' as 배서여부, '' as 계속보험료여부, '' as 보험종목
		from	#계약_자동차신계약업로드
		group by 업적년월, 보험사코드, 증권번호, 영수일자, 보험개시일자, 납입회차, 계약구분

		-- 그룹 집계 Update
		update	a
		set		일련번호			= b.일련번호
				, 처리일자			= b.처리일자
				, 보험개시일자		= b.보험개시일자
				, 상품명			= b.상품명
				, 물건구분			= b.물건구분
				, 계약자			= b.계약자
				, 차량번호			= b.차량번호
				, 세부구분			= b.세부구분
				, 납입방법			= b.납입방법
				, 모집사용인코드	= b.모집사용인코드
				, 모집사원코드		= b.모집사원코드

				/* 배서여부 다시 설정 */
				-- 배서여부 'N', 계속보험료여부 'N'이면서 보험료가 10000원 이하인 경우 배서여부 'Y' 처리
				, 배서여부			= case	when b.배서여부 = 'N' and b.계속보험료여부 = 'N' and b.보험료 <= 10000
											then
												'Y'
											else
												b.배서여부
											end

				, 계속보험료여부	= b.계속보험료여부
		from	#계약_자동차신계약업로드_GRP as a
				inner join #계약_자동차신계약업로드 as b
				on a.업적년월 = b.업적년월
				and a.보험사코드 = b.보험사코드
				and a.증권번호 = b.증권번호
				and a.영수일자 = b.영수일자
				and a.보험개시일자 = b.보험개시일자
				and a.납입회차 = b.납입회차
				and a.계약구분 = b.계약구분
				and b.일련번호 = (
					select	max(일련번호)
					from	#계약_자동차신계약업로드
					where	업적년월 = b.업적년월
					and		보험사코드 = b.보험사코드
					and		증권번호 = b.증권번호
					and		영수일자 = b.영수일자
					and		보험개시일자 = b.보험개시일자
					and		납입회차 = b.납입회차
					and		계약구분 = b.계약구분
				)


		-- 에러 판별 위한 데이터 그룹 집계
		/*
			동일 증권번호, 영수일자(영수일), 보험개시일자(개시일), 세부구분, 납입회차(회차), 계약구분(상태), 보험료가
			2건 이상인 경우 '에러'로 처리
		*/
		select	업적년월, 보험사코드, 증권번호, 영수일자, 보험개시일자, 세부구분, 납입회차, 계약구분, 보험료
				, case when count(*) > 1 then '에러'		else '정상'	end as 처리구분
				, case when count(*) > 1 then '중복계약'	else ''		end as 처리사유
		into	#동부화재_자동차신계약_중복
		from	#계약_자동차신계약업로드_GRP
		group by 업적년월, 보험사코드, 증권번호, 영수일자, 보험개시일자, 세부구분, 납입회차, 계약구분, 보험료

		-- 에러처리구분 Update
		update	a
		set		처리구분	= b.처리구분
				, 처리사유	= b.처리사유
		from	#계약_자동차신계약업로드_GRP as a
				inner join #동부화재_자동차신계약_중복 as b
				on a.업적년월 = b.업적년월
				and a.보험사코드 = b.보험사코드
				and a.증권번호 = b.증권번호
				and a.영수일자 = b.영수일자
				and a.보험개시일자 = b.보험개시일자
				and a.세부구분 = b.세부구분
				and a.납입회차 = b.납입회차
				and a.계약구분 = b.계약구분


		-- 에러 처리건들 다시 '정상'으로 Update 될 수 있게 처리
		update	a
		set		처리구분	= b.처리구분
				, 처리사유	= b.처리사유
		from	계약_자동차신계약업로드 as a
				inner join #계약_자동차신계약업로드_GRP as b
				on a.업적년월 = b.업적년월
				and a.보험사코드 = b.보험사코드
				and a.증권번호 = b.증권번호
				and a.영수일자 = b.영수일자
				and a.보험개시일자 = b.보험개시일자
				and a.세부구분 = b.세부구분
				and a.납입회차 = b.납입회차
				and a.계약구분 = b.계약구분

		-- Update 매칭 처리한 건 삭제
		delete	a
		from	#계약_자동차신계약업로드_GRP as a
				inner join 계약_자동차신계약업로드 as b
				on a.업적년월 = b.업적년월
				and a.보험사코드 = b.보험사코드
				and a.증권번호 = b.증권번호
				and a.영수일자 = b.영수일자
				and a.보험개시일자 = b.보험개시일자
				and a.세부구분 = b.세부구분
				and a.납입회차 = b.납입회차
				and a.계약구분 = b.계약구분
	end -- end of if @보험사코드 : 'ISR202'

	-- 메리츠화재
	if @보험사코드 = 'ISR205'
	begin
		-- 대상 계약 기본 집계
		insert into #계약_자동차신계약업로드(업적년월, 보험사코드, 증권번호, 영수일자, 일련번호, 상품명 
				, 계약자, 차량번호, 처리일자, 보험료, 인수구분, 계약구분, 결제방법, 납입방법, 납입회차
				, 모집사용인코드, 모집사원코드
				, 배서여부, 계속보험료여부, 보험종목)
		select	업적년월, a.보험사코드, 증권번호, 영수일자, a.일련번호, 상품명
				, 계약자명, 차량번호, 입력일 as 처리일자, 보험료, isnull(리스크등급, '') as 인수구분
				
				/* 계약구분 */
				, case	when 영수 in ('배서', '취소')
						then
							'배서'
						when 횟수 >= 2 or 영수 = '분납'
						then
							'유지'
						else
							''
						end as 계약구분

				, isnull(수금방법, '') as 결제방법
				, case	when isnull(납입주기, '')  =''
						then ''
						when CHARINDEX('일시납',납입주기) > 0	
						then '0'
						when CHARINDEX('2회납',납입주기) > 0	
						then '2'
						when CHARINDEX('3회납',납입주기) > 0	
						then '3'
						when CHARINDEX('4회납',납입주기) > 0	
						then '4'
						when CHARINDEX('5회납',납입주기) > 0	
						then '5'
						when CHARINDEX('6회납',납입주기) > 0	
						then '6'
						when CHARINDEX('10회납',납입주기) > 0	
						then '10'
						when CHARINDEX('11회납',납입주기) > 0	
						then '11'
						when CHARINDEX('비연속2회',납입주기) > 0	
						then '1'
						when CHARINDEX('비연속4회',납입주기) > 0	
						then '24'
						else 
							 ''				
						end
						as 납입방법

				, 횟수 as 납입회차
				, a.사용인코드 as 모집사용인코드, isnull(jc2.사원코드, '203739') as 모집사원코드

				/* 배서여부 표시 */
				, case	when isnull(보험료, 0) < 0 or 영수 in ('배서', '취소')
						then
							'Y'
						else
							'N'
						end as 배서여부

				/* 계속보험료여부 표시 */
				, case	when isnull(영수, '') = '분납' or 횟수 >= 2 then 'Y' else 'N' end as 계속보험료여부
				, case	when isnull(상품명,'') =''	--보종없음
						then ''
						when CHARINDEX('개인용',상품명) > 0	
						then 'G'
						when CHARINDEX('업무용',상품명) > 0	
						then 'U'
						when CHARINDEX('영업용',상품명) > 0	
						then 'Y'
						when CHARINDEX('이륜',상품명) > 0	
						then 'E'
						else 
							 'Z'
						end	as 보험종목

		from	계약_자동차신계약_메리츠화재 as a (nolock)
				left outer join 사원_사용인코드 as jc2 (nolock)
				on a.보험사코드 = jc2.보험사코드
				and a.사용인코드 = jc2.사용인코드
		where	업적년월		= @업적년월
		and		a.보험사코드	= @보험사코드
		and		a.등록사원코드	= @등록사원코드
		order by a.일련번호


		-- 그룹 집계(특별히 합산하는 게 없으므로, 그냥 Insert)
		insert into #계약_자동차신계약업로드_GRP(업적년월, 보험사코드, 증권번호, 영수일자, 일련번호,상품명
				, 계약자, 차량번호, 처리일자, 보험료, 인수구분, 계약구분, 결제방법, 납입방법, 납입회차
				, 모집사용인코드, 모집사원코드
				, 배서여부, 계속보험료여부,보험종목)
		select	업적년월, 보험사코드, 증권번호, 영수일자, 일련번호,상품명
				, 계약자, 차량번호, 처리일자, 보험료, 인수구분, 계약구분, 결제방법, 납입방법, 납입회차
				, 모집사용인코드, 모집사원코드, 보험종목
				
				/* 배서여부 다시 설정 */
				-- 배서여부 'N', 계속보험료여부 'N'이면서 보험료가 20000원 이하인 경우 배서여부 'Y' 처리
				, case	when 배서여부 = 'N' and 계속보험료여부 = 'N' and 보험료 <= 20000
						then
							'Y'
						else
							배서여부
						end as 배서여부
				
				, 계속보험료여부
		from	#계약_자동차신계약업로드


		-- 에러 판별 위한 데이터 그룹 집계
		/*
			동일 증권번호, 영수일자(일자), 납입방법(납입주기), 납입회차(횟수), 계약구분(영수), 보험료가
			2건 이상인 경우 '에러'로 처리
		*/
		select	업적년월, 보험사코드, 증권번호, 영수일자, 납입방법, 납입회차, 계약구분, 보험료
				, case when count(*) > 1 then '에러'		else '정상'	end as 처리구분
				, case when count(*) > 1 then '중복계약'	else ''		end as 처리사유
		into	#메리츠화재_자동차신계약_중복
		from	#계약_자동차신계약업로드_GRP
		group by 업적년월, 보험사코드, 증권번호, 영수일자, 납입방법, 납입회차, 계약구분, 보험료

		-- 에러처리구분 Update
		update	a
		set		처리구분	= b.처리구분
				, 처리사유	= b.처리사유
		from	#계약_자동차신계약업로드_GRP as a
				inner join #메리츠화재_자동차신계약_중복 as b
				on a.업적년월 = b.업적년월
				and a.보험사코드 = b.보험사코드
				and a.증권번호 = b.증권번호
				and a.영수일자 = b.영수일자
				and a.납입방법 = b.납입방법
				and a.납입회차 = b.납입회차
				and a.계약구분 = b.계약구분


		-- 에러 처리건들 다시 '정상'으로 Update 될 수 있게 처리
		update	a
		set		처리구분	= b.처리구분
				, 처리사유	= b.처리사유
		from	계약_자동차신계약업로드 as a
				inner join #계약_자동차신계약업로드_GRP as b
				on a.업적년월 = b.업적년월
				and a.보험사코드 = b.보험사코드
				and a.증권번호 = b.증권번호
				and a.영수일자 = b.영수일자
				and a.납입방법 = b.납입방법
				and a.납입회차 = b.납입회차
				and a.계약구분 = b.계약구분

		-- Update 매칭 처리한 건 삭제
		delete	a
		from	#계약_자동차신계약업로드_GRP as a
				inner join 계약_자동차신계약업로드 as b
				on a.업적년월 = b.업적년월
				and a.보험사코드 = b.보험사코드
				and a.증권번호 = b.증권번호
				and a.영수일자 = b.영수일자
				and a.납입방법 = b.납입방법
				and a.납입회차 = b.납입회차
				and a.계약구분 = b.계약구분
	end -- end of if @보험사코드 : 'ISR205'

	-- 한화손보
	if @보험사코드 = 'ISR206'
	begin
		-- 대상 계약 기본 집계
		insert into #계약_자동차신계약업로드(업적년월, 보험사코드, 증권번호, 영수일자, 일련번호
				, 보험개시일자, 보험종기일자
				, 상품명, 나눔특약, 피보험자, 차량번호, 비례수수료, 보험료
				, 물건구분, 마일리지, 계약구분, 수수료차등
				, 결제방법, 납입회차, 할인할증
				, 모집사용인코드, 모집사원코드
				, 배서여부, 계속보험료여부, 보험종목)
		select	업적년월, a.보험사코드, 증권번호, 영수일자, a.일련번호
				, left(replace(보험기간, '.', ''), 8) as 보험개시일자, right(replace(보험기간, '.', ''), 8) as 보험종기일자
				, 보험상품, isnull(플랜형, '') as 나눔특약, 피보험자명, 차량번호, 비례소득 as 비례수수료, 보험료
				, isnull(물건구분, '') as 물건구분, isnull(마일리지특약, '') as 마일리지, isnull(발생구분, '') as 계약구분, isnull(자율여부, '') as 수수료차등
				, isnull(금종구분, '') as 결제방법, 납입회차, 표준율 as 할인할증
				, a.사용인코드 as 모집사용인코드, isnull(jc2.사원코드, '203739') as 모집사원코드

				/* 배서여부 표시 */
				, case	when isnull(보험료, 0) < 0 or 발생구분 in ('추징', '환급', '취소')
						then 'Y'
						else 'N'
						end as 배서여부

				/* 계속보험료여부 표시 */
				, case	when 납입회차 >= 2 then 'Y' else 'N' end as 계속보험료여부
				, case	when isnull(보험상품,'') =''	--보종없음
						then ''
						when CHARINDEX('개인용',보험상품) > 0	
						then 'G'
						when CHARINDEX('업무용',보험상품) > 0	
						then 'U'
						when CHARINDEX('영업용',보험상품) > 0	
						then 'Y'
						when CHARINDEX('이륜',보험상품) > 0	
						then 'E'
						else 
							 'Z'
						end	as 보험종목

		from	계약_자동차신계약_한화손보 as a (nolock)
				left outer join 사원_사용인코드 as jc2 (nolock)
				on a.보험사코드 = jc2.보험사코드
				and a.사용인코드 = jc2.사용인코드
		where	업적년월		= @업적년월
		and		a.보험사코드	= @보험사코드
		and		a.등록사원코드	= @등록사원코드
		order by a.일련번호


		-- 그룹 집계(특별히 합산하는 게 없으므로, 그냥 Insert)
		insert into #계약_자동차신계약업로드_GRP(업적년월, 보험사코드, 증권번호, 영수일자, 일련번호
				, 보험개시일자, 보험종기일자
				, 상품명, 나눔특약, 피보험자, 차량번호, 비례수수료, 보험료
				, 물건구분, 마일리지, 계약구분, 수수료차등
				, 결제방법, 납입회차, 할인할증
				, 모집사용인코드, 모집사원코드
				, 배서여부, 계속보험료여부, 보험종목)
		select	업적년월, 보험사코드, 증권번호, 영수일자, 일련번호
				, 보험개시일자, 보험종기일자
				, 상품명, 나눔특약, 피보험자, 차량번호, 비례수수료, 보험료
				, 물건구분, 마일리지, 계약구분, 수수료차등
				, 결제방법, 납입회차, 할인할증
				, 모집사용인코드, 모집사원코드
				
				/* 배서여부 다시 설정 */
				-- 배서여부 'N', 계속보험료여부 'N'이면서 보험료가 20000원 이하인 경우 배서여부 'Y' 처리
				, case	when 배서여부 = 'N' and 계속보험료여부 = 'N' and 보험료 <= 20000
						then
							'Y'
						else
							배서여부
						end as 배서여부
				
				, 계속보험료여부
				, 보험종목
		from	#계약_자동차신계약업로드


		/*
			동일 증권번호, 영수일자, 납입회차, 계약구분(발생구분), 보험개시일(보험기간), 보험종기일(보험기간)이
			2건 이상인 경우 '에러'로 처리
		*/
		select	업적년월, 보험사코드, 증권번호, 영수일자, 납입회차, 계약구분, 보험개시일자, 보험종기일자
				, case when count(*) > 1 then '에러'		else '정상'	end as 처리구분
				, case when count(*) > 1 then '중복계약'	else ''		end as 처리사유
		into	#한화손보_자동차신계약_중복
		from	#계약_자동차신계약업로드_GRP
		group by 업적년월, 보험사코드, 증권번호, 영수일자, 납입회차, 계약구분, 보험개시일자, 보험종기일자

		-- 에러처리구분 Update
		update	a
		set		처리구분	= b.처리구분
				, 처리사유	= b.처리사유
		from	#계약_자동차신계약업로드_GRP as a
				inner join #한화손보_자동차신계약_중복 as b
				on a.업적년월 = b.업적년월
				and a.보험사코드 = b.보험사코드
				and a.증권번호 = b.증권번호
				and a.영수일자 = b.영수일자
				and a.납입회차 = b.납입회차
				and a.계약구분 = b.계약구분
				and a.보험개시일자 = b.보험개시일자
				and a.보험종기일자 = b.보험종기일자


		-- 에러 처리건들 다시 '정상'으로 Update 될 수 있게 처리
		update	a
		set		처리구분	= b.처리구분
				, 처리사유	= b.처리사유
		from	계약_자동차신계약업로드 as a
				inner join #계약_자동차신계약업로드_GRP as b
				on a.업적년월 = b.업적년월
				and a.보험사코드 = b.보험사코드
				and a.증권번호 = b.증권번호
				and a.영수일자 = b.영수일자
				and a.납입회차 = b.납입회차
				and a.계약구분 = b.계약구분
				and a.보험개시일자 = b.보험개시일자
				and a.보험종기일자 = b.보험종기일자

		-- Update 매칭 처리한 건 삭제
		delete	a
		from	#계약_자동차신계약업로드_GRP as a
				inner join 계약_자동차신계약업로드 as b
				on a.업적년월 = b.업적년월
				and a.보험사코드 = b.보험사코드
				and a.증권번호 = b.증권번호
				and a.영수일자 = b.영수일자
				and a.납입회차 = b.납입회차
				and a.계약구분 = b.계약구분
				and a.보험개시일자 = b.보험개시일자
				and a.보험종기일자 = b.보험종기일자
	end

	-- 현대해상
	if @보험사코드 = 'ISR207'
	begin
		-- 대상 계약 기본 집계
		insert into #계약_자동차신계약업로드(업적년월, 보험사코드, 증권번호, 영수일자, 일련번호
				, 처리일자, 보험개시일자, 보험종기일자, 상품코드, 상품명
				, 피보험자, 계약자, 차량번호, 물건구분, 보험료
				, 배서구분, 인수구분, 영수구분, 배서구분코드
				, 결제방법, 납입방법, 전보험사명, 할인할증
				, 모집사용인코드, 모집사원코드
				, 배서여부, 계속보험료여부,보험종목)
		select	업적년월, a.보험사코드, 증권번호, 영수일자, a.일련번호
				, 입력일자 as 처리일자, 보험개시일자, 만기일자, isnull(보종코드, '') as 상품코드, isnull(보종명, '') as 상품명
				, 피보험자명, 계약자명, 차량번호
				
				/* 물건구분 */
				-- 보종코드가 '5102', '5202', '5302'인 경우 '공동인수'로 표시
				, case	when 보종코드 in ('5102', '5202', '5302') then '공동인수'
						else ''
						end as 물건구분

				/* 보험료 */
				-- 계약구분이 '공동인수'인 공동인수보험료
				, case	when 계약구분 = '공동인수' then 공동인수보험료 else 보험료 end as 보험료

				/* 배서구분 */
				-- 배서구분코드가 10 : '추징', 20 : '환급', 22 : '일부담보해지', 24 : '취소', 40 : '해지'
				, case	배서구분코드	when '10' then '추징'
										when '20' then '환급'
										when '22' then '일부담보해지'
										when '24' then '취소'
										when '40' then '해지'
						else ''
						end as 배서구분

				, isnull(지역구분, '') as 인수구분, isnull(유입방법, '') as 영수구분, isnull(배서구분코드, '') as 배서구분코드
				, isnull(수납방법, '') as 결제방법
				, case	when isnull(납입방법, '')  =''
						then ''
						when CHARINDEX('일시납',납입방법) > 0	
						then '0'
						when CHARINDEX('2회납',납입방법) > 0	
						then '2'
						when CHARINDEX('3회납',납입방법) > 0	
						then '3'
						when CHARINDEX('4회납',납입방법) > 0	
						then '4'
						when CHARINDEX('5회납',납입방법) > 0	
						then '5'
						when CHARINDEX('6회납',납입방법) > 0	
						then '6'
						when CHARINDEX('10회납',납입방법) > 0	
						then '10'
						when CHARINDEX('11회납',납입방법) > 0	
						then '11'
						when CHARINDEX('비연속2회',납입방법) > 0	
						then '1'
						when CHARINDEX('비연속4회',납입방법) > 0	
						then '24'
						else 
							 ''				
						end
						as 납입방법

				/* 전보험사명 */
				, case	전가입사	when '1'	then '메리츠'
									when '2'	then '한화'
									when '3'	then '롯데'
									when '4'	then 'MG'
									when '5'	then '흥국'
									when '8'	then '삼성'
									when '9'	then '현대'
									when '10'	then 'KB'
									when '13'	then '동부'
									when '41'	then 'AXA'
									when '42'	then 'THE-K'
									when '45'	then 'HID'
						else ''
						end as 전보험사명
				
				, 할인할증
				, a.사용인코드 as 모집사용인코드, isnull(jc2.사원코드, '203739') as 모집사원코드

				/* 배서여부 표시 */
				, case	when (case when 계약구분 = '공동인수' then 공동인수보험료 else 보험료 end) < 0 or 배서구분코드 in ('10', '20', '22', '24', '40')
						then 'Y'
						else 'N'
						end as 배서여부

				/* 계속보험료여부 표시 */
				, case	when 유입방법 = '분납' or 수납방법 = '지로' then 'Y' else 'N' end as 계속보험료여부
				, case	when isnull(보종명,'') =''	--보종없음
						then ''
						when CHARINDEX('개인용',보종명) > 0	
						then 'G'
						when CHARINDEX('업무용',보종명) > 0	
						then 'U'
						when CHARINDEX('영업용',보종명) > 0	
						then 'Y'
						when CHARINDEX('이륜차',보종명) > 0	
						then 'E'
						else 
							 'Z'
						end	as 보험종목

		from	계약_자동차신계약_현대해상 as a (nolock)
				left outer join 사원_사용인코드 as jc2 (nolock)
				on a.보험사코드 = jc2.보험사코드
				and a.사용인코드 = jc2.사용인코드
		where	업적년월		= @업적년월
		and		a.보험사코드	= @보험사코드
		and		a.등록사원코드	= @등록사원코드
		order by a.일련번호


		-- 그룹 집계
		insert into #계약_자동차신계약업로드_GRP(업적년월, 보험사코드, 증권번호, 영수일자, 일련번호
				, 처리일자, 보험개시일자, 보험종기일자, 상품코드, 상품명
				, 피보험자, 계약자, 차량번호, 물건구분, 보험료
				, 배서구분, 인수구분, 영수구분, 배서구분코드
				, 결제방법, 납입방법, 전보험사명, 할인할증
				, 모집사용인코드, 모집사원코드
				, 배서여부, 계속보험료여부, 보험종목)
		select	업적년월, 보험사코드, 증권번호, 영수일자, 0 as 일련번호
				, '' as 처리일자, 보험개시일자, 보험종기일자, '' as 상품코드, '' as 상품명
				, '' as 피보험자, '' as 계약자, '' as 차량번호, '' as 물건구분, sum(보험료) as 보험료
				, '' as 배서구분, '' as 인수구분, '' as 영수구분, 배서구분코드
				, '' as 결제방법, '' as 납입방법, '' as 전보험사명, 0.000 as 할인할증
				, '' as 모집사용인코드, '' as 모집사원코드
				, '' as 배서여부, '' as 계속보험료여부, '' as 보험종목
		from	#계약_자동차신계약업로드
		group by 업적년월, 보험사코드, 증권번호, 영수일자, 보험개시일자, 보험종기일자, 배서구분코드

		-- 그룹 집계 Update
		update	a
		set		일련번호			= b.일련번호
				, 처리일자			= b.처리일자
				, 상품코드			= b.상품코드
				, 상품명			= b.상품명
				, 피보험자			= b.피보험자
				, 계약자			= b.계약자
				, 차량번호			= b.차량번호
				, 물건구분			= b.물건구분
				, 배서구분			= b.배서구분
				, 인수구분			= b.인수구분
				, 영수구분			= b.영수구분
				, 결제방법			= b.결제방법
				, 납입방법			= b.납입방법
				, 전보험사명		= b.전보험사명
				, 할인할증			= b.할인할증
				, 모집사용인코드	= b.모집사용인코드
				, 모집사원코드		= b.모집사원코드

				/* 배서여부 다시 설정 */
				-- 배서여부 'N', 계속보험료여부 'N'이면서 보험료가 10000원 이하인 경우 배서여부 'Y' 처리
				, 배서여부			= case	when b.배서여부 = 'N' and b.계속보험료여부 = 'N' and b.보험료 <= 10000
											then
												'Y'
											else
												b.배서여부
											end

				, 계속보험료여부	= b.계속보험료여부
		from	#계약_자동차신계약업로드_GRP as a
				inner join #계약_자동차신계약업로드 as b
				on a.업적년월 = b.업적년월
				and a.보험사코드 = b.보험사코드
				and a.증권번호 = b.증권번호
				and a.영수일자 = b.영수일자
				and a.보험개시일자 = b.보험개시일자
				and a.배서구분코드 = b.배서구분코드
				and b.일련번호 = (
					select	max(일련번호)
					from	#계약_자동차신계약업로드
					where	업적년월 = b.업적년월
					and		보험사코드 = b.보험사코드
					and		증권번호 = b.증권번호
					and		영수일자 = b.영수일자
					and		보험개시일자 = b.보험개시일자
					and		배서구분코드 = b.배서구분코드
				)


		-- 에러 판별 위한 데이터 그룹 집계
		/*
			동일 증권번호, 영수일자(영수일), 보험개시일자(개시일), 배서구분코드, 보험료가
			2건 이상인 경우 '에러'로 처리
		*/
		select	업적년월, 보험사코드, 증권번호, 영수일자, 보험개시일자, 배서구분코드, 보험료
				, case when count(*) > 1 then '에러'		else '정상'	end as 처리구분
				, case when count(*) > 1 then '중복계약'	else ''		end as 처리사유
		into	#현대해상_자동차신계약_중복
		from	#계약_자동차신계약업로드_GRP
		group by 업적년월, 보험사코드, 증권번호, 영수일자, 보험개시일자, 배서구분코드, 보험료

		-- 에러처리구분 Update
		update	a
		set		처리구분	= b.처리구분
				, 처리사유	= b.처리사유
		from	#계약_자동차신계약업로드_GRP as a
				inner join #현대해상_자동차신계약_중복 as b
				on a.업적년월 = b.업적년월
				and a.보험사코드 = b.보험사코드
				and a.증권번호 = b.증권번호
				and a.영수일자 = b.영수일자
				and a.보험개시일자 = b.보험개시일자
				and a.배서구분코드 = b.배서구분코드


		-- 에러 처리건들 다시 '정상'으로 Update 될 수 있게 처리
		update	a
		set		처리구분	= b.처리구분
				, 처리사유	= b.처리사유
		from	계약_자동차신계약업로드 as a
				inner join #계약_자동차신계약업로드_GRP as b
				on a.업적년월 = b.업적년월
				and a.보험사코드 = b.보험사코드
				and a.증권번호 = b.증권번호
				and a.영수일자 = b.영수일자
				and a.보험개시일자 = b.보험개시일자
				and a.배서구분코드 = b.배서구분코드

		-- Update 매칭 처리한 건 삭제
		delete	a
		from	#계약_자동차신계약업로드_GRP as a
				inner join 계약_자동차신계약업로드 as b
				on a.업적년월 = b.업적년월
				and a.보험사코드 = b.보험사코드
				and a.증권번호 = b.증권번호
				and a.영수일자 = b.영수일자
				and a.보험개시일자 = b.보험개시일자
				and a.배서구분코드 = b.배서구분코드
	end -- end of if @보험사코드 : 'ISR207'

	-- 흥국화재
	if @보험사코드 = 'ISR208'
	begin
		-- 대상 계약 기본 집계
		insert into #계약_자동차신계약업로드(업적년월, 보험사코드, 증권번호, 영수일자, 일련번호
				, 상품코드, 상품명, 물건구분, 피보험자, 계약자, 보험료
				, 계약구분, 수수료차등, 납입방법, 납입회차
				, 모집사용인코드, 모집사원코드
				, 배서여부, 계속보험료여부, 보험종목)
		select	업적년월, a.보험사코드, 증권번호, 영수일자, a.일련번호
				, 상품코드, 상품명, 물건구분, 피보험자명, 계약자명, 보험료
				, isnull(상태, '') as 계약구분, isnull(대상, '') as 수수료차등
				, case	when isnull(납입방법, '')  =''
						then ''
						when CHARINDEX('일시납',납입방법) > 0
						then '0'
						when CHARINDEX('2분납',납입방법) > 0
						then '2'
						when CHARINDEX('2회연속',납입방법) > 0
						then '2'
						when CHARINDEX('3분납',납입방법) > 0
						then '3'
						when CHARINDEX('4분납',납입방법) > 0
						then '4'
						when CHARINDEX('5분납',납입방법) > 0
						then '5'
						when CHARINDEX('6분납',납입방법) > 0
						then '6'
						when CHARINDEX('6회연속',납입방법) > 0
						then '6'
						when CHARINDEX('10분납',납입방법) > 0	
						then '10'
						when CHARINDEX('11회',납입방법) > 0	
						then '11'
						when CHARINDEX('비연속2회',납입방법) > 0
						then '1'
						when CHARINDEX('비연속4회',납입방법) > 0
						then '24'
						else 
							 ''				
						end
						as 납입방법

				, 회차 as 납입회차
				, a.사용인코드 as 모집사용인코드, isnull(jc2.사원코드, '203739') as 모집사원코드

				/* 배서여부 표시 */
				, case	when isnull(보험료, 0) < 0 or 회차 = 0 or 상태 in ('만기', '무효', '해지', '오류입금취소')
						then 'Y'
						else 'N'
						end as 배서여부

				/* 계속보험료여부 표시 */
				, case	when 회차 >= 2 then 'Y' else 'N' end as 계속보험료여부
				, case	when isnull(상품명,'') =''	--보종없음
						then ''
						when CHARINDEX('개인용',상품명) > 0	
						then 'G'
						when CHARINDEX('업무용',상품명) > 0	
						then 'U'
						when CHARINDEX('영업용',상품명) > 0	
						then 'Y'
						when CHARINDEX('이륜',상품명) > 0	
						then 'E'
						when CHARINDEX('마이카',상품명) > 0	
						then 'G'
						else 
							 'Z'
						end	as 보험종목

		from	계약_자동차신계약_흥국화재 as a (nolock)
				left outer join 사원_사용인코드 as jc2 (nolock)
				on a.보험사코드 = jc2.보험사코드
				and a.사용인코드 = jc2.사용인코드
		where	업적년월		= @업적년월
		and		a.보험사코드	= @보험사코드
		and		a.등록사원코드	= @등록사원코드
		order by a.일련번호


		-- 그룹 집계(특별히 합산하는 게 없으므로, 그냥 Insert)
		insert into #계약_자동차신계약업로드_GRP(업적년월, 보험사코드, 증권번호, 영수일자, 일련번호
				, 상품코드, 상품명, 물건구분, 피보험자, 계약자, 보험료
				, 계약구분, 수수료차등, 납입방법, 납입회차
				, 모집사용인코드, 모집사원코드
				, 배서여부, 계속보험료여부,보험종목)
		select	업적년월, 보험사코드, 증권번호, 영수일자, 일련번호
				, 상품코드, 상품명, 물건구분, 피보험자, 계약자, 보험료
				, 계약구분, 수수료차등, 납입방법, 납입회차
				, 모집사용인코드, 모집사원코드
				
				/* 배서여부 다시 설정 */
				-- 배서여부 'N', 계속보험료여부 'N'이면서 보험료가 20000원 이하인 경우 배서여부 'Y' 처리
				, case	when 배서여부 = 'N' and 계속보험료여부 = 'N' and 보험료 <= 20000
						then
							'Y'
						else
							배서여부
						end as 배서여부
				
				, 계속보험료여부, 보험종목
		from	#계약_자동차신계약업로드


		-- 에러 판별 위한 데이터 그룹 집계
		/*
			동일 증권번호, 영수일자, 납입회차(회차), 계약구분(상태)가
			2건 이상인 경우 '에러'로 처리
		*/
		select	업적년월, 보험사코드, 증권번호, 영수일자, 납입회차, 계약구분
				, case when count(*) > 1 then '에러'		else '정상'	end as 처리구분
				, case when count(*) > 1 then '중복계약'	else ''		end as 처리사유
		into	#흥국화재_자동차신계약_중복
		from	#계약_자동차신계약업로드_GRP
		group by 업적년월, 보험사코드, 증권번호, 영수일자, 납입회차, 계약구분

		-- 에러처리구분 Update
		update	a
		set		처리구분	= b.처리구분
				, 처리사유	= b.처리사유
		from	#계약_자동차신계약업로드_GRP as a
				inner join #흥국화재_자동차신계약_중복 as b
				on a.업적년월 = b.업적년월
				and a.보험사코드 = b.보험사코드
				and a.증권번호 = b.증권번호
				and a.영수일자 = b.영수일자
				and a.납입회차 = b.납입회차
				and a.계약구분 = b.계약구분


		-- 에러 처리건들 다시 '정상'으로 Update 될 수 있게 처리
		update	a
		set		처리구분	= b.처리구분
				, 처리사유	= b.처리사유
		from	계약_자동차신계약업로드 as a
				inner join #계약_자동차신계약업로드_GRP as b
				on a.업적년월 = b.업적년월
				and a.보험사코드 = b.보험사코드
				and a.증권번호 = b.증권번호
				and a.영수일자 = b.영수일자
				and a.납입회차 = b.납입회차
				and a.계약구분 = b.계약구분

		-- Update 매칭 처리한 건 삭제
		delete	a
		from	#계약_자동차신계약업로드_GRP as a
				inner join 계약_자동차신계약업로드 as b
				on a.업적년월 = b.업적년월
				and a.보험사코드 = b.보험사코드
				and a.증권번호 = b.증권번호
				and a.영수일자 = b.영수일자
				and a.납입회차 = b.납입회차
				and a.계약구분 = b.계약구분
	end -- end of if @보험사코드 : 'ISR208'

	-- 롯데손보
	if @보험사코드 = 'ISR209'
	begin
		-- 대상 계약 기본 집계
		insert into #계약_자동차신계약업로드(업적년월, 보험사코드, 증권번호, 영수일자, 일련번호
				, 보험개시일자, 보험종기일자, 상품명, 물건구분
				, 계약자, 계약자주민번호, 차량번호, 보험료, 비례수수료
				, 계약구분, 납입방법, 인수구분, 배서구분코드, 납입회차
				, 모집사용인코드, 모집사원코드
				, 배서여부, 계속보험료여부)
		select	업적년월, a.보험사코드, left(증권번호, 15) as 증권번호, 영수일자, a.일련번호
				, 보험개시일자, 보험종기일자, isnull(보종명, '') as 상품명

				/* 물건구분 */
				-- 물건이 '특정'인 경우 '공동'으로 표시
				, case	when 물건 = '특정' then '공동' else isnull(물건, '') end as 물건구분

				, 계약자명, 주민번호 as 계약자주민번호, 차량번호
				 
				/* 보험료 */
				, case	when 처리구분 in ('계속/추징', '신규/추징') then 당사보험료_주 else 수입실적 end as 보험료
				-- 처리구분 ='계속/추징', '신규/추징' => 당사보험료 => 보험료로,
				-- 처리구분 = '해약','환급' => 수입실적 => 보험료로
				--, 수납실적_부 as 보험료

				, 수당합계 as 비례수수료, isnull(처리구분, '') as 계약구분, 납입방법

				/* 인수구분 */
				-- 상품명이 '이륜'이 포함되었거나, 물건구분이 '특정(공동)'인 경우 무조건 'H'로 표시
				, case	when (보종명 like '%이륜%' or 물건 = '특정')
						then 'H'
						else 군분류
						end as 인수구분

				/* 배서구분코드 */
				, case	when len(증권번호) = 26
						then replace(replace(증권번호, left(증권번호, 15), ''), '0', '')
						else ''
						end as 배서구분코드
				
				/* 납입회차 */
				, case	when len(증권번호) = 29
						then replace(replace(증권번호, left(증권번호, 15), ''), '0', '')
						else 0
						end as 납입회차

				, a.사용인코드 as 모집사용인코드, isnull(jc2.사원코드, '203739') as 모집사원코드

				/* 배서여부 표시 */
				, case	when isnull(case when 처리구분 in ('환급', '해약') then 수납실적_부 else 당사보험료_주 end, 0) < 0
								or 처리구분 in ('만기', '무효', '해지', '오류입금취소')
						then 'Y'
						else 'N'
						end as 배서여부

				/* 계속보험료여부 표시 */
				, case	when (	case	when len(증권번호) = 29
										then replace(replace(증권번호, left(증권번호, 15), ''), '0', '')
										else 0
										end) >= 2
						then 'Y'
						else 'N'
						end as 계속보험료여부
	    from	계약_자동차신계약_롯데손보 as a (nolock)
				left outer join 사원_사용인코드 as jc2 (nolock)
				on a.보험사코드 = jc2.보험사코드
				and a.사용인코드 = jc2.사용인코드
		where	업적년월		= @업적년월
		and		a.보험사코드	= @보험사코드
		and		a.등록사원코드	= @등록사원코드
		order by a.일련번호


		-- 그룹 집계(특별히 합산하는 게 없으므로, 그냥 Insert)
		insert into #계약_자동차신계약업로드_GRP(업적년월, 보험사코드, 증권번호, 영수일자, 일련번호
				, 보험개시일자, 보험종기일자, 상품명, 물건구분
				, 계약자, 계약자주민번호, 차량번호, 보험료, 비례수수료
				, 계약구분, 납입방법, 인수구분, 배서구분코드, 납입회차
				, 모집사용인코드, 모집사원코드
				, 배서여부, 계속보험료여부)
		select	업적년월, 보험사코드, 증권번호, 영수일자, 일련번호
				, 보험개시일자, 보험종기일자, 상품명, 물건구분
				, 계약자, 계약자주민번호, 차량번호, 보험료, 비례수수료
				, 계약구분, 납입방법, 인수구분, 배서구분코드, 납입회차
				, 모집사용인코드, 모집사원코드
				
				/* 배서여부 다시 설정 */
				-- 배서여부 'N', 계속보험료여부 'N'이면서 보험료가 20000원 이하인 경우 배서여부 'Y' 처리
				, case	when 배서여부 = 'N' and 계속보험료여부 = 'N' and 보험료 <= 20000
						then
							'Y'
						else
							배서여부
						end as 배서여부
				
				, 계속보험료여부
		from	#계약_자동차신계약업로드


		-- 에러 판별 위한 데이터 그룹 집계
		/*
			동일 증권번호, 영수일자(수납일자), 계약구분(처리구분)가
			2건 이상인 경우 '에러'로 처리
		*/
		select	업적년월, 보험사코드, 증권번호, 영수일자, 계약구분
				, case when count(*) > 1 then '에러'		else '정상'	end as 처리구분
				, case when count(*) > 1 then '중복계약'	else ''		end as 처리사유
		into	#롯데손보_자동차신계약_중복
		from	#계약_자동차신계약업로드_GRP
		group by 업적년월, 보험사코드, 증권번호, 영수일자, 계약구분

		-- 에러처리구분 Update
		update	a
		set		처리구분	= b.처리구분
				, 처리사유	= b.처리사유
		from	#계약_자동차신계약업로드_GRP as a
				inner join #롯데손보_자동차신계약_중복 as b
				on a.업적년월 = b.업적년월
				and a.보험사코드 = b.보험사코드
				and a.증권번호 = b.증권번호
				and a.영수일자 = b.영수일자
				and a.계약구분 = b.계약구분


		-- 에러 처리건들 다시 '정상'으로 Update 될 수 있게 처리
		update	a
		set		처리구분	= b.처리구분
				, 처리사유	= b.처리사유
		from	계약_자동차신계약업로드 as a
				inner join #계약_자동차신계약업로드_GRP as b
				on a.업적년월 = b.업적년월
				and a.보험사코드 = b.보험사코드
				and a.증권번호 = b.증권번호
				and a.영수일자 = b.영수일자
				and a.계약구분 = b.계약구분

		-- Update 매칭 처리한 건 삭제
		delete	a
		from	#계약_자동차신계약업로드_GRP as a
				inner join 계약_자동차신계약업로드 as b
				on a.업적년월 = b.업적년월
				and a.보험사코드 = b.보험사코드
				and a.증권번호 = b.증권번호
				and a.영수일자 = b.영수일자
				and a.계약구분 = b.계약구분
	end -- end of if @보험사코드 : 'ISR209'

	-- 삼성화재
	if @보험사코드 = 'ISR210'
	begin
		-- 대상 계약 기본 집계
		insert into #계약_자동차신계약업로드(업적년월, 보험사코드, 증권번호, 영수일자, 일련번호
				, 보험개시일자, 보험종기일자, 상품코드, 상품명
				, 피보험자, 계약자, 차량번호, 차량종류, 비례수수료
				, 보험료, 책임보험료, 임의보험료, 결제방법, 납입방법, 납입회차
				, 배서구분, 배서구분코드
				, 모집사용인코드, 모집사원코드
				, 배서여부, 계속보험료여부)
		select	업적년월, a.보험사코드, 증권번호, 영수일자, a.일련번호
				, isnull(보험개시일자, '') as 보험개시일자, 보험종기일자, 상품코드, 상품명
				, 피보험자명, 계약자명, 차량번호, 차종 as 차랑종류, 커미션계 as 비례수수료
				, 보험료, 책임보험료, 보험료 - 책임보험료 as 임의보험료, 금종 as 결제방법, 납입방법, 납회 as 납입회차

				/* 배서구분 */
				-- 관련번호에 따라 배서구분 표기
				, case	when 관련번호 between '10001' and '10010' then '분납'
						when 관련번호 between '20001' and '20056' then '추징'
						when 관련번호 between '30001' and '30010' then '환급'
						when 관련번호 between '30011' and '40001' then '해지'
						else '' end as 배서구분, 관련번호

				, 관리인코드 as 모집사용인코드, isnull(jc2.사원코드, '203739') as 모집사원코드

				/* 배서여부 표시 */
				, case	when isnull(보험료, 0) < 0 or 납회 = 0 or (관련번호 between '20001' and '40011')
						then 'Y'
						else 'N'
						end as 배서여부

				/* 계속보험료여부 표시 */
				, case	when 납회 >= 2 or (관련번호 between '10001' and '10010') then 'Y' else 'N' end as 계속보험료여부
		from	계약_자동차신계약_삼성화재 as a (nolock)
				left outer join 사원_사용인코드 as jc2 (nolock)
				on a.보험사코드 = jc2.보험사코드
				and a.관리인코드 = jc2.사용인코드
		where	업적년월		= @업적년월
		and		a.보험사코드	= @보험사코드
		and		a.등록사원코드	= @등록사원코드
		order by a.일련번호


		-- 그룹 집계
		insert into #계약_자동차신계약업로드_GRP(업적년월, 보험사코드, 증권번호, 영수일자, 일련번호
				, 보험개시일자, 보험종기일자, 상품코드, 상품명
				, 피보험자, 계약자, 차량번호, 차량종류
				, 비례수수료, 보험료, 책임보험료, 임의보험료
				, 결제방법, 납입방법, 납입회차
				, 배서구분, 배서구분코드
				, 모집사용인코드, 모집사원코드
				, 배서여부, 계속보험료여부)
		select	업적년월, 보험사코드, 증권번호, 영수일자, 0 as 일련번호
				, '' as 보험개시일자, '' as 보험종기일자, '' as 상품코드, '' as 상품명
				, '' as 피보험자, '' as 계약자, '' as 차량번호, '' as 차량종류
				, sum(비례수수료) as 비례수수료, sum(보험료) as 보험료, sum(책임보험료) as 책임보험료, sum(임의보험료) as 임의보험료
				, '' as 결제방법, '' as 납입방법, 납입회차
				, '' as 배서구분, '' as 배서구분코드
				, '' as 모집사용인코드, '' as 모집사원코드
				, '' as 배서여부, '' as 계속보험료여부
		from	#계약_자동차신계약업로드
		group by 업적년월, 보험사코드, 증권번호, 영수일자, 납입회차

		-- 그룹 집계 Update
		update	a
		set		일련번호			= b.일련번호
				, 보험개시일자		= b.보험개시일자
				, 보험종기일자		= b.보험종기일자
				, 상품코드			= b.상품코드
				, 상품명			= b.상품명
				, 피보험자			= b.피보험자
				, 계약자			= b.계약자
				, 차량번호			= b.차량번호
				, 차량종류			= b.차량종류
				, 결제방법			= b.결제방법
				, 납입방법			= b.납입방법
				, 배서구분			= b.배서구분
				, 배서구분코드		= b.배서구분코드
				, 모집사용인코드	= b.모집사용인코드
				, 모집사원코드		= b.모집사원코드
				, 배서여부			= case	when b.배서여부 = 'N' and b.계속보험료여부 = 'N' and b.보험료 <= 10000
											then
												'Y'
											else
												b.배서여부
											end
				, 계속보험료여부	= b.계속보험료여부
		from	#계약_자동차신계약업로드_GRP as a
				inner join #계약_자동차신계약업로드 as b
				on a.업적년월 = b.업적년월
				and a.보험사코드 = b.보험사코드
				and a.증권번호 = b.증권번호
				and a.영수일자 = b.영수일자
				and a.납입회차 = b.납입회차
				and b.일련번호 = (
					select	max(일련번호)
					from	#계약_자동차신계약업로드
					where	업적년월 = b.업적년월
					and		보험사코드 = b.보험사코드
					and		증권번호 = b.증권번호
					and		영수일자 = b.영수일자
					and		납입회차 = b.납입회차
				)


		-- 에러 판별 위한 데이터 그룹 집계
		/*
			동일 증권번호, 영수일자, 납입회차(납회), 보험개시일자(보험개시일), 보험료가
			2건 이상인 경우 '에러'로 처리
		*/
		select	업적년월, 보험사코드, 증권번호, 영수일자, 납입회차, 보험개시일자, 보험료
				, case when count(*) > 1 then '에러'		else '정상'	end as 처리구분
				, case when count(*) > 1 then '중복계약'	else ''		end as 처리사유
		into	#삼성화재_자동차신계약_중복
		from	#계약_자동차신계약업로드_GRP
		group by 업적년월, 보험사코드, 증권번호, 영수일자, 납입회차, 보험개시일자, 보험료

		-- 에러처리구분 Update
		update	a
		set		처리구분	= b.처리구분
				, 처리사유	= b.처리사유
		from	#계약_자동차신계약업로드_GRP as a
				inner join #삼성화재_자동차신계약_중복 as b
				on a.업적년월 = b.업적년월
				and a.보험사코드 = b.보험사코드
				and a.증권번호 = b.증권번호
				and a.영수일자 = b.영수일자
				and a.납입회차 = b.납입회차
				and a.보험개시일자 = b.보험개시일자


		-- 에러 처리건들 다시 '정상'으로 Update 될 수 있게 처리
		update	a
		set		처리구분	= b.처리구분
				, 처리사유	= b.처리사유
		from	계약_자동차신계약업로드 as a
				inner join #계약_자동차신계약업로드_GRP as b
				on a.업적년월 = b.업적년월
				and a.보험사코드 = b.보험사코드
				and a.증권번호 = b.증권번호
				and a.영수일자 = b.영수일자
				and a.납입회차 = b.납입회차
				and a.보험개시일자 = b.보험개시일자

		-- Update 매칭 처리한 건 삭제
		delete	a
		from	#계약_자동차신계약업로드_GRP as a
				inner join 계약_자동차신계약업로드 as b
				on a.업적년월 = b.업적년월
				and a.보험사코드 = b.보험사코드
				and a.증권번호 = b.증권번호
				and a.영수일자 = b.영수일자
				and a.납입회차 = b.납입회차
				and a.보험개시일자 = b.보험개시일자
	end -- end of if @보험사코드 : 'ISR210'


	-- 계약 업로드 테이블에 Insert
	insert into 계약_자동차신계약업로드(업적년월, 보험사코드, 증권번호, 영수일자, 일련번호
			, 처리일자, 보험개시일자, 보험종기일자, 상품코드, 상품명, 나눔특약, 물건구분
			, 피보험자, 피보험자주민번호, 계약자, 계약자주민번호, 차량번호, 차량종류
			, 보험료, 책임보험료, 임의보험료, 비례수수료, 성과수수료, 수수료합계
			, 마일리지, 배서구분코드, 배서구분, 계약구분, 세부구분, 인수구분, 수수료차등, 결제방법, 납입방법, 영수구분
			, 납입회차, 전보험사명, 할인할증, 모집사용인코드, 모집사원코드
			, 처리구분, 처리사유, 구분, 배서여부, 계속보험료여부
			, 등록사원코드, 수정사원코드)
	select	업적년월, 보험사코드, 증권번호, 영수일자, 일련번호
			, 처리일자, 보험개시일자, 보험종기일자, 상품코드, 상품명, 나눔특약, 물건구분
			, 피보험자, 피보험자주민번호, 계약자, 계약자주민번호, 차량번호, 차량종류
			, 보험료, 책임보험료, 임의보험료, 비례수수료, 성과수수료, 수수료합계
			, 마일리지, 배서구분코드, 배서구분, 계약구분, 세부구분, 인수구분, 수수료차등, 결제방법, 납입방법, 영수구분
			, 납입회차, 전보험사명, 할인할증, 모집사용인코드, 모집사원코드
			, 처리구분, 처리사유, '실적', 배서여부, 계속보험료여부
			, @등록사원코드, @등록사원코드
	from	#계약_자동차신계약업로드_GRP a
	where not exists(select 'x' from 계약_자동차신계약업로드 where 업적년월 = a.업적년월 and 보험사코드 = a.보험사코드 and 증권번호 = a.증권번호  )
	order by 일련번호
END

