


/***************************************************************
    알리안츠생명  ==> ABL생명  명칭 변경
 
 -- 2017.08.09 백성흠

 -- EXEC PROC P_수입수수료_ABL생명 '201911','ADMIN'
 ***************************************************************/

CREATE procedure [dbo].[P_수입수수료_ABL생명]
	 @업적년월 varchar(10) = ''
	,@등록자   varchar(10) = ''
as

declare @성과지급율   float = 0, @성과가산율  float = 0, @사무지원율    float = 0, 
        @유지율보너스 float = 0, @보너스 float = 0,
        @OV율_개정전 float = 0, @OV율_보장성 float = 0, @OV율_보장성외 float = 0,
		@효율지급율 float = 0

select @성과지급율 = 성과지급율/100, @성과가산율 = 성과가산율/100, 
       @사무지원율 = 사무지원율/100, @유지율보너스 = 유지율보너스,
	   @OV율_개정전 = OV율_개정전/100, @OV율_보장성 = OV율_보장성/100,@OV율_보장성외 = OV율_보장성외/100,
	   @효율지급율 = 효율지급율/100
  from Pay_ABL생명_기초자료 (NOLOCK)
 where 업적년월 = @업적년월

create table #결과 (
	증권번호		           varchar(50) null,
	모집자코드		           varchar(20) null,
	수금자코드		           varchar(20) null,
    계약일자		           varchar(10) null,
	보종코드	               varchar(50) null,
	상품명			           varchar(200) null,
	보종                       varchar(50) default '',  --보장, 기타
	납입방법		           varchar(50) null,
	회차			           numeric(18,0) default 0,
	계약자명		           varchar(50) null,
	상태			           varchar(50) default '',
                               
	보험료		               numeric(18,0) default 0,
	환산보험료		           numeric(18,0) default 0,
	계약수수료		           numeric(18,0) default 0,					 
	선지급			           numeric(18,0) default 0,
	유지FYDC   		           numeric(18,0) default 0,
	성과수수료		           numeric(18,0) default 0,
	운영지원수수료	           numeric(18,0) default 0,
	유지율보너스	           numeric(18,0) default 0,
	오버라이딩보너스           numeric(18,0) default 0,
	기타지급		           numeric(18,0) default 0,
	사무지원		           numeric(18,0) default 0,
	성과환수		           numeric(18,0) default 0,
	선지급DC환수	           numeric(18,0) default 0,
                               
	사무지원성적               numeric(18,0) default 0,
	지급용_사무지원            numeric(18,0) default 0,  --수입수수료는 제외(지급에서만 사용됨)
	생산성수수료	           numeric(18,0) default 0,
    GA장기유지수수료_지급액    numeric(18,0) default 0, -- 2025.04.22 추가
	원장테이블명	           varchar(100) null
)
create nonclustered index aa_idx on #결과(증권번호)

create table #기준정보 (
	증권번호		varchar(50) null,
    계약일자		varchar(10) null,
	환산보험료	 numeric(18,0) default 0
)
create nonclustered index bb_idx on #기준정보(증권번호)


--환산보험료 = 수수료1회 
insert #결과(증권번호, 모집자코드, 수금자코드, 계약일자, 보종코드, 상품명, 납입방법, 회차, 계약자명, 보험료, 환산보험료, 계약수수료, 선지급, 유지FYDC, 유지율보너스, 오버라이딩보너스, 선지급DC환수, 상태,
	   원장테이블명)
select 증번, 모집사원코드, 수금사원코드, replace(계약일자,'-','') as 계약일자, 보종코드, 상품명, 납입방법, 회차, 계약자명, 
       보험료, 
	   수수료1회  AS 환산보험료,
       계약수수료,
       -- 선지급,
       isnull(선지급,0)+isnull(차년도유지수수료_선지급,0) as 선지급, -- 2022-05-20, 차년도유지수수료_선지급 항목추가
       분급, 
       (FYC201104이후*@효율지급율) as 유지율보너스, 
	   ((FYC201407이전*@OV율_개정전) + (FYDC보장성*@OV율_보장성) + (FYDC보장성외*@OV율_보장성외)) as 오버라이딩보너스,
	   선지급DC환수1412이전,
       (case when isnull(환수사유,'') = '' then '정상' else 환수사유 end) as 상태, -- 2022-05-17 추가
	   'RAW2_ABL생명_선지급분급' AS 원장테이블명
  from RAW2_ABL생명_선지급분급 (NOLOCK)
 where 업적년월 = @업적년월 

--정산성적 원장의 정산성적(환산보험료) 사용 (※2017.09.26 백성흠)
UPDATE A
   SET A.환산보험료 = B.정산성적
  FROM #결과 A
       INNER JOIN RAW2_ABL생명_정산성적 B (NOLOCK) ON B.업적년월 = @업적년월 AND A.증권번호 = B.증번 AND A.회차 = B.유지회차 
  

-- 환산보험료 : 정산성적
-- 성과수수료 (성과수수료(보장성) + 성과수수료(비보장성)) : @성과가산율-> 성과수수료 비보장성 지급율
insert #결과(
        증권번호, 모집자코드, 수금자코드, 계약일자, 회차
        , 보험료, 환산보험료, 사무지원, 성과수수료, 성과환수, 사무지원성적, 지급용_사무지원, 보종, 생산성수수료
        , 상태, 원장테이블명
)
select 증번, 모집사원코드, 수금사원코드, 
       replace(계약일자,'-','') AS 계약일자, 유지회차,
	   합계보험료 AS 보험료,
	   정산성적   AS 환산보험료,
       0 as 사무지원,  --예외처리 결정(사업단별 관리)
       --((초년도환산보장 * @성과지급율) + (초년도환산비보장 * @성과가산율)) as 성과수수료,
	   (case when (환수사유 IN ('','정상'))     then 성과수수료 else 0 end) AS 성과수수료, --2017.08월 업적분부터 적용됨(2017.09.21 백성흠)
	   (case when (환수사유 NOT IN ('','정상')) then 성과수수료 else 0 end) AS 성과환수,   --원장화일에서 정상건은 공백으로 올때도 있으므로

	   정산성적 AS 사무지원성적, 
	   --2020.06.23 손혜진 수정 - 김준범 과장: 5월 업적부터 OA수수료가 없어졌음
	   case when @업적년월 >= '202005' then 0 else ROUND(정산성적 * 0.17,0,1) end as 지급용_사무지원,-- 지급용_사무지원, --17%지급
	   ISNULL(보종,'') AS 보종,
--	   case when replace(계약일자,'-','') <= '20201231' then ROUND(정산성적 * 0.17,0,1) else 0 end as  생산성수수료, --17%지급
	   생산성수수료 as  생산성수수료, -- 20220822 김지희대리님 요청
       (case when isnull(환수사유,'') = '' then '정상' else 환수사유 end) as 상태, -- 2022-05-17 추가
	   'RAW2_ABL생명_정산성적' AS 원장테이블명
  from RAW2_ABL생명_정산성적 (NOLOCK)
 where 업적년월 = @업적년월 

-- 장기유지
-- 2025.04.22 추가 : 김지희 대리 요청, 장기유지 시트 추가
INSERT INTO #결과(
        증권번호, 모집자코드, 수금자코드
        , 계약일자
        , 회차, 보험료, 환산보험료, GA장기유지수수료_지급액
        , 상태
        , 원장테이블명
)
SELECT  증번, 모집사원코드, 수금사원코드
        , replace(계약일자,'-','') AS 계약일자
        , 회차
        , GA장기유지수수료_보험료 AS 보험료
        , GA장기유지수수료_보험료 AS 환산보험료
        , GA장기유지수수료_지급액 AS GA장기유지수수료_지급액
        , (CASE WHEN ISNULL(환수사유,'') = '' THEN '정상' ELSE 환수사유 END) AS 상태
        , 'RAW2_ABL생명_장기유지' AS 원장테이블명
FROM    RAW2_ABL생명_장기유지 (NOLOCK)
WHERE   업적년월 = @업적년월 

/*******************************************************************
                [사무지원성적] 기초자료 설정 (시작)
 *******************************************************************/
DECLARE @사무지원성적 FLOAT
SELECT @사무지원성적 = 0

--사무지원성적 계산
SELECT @사무지원성적 = SUM(사무지원성적)  FROM #결과;

IF NOT EXISTS (SELECT * FROM Pay_ABL생명_기초자료 WHERE 업적년월 = @업적년월)
  BEGIN
       INSERT INTO Pay_ABL생명_기초자료(업적년월, 구분, 사무지원성적)
       SELECT @업적년월, '', @사무지원성적
  END
ELSE
  BEGIN
       UPDATE Pay_ABL생명_기초자료 
          SET 사무지원성적 = @사무지원성적
        WHERE 업적년월 = @업적년월
  END
/*******************************************************************
                [사무지원성적] 기초자료 설정 (끝)
 *******************************************************************/


update #결과 set 계약일자 = left(replace(replace(replace(replace(계약일자,'/',''),'-',''),'.',''),' ',''),8);
 
-- 매칭 ------------------------------------------------------------------------------------------------------------------------------------------
update #결과 set 계약일자   = isnull((select top 1 계약일자		from #결과 a where a.증권번호 = #결과.증권번호 and isnull(계약일자,'') <> ''),'')   
update #결과 set 보험료	    = isnull((select top 1 보험료		from #결과 a where a.증권번호 = #결과.증권번호 and isnull(보험료,0)    <> 0),0)   
update #결과 set 계약자명	= isnull((select top 1 계약자명		from #결과 a where a.증권번호 = #결과.증권번호 and isnull(계약자명,'') <> ''),'')   
update #결과 set 상품명		= isnull((select top 1 상품명		from #결과 a where a.증권번호 = #결과.증권번호 and isnull(상품명,  '') <> ''),'')   
update #결과 set 납입방법	= isnull((select top 1 납입방법		from #결과 a where a.증권번호 = #결과.증권번호 and isnull(납입방법,'') <> ''),'')   

--1.모집사원 공백시 반영 : (※2020.08.12 백성흠 추가)
UPDATE #결과 
   SET 모집자코드 = ISNULL((SELECT TOP 1 모집자코드	FROM #결과 A WHERE A.증권번호 = #결과.증권번호 AND ISNULL(모집자코드,'')  <> ''),'') 
  WHERE ISNULL(모집자코드,'') = ''

--2.수금자코드 공백시 반영 : (※2020.08.12 백성흠 추가)
UPDATE #결과 
   SET 수금자코드 = ISNULL((SELECT TOP 1 수금자코드	FROM #결과 A WHERE A.증권번호 = #결과.증권번호 AND ISNULL(수금자코드,'')  <> ''),'') 
  WHERE ISNULL(수금자코드,'') = ''
--------------------------------------------------------------------------------------------------------------------------------------------------
--2.계약일자 설정 2021.06.24 추가
UPDATE A
   SET 계약일자 = (CASE WHEN A.계약일자 = '' THEN B.계약일자 ELSE A.계약일자 END)
  FROM #결과 A
       INNER JOIN 계약마스터 B (NOLOCK) ON A.증권번호 = B.증권번호 AND B.보험사코드 = 'ISR110'  --ABL생명 
 WHERE ISNULL(A.계약일자,'') = ''
 ;

 
--납입회차 = 0 인 증번 수납정보 값으로 설정 --------------------------//시작
--1.납입회차 = 0인 증번 수납정보 임시 저장
SELECT B.증권번호, MAX(B.납입회차) 납입회차
  INTO #결과_납입회차
  FROM #결과 A
       INNER JOIN 계약_수금마스터 B (NOLOCK) ON LEFT(B.수금반영일자,6) <= @업적년월 AND B.보험사코드 = 'ISR110'  --00014 ABL생명 (구.알리안츠생명)
	                                  AND A.증권번호 = B.증권번호
 WHERE A.회차 = 0
 GROUP BY B.증권번호
 ;

--2.수납정보의 최종 납입회차 반영
UPDATE A
   SET 회차 = B.납입회차
  FROM #결과 A
       INNER JOIN #결과_납입회차 B (NOLOCK) ON A.증권번호 = B.증권번호
 WHERE A.회차 = 0
;

DROP TABLE #결과_납입회차;
--납입회차 = 0 인 증번 수납정보 값으로 설정 --------------------------//끝
 

--※ 지급용_사무지원 : 수입수수료는 제외(지급에서만 사용됨)
--결과 저장 -----------------------------------------------------------------------------//시작
--1.삭제
delete from Pay_ABL생명 where 업적년월 = @업적년월;

--2.저장
insert Pay_ABL생명
       (업적년월, 증권번호, 계약코드, 모집사원, 수금사원, 계약일자, 계약자명, 납입회차, 보험료, 환산보험료, 상품명, 보종, 납입방법, 상태,
	    계약수수료, 선지급, 유지FYDC, 성과수수료, 사무지원, 유지율보너스,오버라이딩보너스, 성과환수, 선지급DC환수, 합계, 
	    지급용_사무지원,생산성수수료,GA장기유지수수료_지급액,
	    원장테이블명,
	    등록자, 시스템일자)
select @업적년월, 
       증권번호, 
	   '' AS 계약코드, 
	   모집자코드, 
	   수금자코드, 
	   MAX(계약일자) AS 계약일자, 
	   MAX(계약자명) AS 계약자명, 
	   회차, 

	   MAX(보험료) AS 보험료, 
	   환산보험료, 

	   MAX(상품명) AS 상품명, 
	   MAX(보종)   AS 보종,
	   납입방법,
       상태,

       sum(계약수수료), SUM(선지급), SUM(유지FYDC), SUM(성과수수료), SUM(사무지원), sum(유지율보너스),sum(오버라이딩보너스), sum(성과환수), sum(선지급DC환수),

	   --합계
       -- sum(계약수수료)+SUM(선지급)+SUM(유지FYDC)+SUM(성과수수료)+SUM(사무지원)+sum(유지율보너스)+sum(오버라이딩보너스)+sum(성과환수)+sum(선지급DC환수)+SUM(생산성수수료),
       SUM(ISNULL(계약수수료,0))+SUM(ISNULL(선지급,0))+SUM(ISNULL(유지FYDC,0))
       +SUM(ISNULL(성과수수료,0))+SUM(ISNULL(사무지원,0))+SUM(ISNULL(유지율보너스,0))
       +SUM(ISNULL(오버라이딩보너스,0))+SUM(ISNULL(성과환수,0))+SUM(ISNULL(선지급DC환수,0))
       +SUM(ISNULL(생산성수수료,0))+SUM(ISNULL(GA장기유지수수료_지급액,0)),

       --※ 지급용_사무지원 : 수입수수료는 제외(지급에서만 사용됨)
	   ISNULL(SUM(지급용_사무지원),0) AS 지급용_사무지원,
	   SUM(생산성수수료) AS 생산성수수료,
       SUM(GA장기유지수수료_지급액) AS GA장기유지수수료_지급액,
	    원장테이블명,
	   @등록자,
	   GETDATE()
  from #결과       
group by 증권번호, 모집자코드, 수금자코드, 회차, 환산보험료, 납입방법, 상태, 원장테이블명
--결과 저장 ------------------------------------------------------------------------
