
-- exec P_수입수수료_메트라이프 '201911','ADMIN'

-- exec P_수입수수료_메트라이프 '202001','ADMIN'
CREATE procedure [dbo].[P_수입수수료_메트라이프_백업_202012업적까지사용]
	 @업적년월 varchar(10) = ''
	,@등록자   varchar(10) = ''
as

set nocount on 

declare @영업차월 int = 0, @제휴일자 varchar(10) = '', @업적일자 varchar(10) = ''
declare @PB1지급율 float = 0, @PB2지급율 float = 0, 
        @OA1지급율 float = 0, @OA2지급율 float = 0, 
		@PC1지급율 float = 0, @PC2지급율 float = 0, 
		@PC3지급율 float = 0, @PC3지급율_두달전 float = 0,
		@장기운영PC지급액 float = 0

set @업적일자 = left(@업적년월,6)+'01'

-- select @제휴일자 = 제휴일자 from 보험사코드 where 보험사명 like '메트라이프%' -- 구메가소스
select @제휴일자 = '20091201' -- 2020-03-05기준 FIX, 제휴일자 메트라이프만사용
select @영업차월 = DATEDIFF(month, @제휴일자, @업적일자)

select @PB1지급율=PB1지급율/100,  @PB2지급율=PB2지급율/100, 
       @OA1지급율=OA1지급율/100,  @OA2지급율=OA2지급율/100, 
	   @PC1지급율=PC1지급율/100,  @PC2지급율=PC2지급율/100, @PC3지급율=PC3지급율/100,
	   @장기운영PC지급액 = 장기운영PC지급액
  from Pay_메트라이프_기초자료 (NOLOCK)
 where 업적년월 = @업적년월

select @PC3지급율_두달전=PC3지급율/100
  from Pay_메트라이프_기초자료 (NOLOCK)
 where 업적년월 like left(convert(varchar(10),dateadd(month, -2, @업적일자),112),6)+'%'



create table #결과 (
	증권번호	varchar(50) null,
	모집자코드	varchar(20) null,
	수금자코드	varchar(20) null,	
	상태		varchar(50) default '',
	상품구분	varchar(20) null,
	상품명		varchar(100) null,
	장단		varchar(20) null,
	납입회차	numeric(18) default 0,
	계약일자	varchar(10) null,
	납입방법	varchar(50) null,
	계약자명	varchar(50) null,
	보험료		numeric(18) default 0,
	환산보험료	numeric(18) default 0,
	최종납입일	varchar(10) null,
	월초구분	varchar(5) null,
	
	BC			numeric(18,0) default 0,
	OA			numeric(18,0) default 0,
	OA2			numeric(18,0) default 0,
	PB1			numeric(18,0) default 0,
	PB2			numeric(18,0) default 0,
	PC1			numeric(18,0) default 0,
	PC2			numeric(18,0) default 0,
	PC3			numeric(18,0) default 0,
	OV			numeric(18,0) default 0,
	장기유지보너스	numeric(18,0) default 0,  -->2017.01월 업적분부터 명칭 변경 (GAPI -> 장기유지보너스) : 2017.02.21 백성흠 수정
	유지FYC		numeric(18,0) default 0,
	환수FYC		numeric(18,0) default 0,
	부활FYC		numeric(18,0) default 0,
	SC			numeric(18,0) default 0,
	NSC			numeric(18,0) default 0,
	수금수당	numeric(18,0) default 0,

	업적보너스	numeric(18,0) default 0,	
	우대보너스	numeric(18,0) default 0,
	SpecialPB	numeric(18,0) default 0
)


insert #결과
       (증권번호, 모집자코드, 수금자코드, 계약자명, 상태, 상품명, 계약일자, 납입방법, 납입회차, 보험료, 환산보험료, 최종납입일,
	    BC, OV, 장기유지보너스, 유지FYC, 환수FYC, 부활FYC, 월초구분,
		업적보너스, 우대보너스, SpecialPB)
select 증권번호, 모집자코드, 수금자코드, 계약자명, 계약상세상태, 주보종명, left(replace(계약일자,'-',''),8), 납입주기명, 당월입금회차, 납입보험료, SC금액, left(최종납입년월,8),
       (모집BC1차년도+유지BC1차년도+부활BC1차년도-환수BC1차년도-승환환수BC1차년도+승환취소BC1차년도+
        유지BC2차년도+부활BC2차년도-환수BC2차년도+유지BC3차년도-환수BC3차년도) as BC,             	
	   (GA유지OV-GA환수OV+GA부활OV) as OV, 
       (ISNULL(장기유지보너스지급,0) - ISNULL(장기유지보너스환수,0)) AS 장기유지보너스,	
	   유지FYC, 환수FYC, 부활FYC, 
	   (case when 납입주기명 = '월납' and 당월모집SC > 0 then '+' 
	         else (case when 계약상태 in ('청약철회','반송','해지') then '-' else '0' end)
			 end) AS 월초구분,
       (ISNULL(업적보너스지급,0) - ISNULL(업적보너스환수,0)) AS 업적보너스, 
	   (ISNULL(우대보너스지급,0) - ISNULL(우대보너스환수,0)) AS 우대보너스, 
	   (ISNULL(SpecialPB지급,0)  - ISNULL(SpecialPB환수,0))  AS SpecialPB	   
  from RAW2_메트라이프_증번별 (NOLOCK)
 where 업적년월 = @업적년월
   and 증권번호 not like '%건%'  --전체 합계칸 제거

/*
------------------------------------------------------------------------------------
delete 증권번호별월초 where 업적년월 = @업적년월 and 제휴사명 = '메트라이프'

insert 증권번호별월초
       (업적년월, 제휴사명, 증권번호, 보험료, 월초구분, 비고)
select @업적년월, '메트라이프', replace(증권번호,'-',''), 보험료, 월초구분, ''
  from #결과
 where 월초구분 in ('+','-')
------------------------------------------------------------------------------------
*/
 
update #결과 
   set SC  = (select SUM(당월모집SC) from RAW2_메트라이프_증번별 where 업적년월 = @업적년월),
       NSC = (select SUM(당월모집SC+부활SC-환수SC) from RAW2_메트라이프_증번별 where 업적년월 = @업적년월)


-- OA1 (당월모집SC+부활SC-환수SC => NSC)
update a set a.OA  = case when b.계약상태 = '청약철회' then b.환수SC * @OA1지급율 * -1 else (b.당월모집SC-환수SC+부활SC) * @OA1지급율 end, --(b.당월모집SC+b.부활SC-b.환수SC) * 0.20,
             a.OA2 = 0,
			 /*
			           b.당월모집SC * case when SC >= 30000000 and SC < 50000000 then 0.02
                                         else case when SC >= 50000000 and SC < 70000000 then 0.04
                                              else case when SC >= 70000000 and SC < 100000000 then 0.08
                                                   else case when SC >= 100000000 then 0.15 else 0 end end end end,
             */
             a.PB1 = (b.당월모집SC+b.부활SC-b.환수SC) * @PB1지급율,
			 /*
			           (b.당월모집SC+b.부활SC-b.환수SC) * 
                                    case when NSC >= 150000000  then 0.50
                                         else case when NSC < 150000000 and NSC >= 20000000 then 0.40
                                              else case when @영업차월 >= 7 then 0 else 0.40 end end end,
	         */
             a.PB2 =  0
			 /*
			           b.당월모집SC * 
                                    case when SC >= 100000000  then 0.12
                                         else case when SC >= 70000000 then 0.08
                                              else case when SC >= 50000000 then 0.04 else 0 end end end
			 */
  from #결과 a, RAW2_메트라이프_증번별 b (NOLOCK)
 where a.증권번호 = b.증권번호
   and b.업적년월 = @업적년월  



/*
 분기별로 계산되는 값은 0.02 % 지급율이 아니라
 최근 3개월치 당월모집SC 평균값으로 계산함 
 (예: 2015.02월 기준인 경우 -> 최근 3개월 : 2014.12, 최근2개월 : 2015.01, 최근 1개월 : 2015.02 월 자료임)
  -> 최근 1개월 : 2015.02 월 자료는 청약철회/반송건은 제외하고, 나머진 최근 2 ~ 3개월 자료는 모두 포함
*/
-- PC1 (장기운영PC) = PC1 -----------------------------------------------------------------------------------------//시작
if substring(@업적년월,5,2) in ('02','05','08','11')
begin
    declare @모집SC3개월평균지급액 float

	 --1.최근 3개월
     select 증권번호, 모집자코드, 수금자코드, 계약자명, 계약상세상태, 주보종명, left(replace(계약일자,'-',''),8) 계약일자, 납입주기명, 
	        (CASE WHEN 계약상세상태 = '정상' THEN 당월입금회차+2 ELSE 당월입금회차 END) AS 당월입금회차,   --2개월 전 회차이므로 회차+2 (이유:표준지급수수료 때문에) : 2017.10.25 백성흠
			납입보험료, SC금액, left(최종납입년월,8) 최종납입일,
           (당월모집SC) as PC1
      into #PC1
      from RAW2_메트라이프_증번별 (NOLOCK) 
     where 업적년월 = LEFT(convert(varchar(10),dateadd(day,-1,DATEADD(month,-1, left(@업적년월,6)+'01')),112),6)
	   and 증권번호 not like '%건%'  --전체 합계칸 제거
	   and 당월모집SC <> 0
     --1.최근 2개월
	 union all
     select 증권번호, 모집자코드, 수금자코드, 계약자명, 계약상세상태, 주보종명, left(replace(계약일자,'-',''),8) 계약일자, 납입주기명, 	        
			(CASE WHEN 계약상세상태 = '정상' THEN 당월입금회차+1 ELSE 당월입금회차 END) AS 당월입금회차,   --1개월 전 회차이므로 회차+1 (이유:표준지급수수료 때문에) : 2017.10.25 백성흠
			납입보험료, SC금액, left(최종납입년월,8) 최종납입일,
           (당월모집SC) as PC1    
      from RAW2_메트라이프_증번별 (NOLOCK) 
     where 업적년월 = LEFT(convert(varchar(10),dateadd(day,-1,DATEADD(month,0,left(@업적년월,6)+'01')),112),6)
	   and 증권번호 not like '%건%'  --전체 합계칸 제거
	   and 당월모집SC <> 0
     union all
	 --당월 자료 (※ 환수자료 : 마감후청약철회,청약철회,반송  는 당월에서만 참조한다) -> ※ 이유 : 메트라이프는 매월 누적해서 자료가 나오므로..
    select 증권번호, 모집자코드, 수금자코드, 계약자명, 계약상세상태, 주보종명, left(replace(계약일자,'-',''),8) 계약일자, 납입주기명, 당월입금회차, 납입보험료, SC금액, left(최종납입년월,8),
           (case when 계약상세상태 not in ('마감후청약철회','청약철회','반송') then 당월모집SC  else SC금액 * -1 end) PC1
      from RAW2_메트라이프_증번별 (NOLOCK) 
     where 업적년월 =  @업적년월
	   and 증권번호 not like '%건%'  --전체 합계칸 제거

	 
   select @모집SC3개월평균지급액 = (sum(PC1) / 3)  from #PC1
   
    update a   set a.수금자코드 = b.수금자코드
      from #PC1 a, #결과 b
     where a.증권번호 = b.증권번호 

    --※ @장기운영PC지급액 관련 작업시  : NFP GA의 수입수수료 SP 참조할 것.
	--3개월평균SC * 지급율 4%(고정, 영업차월 25회차 이상시 4%, 25미만시 2%) *전월2회응당수금율39.7%(지급율70% : 매월 담당자가 PC1지급율 셋팅)
    insert #결과
           (증권번호, 모집자코드, 수금자코드, 계약자명, 상태, 상품명, 계약일자, 납입방법, 납입회차, 보험료, 환산보험료, 최종납입일, PC1)
    select 증권번호, 모집자코드, 수금자코드, 계약자명, 계약상세상태, 주보종명, 계약일자, 납입주기명, 당월입금회차, 납입보험료, SC금액, 최종납입일,
	       ((PC1/@모집SC3개월평균지급액*@장기운영PC지급액) /3) as PC1
      from #PC1
end 
-- PC1 (장기운영PC) = PC1 -----------------------------------------------------------------------------------------//끝

--PC2 (장기우대PC)  -----------------------------------------------------------------------------------------//시작
if substring(@업적년월,5,2) in ('02','05','08','11')
begin
    select 증권번호, 모집자코드, 수금자코드, 계약자명, 계약상세상태, 주보종명, left(replace(계약일자,'-',''),8) 계약일자, 납입주기명, 
	       (CASE WHEN 계약상세상태 = '정상' THEN 당월입금회차+2 ELSE 당월입금회차 END) AS 당월입금회차,   --2개월 전 회차이므로 회차+2 (이유:표준지급수수료 때문에) : 2017.10.25 백성흠
	       납입보험료, SC금액, left(최종납입년월,8) 최종납입일,
           (당월모집SC-환수SC) as PC2
      into #세달전
      from RAW2_메트라이프_증번별 (NOLOCK) 
     where 업적년월 between LEFT(convert(varchar(10),dateadd(day,-1,DATEADD(month,-1, left(@업적년월,6)+'01')),112),6)  and @업적년월 
	   and 증권번호 not like '%건%'  --전체 합계칸 제거
	   and 당월모집SC-환수SC <> 0
	   and 당월입금회차 = 1
	   and 계약상세상태 = '정상'
	   and 당월입금회차 - 전월입금회차 = 1
     union all
    select 증권번호, 모집자코드, 수금자코드, 계약자명, 계약상세상태, 주보종명, left(replace(계약일자,'-',''),8) 계약일자, 납입주기명, 
		   (CASE WHEN 당월입금회차 = 1 THEN 당월입금회차+2 ELSE 당월입금회차 END) AS 당월입금회차,   --2개월 전 회차이므로 회차+2 (이유:표준지급수수료 때문에) : 2017.10.25 백성흠
	       납입보험료, SC금액, left(최종납입년월,8),
           (당월모집SC-환수SC) as PC2
      from RAW2_메트라이프_증번별  (NOLOCK)
     where 업적년월 between LEFT(convert(varchar(10),dateadd(day,-1,DATEADD(month,-1, left(@업적년월,6)+'01')),112),6)  and @업적년월 
	   and 증권번호 not like '%건%'  --전체 합계칸 제거
	   and 계약상태 = '청약철회'

    update a
       set a.수금자코드 = b.수금자코드
      from #세달전 a, #결과 b
     where a.증권번호 = b.증권번호 

    insert #결과
           (증권번호, 모집자코드, 수금자코드, 계약자명, 상태, 상품명, 계약일자, 납입방법, 납입회차, 보험료, 환산보험료, 최종납입일,PC2 )    
    select 증권번호, 모집자코드, 수금자코드, 계약자명, 계약상세상태, 주보종명, 계약일자, 납입주기명, 당월입금회차, 납입보험료, SC금액, 최종납입일, PC2*(@PC2지급율)/3
      from #세달전

end 
--PC2 (장기우대PC)  -----------------------------------------------------------------------------------------//끝

-- PC3 (유지율우대PC)  -----------------------------------------------------------------------------------------//시작
if @업적년월 <= '202005' -- 2020-07-21, 규정이 변경됨
begin
    insert #결과(증권번호, 모집자코드, 수금자코드, 계약자명, 상태, 상품명, 계약일자, 납입방법, 납입회차, 보험료, 환산보험료, 최종납입일, PC3)
    select 증권번호, 모집자코드, 수금자코드, 계약자명, 계약상세상태, 주보종명, left(replace(계약일자,'-',''),8) 계약일자, 납입주기명, 당월입금회차, 납입보험료, SC금액, left(최종납입년월,8),
           ((당월모집SC+부활SC-환수SC) * @PC3지급율 * 0.5) as PC3
    from RAW2_메트라이프_증번별 (NOLOCK)
    where 업적년월 = @업적년월
    and 증권번호 not like '%건%'  --전체 합계칸 제거
    and @영업차월 >= 7

    select *
    into #두달전
    from RAW2_메트라이프_증번별 (NOLOCK)
    where 업적년월 = left(convert(varchar(10),DATEADD(month,-2,@업적일자),112),6)
    and 증권번호 not like '%건%'  --전체 합계칸 제거

    update a  set a.수금자코드 = b.수금자코드
    from #두달전 a, #결과 b
    where a.증권번호 = b.증권번호
    ;

    insert #결과(증권번호, 모집자코드, 수금자코드, 계약자명, 상태, 상품명, 계약일자, 납입방법, 납입회차, 보험료, 환산보험료, 최종납입일, PC3)
    select 증권번호, 모집자코드, 수금자코드, 계약자명, 계약상세상태, 주보종명, left(replace(계약일자,'-',''),8) 계약일자, 납입주기명,        
            (CASE WHEN 당월입금회차 = 1 THEN 3 ELSE 당월입금회차 END) AS 당월입금회차,   --2개월 전 회차이므로 회차+2 (이유:표준지급수수료 때문에) : 2017.10.25 백성흠
            납입보험료, SC금액, left(최종납입년월,8),
            ((당월모집SC+부활SC-환수SC) * @PC3지급율_두달전 * 0.5) as PC3
    from #두달전
    ;
end
else
begin
    insert #결과
        (증권번호, 모집자코드, 수금자코드, 계약자명, 상태, 상품명, 계약일자, 납입방법, 납입회차, 보험료, 환산보험료, 최종납입일, PC3)
    select 증권번호, 모집자코드, 수금자코드, 계약자명, 계약상세상태, 주보종명, left(replace(계약일자,'-',''),8) 계약일자, 납입주기명, 당월입금회차, 납입보험료, SC금액, left(최종납입년월,8),
        -- ((당월모집SC+부활SC-환수SC) * @PC3지급율 * 0.5) as PC3
        ((당월모집SC+부활SC-환수SC) * @PC3지급율) as PC3
    from RAW2_메트라이프_증번별 (NOLOCK)
    where 업적년월 = @업적년월
    and 증권번호 not like '%건%'  --전체 합계칸 제거
    and @영업차월 >= 7
end -- End of if-else
-- PC3 (유지율우대PC)  -----------------------------------------------------------------------------------------//끝


update #결과 set 계약일자 = left(replace(replace(replace(replace(계약일자,'/',''),'-',''),'.',''),' ',''),8)

-- 2016.04.06 로직 추가
-- 증권번호 앞 0 제거 -------------------------------------------------------
while 1=1 
begin
	  update #결과 set 증권번호 = substring(증권번호,2,50) where 증권번호 like '0%'
	  if @@ROWCOUNT = 0 break
end
-----------------------------------------------------------------------------
 
-- 모집자코드/수금자코드 앞 0 제거 ----------------------------------------------------------------
while 1=1 
begin
	  update #결과 set 모집자코드 = substring(모집자코드,2,50) where 모집자코드 like '0%'
	  if @@ROWCOUNT = 0 break
end

while 1=1 
begin
	  update #결과 set 수금자코드 = substring(수금자코드,2,50) where 수금자코드 like '0%'
	  if @@ROWCOUNT = 0 break
end
---------------------------------------------------------------------------------------------------

--- 매칭 -----------------------------------------------------------------------------------------------------------------------------
update #결과 set 계약일자   = isnull((select top 1 계약일자   from #결과 a where a.증권번호 = #결과.증권번호 and isnull(계약일자,'')  <> ''),'')
update #결과 set 납입방법   = isnull((select top 1 납입방법   from #결과 a where a.증권번호 = #결과.증권번호 and isnull(납입방법,'')  <> ''),'')   
update #결과 set 보험료     = isnull((select top 1 보험료     from #결과 a where a.증권번호 = #결과.증권번호 and isnull(보험료,0)     <> 0 ),0 )   
update #결과 set 최종납입일 = isnull((select max(최종납입일)  from #결과 a where a.증권번호 = #결과.증권번호 and isnull(최종납입일,'')<> ''),'')
update #결과 set 상품명     = isnull((select top 1 상품명     from #결과 a where a.증권번호 = #결과.증권번호 and isnull(상품명,  '')  <> ''),'')   
update #결과 set 계약자명	= isnull((select top 1 계약자명	  from #결과 a where a.증권번호 = #결과.증권번호 and isnull(계약자명,	'')<> ''),'')   
update #결과 set 상품구분   = isnull((select top 1 상품구분   from #결과 a where a.증권번호 = #결과.증권번호 and isnull(상품구분,'')  <> ''),'')   


--1.모집사원 공백시 반영 : (※2020.08.12 백성흠 추가)
UPDATE #결과 
   SET 모집자코드 = ISNULL((SELECT TOP 1 모집자코드	FROM #결과 A WHERE A.증권번호 = #결과.증권번호 AND ISNULL(모집자코드,'')  <> ''),'') 
  WHERE ISNULL(모집자코드,'') = ''

--2.수금자코드 공백시 반영 : (※2020.08.12 백성흠 추가)
UPDATE #결과 
   SET 수금자코드 = ISNULL((SELECT TOP 1 수금자코드	FROM #결과 A WHERE A.증권번호 = #결과.증권번호 AND ISNULL(수금자코드,'')  <> ''),'') 
  WHERE ISNULL(수금자코드,'') = ''
-----------------------------------------------------------------------------------------------------------------------------------------


-- 결과 저장 -------------------------------------------------------------------------------------------------------//시작
delete from Pay_메트라이프 where 업적년월 = @업적년월
 
-- 예외처리 : 임차지원OA상환, OAPlus환수, Claw-Back환수액
insert Pay_메트라이프
       (업적년월,증권번호,계약코드,조직명,모집사원,수금사원,계약일자,납입방법,유지회차,
        보험료,환산보험료,최종납입일,계약자명, 상태, 상품명,
        BC,OA,OA2,PB1,PB2,PC1,PC2,PC3,OV,장기유지보너스,FYC, 임차지원OA,임차지원OA상환,DS상환,OAPlus환수,OAPlus지급,
        수금수당, 업적보너스, 우대보너스, SpecialPB, 합계, 
        비고,등록자,시스템일자)       
select @업적년월, 
       증권번호, 
	   '' AS 계약코드, 
	   '' AS 조직명, 
	   모집자코드, 
	   수금자코드, 
	   MAX(계약일자)   AS 계약일자, 
	   납입방법, 
	   납입회차,
       MAX(보험료)     AS 보험료, 
	   환산보험료, 
	   MAX(최종납입일) AS 최종납입일, 
	   MAX(계약자명)   AS 계약자명, 
	   상태, 
	   MAX(상품명)     AS 상품명,
       sum(BC), sum(OA), sum(OA2), sum(PB1), sum(PB2), sum(PC1), sum(PC2), sum(PC3), sum(OV), sum(장기유지보너스), sum(유지FYC-환수FYC+부활FYC), 0, 0, 0, 0, 0,
       sum(수금수당), sum(업적보너스) as 업적보너스, sum(우대보너스) as 우대보너스, sum(SpecialPB) as SpecialPB,

	   --합계
       sum(BC)+sum(OA)+sum(OA2)+sum(PB1)+sum(PB2)+sum(PC1)+sum(PC2)+sum(PC3)+sum(OV)+sum(장기유지보너스)+sum(유지FYC-환수FYC+부활FYC)+sum(수금수당)+
	   sum(업적보너스)+sum(우대보너스)+sum(SpecialPB),

       '' AS 비고, 
	   @등록자, 
	   GETDATE()
  from #결과
 where BC+OA+OA2+PB1+PB2+PC1+PC2+PC3+OV+장기유지보너스+유지FYC+환수FYC+부활FYC+수금수당+업적보너스+우대보너스+SpecialPB <> 0
 group by 증권번호, 모집자코드, 수금자코드, 납입방법, 납입회차, 환산보험료, 상태
-- 결과 저장 -------------------------------------------------------------------------------------------------------//끝 


