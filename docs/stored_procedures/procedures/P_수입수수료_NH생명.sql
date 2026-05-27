

 -- 신전산 MegaNet 반영 완료 2020.02.05
-- exec P_수입수수료_NH생명 '202212'
CREATE procedure [dbo].[P_수입수수료_NH생명]
	@업적년월 varchar(10) = ''
	,@등록사원코드 varchar(10) = ''
as

declare @정산성적합계 FLOAT = 0,           @성과평균   FLOAT = 0,         @성과율 FLOAT = 0, 
        @GA생산성수수료율 FLOAT = 0,       @GA성과수수료율연금 FLOAT = 0, @GA성과수수료율기타 FLOAT = 0, 
        @GA성과수수료율보장기타 FLOAT = 0, @사무지원율 FLOAT = 0,         @불완전판매차감률 FLOAT = 0,
	    @효율수수료율 FLOAT = 0,           @우수GA생산성_보장 FLOAT = 0,  @우수GA생산성_저축 FLOAT = 0,
        @GA성과수수료율통합 FLOAT = 0,     @GA성과수수료율_마이초이스NH종신 FLOAT = 0,
        @GA성과수수료율_그룹A FLOAT = 0,   @GA성과수수료율_그룹B FLOAT = 0,  @GA성과수수료율_그룹C FLOAT = 0,
        @GA성과수수료율_마이초이스NH종신_13회차 FLOAT = 0,  @GA성과수수료율_그룹A_13회차 FLOAT = 0,  
		@GA성과수수료율_그룹B_13회차 FLOAT = 0,				@GA성과수수료율_그룹C_13회차 FLOAT = 0 


select @GA생산성수수료율		= GA생산성수수료율/100, 
       @GA성과수수료율연금		= GA성과수수료율연금/100, 
	   @GA성과수수료율기타	    = GA성과수수료율기타/100,
	   @GA성과수수료율보장기타	= GA성과수수료율보장기타/100,
	   @사무지원율              = 사무지원율/100,
	   @불완전판매차감률        = 불완전판매차감률/100,
	   @효율수수료율            = 효율수수료율/100.,
	   @우수GA생산성_보장       = 우수GA생산성_보장/100.,
	   @우수GA생산성_저축       = 우수GA생산성_저축/100.,
  --     @GA성과수수료율통합      = GA성과수수료율통합/100. --2021.04.21 황병석부장 요청: GA성과수수료율통합은 업적 기준이 아닌 계약월기준임
      @GA성과수수료율_마이초이스NH종신 = GA성과수수료율_마이초이스NH종신/100.,
	  
      -- 2021-11-18 추가
      @GA성과수수료율_그룹A = GA성과수수료율_그룹A/100.,
      @GA성과수수료율_그룹B = GA성과수수료율_그룹B/100.,
      @GA성과수수료율_그룹C = GA성과수수료율_그룹C/100.,
      -- 2022-09-19 추가
      @GA성과수수료율_마이초이스NH종신_13회차	= GA성과수수료율_마이초이스NH종신_13회차/100.,
      @GA성과수수료율_그룹A_13회차				= GA성과수수료율_그룹A_13회차/100.,
      @GA성과수수료율_그룹B_13회차				= GA성과수수료율_그룹B_13회차/100.,
      @GA성과수수료율_그룹C_13회차				= GA성과수수료율_그룹C_13회차/100.
  from Pay_NH생명_기초자료 (NOLOCK)
 where 업적년월 like left(@업적년월,6)+'%'

 
create table #결과 (
	업적년월		varchar(10),
	모집자코드		varchar(15),
	수금자코드		varchar(15),
	지점			varchar(100),
	계약자성명		varchar(50),	
	증권번호		varchar(50),
	납입주기		varchar(50),
	납입기간		varchar(50),
	계약일자		varchar(10),
	종납일자		varchar(10),
	월초구분		varchar(5),	
	상태			varchar(50) default '',
	상품명			varchar(200),
	보종            varchar(50) default '',  --보장, 연금, 저축
	회차			int,
	보험종류		varchar(50),
	보험료			numeric(18,0) default 0,
	환산보험료		numeric(18,0) default 0,

	모집			numeric(18,0) default 0,	
	계약관리		numeric(18,0) default 0,
	장기유지성과	numeric(18,0) default 0,
	파트너쉽		numeric(18,0) default 0,
	환수모집		numeric(18,0) default 0,
	GA성과			numeric(18,0) default 0,
	GA생산성		numeric(18,0) default 0,	
	효율수수료		numeric(18,0) default 0,
	사무지원		numeric(18,0) default 0,
	기타공제		numeric(18,0) default 0,
	GA성과연금				numeric(18,0) default 0,
	GA성과연금외			numeric(18,0) default 0,
	GA성과일시납			numeric(18,0) default 0,	
	GA13회차성과반영		numeric(18,0) default 0,		-- 2022 09 19
	정산성적				numeric(18,0) default 0,
	불완전판매차감수수료  numeric(18,0) default 0,  --2016.04.20일 추가
	우수GA생산성_보장	  numeric(18,0) default 0,	
	우수GA생산성_저축	  numeric(18,0) default 0,	
    상품그룹	          varchar(10) default 0, -- 2021-11-18 추가
    기타보장성판매수수료  numeric(18,0) default 0,	-- 2024-02-21 추가
	비고			      varchar(100),
	원장테이블명	  varchar(100) null
) 

-- 성과율 / 정산성적 조회 ---------------------------------------------------------------------//시작
select @성과평균 = sum(정산CPC성과)/3
  from Pay_NH생명_기초자료 (NOLOCK)
 where 업적년월 between left(convert(varchar(10),DATEADD(month, -3,@업적년월+'01'),112),6) and left(convert(varchar(10),DATEADD(month, -1,@업적년월+'01'),112),6) 
 
select @성과율 = case when @성과평균 < 30000000 then 0.8
                      else case when @성과평균 < 80000000 then 1.0
                           else case when @성과평균 < 150000000 then 1.1
                                else case when @성과평균 < 250000000 then 1.2 
                                end 
                           end 
                      end 
                 end

-- 사무지원 계산시 정산성적합계 금액 참조하지 않음 [※2017.11.20 백성흠 수정]
--select @정산성적합계 = sum(정산성적) from RAW2_NH생명_계약건별 (NOLOCK) where 업적년월 = @업적년월;
  
  
-- 성과율 / 정산성적 조회  ---------------------------------------------------------------------//끝


-- 신계약환산성적 = 신계약 환산보험료, 입금환산성적연기준 = 2015.04.01 이전 계약 환산보험료, 입금환산성적월기준 = 2015.04.01 이후 계약 환산보험료, 환수성적_수당기준 = 환수보험료
-- 2015.06월 자료중 (3180045051521,3180067597641,3180096630411,3180091350771) -> (입금환산성적연기준+입금환산성적월기준) <> 0  이면서 정산성적 = 환수성적수당기준  -> 환수성적수당기준
insert #결과
       (업적년월,모집자코드,수금자코드,지점,계약자성명,증권번호,납입주기,납입기간,계약일자,종납일자,월초구분,
	    회차,보험종류,보험료,환산보험료,모집,계약관리,장기유지성과,파트너쉽,환수모집,GA성과,GA생산성, 효율수수료, 사무지원,
	    기타공제,GA성과연금,GA성과연금외,GA성과일시납, 불완전판매차감수수료, 
		우수GA생산성_보장, 우수GA생산성_저축,GA13회차성과반영,기타보장성판매수수료,
		정산성적, 비고, 상품명, 보종, 상태, 상품그룹,
		원장테이블명
)
select a.업적년월, 모집자개인번호, 수금자개인번호, 모집사무소명, 계약자명, 
       증권번호, 
       -- 2024.04.12 정혜원 과장 요청, 납입주기 표시 수정
       CASE 
            WHEN 납입주기 = '01-월납' THEN '월납'
            WHEN 납입주기 = '02-2개월납' THEN '2월납'
            WHEN 납입주기 = '03-3개월납' THEN '3월납'
            WHEN 납입주기 = '06-6개월납' THEN '6월납'
            WHEN 납입주기 = '12-12개월납' THEN '연납'
            WHEN 납입주기 = '00-일시납' THEN '일시납'
            ELSE 납입주기
       END AS 납입주기, 
       납입기간, 계약일자, 납입일자, 
	   (case when 납입주기 = '01-월납' and 납입회차 = 1 then '+' else '0' end) as 월초구분,
       납입회차, '', 
       -- 2024.04.16 정혜원 과장 요청, 계약상세상태코드에 따라 보험료 다르게 설정
       CASE 
            WHEN 계약상세상태코드 IN ('실효', '부활') THEN 초회보험료
            ELSE 월납기준보험료 
       END AS 보험료, 
	   
	   (case when 신계약환산성적 <> 0 then 신계약환산성적
	         else case when (입금환산성적연기준+입금환산성적월기준) <> 0 and 환수성적수당기준 = 0  then (입금환산성적연기준+입금환산성적월기준)
			 else 환수성적수당기준 end end) as 환산보험료, 

	   모집수수료, 계약관리수수료, 장기유지성과수수료, 파트너쉽수수료, 환수모집수수료,
	   -- 0 GA성과, 
	
        /*
	   입금환산성적월기준 * (case
	   					 WHEN 납입주기 = '00-일시납' THEN 0
                         when 상품명 like '마이초이스NH종신%' and 납입회차 = 13 then b.GA성과수수료율_마이초이스NH종신/100
                         when 상품그룹 IN ('A','A형') then b.GA성과수수료율_그룹A/100
                         when 상품그룹 IN ('B','B형') then b.GA성과수수료율_그룹B/100
                         when 상품그룹 IN ('C','C형') then b.GA성과수수료율_그룹C/100
                         else 0 -- 해당안하는 건은 지급안함
        end) AS GA성과, -- 2022-09-19 추가, 정혜원대리
        */
        ISNULL(성과수수료,0) AS GA성과,
       (정산성적 * @GA생산성수수료율) as GA생산성,
	   (정산성적 * @효율수수료율) AS 효율수수료,
       
	   (정산성적 * @사무지원율) as 사무지원, 	    --(case when @정산성적합계 > 1000000 then 정산성적 * @사무지원율 else 0 end) as 사무지원,  [※2017.11.20 백성흠 수정]
       0 기타공제,
	   
--	   (CASE WHEN (상품명 LIKE '%연금%' and 상품명 NOT LIKE '%연금저축%') THEN 정산성적 * (CASE WHEN ISNULL(계약일자,'') <= '20201231' THEN @GA성과수수료율연금 
--																								ELSE (CASE WHEN ISNULL(납입주기,'') NOT LIKE '%일시납%' THEN b.GA성과수수료율통합/100. 
--																										   ELSE 0 
--																									  END) 
--																						   END) 
--			 ELSE 0 
--		END
--	   +CASE WHEN (상품명 NOT LIKE '%연금%' and 상품명 NOT LIKE '%저축%') THEN 정산성적 * (CASE WHEN ISNULL(계약일자,'') <= '20201231' THEN @GA성과수수료율보장기타 
--																								ELSE (CASE WHEN ISNULL(납입주기,'') NOT LIKE '%일시납%' THEN b.GA성과수수료율통합/100. 
--																										   ELSE 0 
--																									  END) 
--																						   END) 
--			 ELSE 0 
--		END 
--	   +CASE WHEN (상품명 LIKE '%저축%') THEN 정산성적 * (CASE WHEN ISNULL(계약일자,'') <= '20201231' THEN b.GA성과수수료율기타/100
--															   ELSE (CASE WHEN ISNULL(납입주기,'') NOT LIKE '%일시납%' THEN b.GA성과수수료율통합/100. 
--																		  ELSE 0 
--																	 END) 
--														  END) 
--			 ELSE 0 
--		END) AS GA성과연금,

        /*
		(CASE
			 WHEN 납입주기 = '00-일시납' THEN 0 
			 WHEN (보종 LIKE '%연금%' and 상품명 NOT LIKE '%연금저축%' AND 수수료유형 = '선지급_과거') THEN 정산성적 *  b.GA성과수수료율연금/100.
			 ELSE 0 
		END
	   +CASE
	   	 	 WHEN 납입주기 = '00-일시납' THEN 0 
	   	     WHEN (보종 LIKE '%저축%' AND 수수료유형 = '선지급_과거') THEN 정산성적 *  b.GA성과수수료율기타/100 
			 ELSE 0 
		END 
	   +CASE
	   		 WHEN 납입주기 = '00-일시납' AND LEFT(ISNULL(계약일자,''),4) <= '2018' AND 수수료유형 = '선지급_과거' THEN 정산성적 *  b.GA성과수수료율보장기타/100 -- 2023-12-20, 정혜원과장요청 옛날계약은 일시납 적용되게
             WHEN 납입주기 = '00-일시납' THEN 0 
	   		 WHEN (보종 LIKE '%보장%' AND 수수료유형 = '선지급_과거') THEN 정산성적 *  b.GA성과수수료율보장기타/100 
			 ELSE 0 
		END
	   +CASE
	   		 WHEN 납입주기 = '00-일시납' THEN 0 
	   		 WHEN (수수료유형 IN ('선지급_202101_1형','선지급_202101_2형','선지급_202104')) THEN 정산성적 *  b.GA성과수수료율통합/100 
			 ELSE 0 
		END 
	   +CASE
	   		 WHEN 납입주기 = '00-일시납' THEN 0 
	   		 WHEN (수수료유형 IN ('선지급_202108_3형') AND 상품그룹 = 'C형') AND 납입회차 >=13 AND 계약상세상태코드 <> '정상' THEN 정산성적 *  b.GA성과수수료율_마이초이스NH종신/100 
			 ELSE 0 
		END
	   +CASE
	   		 WHEN 납입주기 = '00-일시납' THEN 0 
	   		 WHEN (수수료유형 IN ('선지급_202110_A형') AND 상품그룹 = 'A형') THEN 정산성적 *  b.GA성과수수료율_그룹A/100 
			 ELSE 0 
		END
	   +CASE
	   		 WHEN 납입주기 = '00-일시납' THEN 0 
	   		 WHEN (수수료유형 IN ('선지급_202110_B형') AND 상품그룹 = 'B형') THEN 정산성적 *  b.GA성과수수료율_그룹B/100 
			 ELSE 0 
		END
	   +CASE
	   		 WHEN 납입주기 = '00-일시납' THEN 0 
	   		 WHEN (수수료유형 IN ('선지급_202201_C형','선지급_202110_C형') AND 상품그룹 = 'C형') THEN 정산성적 *  b.GA성과수수료율_그룹C/100 
			 ELSE 0 
		END
		) AS GA성과연금,
		
	   0 as GA성과연금외,
       (case when (상품명 like '%연금%') and (납입주기 like '%일시납%') then 정산성적 * b.GA성과수수료율연금/100 
			 else 0 
		end) as GA성과일시납,
        */
        -- 2024-02-20, 2024-01업적부터는 계산안되도록 수정,정혜원과장
        0 AS GA성과연금,
        0 as GA성과연금외,
        0 as GA성과일시납,

	   (정산성적 * @불완전판매차감률) AS 불완전판매차감수수료,
	   
	--   (CASE WHEN ISNULL(보종,'') = '보장'  THEN 정산성적 * b.우수GA생산성_보장/100 ELSE 0 END) AS 우수GA생산성_보장, 
	   0 AS 우수GA생산성_보장, -- 20230222 현재 사용하지 않는 규정(값)이라 삭제, 정혜원대리님 요청
	   (CASE WHEN ISNULL(보종,'') <> '보장' THEN 정산성적 * b.우수GA생산성_저축/100 ELSE 0 END) AS 우수GA생산성_저축,
	--   (입금환산성적월기준+정산성적) * (case
    --                     when 상품명 like '마이초이스NH종신%' and 납입회차 = 13 then @GA성과수수료율_마이초이스NH종신_13회차
    --                     when 상품그룹 IN ('A','A형') and 납입회차 = 13 then @GA성과수수료율_그룹A_13회차
    --                     when 상품그룹 IN ('B','B형') and 납입회차 = 13 then @GA성과수수료율_그룹B_13회차
    --                     when 상품그룹 IN ('C','C형') and 납입회차 = 13 then @GA성과수수료율_그룹C_13회차
    --                     else 0 -- 해당안하는 건은 지급안함
    --               end) AS GA13회차성과반영, -- 2022-09-19 추가, 정혜원대리
	   (입금환산성적월기준+정산성적) * (case
						 -- 지급(계약상세상태코드 = '정상')
						 WHEN 납입주기 = '00-일시납' THEN 0
						 when 납입회차 = 13 AND 수수료유형 = '선지급_202108_3형' AND 상품그룹 = 'C형' AND 계약상세상태코드 = '정상' then b.GA성과수수료율_마이초이스NH종신_13회차/100
						 when 상품그룹 IN ('A','A형') and 납입회차 = 13 AND 수수료유형 = '선지급_202110_A형' AND 계약상세상태코드 = '정상' then b.GA성과수수료율_그룹A_13회차/100
						 when 상품그룹 IN ('B','B형') and 납입회차 = 13 AND 수수료유형 = '선지급_202110_B형' AND 계약상세상태코드 = '정상' then b.GA성과수수료율_그룹B_13회차/100
						 when 상품그룹 IN ('C','C형') and 납입회차 = 13 AND 수수료유형 IN ( '선지급_202110_C형','선지급_202201_C형' ) AND 계약상세상태코드 = '정상' then b.GA성과수수료율_그룹C_13회차/100
						 -- 환수(계약상세상태코드 != '정상')
						 when 납입회차 >= 13 AND 수수료유형 = '선지급_202108_3형' AND 상품그룹 = 'C형' AND 계약상세상태코드 <> '정상' then b.GA성과수수료율_마이초이스NH종신_13회차/100
                         when 상품그룹 IN ('A','A형') and 납입회차 >= 13 AND 수수료유형 = '선지급_202110_A형' AND 계약상세상태코드 <> '정상' then b.GA성과수수료율_그룹A_13회차/100
                         when 상품그룹 IN ('B','B형') and 납입회차 >= 13 AND 수수료유형 = '선지급_202110_B형' AND 계약상세상태코드 <> '정상' then b.GA성과수수료율_그룹B_13회차/100
                         when 상품그룹 IN ('C','C형') and 납입회차 >= 13 AND 수수료유형 IN ( '선지급_202110_C형','선지급_202201_C형' ) AND 계약상세상태코드 <> '정상' then b.GA성과수수료율_그룹C_13회차/100
                         else 0 -- 해당안하는 건은 지급안함
                   end) AS GA13회차성과반영, -- 2022-09-19 추가, 정혜원대리
        
        ISNULL(기타보장성판매수수료,0) AS 기타보장성판매수수료, -- 2024-02-24 추가

       정산성적, 
	   계약상세상태코드, 
	   상품명, 
	   ISNULL(상품그룹,'') AS 보종, -- 20221121 정혜원대리 보종값 보종->상품구분 요청
	   -- ltrim(rtrim(계약상세상태코드)) AS 상태,
       -- 2022-05-18 부터 적용
       (case when left(isnull(부활일자,''),6) = @업적년월 and ltrim(rtrim(isnull(계약상세상태코드,''))) = '정상' and isnull(계약거래구분코드,'') = '부활' then '부활' else ltrim(rtrim(isnull(계약상세상태코드,''))) end) as 상태,
       isnull(상품그룹,'') as 상품그룹,
	  'RAW2_NH생명_계약건별' AS 원장테이블명
  from RAW2_NH생명_계약건별 a(NOLOCK)
  left outer join
		Pay_NH생명_기초자료 b (nolock)
  on	a.계약일자 like b.업적년월+'%'
 where a.업적년월 = @업적년월

-- update #결과 set GA성과연금외 = Case when GA성과연금 = 0 and GA성과일시납 = 0 then 정산성적 * @GA성과수수료율보장기타 else 0 end
-- 2021-10-20 로직 수정, 모든 계약 일시납 해당안되게
/*
update  #결과
set     GA성과연금외 = (Case
                            when GA성과연금 = 0 and GA성과일시납 = 0 then
                                정산성적 * (case
                                                when isnull(계약일자,'') >= '20210101' and isnull(납입주기,'') like '%일시납%' then 0
                                                else @GA성과수수료율보장기타
                                            end)
                            else 0
                       end)
*/
update  #결과
set     GA성과연금외 = (Case
                            when GA성과연금 = 0 and GA성과일시납 = 0 then
                                정산성적 * (case
                                                when isnull(계약일자,'') >= '20210101' and isnull(납입주기,'') like '%일시납%' then 0
                                                else @GA성과수수료율보장기타
                                            end)
                            else 0
                       end)
where 계약일자 <= '20210930'

-- 2021-11-18 추가, 정혜원대리, 2021-10게약부터 상품그룹에 따라 지급율이 틀려짐, 상품그룹은 담당자가 수기로 작업
--update  A 
--set     GA성과연금외 = 정산성적 * (case
--                                        when 상품그룹 IN ('A','A형') and isnull(납입주기,'') not like '%일시납%' then ISNULL(b.GA성과수수료율_그룹A/100,@GA성과수수료율_그룹A)
--                                        when 상품그룹 IN ('B','B형') and isnull(납입주기,'') not like '%일시납%' then ISNULL(b.GA성과수수료율_그룹B/100,@GA성과수수료율_그룹B)
--                                        when 상품그룹 IN ('C','C형') and isnull(납입주기,'') not like '%일시납%' then ISNULL(b.GA성과수수료율_그룹C/100,@GA성과수수료율_그룹C)
--                                        else 0 -- 해당안하는 건은 지급안함
--                                  end)
--        ,GA성과연금 = 0
--        ,GA성과일시납 = 0
--FROM #결과 A
--left outer join
--	Pay_NH생명_기초자료 b (nolock)
--on	a.계약일자 like b.업적년월+'%'
--where 계약일자 >= '20211001'



/*
3180307954141	A	787,421	    20211026
3180308130251	B	276,000 	20211029
3180307988361	C	2,789,912	20211027
*/

--update  a
--set     GA성과연금외 = (정산성적 * @GA성과수수료율_마이초이스NH종신)
--        ,GA성과연금 = 0
--        ,GA성과일시납 = 0
--from    #결과 as a
---- where   계약일자 >= '20210801'
--where   계약일자 between '20210801' and '20210930'
--and     상품명 like '마이초이스NH종신%'





-- update #결과 set GA성과연금외 = case when not (상품명 like '%연금%') and (납입주기 like '%월납%') and GA성과연금 = 0 then 정산성적 * 0.85 else 0 end

-- 2024-02-21, 정혜원과장요청,원장그대로 반영하여 계산 안하도록 수정
-- update #결과 set GA성과 = isnull(GA성과연금,0) + isnull(GA13회차성과반영,0) + isnull(GA성과연금외,0) --  + isnull(GA성과일시납,0)



update #결과 set 계약일자 = left(replace(replace(replace(replace(계약일자,'/',''),'-',''),'.',''),' ',''),8)

-- 2022-05-18, 해당업적년월의 증번 중 하나라도 부활이면 모든 건 계약상태 부활로
update  a
set     a.상태 = '부활'
from    #결과 as a
inner join (
    select  증권번호
    from    #결과
    where 상태 = '부활'
    group by 증권번호
) as b
on  a.증권번호 = b.증권번호

-- 매칭 ------------------------------------------------------------------------------------------------------------------------------------------
update #결과 set 계약일자	= isnull((select top 1 계약일자		from #결과 a where a.증권번호 = #결과.증권번호 and isnull(계약일자,'')  <> ''),'')
update #결과 set 납입주기	= isnull((select top 1 납입주기		from #결과 a where a.증권번호 = #결과.증권번호 and isnull(납입주기,'')  <> ''),'')   
update #결과 set 보험료		= isnull((select top 1 보험료		from #결과 a where a.증권번호 = #결과.증권번호 and isnull(보험료,0)     <> 0 ),0 )   
update #결과 set 종납일자	= isnull((select top 1 종납일자		from #결과 a where a.증권번호 = #결과.증권번호 and isnull(종납일자,'')<> ''),'')
update #결과 set 상품명		= isnull((select top 1 상품명		from #결과 a where a.증권번호 = #결과.증권번호 and isnull(상품명,  '')  <> ''),'')   

--1.모집사원 공백시 반영 : (※2020.08.12 백성흠 추가)
UPDATE #결과 
   SET 모집자코드 = ISNULL((SELECT TOP 1 모집자코드	FROM #결과 A WHERE A.증권번호 = #결과.증권번호 AND ISNULL(모집자코드,'')  <> ''),'') 
  WHERE ISNULL(모집자코드,'') = ''

--2.수금자코드 공백시 반영 : (※2020.08.12 백성흠 추가)
UPDATE #결과 
   SET 수금자코드 = ISNULL((SELECT TOP 1 수금자코드	FROM #결과 A WHERE A.증권번호 = #결과.증권번호 AND ISNULL(수금자코드,'')  <> ''),'') 
  WHERE ISNULL(수금자코드,'') = ''
--------------------------------------------------------------------------------------------------------------------------------------------------

--2016.02.26 백성흠 작업 (※2016.01월 업적분 부터 NH생명 증권번호 앞 0 제거)
-- 모집자코드/수금자코드 앞 0 제거 ----------------------------------------------------------------
while 1=1 
begin
	  update #결과 set 증권번호 = substring(증권번호,2,50) where 증권번호 like '0%'
	  if @@ROWCOUNT = 0 break
end
---------------------------------------------------------------------------------------------------

--결과 저장 ----------------------------------------------------------------------------------------//시작
delete from Pay_NH생명 where 업적년월 = @업적년월

insert Pay_NH생명
       (업적년월, 증권번호, 계약코드, 상태, 조직명, 모집사원, 수금사원, 계약일자, 납입방법, 납입회차, 보험료, 환산보험료, 최종납입일, 상품명, 보종,
        
        모집, 계약관리, 장기유지성과, 파트너쉽, 환수모집, GA성과, GA생산성, 효율수수료, 사무지원, 불완전판매차감수수료,
		우수GA생산성_보장, 우수GA생산성_저축, 기타보장성판매수수료, 합계,
        구분, 상세구분,
		원장테이블명,
		비고,
		등록자, 시스템일자)

select @업적년월, 증권번호, '', 상태,  지점, 모집자코드, 수금자코드, 계약일자, 납입주기, 회차, 보험료, 환산보험료, 종납일자, 상품명, 보종,
       
       ISNULL(모집,0), ISNULL(계약관리,0), 
       ISNULL(장기유지성과,0), ISNULL(파트너쉽,0), ISNULL(환수모집,0), ISNULL(GA성과,0) AS GA성과, -- GA13회차성과반영추가 
	   ISNULL(GA생산성,0), ISNULL(효율수수료,0), ISNULL(사무지원,0), ISNULL(불완전판매차감수수료,0),
       ISNULL(우수GA생산성_보장,0), ISNULL(우수GA생산성_저축,0), ISNULL(기타보장성판매수수료,0),

	   --합계
       ISNULL(모집,0) + ISNULL(계약관리,0) +
       ISNULL(장기유지성과,0) + ISNULL(파트너쉽,0) + ISNULL(환수모집,0) + ISNULL(GA성과,0) + ISNULL(GA생산성,0) + ISNULL(효율수수료,0) + ISNULL(사무지원,0) + ISNULL(불완전판매차감수수료,0)+
	   ISNULL(우수GA생산성_보장,0) + ISNULL(우수GA생산성_저축,0) + ISNULL(기타보장성판매수수료,0),
       
       비고, '',
	   원장테이블명,
	   비고, @등록사원코드 --'system'
	   , GETDATE()
  from #결과
--결과 저장 ----------------------------------------------------------------------------------------//끝

