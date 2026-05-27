

-- P_수입수수료_한화생명 '201911','ADMIN'
CREATE procedure [dbo].[P_수입수수료_한화생명_20211117]
	 @업적년월 varchar(10) = ''
	,@등록자   varchar(10) = ''
as

declare @생산성PDB율 FLOAT = 0,       @유지PB1율 FLOAT = 0,           @유지PB2율 FLOAT = 0,     @등급GB율 FLOAT = 0, 
        @생산성PDB가삭감율 FLOAT = 0, @생산성PDB1204이전율 FLOAT = 0, @보장실적우대율 FLOAT = 0

select @생산성PDB율 = 생산성PDB율/100,  @유지PB1율 = 유지PB1율/100, @유지PB2율 = 유지PB2율/100, @등급GB율 = 등급GB율/100,
       @생산성PDB가삭감율 = 생산성PDB가삭감율/100, @생산성PDB1204이전율 = 생산성PDB1204이전율/100, @보장실적우대율 = ISNULL(보장실적우대율,0)/100
  from Pay_한화생명_기초자료 (NOLOCK)
 where 업적년월 = @업적년월  

-------------------------------------------------------------------------------//시작
create table #결과 (
	증권번호		 varchar(50) null,
	상태			 varchar(50) default '',
	모집자코드		 varchar(20) null,
	수금자코드		 varchar(20) null,
	계약자명		 varchar(50) null,
	상품명			 varchar(100) null,
	보험료			 numeric(18,0) default 0,
	환산보험료		 numeric(18,0) default 0,
	월초구분		 varchar(5) null,
	납입회차		 int,
	계약일자		 varchar(10),
	최종납입일		 varchar(10),
	납입방법         varchar(20) default '',

	초년도모집		  numeric(18,0) default 0,
	고객관리		  numeric(18,0) default 0,
	생산성PDB		  numeric(18,0) default 0,
	생산성PDB1204이전 numeric(18,0) default 0,
	환수부활		  numeric(18,0) default 0,
	유지PB1205이후	  numeric(18,0) default 0,  
	유지PB1205이전	  numeric(18,0) default 0,   
	등급GB			  numeric(18,0) default 0,
	장기정착RB		  numeric(18,0) default 0,
	운영사무지원	  numeric(18,0) default 0,
	운영사무부활	  numeric(18,0) default 0,
	전략상품		  numeric(18,0) default 0,
	RC				  numeric(18,0) default 0,
	생산성PDB환수	  numeric(18,0) default 0,
	선지급환수		  numeric(18,0) default 0,
	장기유지보너스	  numeric(18,0) default 0,
	운영사무환수      numeric(18,0) default 0,
	보장실적우대      numeric(18,0) default 0,
    성과보너스        numeric(18,0) default 0, -- 2020-02-19, 추가
	보종              varchar(50) default ''   --기타,연금,종신(2020.05월 업적분부터 적용)
)
create nonclustered index aa_idx on #결과(증권번호)

create table #기준정보 (
	증권번호		varchar(50) null,
    계약일자		varchar(10) null,
	환산보험료		numeric(18,0) default 0
)
create nonclustered index bb_idx on #기준정보(증권번호)
-------------------------------------------------------------------------------//끝


-- 환산보험료 : 총환산월초
-- PAYM_CYCL_CODE = '0' 일시납 제외
insert #결과
       (증권번호, 모집자코드, 수금자코드, 생산성PDB, 보장실적우대, 초년도모집, 보험료, 월초구분, 납입회차, 계약일자, 상품명, 계약자명, 상태, 환산보험료, 최종납입일, 보종)
select 증권번호, 모집자, 모집자
       ,(CASE WHEN PAYM_CYCL_CODE = '0' THEN 0 ELSE (총환산월초 * @생산성PDB율) + (총환산월초 * @생산성PDB가삭감율) END) AS 생산성PDB  -- 생산성PDB : 생산성PDB + 가삭감
	   ,(CASE WHEN PAYM_CYCL_CODE = '0' THEN 0 ELSE (총환산월초 * @보장실적우대율) END) AS 보장실적우대
       ,FYC모집수수료, 보험료1 AS 보험료
       ,(case when PAYM_CYCL_CODE <> '0' then '+' else '0' end) AS 월초구분
	   ,1 AS 납입회차, 계약일자, 상품명, 계약자명, '정상', 총환산월초
	   ,LEFT(@업적년월,6) AS 최종납입일
	   ,ISNULL(상품군,'') AS 보종
 from RAW2_한화생명_신계약건별업적 (NOLOCK)
 where 업적년월 = @업적년월
   and 증권번호 NOT IN ('','계','합계')

 /*
-------------------------------------------------------------------------------
delete 증권번호별월초 where 업적년월 = @업적년월 and 제휴사명 = '한화생명';

insert 증권번호별월초
       (업적년월, 제휴사명, 증권번호, 보험료, 월초구분, 비고)
select @업적년월, '한화생명', replace(증권번호,'-',''),보험료, 월초구분, ''
  from #결과
 where 월초구분 in ('+','-')
-------------------------------------------------------------------------------
*/

-- 유지PB1205이후 : 당월(FYC) - 환수(FYC) + RC
insert #결과
       (증권번호, 모집자코드, 수금자코드, /* 초년도모집, */ 유지PB1205이후, 유지PB1205이전, 등급GB, 납입회차, 계약일자 )
select 증권번호, 모집자, 수금자,
       -- case when 회차 = 1 then 수당금액 else 0 end 초년도모집, 
       (case when (replace(계약일자,'.','') >=  '20120501' and replace(계약일자,'.','') <= '20140430') then 수당금액*@유지PB1율 else 0 end) as 유지PB1,  
       (case when replace(계약일자,'.','') <   '20120501' then 수당금액*@유지PB2율 else 0 end) as 유지PB2,
       수당금액*@등급GB율, 회차, 계약일자
  from RAW2_한화생명_당월FYC (NOLOCK)
 where 업적년월 = @업적년월 

-- 유지PB1205이후 : 당월(FYC) - 환수(FYC) + RC(RC12.5~)
-- 2020-02-19, 성과보너스추가
insert #결과
       (증권번호, 모집자코드, 수금자코드, 고객관리, 유지PB1205이후,  유지PB1205이전, 전략상품, RC, 장기유지보너스, 성과보너스, 납입회차, 계약일자)
select 증권번호, 모집자, 모집자, 
       (case when replace(수수료코드,' ','') = 'D094'  then 수당금액 else 0 end) as 고객관리,
       (case when (계약일자 >= '20120501' and 계약일자 <= '20140430') and replace(수수료코드,' ','') = 'D104'  then 수당금액 * @유지PB1율 else 0 end) as 유지PB1,	   
       (case when 계약일자 <   '20120501' and replace(수수료코드,' ','') = 'D104'  then 수당금액 * @유지PB2율 else 0 end) as 유지PB2,
	   (case when                             replace(수수료코드,' ','') = 'D142'  then 수당금액 else 0 end) as 전략상품,   --D142	(대리점)전략상품수수료(2016)
	   (case when                             replace(수수료코드,' ','') = 'D104'  then 수당금액 else 0 end) as RC,
	   (case when replace(수수료코드,' ','') = 'D137' or replace(수수료코드,' ','') = 'K065' or replace(수수료코드,' ','') = 'D149' then 수당금액 else 0 end) as 장기유지보너스, -- 2021.06.18 김세연대리 요청: D139 코드 추가
       (case when replace(수수료코드,' ','') = 'D147'  then 수당금액 else 0 end) as 성과보너스, -- (대리점)성과보너스
	   납회, 계약일자
  from RAW2_한화생명_초년도FYC (NOLOCK)
 where 업적년월 = @업적년월 


-- 유지PB1205이후 : 당월(FYC) - 환수(FYC) + RC 
insert #결과
       (증권번호, 모집자코드, 수금자코드, 유지PB1205이후, 유지PB1205이전, 등급GB, 납입회차, 계약일자)
select 증권번호, 모집인코드, 모집인코드, 
       (case when (계약일자 >= '20120501') then 수당금액*@유지PB1율*-1 else 0 end) as 유지PB1,
	   --(case when (계약일자 >= '20120501' and 계약일자 <= '20140430') then 수당금액*@유지PB1율*-1 else 0 end) as 유지PB1,  --※2015.11.23 백성흠 수정
       (case when 계약일자 <   '20120501' then 수당금액*@유지PB2율*-1 else 0 end) as 유지PB2,
       (case when not(수당코드명 like '%RC%') then 수당금액*@등급GB율*-1 else 0 end) as 등급GB,
	   회차, 계약일자
 from RAW2_한화생명_환수FYCRC (NOLOCK)
 where 업적년월 = @업적년월  


update a
set    구분 = ltrim(rtrim(구분))
from   RAW2_한화생명_환수수수료 as a
where  업적년월 = @업적년월

if @업적년월 <= '202002'
begin
    insert #결과
       (증권번호, 모집자코드, 수금자코드, 환수부활, 운영사무부활, 선지급환수, 생산성PDB환수, 전략상품, 운영사무환수, 납입회차, 계약일자)
    select 증권번호, 모집자, 수금자, 
           (case when 구분 = '생산성'   and 감소구분코드 = '19' then 환수수수료 else 0 end) as 환수부활,
           (case when 구분 = '운영'     and 감소구분코드 = '19' then 환수수수료 else 0 end) as 운영사무부활,       
            (case when 구분 ='FYC/RC' then  환수수수료*-1 else 0 end) as 선지급환수,
            (case when 구분 = '생산성'   and 감소구분코드 <> '19' then 환수수수료*-1 else 0 end) as 생산성PDB환수,
            (case when 구분 LIKE '전략상품%' and 감소구분코드 <> '19' then 환수수수료*-1 else 0 end) as 전략상품,
            (case when 구분 = '운영'     and 감소구분코드 <> '19' then 환수수수료*-1 else 0 end) as 운영사무환수,
            최종납회, 계약일자
    from    dbo.RAW2_한화생명_환수수수료 (NOLOCK)
    where   업적년월 = @업적년월
end
else
begin
    -- 2020-04-17, 안현주과장, 원장내용변경으로 환수수수료 반경요청
    -- 감소구분코드 기준으로 부활=환수부활 / 나머지=선지급환수로만 처리
    insert #결과
        (증권번호, 모집자코드, 수금자코드, 환수부활, 운영사무부활, 선지급환수, 생산성PDB환수, 전략상품, 운영사무환수, 납입회차, 계약일자)
    select  증권번호, 모집자, 수금자, 
            (case when 감소구분코드 = '19' then 환수수수료 else 0 end) as 환수부활,
            0 as 운영사무부활,
            (case when 감소구분코드 <> '19' then  환수수수료*-1 else 0 end) as 선지급환수,
            0 as 생산성PDB환수,
            0 as 전략상품,
            0 as 운영사무환수,
            최종납회, 계약일자
    from    dbo.RAW2_한화생명_환수수수료 (NOLOCK)
    where   업적년월 = @업적년월
end -- End of if-else
 
-- 생산성PDB(~ 12.04) 계산 ------------------------------------------------------//시작
insert #결과
       (증권번호, 모집자코드, 수금자코드, 생산성PDB1204이전, 납입회차, 계약일자)
select 증권번호, 모집자, 수금자, (환수업적 * @생산성PDB1204이전율*-1), 미유지회차, 계약일자
  from RAW2_한화생명_환수업적 (NOLOCK)
 where 업적년월 = @업적년월  
   and 계약일자 < '20120501'
-- 생산성PDB(~ 12.04) 계산 ------------------------------------------------------//끝


------------------------------------------------------------
update a 
   set a.상품명 = b.상품명,
       a.계약자명 = b.계약자명,
	   a.최종납입일 = b.최종납월
  from #결과 a, RAW2_한화생명_수금건별업적 b  (NOLOCK)
 where a.증권번호 = b.증권번호
   and b.업적년월 = @업적년월
------------------------------------------------------------

 /************************************************************
              기준정보 자료 저장 (시작)
 *************************************************************/
 --1.기준정보 저장 (환산보험료 : 총환산월초)
 insert #기준정보(증권번호, 계약일자, 환산보험료)
 select 증권번호, 계약일자, 총환산월초
  from RAW2_한화생명_신계약건별업적 (NOLOCK)
 where 업적년월 = @업적년월 

 --2.계약일자, 환산보험료 셋팅
update #결과 set 계약일자 = b.계약일자, 환산보험료 = b.환산보험료
  from #결과 a, #기준정보 b
  where a.증권번호 = b.증권번호
 /************************************************************
              기준정보 자료 저장 (끝)
 *************************************************************/


update #결과 set 계약일자 = left(replace(replace(replace(replace(계약일자,'/',''),'-',''),'.',''),' ',''),8);

-- 매칭 ------------------------------------------------------------------------------------------------------------------------------------------
update #결과 set 보험료		= isnull((select top 1 보험료		from #결과 a where a.증권번호 = #결과.증권번호 and isnull(보험료,0)     <> 0 ),0 )   
update #결과 set 상품명		= isnull((select top 1 상품명		from #결과 a where a.증권번호 = #결과.증권번호 and isnull(상품명,  '')  <> ''),'')   
update #결과 set 계약자명	= isnull((select top 1 계약자명		from #결과 a where a.증권번호 = #결과.증권번호 and isnull(계약자명,'')<> ''),'')
update #결과 set 최종납입일	= isnull((select top 1 최종납입일	from #결과 a where a.증권번호 = #결과.증권번호 and isnull(최종납입일,'')<> ''),'')


--1.모집사원 공백시 반영 : (※2020.08.12 백성흠 추가)
UPDATE #결과 
   SET 모집자코드 = ISNULL((SELECT TOP 1 모집자코드	FROM #결과 A WHERE A.증권번호 = #결과.증권번호 AND ISNULL(모집자코드,'')  <> ''),'') 
  WHERE ISNULL(모집자코드,'') = ''

--2.수금자코드 공백시 반영 : (※2020.08.12 백성흠 추가)
UPDATE #결과 
   SET 수금자코드 = ISNULL((SELECT TOP 1 수금자코드	FROM #결과 A WHERE A.증권번호 = #결과.증권번호 AND ISNULL(수금자코드,'')  <> ''),'') 
  WHERE ISNULL(수금자코드,'') = ''
--------------------------------------------------------------------------------------------------------------------------------------------------

--한화생명 납입방법이 모두 공백이므로  '월납' 으로 DEFAULT VALUE SETTING (※2017.07.07 백성흠)
UPDATE #결과 SET 납입방법 = '월납' WHERE ISNULL(납입방법,'') = '';

-- 결과 저장 --------------------------------------------------------------------------------------------//시작 
delete from Pay_한화생명 where 업적년월 = @업적년월;

insert Pay_한화생명
       (업적년월, 증권번호, 계약코드, 모집사원, 수금사원, 상품명, 계약자명, 납입방법, 납입회차, 계약일자, 최종납입일, 보종,
	    보험료, 환산보험료,
        초년도모집, 고객관리, 생산성PDB, 보장실적우대, 환수부활, 유지PB1205이후, 유지PB1205이전, 등급GB, 운영사무부활, 
전략상품, RC,  생산성PDB환수, 선지급환수, 장기유지보너스, 운영사무환수, 성과보너스, 합계,
        등록자, 시스템일자)
select @업적년월, 
       증권번호, 
	   '' AS 계약코드, 
	   모집자코드, 
	   수금자코드, 
	   MAX(ISNULL(상품명,'')) AS 상품명, 
	   MAX(계약자명) AS 계약자명, 
	   납입방법,
       납입회차, 
	   MAX(계약일자)    AS 계약일자, 
	   MAX(최종납입일)  AS 최종납입일, 
	   보종,

	   MAX(보험료)   AS 보험료, 
	   환산보험료,

       SUM(초년도모집) 초년도모집 ,			SUM(고객관리) 고객관리,				SUM(생산성PDB+생산성PDB1204이전) 생산성PDB,	
	   SUM(보장실적우대) AS 보장실적우대,   SUM(환수부활) 환수부활,
       SUM(유지PB1205이후) 유지PB1205이후,	SUM(유지PB1205이전) 유지PB1205이전, SUM(등급GB) 등급GB,			SUM(운영사무부활) 운영사무부활, sum(전략상품) 전략상품, sum(RC) RC,
       SUM(생산성PDB환수) 생산성PDB환수,	SUM(선지급환수) 선지급환수,			sum(장기유지보너스),		sum(운영사무환수), sum(성과보너스),

	   --합계
       SUM(초년도모집)+SUM(고객관리)+SUM(생산성PDB+생산성PDB1204이전)+SUM(보장실적우대)+SUM(환수부활)+SUM(유지PB1205이후)+SUM(유지PB1205이전)+
	   SUM(등급GB)+SUM(운영사무부활)+SUM(전략상품)+
       SUM(RC)+SUM(생산성PDB환수)+SUM(선지급환수)+SUM(장기유지보너스)+SUM(운영사무환수)+SUM(성과보너스),
	   		
	   @등록자, 
	   GETDATE()
  from #결과
 group by 증권번호, 모집자코드, 수금자코드, 납입방법, 환산보험료, 납입회차, 보종
-- 결과 저장 --------------------------------------------------------------------------------------------//끝
