

-- EXEC P_수입수수료_한화생명 '202307','ADMIN'
CREATE procedure [dbo].[P_수입수수료_한화생명]
	 @업적년월 varchar(10) = ''
	,@등록자   varchar(10) = ''
AS

declare @생산성PDB율 FLOAT = 0,       @유지PB1율 FLOAT = 0,           @유지PB2율 FLOAT = 0,     @등급GB율 FLOAT = 0, 
        @생산성PDB가삭감율 FLOAT = 0, @생산성PDB1204이전율 FLOAT = 0, @보장실적우대율 FLOAT = 0

select @생산성PDB율 = 생산성PDB율/100,  @유지PB1율 = 유지PB1율/100, @유지PB2율 = 유지PB2율/100, @등급GB율 = 등급GB율/100,
       @생산성PDB가삭감율 = 생산성PDB가삭감율/100, @생산성PDB1204이전율 = 생산성PDB1204이전율/100, @보장실적우대율 = ISNULL(보장실적우대율,0)/100
  from Pay_한화생명_기초자료 (NOLOCK)
 where 업적년월 = @업적년월  

-------------------------------------------------------------------------------//시작
CREATE table #결과 (
       증권번호		        varchar(50) null,
       상태			        varchar(50) default '',
       모집자코드	        varchar(20) null,
       수금자코드	        varchar(20) null,
       계약자명		        varchar(50) null,
       상품명		        varchar(100) null,
       보험료		        numeric(18,0) default 0,
       환산보험료	        numeric(18,0) default 0,
       월초구분		        varchar(5) null,
       납입회차		        int,
       계약일자		        varchar(10),
       최종납입일	        varchar(10),
       납입방법             varchar(20) default '',
       초년도모집	        numeric(18,0) default 0,
       고객관리		        numeric(18,0) default 0,
       생산성PDB		    numeric(18,0) default 0,
       생산성PDB1204이전    numeric(18,0) default 0,
       환수부활		        numeric(18,0) default 0,
       유지PB1205이후	    numeric(18,0) default 0,  
       유지PB1205이전	    numeric(18,0) default 0,   
       등급GB			    numeric(18,0) default 0,
       장기정착RB		    numeric(18,0) default 0,
       운영사무지원	        numeric(18,0) default 0,
       운영사무부활	        numeric(18,0) default 0,
       /*
       정혜원 담당자 요청으로 신규항목 추가
       5개 항목 추가 >> 성과보너스환수, 모집환수, 시그니처모집환수, 시그니처형13회모집환수, FYC_RC환수
       */
       성과보너스환수          numeric(18,0) default 0,
       모집환수                numeric(18,0) default 0,
       시그니처모집환수        numeric(18,0) default 0,
       시그니처형13회모집환수  numeric(18,0) default 0,
       FYC_RC환수              numeric(18,0) default 0,
       전략상품		           numeric(18,0) default 0,
       RC				       numeric(18,0) default 0,
       생산성PDB환수	       numeric(18,0) default 0,
       선지급환수		       numeric(18,0) default 0,
       장기유지보너스	       numeric(18,0) default 0,
       운영사무환수            numeric(18,0) default 0,
       보장실적우대            numeric(18,0) default 0,
       성과보너스              numeric(18,0) default 0,   -- 2020-02-19, 추가
       시그니처형13회모집      NUMERIC(18, 0) DEFAULT 0,  -- 2023-05-22 추가
       시그니처형고객관리      NUMERIC(18, 0) DEFAULT 0,
       프로모션모집환수        NUMERIC(18, 0) DEFAULT 0,  -- 2024.03.19 추가
       시그니처파트너환수      NUMERIC(18, 0) DEFAULT 0,  -- 2024.03.19 추가
       변경후총환산월초        NUMERIC(18, 0) DEFAULT 0,  -- 2024.06.10 추가
       감소구분코드            VARCHAR(30)    DEFAULT '', -- 2024.06.10 추가
       프로모션형고객관리      NUMERIC(18, 0) DEFAULT 0,  -- 2025.02.19 추가
       보종                    VARCHAR(50)    DEFAULT '', -- 기타, 연금, 종신(2020.05월 업적분부터 적용)
       원장테이블명		       VARCHAR(100) NULL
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
       (증권번호, 모집자코드, 수금자코드, 생산성PDB, 보장실적우대, 초년도모집, 보험료, 월초구분, 납입회차, 납입방법, 계약일자, 상품명, 계약자명, 상태, 환산보험료, 최종납입일, 보종, 원장테이블명)
select 증권번호, 모집자, 모집자
       ,(CASE WHEN PAYM_CYCL_CODE = '0' THEN 0 ELSE (총환산월초 * @생산성PDB율) + (총환산월초 * @생산성PDB가삭감율) END) AS 생산성PDB  -- 생산성PDB : 생산성PDB + 가삭감
	   ,(CASE WHEN PAYM_CYCL_CODE = '0' THEN 0 ELSE (총환산월초 * @보장실적우대율) END) AS 보장실적우대
       ,FYC모집수수료, 보험료1 AS 보험료
       ,(case when PAYM_CYCL_CODE <> '0' then '+' else '0' end) AS 월초구분
	   ,1 AS 납입회차, 납입주기, 계약일자, 상품명, 계약자명, '정상', 총환산월초
	   ,LEFT(@업적년월,6) AS 최종납입일
	   ,ISNULL(상품군,'') AS 보종,
	  'RAW2_한화생명_신계약건별업적' AS 원장테이블명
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
       (증권번호, 모집자코드, 수금자코드, /* 초년도모집, */ 유지PB1205이후, 유지PB1205이전, 등급GB, 납입회차, 계약일자, 원장테이블명)
select 증권번호, 모집자, 수금자,
       -- case when 회차 = 1 then 수당금액 else 0 end 초년도모집, 
       (case when (replace(계약일자,'.','') >=  '20120501' and replace(계약일자,'.','') <= '20140430') then 수당금액*@유지PB1율 else 0 end) as 유지PB1,  
       (case when replace(계약일자,'.','') <   '20120501' then 수당금액*@유지PB2율 else 0 end) as 유지PB2,
       수당금액*@등급GB율, 회차, 계약일자,
	  'RAW2_한화생명_당월FYC' AS 원장테이블명
  from RAW2_한화생명_당월FYC (NOLOCK)
 where 업적년월 = @업적년월 

-- 유지PB1205이후 : 당월(FYC) - 환수(FYC) + RC(RC12.5~)
-- 2020-02-19, 성과보너스추가
insert #결과 (
       증권번호, 모집자코드, 수금자코드, 고객관리, 유지PB1205이후,  유지PB1205이전, 전략상품, RC, 장기유지보너스, 성과보너스, 납입회차, 계약일자, 상태,
       환산보험료,
       -- 2023-05-22 추가
       시그니처형13회모집, 시그니처형고객관리, 프로모션형고객관리,
       원장테이블명
)
SELECT 증권번호, 모집자, 모집자,
       (case when replace(수수료코드,' ','') = 'D094'  then 수당금액 else 0 end) as 고객관리,
       (case when (계약일자 >= '20120501' and 계약일자 <= '20140430') and replace(수수료코드,' ','') = 'D104'  then 수당금액 * @유지PB1율 else 0 end) as 유지PB1,	   
       (case when 계약일자 <   '20120501' and replace(수수료코드,' ','') = 'D104'  then 수당금액 * @유지PB2율 else 0 end) as 유지PB2,
	(case when                             replace(수수료코드,' ','') = 'D142'  then 수당금액 else 0 end) as 전략상품,   --D142	(대리점)전략상품수수료(2016)
	(case when                             replace(수수료코드,' ','') = 'D104'  then 수당금액 else 0 end) as RC,
	(case when replace(수수료코드,' ','') = 'D137' or replace(수수료코드,' ','') = 'K065' or replace(수수료코드,' ','') = 'D149' then 수당금액 else 0 end) as 장기유지보너스, -- 2021.06.18 김세연대리 요청: D139 코드 추가
       (case when replace(수수료코드,' ','') = 'D147'  then 수당금액 else 0 end) as 성과보너스, -- (대리점)성과보너스
	   납회, 계약일자,
       '정상' AS 상태,
       수금총환산월초  AS 환산보험료,
	(CASE WHEN 수수료코드 = 'D155' THEN 수당금액 ELSE 0 END) AS 시그니처형13회모집,
	(CASE WHEN 수수료코드 = 'D157' THEN 수당금액 ELSE 0 END) AS 시그니처형고객관리,
    (CASE WHEN 수수료코드 = 'D161' THEN 수당금액 ELSE 0 END) AS 프로모션형고객관리,
	'RAW2_한화생명_초년도FYC' AS 원장테이블명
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
       -- 2022-05-13, 나진화부장, 감소구분코드로 계약상태 설정
       INSERT #결과 (
              증권번호, 모집자코드, 수금자코드, 환수부활, 운영사무부활,
              성과보너스환수, 모집환수, 시그니처모집환수, 시그니처형13회모집환수, FYC_RC환수,
              선지급환수, 생산성PDB환수, 전략상품, 운영사무환수, 프로모션모집환수, 시그니처파트너환수,
              감소구분코드, 환산보험료,
              보험료,
              납입회차, 계약일자, 상태,원장테이블명
       )
       SELECT 증권번호, 모집자, 수금자,
              /*
                성과보너스_1904 ~ 시그니처형13회모집 까지 전체 항목 중 감소구분코드 '19' 인 건 합계 
                2024.03.19 추가 : 프로모션모집, 시그니처파트너 추가
              */
              (CASE
                    WHEN 감소구분코드 = '19' THEN (성과보너스_1904+모집_2005_이후+시그니처모집+생산성수수료+FYC_RC_해지무효+FYC_RC_선지급+활동성과+전속우대+운영+관리+시그니처형13회모집+프로모션모집+시그니처파트너)
                    ELSE 0
               END) AS 환수부활,
              0 as 운영사무부활,
              /*
                정혜원 담당자 요청으로 신규항목 추가
                5개 항목 추가 >> 성과보너스환수, 모집환수, 시그니처모집환수, 시그니처형13회모집환수, FYC_RC환수
              */
              -1 * (CASE WHEN 감소구분코드 != '19' THEN 성과보너스_1904 ELSE 0 END)    AS 성과보너스환수,   -- '성과보너스_1904 항목 중  감소구분코드 '19' 아닌 건 합계
              -1 * (CASE WHEN 감소구분코드 != '19' THEN 모집_2005_이후 ELSE 0 END)     AS 모집환수,        -- '모집_2005_이후' 항목 중  감소구분코드 '19'  아닌 건 합계
              -1 * (CASE WHEN 감소구분코드 != '19' THEN 시그니처모집 ELSE 0 END)       AS 시그니처모집환수,  -- '시그니처모집' 항목 중  감소구분코드 '19'  아닌 건 합계
              -1 * (CASE WHEN 감소구분코드 != '19' THEN 시그니처형13회모집 ELSE 0 END) AS 시그니처형13회모집환수,   -- '시그니처형13회모집' 항목 중 감소구분코드 '19'  아닌 건 합계
              -1 * (CASE WHEN 감소구분코드 != '19' THEN FYC_RC_해지무효 + FYC_RC_선지급 ELSE 0 END) AS FYC_RC환수, -- 'FYC_RC_해지무효','FYC_RC_선지급' 항목 중  감소구분코드 '19'  아닌 건 합계
              -1 * (CASE WHEN 감소구분코드 != '19' THEN (생산성수수료+활동성과+전속우대+운영+관리) ELSE 0 END) AS 선지급환수,
              0 as 생산성PDB환수,
              0 as 전략상품,
              0 as 운영사무환수,
              -- 2024.03.19 추가 : 정혜원 담당장 요청. 프로모션모집환수, 시그니처파트너환수
              -1 * (CASE WHEN 감소구분코드 != '19' THEN 프로모션모집 ELSE 0 END) AS 프로모션모집환수,
              -1 * (CASE WHEN 감소구분코드 != '19' THEN 시그니처파트너 ELSE 0 END) AS 시그니처파트너환수,
              -- 2024.06.10 추가 : 정혜원 과장 요청
              감소구분코드,
              (CASE WHEN 감소구분코드 = '17' THEN 변경후총환산월초 ELSE 0 END) AS 환산보험료,
              -- 2024.04.16 추가 : 정혜원 담당자 요청. 초회보험료
              초회보험료 AS 보험료,
              -- 2024.06.19 수정 : 정혜원 과장 요청, 감소구분코드 = '19'(부활)은 그대로 표시. 그 외 감소구분코드는 (최종납회 - 1) 단, 1은 1 표시
              CASE 
                WHEN 감소구분코드 = '19'  THEN  최종납회
                WHEN 감소구분코드 <> '19' THEN  CASE
                                                    WHEN 최종납회 = '1' THEN '1'
                                                    ELSE (최종납회 - 1)
                                                END
              END AS 납입회차,
              계약일자,
              -- 상태값 추가
              (case isnull(감소구분코드,'')
                when '1' then '해약'
                when '2' then '감액'
                when '3' then '품질보증'
                when '4' then '해지'
                when '6' then '품질보증'
                when '8' then '해지'
                when '9' then '청철' -- 철회
                when '10' then '승환'
                when '11' then '실효'
                when '15' then '민원해지'
                when '16' then '해지'
                when '17' then '감액'
                when '18' then '실효'
                when '19' then '부활'
                when 'N' then '취소'
                when 'X' then '품질보증'
                when 'Y' then '철회'
                else ''
               end) as 상태,
	           'RAW2_한화생명_환수수수료' AS 원장테이블명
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
 update #결과 
 set    계약일자 = b.계약일자
        -- 2024.06.10 수정 : 환수수수료 시트 감소구분 '17'일 때 환산보험료 사용
        , 환산보험료 = case when a.감소구분코드 = '17' then a.환산보험료
                            else b.환산보험료
                       end
 from   #결과 a, #기준정보 b
 where  a.증권번호 = b.증권번호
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

 -- 보종열 공란일 경우
 UPDATE	A
 SET	보종 = B.보종
 FROM	#결과 A
 INNER JOIN 
		Pay_증권번호별수수료 B
 ON		A.증권번호 = B.증권번호
 WHERE	ISNULL(A.보종,'') = ''
 AND	B.제휴사 = 'ISR107'
 AND	B.업적년월 = (SELECT MAX(업적년월) FROM Pay_증권번호별수수료 WHERE 증권번호 = A.증권번호 AND 보종 <> '' AND 보종 IS NOT NULL)
 ;
--------------------------------------------------------------------------------------------------------------------------------------------------

-- 2024.05.20 유정목 수정 : 정혜원 과장 요청, 납입방법 항목 표시 기준 수정 요청
UPDATE  A
SET     A.납입방법 = CASE A.납입방법
                        WHEN '0' THEN '일시납'
                        WHEN '1' THEN '월납'
                        WHEN '2' THEN '2월납'
                        WHEN '3' THEN '3월납'
                        WHEN '6' THEN '6월납'
                        WHEN '12' THEN '연납'
                        ELSE A.납입방법
                   END
FROM    #결과 AS A

--한화생명 납입방법이 모두 공백이므로  '월납' 으로 DEFAULT VALUE SETTING (※2017.07.07 백성흠)
UPDATE #결과 SET 납입방법 = '월납' WHERE ISNULL(납입방법,'') = '';


-- 결과 저장 --------------------------------------------------------------------------------------------//시작 
delete from Pay_한화생명 where 업적년월 = @업적년월;

INSERT Pay_한화생명 (
       업적년월, 증권번호, 계약코드, 모집사원, 수금사원, 상품명, 계약자명, 납입방법, 납입회차, 계약일자, 최종납입일, 보종, 상태,
       보험료, 환산보험료,
       초년도모집, 고객관리, 생산성PDB, 보장실적우대, 환수부활, 유지PB1205이후, 유지PB1205이전, 등급GB, 운영사무부활,
       /*
       정혜원 담당자 요청으로 신규항목 추가
       5개 항목 추가 >> 성과보너스환수, 모집환수, 시그니처모집환수, 시그니처형13회모집환수, FYC_RC환수
       */
       성과보너스환수, 모집환수, 시그니처모집환수, 시그니처형13회모집환수, FYC_RC환수,
       전략상품, RC,
       생산성PDB환수, 선지급환수, 장기유지보너스, 운영사무환수, 성과보너스,
       시그니처형13회모집,시그니처형고객관리,프로모션형고객관리,
       프로모션모집환수,시그니처파트너환수,
       합계,
       원장테이블명,
       등록자, 시스템일자
)
SELECT @업적년월, 증권번호, '' AS 계약코드, 모집자코드, 수금자코드,
       MAX(ISNULL(상품명,'')) AS 상품명,
       MAX(계약자명)          AS 계약자명,
       납입방법,
       납입회차, 
       MAX(계약일자)    AS 계약일자,
       MAX(최종납입일)  AS 최종납입일,
       보종,상태,
       MAX(보험료)      AS 보험료,
       환산보험료,

       SUM(초년도모집)     AS 초년도모집,
       SUM(고객관리)       AS 고객관리,
       SUM(생산성PDB+생산성PDB1204이전) AS 생산성PDB,
       SUM(보장실적우대)   AS 보장실적우대,
       SUM(환수부활)       AS 환수부활,
       SUM(유지PB1205이후) AS 유지PB1205이후,
       SUM(유지PB1205이전) AS 유지PB1205이전, SUM(등급GB) 등급GB,
       SUM(운영사무부활)   AS 운영사무부활,
       SUM(성과보너스환수) AS 성과보너스환수,
       SUM(모집환수)              AS 모집환수,
       SUM(시그니처모집환수)       AS 시그니처모집환수,
       SUM(시그니처형13회모집환수) AS 시그니처형13회모집환수,
       SUM(FYC_RC환수)            AS FYC_RC환수,
       SUM(전략상품) AS 전략상품, SUM(RC) AS RC,
       SUM(생산성PDB환수), SUM(선지급환수), SUM(장기유지보너스), SUM(운영사무환수), SUM(성과보너스),
	   SUM(시그니처형13회모집),
       SUM(시그니처형고객관리),
       SUM(프로모션형고객관리),
       SUM(프로모션모집환수),
       SUM(시그니처파트너환수),
       --합계
       SUM(초년도모집)+SUM(고객관리)+SUM(생산성PDB)+SUM(생산성PDB1204이전)+SUM(보장실적우대)+SUM(환수부활)+SUM(유지PB1205이후)+SUM(유지PB1205이전)+
       SUM(등급GB)+SUM(운영사무부활)+SUM(성과보너스환수)+SUM(모집환수)+SUM(시그니처모집환수)+SUM(시그니처형13회모집환수)+SUM(FYC_RC환수)+
       SUM(전략상품)+
       SUM(RC)+SUM(생산성PDB환수)+SUM(선지급환수)+SUM(장기유지보너스)+SUM(운영사무환수)+SUM(성과보너스)+SUM(시그니처형13회모집)+SUM(시그니처형고객관리)+
       SUM(프로모션형고객관리)+
       SUM(프로모션모집환수)+SUM(시그니처파트너환수)+SUM(변경후총환산월초),
	   
	   MAX(원장테이블명),
	   @등록자, 
	   GETDATE()
  from #결과
 group by 증권번호, 모집자코드, 수금자코드, 납입방법, 환산보험료, 납입회차, 보종, 상태
-- 결과 저장 --------------------------------------------------------------------------------------------//끝
