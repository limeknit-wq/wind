
-- 

-- exec P_수입수수료_처브라이프생명 '201911','ADMIN'
CREATE procedure [dbo].[P_수입수수료_처브라이프생명_백업_20190220]
	 @업적년월 varchar(10) = ''
	,@등록자   varchar(10) = ''
as
  SET NOCOUNT ON;

--------------------------------------------
DECLARE @OA지급율 FLOAT = 0, @파트너쉽지급율 FLOAT = 0

SELECT @OA지급율       = OA지급율/100.,
       @파트너쉽지급율 = 파트너쉽지급율/100.
  FROM Pay_처브라이프생명_기초자료 (NOLOCK)
 WHERE 업적년월 = @업적년월
--------------------------------------------

CREATE TABLE #결과(
    업적년월	   VARCHAR(10) NULL,
    증권번호	   VARCHAR(50) NULL,
    모집사원	   VARCHAR(15) NULL,
    수금사원	   VARCHAR(15) NULL,
    계약일자	   VARCHAR(10) DEFAULT '',
    계약자명	   VARCHAR(50) NULL,
    상태		   VARCHAR(50) DEFAULT '',
    보종코드	   VARCHAR(50) NULL,
    상품명		   VARCHAR(100) NULL,
    보험료		   NUMERIC(18,0) NULL DEFAULT 0,
    환산보험료	   NUMERIC(18,0) NULL DEFAULT 0,
    최종납입일	   VARCHAR(10) NULL,
    납입회차	   INT DEFAULT 0,
    납입기간	   VARCHAR(50) NULL,
    납입방법	   VARCHAR(50) NULL,
    월초구분	   VARCHAR(5) NULL,
	신계약월초	   NUMERIC(18,0) DEFAULT 0,    --2015.10.13 백성흠 추가
	환수월초       NUMERIC(18,0) DEFAULT 0,

    GROSS커미션    NUMERIC(18,0) DEFAULT 0,
    PP보너스	   NUMERIC(18,0) DEFAULT 0,
    OA	           NUMERIC(18,0) DEFAULT 0,
	파트너쉽보너스 NUMERIC(18,0) DEFAULT 0,   --2018.02월 업적분부터 적용됨.

	비고		   VARCHAR(100),
	기타수수료 	   NUMERIC(18,0) DEFAULT 0,   --코인스 GA에서만 사용되는 수수료항목
	임차수수료	   NUMERIC(18,0) DEFAULT 0,
	시상금		   NUMERIC(18,0) DEFAULT 0
) 

-- 청약일/성립일 수정작업 (시작) =========================================================================
-- 2160820 --> 20160820 수정 작업
 UPDATE RAW2_처브라이프생명_수수료
    SET 청약일 = (CASE WHEN DATALENGTH(REPLACE((REPLACE(청약일,'-','')),'/','')) = 7 AND
                           LEFT(REPLACE((REPLACE(청약일,'-','')),'/',''),2) = '21' 
                       THEN '20'+RIGHT(REPLACE((REPLACE(청약일,'-','')),'/',''),6)
                       ELSE REPLACE((REPLACE(청약일,'-','')),'/','')
                       END),
        성립일 = (CASE WHEN DATALENGTH(REPLACE((REPLACE(성립일,'-','')),'/','')) = 7 AND
                           LEFT(REPLACE((REPLACE(성립일,'-','')),'/',''),2) = '21' 
                       THEN '20'+RIGHT(REPLACE((REPLACE(성립일,'-','')),'/',''),6)
                       ELSE REPLACE((REPLACE(성립일,'-','')),'/','')
                       END)
  WHERE 업적년월 = @업적년월
    AND ISNULL(증권번호,'') <> ''
-- 청약일/성립일 수정작업 (끝) =========================================================================

-- gross커미션, PP보너스, OA (시작) =========================================================================
-- 환산보험료 = PC
insert #결과
      (업적년월, 증권번호, 모집사원, 수금사원, 계약일자, 계약자명, 상태, 	  
	   보종코드, 상품명, 보험료, 환산보험료, 최종납입일, 납입회차, 납입기간, 납입방법, 
	   gross커미션, PP보너스, OA, 월초구분, 신계약월초, 환수월초, 파트너쉽보너스)
select @업적년월, 증권번호, 모집인코드, 수금인코드, 
       left(replace(청약일,'-',''),8) AS 계약일자, 계약자명, 상태, 
	   보종코드, 보종명, 
	   보험료, 
	   NPC AS 환산보험료,    -- pc -> NPC 변경(※2017.10.25 백성흠)
	   left(replace(성립일,'-',''),8) AS 최종납입일, 
	   회차, 납입기간, 납입주기,
       gross커미션, PP보너스, (NPC * @OA지급율) as OA,

	   (case when (성립일 > left(@업적년월,6)+'00' and 납입주기 = '월납' and 상태 = '유지') then '+' 
	         else case when (성립일 > left(@업적년월,6)+'00' and 납입주기 = '월납' and 상태 = '철회') then '-' else '0' end end) as 월초구분,
	   (case when (성립일 > left(@업적년월,6)+'00' and 납입주기 = '월납' and 상태 = '유지') then 수수료기준보험료 else 0 end) as 신계약월초,
	   (case when (성립일 > left(@업적년월,6)+'00' and 납입주기 = '월납' and 상태 = '철회') then 수수료기준보험료*-1 else 0 end) as 환수월초,
	   (case when (회차 =1  and 특약구분 ='주계약' and 납입주기 = '월납') 
			 then (case when 상태='철회' 
						then -1 * abs(수수료기준보험료) 
						else case when 상태='실효' 
								  then 0 
								  else case when 상태='해약'					-- 20180919 추가
									   then 0 
									   else case when 승환구분 = '전액승환'		-- 20180919 추가
												 then 0 
												 else 수수료기준보험료 
												 end
									   end 
								   end 
						end  * @파트너쉽지급율) else 0 end) as 파트너쉽보너스 
	   --2018년 2월 업적분부터 파트너쉽보너스 로직 추가 (※2018.03.21 정경윤 수정)
  from RAW2_처브라이프생명_수수료 (NOLOCK)
 where 업적년월 = @업적년월
   and isnull(증권번호,'') <> ''
-- gross커미션, PP보너스, OA (끝) =========================================================================

/* 
--사용하지 않는 로직임
--※2018.03.21 백성흠 수정
-------------------------------------------------------------------------------------
delete 증권번호별월초 where 업적년월 = @업적년월 and 제휴사명 = '처브라이프생명'

insert 증권번호별월초
       (업적년월, 제휴사명, 증권번호, 보험료, 월초구분, 비고)
select @업적년월, '처브라이프생명', replace(증권번호,'-',''), 
       (case when 월초구분 = '+' then 신계약월초 else 환수월초 end) as 보험료, 
       월초구분, ''
  from #결과
 where 월초구분 in ('+','-')
-------------------------------------------------------------------------------------
*/

update #결과 set 계약일자 = left(replace(replace(replace(replace(계약일자,'/',''),'-',''),'.',''),' ',''),8);


--보험료/ 환산보험료는 SUM 처리함(※2017.06.19 백성흠 수정) - 2017.05월 업적분부터 반영됨.
--결과 반영 ----------------------------------------------------------------------------------------//시작
delete from Pay_처브라이프생명 where 업적년월 = @업적년월;

insert Pay_처브라이프생명
       (업적년월, 증권번호, 계약코드, 상태, 모집사원, 수금사원, 계약일자, 계약자명, 상품명, 보험료, 환산보험료, 최종납입일, 납입회차, 납입방법, 
	    GROSS, PPB, OA, 파트너쉽보너스, 합계, 비고, 
		등록자, 시스템일자)
select @업적년월, 
       증권번호,
	   '' AS 계약코드, 
	   상태, 
	   모집사원, 
	   수금사원, 
	   MAX(계약일자)   AS 계약일자, 
	   MAX(계약자명)   AS 계약자명, 
	   MAX(상품명)     AS 상품명, 
	   
	   보험료, 
	   환산보험료, 
	   
	   MAX(최종납입일) AS 최종납입일, 
	   납입회차, 
	   납입방법, 

	   SUM(gross커미션), SUM(PP보너스), SUM(OA), SUM(파트너쉽보너스),

	   --합계
	   SUM(gross커미션) + SUM(PP보너스) + SUM(OA) + SUM(파트너쉽보너스),

	   '' AS 비고, 
	   @등록자,
	   GETDATE()
  from #결과
  group by 증권번호, 상태, 모집사원, 수금사원, 보험료, 환산보험료, 납입회차, 납입방법
--결과 반영 ----------------------------------------------------------------------------------------//끝



