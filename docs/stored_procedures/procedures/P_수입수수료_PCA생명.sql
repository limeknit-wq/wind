
-- exec P_수입수수료_PCA생명 '201911','ADMIN'
CREATE procedure [dbo].[P_수입수수료_PCA생명]
	 @업적년월 varchar(10) = ''
	,@등록자   varchar(10) = ''
as

/*
declare @성과지급율 float

select @성과지급율 = 성과지급율/100
  from Pay_동양생명_기초자료 
 where 업적년월 = @업적년월
*/

create table #PCA생명
(
	증권번호	varchar(50) not null,
	모집자코드	varchar(50) null,
	수금자코드	varchar(50) null,
	지점코드	varchar(50) null,
	상태		varchar(50) default '',
	상품명		varchar(100) null,
	납입회차	numeric(18) null,
	계약일자	varchar(10) null,
	납입방법	varchar(50) null,
	보험료		numeric(18) default 0,
	환산보험료	numeric(18) default 0,
	최종납입일	varchar(10) null,
	월초구분	varchar(5) null,
	환산구분	varchar(5) null,

	BC			numeric(18) default 0,
	ISI			numeric(18) default 0,
	ISI추가		numeric(18) default 0,	
	GAI			numeric(18) default 0,
	GAI추가		numeric(18) default 0,
	PB			numeric(18) default 0,
	PB추가		numeric(18) default 0,	
	PB2			numeric(18) default 0,
	PB2추가		numeric(18) default 0,
	PMB			numeric(18) default 0,
	PMB추가		numeric(18) default 0
)

-- 환수성과, 환수운영,환수임차지원,환수모집, 환수환산Canp ----------------------------------------------------------------------------
--delete 증권번호별월초 where 업적년월 = @업적년월 and 제휴사명 = 'PCA생명'

-- 신계약 -----------------------------------------------------------------------------------------------------------------------
-- 환산보험료 = 발생커미션 항목으로 대체함(※2017.06.13 백성흠)
insert #PCA생명 
      (증권번호, 모집자코드, 수금자코드, 지점코드, 상품명, 납입회차, 계약일자, 납입방법, 보험료, 환산보험료, 최종납입일,월초구분,
       BC,ISI,ISI추가,GAI,GAI추가,PB,PB추가,상태)
select 증권번호, 모집코드, 수금코드, '', 상품명, 납입회차, 청약일, 납방, 
       입금보험료, 
	   발생커미션 AS 환산보험료, -- 환산보험료 = 발생커미션 항목으로 대체함(※2017.06.13 백성흠)
	   응당월,
       case when left(청약일,6) = left(@업적년월,6) then '초회' else '유지' end,
       발생커미션, ISI, ISI추가, GAI, GAI추가, PB, PB추가, '유지'
  from RAW2_PCA생명_인센티브 (NOLOCK)
 where 업적년월 = @업적년월

insert #PCA생명 
      (증권번호, 모집자코드, 수금자코드, 지점코드, 상품명, 납입회차, 계약일자, 납입방법, 보험료, 환산보험료, 최종납입일,월초구분,
       PB2,PB2추가,PMB,PMB추가, 상태)
select 증권번호, 인사번호, 인사번호, '', 상품명, 유지회차, 계약일자, 납입방법, 합계보험료, 0 AS 환산보험료, 처리일자,
       (case when left(계약일자,6) = left(@업적년월,6) then '초회' else '유지' end) AS 월초구분,
       PB2, PB2추가, PMB, PMB추가, '유지'
  from RAW2_PCA생명_인센티브2 (NOLOCK)
 where 업적년월 = @업적년월

---------------------------------------------------------------------------------------------------------------------------------------
/* 결과반영 */
select 증권번호, 모집자코드, 수금자코드, 상품명, 납입회차, 계약일자, 납입방법, 보험료, 환산보험료, 최종납입일, 상태, 월초구분,
       SUM(BC) BC, SUM(ISI) ISI, SUM(ISI추가) ISI추가, 
       SUM(GAI) GAI,SUM(GAI추가) GAI추가,	SUM(PB) PB, SUM(PB추가) PB추가, 
       SUM(PB2) PB2, SUM(PB2추가) PB2추가, 
       SUM(PMB) PMB,SUM(PMB추가) 환수모집,SUM(PMB추가) PMB추가
  into #결과       
  from #PCA생명
 group by 증권번호, 모집자코드, 수금자코드, 상품명, 납입회차, 계약일자, 납입방법, 보험료, 환산보험료, 최종납입일, 상태, 월초구분  


update #결과 set 계약일자 = left(replace(replace(replace(replace(계약일자,'/',''),'-',''),'.',''),' ',''),8);

-- 매칭 ------------------------------------------------------------------------------------------------------------------------------------------
update #결과 set 계약일자	= isnull((select top 1 계약일자		from #결과 a where a.증권번호 = #결과.증권번호 and isnull(계약일자,'')  <> ''),'')
update #결과 set 납입방법	= isnull((select top 1 납입방법		from #결과 a where a.증권번호 = #결과.증권번호 and isnull(납입방법,'')  <> ''),'')   
update #결과 set 보험료		= isnull((select top 1 보험료		from #결과 a where a.증권번호 = #결과.증권번호 and isnull(보험료,0)     <> 0 ),0 )   
update #결과 set 최종납입일	= isnull((select top 1 최종납입일	from #결과 a where a.증권번호 = #결과.증권번호 and isnull(최종납입일,'')<> ''),'')
update #결과 set 상품명		= isnull((select top 1 상품명		from #결과 a where a.증권번호 = #결과.증권번호 and isnull(상품명,  '')  <> ''),'')   
--------------------------------------------------------------------------------------------------------------------------------------------------

-- 2016.03.16 로직 추가
-- 증권번호 앞 0 제거 -------------------------------------------------------
while 1=1 
begin
	  update #결과 set 증권번호 = substring(증권번호,2,50) where 증권번호 like '0%'
	  if @@ROWCOUNT = 0 break
end
-----------------------------------------------------------------------------

--결과 저장 --------------------------------------------------------------------------------------------------------------------------
--1.삭제
delete Pay_PCA생명 where 업적년월 = @업적년월;

--2.저장
insert Pay_PCA생명
       (업적년월, 증권번호, 계약코드, 납입회차, 조직명, 모집사원, 수금사원, 계약일자, 납입방법, 보험료, 환산보험료, 최종납입일, 초회구분,
        BC,ISI,ISI추가,GAI,GAI추가,PB,PB추가,PB2,PB2추가,PMB,PMB추가, 합계,
        구분, 상세구분, 비고, 상태, 상품명, 등록자, 시스템일자)
select @업적년월, 증권번호, '', 납입회차, '', 모집자코드, 수금자코드, 계약일자, 납입방법, 보험료, 환산보험료, 최종납입일, 월초구분,

       BC,ISI,ISI추가,GAI,GAI추가,PB,PB추가,PB2,PB2추가,PMB,PMB추가,
	    --합계
       BC+ISI+ISI추가+GAI+GAI추가+PB+PB추가+PB2+PB2추가+PMB+PMB추가,

       '' AS 구분, 
	   '' AS 상세구분, 
	   '' AS 비고, 
	   상태, 
	   상품명, 
	   @등록자, 
	   GETDATE()
  from #결과

  DROP TABLE #PCA생명;
---------------------------------------------------------------------------------------------------------------------------------------

