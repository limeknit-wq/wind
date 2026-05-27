

/**********************************************************************************
                  지급수수료 지급정산 대상자료 추출 작업

  -1.사용하는 화면 : FPInComeCalcDataPgm (FP수수료 정산자료(본사))
                     화면에서 해당 보험사 선택후 자료 생성시 사용되는 SP.

  -2.내용    : 수입원장을 기준으로 => 지급수수료 계산시 사용되는 기준 정산자료 생성.
  -3.테이블  :  Pay_증권번호별_환산기초 : 지급수수료 기초자료
			    Pay_증권번호별_환산성적 : 정산성적 기초자료

  -4.참고사항	: 
      -1.사용화면 : FPInComeCalcDataPgm (FP수수료 정산자료(본사))
	  -2.본부코드 : 전체 집계 없음.(본부별 / 보험사별 집계해야 함)

  -5.생성자  : 2017.07.27 백성흠

-- 1.환산기초 생성 PROC : EXEC P_FPInComeCalcDataPgm_동양생명_건별생성_환산 '201704', '0000000001', 'ISR103', '환산','ADMIN'
-- Drop Proc P_FPInComeCalcDataPgm_동양생명_건별생성_환산
-- EXEC P_FPInComeCalcDataPgm_건별생성_환산 '201710', '0000000017', '', '환산','ADMIN'
 **********************************************************************************/
 
CREATE PROCEDURE [dbo].[P_FPInComeCalcDataPgm_건별생성_환산]
 @업적년월       VARCHAR(8)  = '',
 @점포코드   	 VARCHAR(10) = '',  --코인스파트-KIC(0000000023)/CSLIFE(0000000008)/직영-지점채널(0000000017)... (※본부(0000000001)전체 집계 없음)
 @보험사코드     VARCHAR(10) = '',
 @작업상세       VARCHAR(10) = '',
 @작업자	     VARCHAR(10) = ''
AS
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
SET NOCOUNT ON;


--SET @보험사코드 = 'ISR103';  -- ISR103	동양생명

/*************************************************************
              0.임시테이블 생성 (시작)
 *************************************************************/
CREATE TABLE #결과 (
	[업적년월]			  [varchar](6) DEFAULT '',
	[증권번호]            [varchar](50) DEFAULT '',	 --KEY VALUE
	[직상점포코드]        [varchar](10) DEFAULT '',	 --KEY VALUE
	[보험사코드]		  [varchar](6) DEFAULT '',
	[사원코드]            [varchar](15) DEFAULT '',	 --KEY VALUE (수금사원코드)
	[납입회차]            [int] DEFAULT 0,		     --KEY VALUE
	[계약상태]            [varchar](20) DEFAULT '',	 --KEY VALUE
	[상품종류]            [varchar](20) DEFAULT '',	 --KEY VALUE (장기/일반/자동차)
	[자동차상세구분]      [varchar](20) DEFAULT '',	 --KEY VALUE
	[납입방법]            [varchar](20) DEFAULT '',	 --KEY VALUE
	[계약상태명]          [varchar](50) DEFAULT '',
	[보험사계약상태]      [varchar](50) DEFAULT '',
	[보험사계약상세상태]  [varchar](50) DEFAULT '',
	[보험사납입방법]      [varchar](20) DEFAULT '',
	[도래회차]            [int]  DEFAULT 0,
	[도래회차구분]        [varchar](20) DEFAULT '',
	[연체회차]            [int]  DEFAULT 0,           --연체지급율 반영
	[미유지회차]          [int]  DEFAULT 0,
	[종납회차]            [int]  DEFAULT 0,
	[종납월]              [varchar](8) DEFAULT '',
	[계약일자]            [varchar](8) DEFAULT '',
	[원계약청약일자]      [varchar](8) DEFAULT '',
	[상품구분]            [varchar](100) NULL,     --단기,종신,연금,장기,등...
	[상품명]              [varchar](200) NULL,
	[보종코드]            [varchar](50) DEFAULT '',
	[지급타입]            [varchar](50) DEFAULT '',

	[계약자]              [varchar](100) NULL,
	[피보험자]            [varchar](100) NULL,	
	[보험료]              [numeric](18, 0)  DEFAULT 0,
	[환산보험료]          [numeric](18, 0)  DEFAULT 0,  --환산/환수/부활P                     --> CS-LIFE 사용
	[초년도환산보험료]    [numeric](18, 0)  DEFAULT 0,  --초년도환산보험료(최초 환산보험료)   --> 코인스 : 직영 사용
	[수입수수료계]        [numeric](18, 0)  DEFAULT 0,

	[K율]                 [numeric](10, 5)  DEFAULT 0,
	[성과율]              [numeric](10, 5)  DEFAULT 0,
	[지급율]              [numeric](10, 5)  DEFAULT 0,
	[환수율]              [numeric](10, 5)  DEFAULT 0,

	[초회유지수수료]      [numeric](18, 0)  DEFAULT 0,
	[성과수수료]          [numeric](18, 0)  DEFAULT 0,
	[부활수수료]          [numeric](18, 0)  DEFAULT 0,
	[환수수수료]          [numeric](18, 0)  DEFAULT 0,
	[선지급수수료]        [numeric](18, 0)  DEFAULT 0,
	[지급수수료계]        [numeric](18, 0)  DEFAULT 0,

	[최종납입일]          [varchar](8) DEFAULT '',
	[연체여부]            [varchar](1) DEFAULT '',    --Y : 연체건
	[정산대상여부]        [varchar](1) DEFAULT 'Y',   --Y : 정산대상건, N : 미대상건
	[마감여부]            [varchar](1) DEFAULT 'N',   --Y : 마감완료, N : 마감전
	[본부코드]            [varchar](10) NULL,
	[지사코드]            [varchar](10) NULL,
	[지점코드]            [varchar](10) NULL,
	[팀코드]              [varchar](10) NULL,	
	[모집사원]            [varchar](15) DEFAULT '',  --모집사원 사용인코드
	[수금사원]            [varchar](15) DEFAULT '',  --수금사원 사용인코드
	[자료구분]            [varchar](20) DEFAULT '원장',  --자료구분(원장, 추가, 사용자) -> 원장 : 원장 자료, 추가 : 원장자료를 이용한 새롭게 추가된 자료,사용자:사용자가 추가한 자료
	[용도구분]            [varchar](20) DEFAULT '',      --용도구분(지급수수료 계산시 사용여부) -> (환산기준 사용시 : BLANK,  정산성적 기준 사용시 : 성적)

	[작업_증권번호]       [varchar](50) DEFAULT ''	 --실제 받는 사원코드 계산용 : [증번관리_NEW] 테이블에는 증권번호 앞 '0' 제거되어 있으므로...
)

CREATE TABLE #결과2 (
	[업적년월]			  [varchar](6) DEFAULT '',
	[증권번호]            [varchar](50) DEFAULT '',	 --KEY VALUE
	[직상점포코드]        [varchar](10) DEFAULT '',	 --KEY VALUE
	[보험사코드]		  [varchar](6) DEFAULT '',
	[사원코드]            [varchar](15) DEFAULT '',	 --KEY VALUE (수금사원코드)
	[납입회차]            [int] DEFAULT 0,		     --KEY VALUE
	[계약상태]            [varchar](20) DEFAULT '',	 --KEY VALUE
	[상품종류]            [varchar](20) DEFAULT '',	 --KEY VALUE (장기/일반/자동차)
	[자동차상세구분]      [varchar](20) DEFAULT '',	 --KEY VALUE
	[납입방법]            [varchar](20) DEFAULT '',	 --KEY VALUE
	[계약상태명]          [varchar](50) DEFAULT '',
	[보험사계약상태]      [varchar](50) DEFAULT '',
	[보험사계약상세상태]  [varchar](50) DEFAULT '',
	[보험사납입방법]      [varchar](20) DEFAULT '',
	[도래회차]            [int]  DEFAULT 0,
	[도래회차구분]        [varchar](20) DEFAULT '',
	[연체회차]            [int]  DEFAULT 0,           --연체지급율 반영
	[미유지회차]          [int]  DEFAULT 0,
	[종납회차]            [int]  DEFAULT 0,
	[종납월]              [varchar](8) DEFAULT '',
	[계약일자]            [varchar](8) DEFAULT '',
	[원계약청약일자]      [varchar](8) DEFAULT '',
	[상품구분]            [varchar](100) NULL,     --단기,종신,연금,장기,등...
	[상품명]              [varchar](200) NULL,
	[보종코드]            [varchar](50) DEFAULT '',
	[지급타입]            [varchar](50) DEFAULT '',

	[계약자]              [varchar](100) NULL,
	[피보험자]            [varchar](100) NULL,	
	[보험료]              [numeric](18, 0)  DEFAULT 0,
	[환산보험료]          [numeric](18, 0)  DEFAULT 0,  --환산/환수/부활P                     --> CS-LIFE 사용
	[초년도환산보험료]    [numeric](18, 0)  DEFAULT 0,  --초년도환산보험료(최초 환산보험료)   --> 코인스 : 직영 사용
	[수입수수료계]        [numeric](18, 0)  DEFAULT 0,

	[K율]                 [numeric](10, 5)  DEFAULT 0,
	[성과율]              [numeric](10, 5)  DEFAULT 0,
	[지급율]              [numeric](10, 5)  DEFAULT 0,
	[환수율]              [numeric](10, 5)  DEFAULT 0,

	[초회유지수수료]      [numeric](18, 0)  DEFAULT 0,
	[성과수수료]          [numeric](18, 0)  DEFAULT 0,
	[부활수수료]          [numeric](18, 0)  DEFAULT 0,
	[환수수수료]          [numeric](18, 0)  DEFAULT 0,
	[선지급수수료]        [numeric](18, 0)  DEFAULT 0,
	[지급수수료계]        [numeric](18, 0)  DEFAULT 0,
	

	[최종납입일]          [varchar](8) DEFAULT '',
	[연체여부]            [varchar](1) DEFAULT '',    --Y : 연체건
	[정산대상여부]        [varchar](1) DEFAULT 'Y',   --Y : 정산대상건, N : 미대상건
	[마감여부]            [varchar](1) DEFAULT 'N',   --Y : 마감완료, N : 마감전
	[본부코드]            [varchar](10) NULL,
	[지사코드]            [varchar](10) NULL,
	[지점코드]            [varchar](10) NULL,
	[팀코드]              [varchar](10) NULL,	
	[모집사원]            [varchar](15) DEFAULT '',  --모집사원 사용인코드
	[수금사원]            [varchar](15) DEFAULT '',  --수금사원 사용인코드
	[자료구분]            [varchar](20) DEFAULT '원장',  --자료구분(원장, 추가, 사용자) -> 원장 : 원장 자료, 추가 : 원장자료를 이용한 새롭게 추가된 자료,사용자:사용자가 추가한 자료
	[용도구분]            [varchar](20) DEFAULT '',      --용도구분(지급수수료 계산시 사용여부) -> (환산기준 사용시 : BLANK,  정산성적 기준 사용시 : 성적)

	[작업_증권번호]       [varchar](50) DEFAULT ''	 --실제 받는 사원코드 계산용 : [증번관리_NEW] 테이블에는 증권번호 앞 '0' 제거되어 있으므로...
)
/*************************************************************
              0.임시테이블 생성 (끝)
 *************************************************************/


 -- 보험사코드
SELECT CD_CODE 보험사코드, NM_CODE 보험사명
INTO #보험사코드
FROM SY_HRCODE
WHERE CL_CODE = 'IS01'
and ISNULL(STR_RELATION2,'') IN ('L','N')
and YN_USE = 'T'


INSERT INTO #결과(업적년월,증권번호,직상점포코드,보험사코드,사원코드,납입회차, 계약상태,
				  납입방법, 보험사계약상태, 보험사계약상세상태, 계약일자, 상품명, 보종코드,
				  계약자, 피보험자, 보험료, 
				  환산보험료, 환수수수료, 부활수수료,수입수수료계,
				  본부코드,지사코드,지점코드,팀코드)
SELECT @업적년월, A.증권번호, B.점포코드, A.보험사코드, A.FP코드, A.납입회차, 
	   A.계약구분정보, 
       A.납입방법, 원수사계약정보, 원수사계약상세정보, A.계약일자, A.상품명, A.보종코드, 
	   A.계약자명, ISNULL(A.피보험자명,'') AS 피보험자, A.보험료,
	   A.환산성적, A.환수성적 ,A.부활성적, A.수수료합계,
	   A.본부, A.지사, A.지점, A.팀
  FROM Pay_증권번호별수수료 A
       --※선택한 조직으로
	  INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) B ON A.점포코드 = B.점포코드
 WHERE A.업적년월   = @업적년월
   AND A.보험사코드 IN ( SELECT 보험사코드 FROM #보험사코드 )

-- 납입방법, 보종코드
update a
set a.납입방법 = b.납입주기
,	a.보종코드 = b.보종코드
,   a.계약일자 = b.계약일자
from #결과 a
inner join 계약마스터 (nolock) b on a.증권번호 = b.증권번호 and a.보험사코드 = b.보험사코드

-- 상품명
update a
set a.상품명 = b.상품명
from #결과 a
inner join 계약마스터 (nolock) b on a.증권번호 = b.증권번호 and a.보험사코드 = b.보험사코드
where isnull(a.상품명,'') = ''
and isnull(b.상품명,'') <> ''

--도래회차
update a
set a.도래회차 = CASE WHEN ISDATE(replace(a.계약일자,'-','')) = 1 
					  THEN datediff(mm,replace(a.계약일자,'-',''),@업적년월+'01') + 1
					  ELSE 0
					  END
from #결과 a

--###########################################################################################################################
--동양생명 (시작)
update a
set a.종납회차 = b.최종횟수
,	a.종납월 = b.최종월도
,	a.보험사계약상세상태 = b.환수사유
,	a.환산보험료 =  b.환산초회
,	a.초년도환산보험료 = b.환수환산CANP
from #결과 a
inner join RAW_동양생명_월별환수 (nolock) b on a.증권번호 = b.증권번호 and a.납입회차 = b.회차 and b.업적년월 = @업적년월 
where a.보험사코드 = 'ISR103'

update a
set a.종납회차 = b.최종횟수
,	a.종납월 = b.최종월도
,	a.보험사계약상세상태 = b.환수사유
,	a.환산보험료 =  b.부활환산초회

from #결과 a
inner join RAW_동양생명_부활환산초회 (nolock) b on a.증권번호 = b.증권번호 and a.납입회차 = b.회차 and b.업적년월 = @업적년월
where a.보험사코드 = 'ISR103'
--동양생명 (끝)
--###########################################################################################################################



insert into #결과2
select 업적년월,
	증권번호,
	직상점포코드,	 --KEY VALUE
	보험사코드,
	사원코드,	 --KEY VALUE (수금사원코드)
	MAX(납입회차) 납입회차,		     --KEY VALUE
	계약상태,	 --KEY VALUE
	MAX(상품종류) 상품종류,	 --KEY VALUE (장기/일반/자동차)
	MAX(자동차상세구분) 자동차상세구분,	 --KEY VALUE
	MAX(납입방법) 납입방법,	 --KEY VALUE
	MAX(계약상태명) 계약상태명,
	MAX(보험사계약상태) 보험사계약상태,
	MAX(보험사계약상세상태) 보험사계약상세상태,
	MAX(보험사납입방법) 보험사납입방법,
	MAX(도래회차) 도래회차,
	MAX(도래회차구분) 도래회차구분,
	MAX(연체회차) 연체회차,           --연체지급율 반영
	MAX(미유지회차) 미유지회차,
	MAX(종납회차) 종납회차,
	MAX(종납월) 종납월,
	MAX(계약일자) 계약일자,
	MAX(원계약청약일자) 원계약청약일자,
	MAX(상품구분) 상품구분,     --단기,종신,연금,장기,등...
	MAX(상품명) 상품명,
	보종코드,
	MAX(지급타입) 지급타입,

	MAX(계약자) 계약자,
	MAX(피보험자) 피보험자,	
	MAX(보험료) 보험료,
	SUM(환산보험료) 환산보험료,				 --환산/환수/부활P                     --> CS-LIFE 사용
	SUM(초년도환산보험료) 초년도환산보험료,  --초년도환산보험료(최초 환산보험료)   --> 코인스 : 직영 사용
	SUM(수입수수료계) 수입수수료계,

	MAX(K율) K율,
	MAX(성과율) 성과율,
	MAX(지급율) 지급율,
	MAX(환수율) 환수율,

	MAX(초회유지수수료) 초회유지수수료,
	MAX(성과수수료) 성과수수료,
	MAX(부활수수료) 부활수수료,
	MAX(환수수수료) 환수수수료,
	MAX(선지급수수료) 선지급수수료,
	0 지급수수료계,

	MAX(최종납입일) 최종납입일,
	MAX(연체여부) 연체여부,    --Y : 연체건
	MAX(정산대상여부) 정산대상여부,   --Y : 정산대상건, N : 미대상건
	MAX(마감여부) 마감여부,   --Y : 마감완료, N : 마감전
	본부코드,
	지사코드,
	지점코드,
	팀코드,	
	모집사원,  --모집사원 사용인코드
	수금사원,  --수금사원 사용인코드
	MAX(자료구분) 자료구분,  --자료구분(원장, 추가, 사용자) -> 원장 : 원장 자료, 추가 : 원장자료를 이용한 새롭게 추가된 자료,사용자:사용자가 추가한 자료
	MAX(용도구분) 용도구분,      --용도구분(지급수수료 계산시 사용여부) -> (환산기준 사용시 : BLANK,  정산성적 기준 사용시 : 성적)

	MAX(작업_증권번호) 작업_증권번호
from #결과
group by 업적년월, 증권번호,직상점포코드,보험사코드,사원코드, 계약상태, 보종코드, 본부코드, 지사코드, 지점코드, 팀코드, 모집사원, 수금사원


update #결과2
set 도래회차구분 = CASE WHEN 도래회차 - 납입회차 = 0 
						THEN '해당'
						ELSE CASE WHEN 도래회차 - 납입회차 = 1
						          THEN '연체'
								  ELSE CASE WHEN 도래회차 - 납입회차 >= 2
						                    THEN '실효'
								            ELSE ''
											END
								  END
					    END
											

/******************************************************************************
                         9.결과 반영 (시작)
 ******************************************************************************/
--1.기존자료 삭제
DELETE A
  FROM Pay_증권번호별_환산기초 A
       --※선택한 조직으로
	   INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) B ON A.직상점포코드 = B.점포코드
  WHERE A.보험사코드 IN ( SELECT 보험사코드 FROM #보험사코드 )
    AND A.업적년월 = @업적년월 
  ;

--2.저장
-----------------------------------------------------------------------------//시작
--2-1.Pay_증권번호별_환산기초 (지급수수료 기초자료) : 저장
INSERT  Pay_증권번호별_환산기초
       (업적년월, 직상점포코드, 보험사코드, 증권번호, 사원코드, 납입회차, 계약상태, 상품종류, 자동차상세구분, 
	    납입방법, 계약상태명, 보험사계약상태, 보험사계약상세상태, 보험사납입방법, 도래회차, 연체회차, 미유지회차, 종납회차, 종납월,
        계약일자, 원계약청약일자, 상품구분, 상품명, 보종코드, 지급타입, 계약자, 피보험자, 
		보험료, 수입수수료계, 환산보험료, 초년도환산보험료,
		연체여부, 정산대상여부, 마감여부,
		본부코드, 지사코드, 지점코드, 팀코드, 
		모집사원, 수금사원, 자료구분, 용도구분,
		등록자, 시스템일자
        )  
SELECT A.업적년월,  B.점포코드, A.보험사코드,  
       A.증권번호, A.사원코드,       A.납입회차,        A.계약상태,           '',       '', 
       ISNULL(A.납입방법,'없음'), '', 보험사계약상태, 보험사계약상세상태, '', 도래회차, null, null, A.종납회차, A.종납월,
       A.계약일자, '', '',        ISNULL(A.상품명,'') AS 상품명,             ISNULL(A.보종코드,'없음'),       '', A.계약자, ISNULL(A.피보험자,'') AS 피보험자, 		
	   A.보험료, A.수입수수료계,   A.환산보험료 + A.환수수수료 + A.부활수수료,      A.환산보험료 + A.환수수수료 + A.부활수수료,
	   '', 'Y', 'N',
	   A.본부코드, A.지사코드, A.지점코드, A.팀코드,
	   '', '',     '원장', '',
	   @작업자, GETDATE()
  FROM #결과2 A
       --※선택한 조직으로
	  INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) B ON A.직상점포코드 = B.점포코드
 WHERE A.업적년월   = @업적년월
   AND A.보험사코드 IN ( SELECT 보험사코드 FROM #보험사코드 )
 ;
-----------------------------------------------------------------------------//끝
/******************************************************************************
                         9.결과 반영 (끝)
 ******************************************************************************/

