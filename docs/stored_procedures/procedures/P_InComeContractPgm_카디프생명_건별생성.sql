
/***************************************************************/
/*
-- 작성일	:	2016.04.27
-- 작성자	:	B.S.H
-- 설명		:	카디프생명 (ISR101) 지사수수료 - 증권번호건별 자료생성
		   
-- 변경이력	:	

-- PROC : EXEC [GaSysII]..[P_InComeContractPgm_교보생명_건별생성] '201603', 'ADMIN'
-- Drop Proc [P_InComeContractPgm_교보생명_건별생성]
*/
/***************************************************************/

CREATE PROC [dbo].[P_InComeContractPgm_카디프생명_건별생성]    
  @업적년월         VARCHAR(6),  
  @작업자	        VARCHAR(10)	
AS  
SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON;

DECLARE
 @보험사코드        VARCHAR(10)

SET @보험사코드 = 'ISR124'

/***********************************************************************
            1.임시테이블 설정 (시작)
 ***********************************************************************/
 CREATE TABLE #계약정보(
  증권번호       VARCHAR(20) NOT NULL, 
  계약일자       VARCHAR(8),  
  계약자명       VARCHAR(60), 
  피보험자명     VARCHAR(60), 
  상품명         VARCHAR(200), 
  납입방법       VARCHAR(20), 
  보종코드       VARCHAR(20), 
  원보험료       NUMERIC(18,0) DEFAULT 0, 
  실보험료       NUMERIC(18,0) DEFAULT 0, 
  월납P          NUMERIC(18,0) DEFAULT 0, 	  
  월납환산P	     NUMERIC(18,0) DEFAULT 0,
  총환산P	     NUMERIC(18,0) DEFAULT 0
 )
 CREATE NONCLUSTERED INDEX BB_IDX on #계약정보(증권번호)

 CREATE TABLE #결과 (
 점포코드            VARCHAR(10),
 증권번호            VARCHAR(20) NOT NULL, 
 계약관리자          VARCHAR(10),   --FP코드
 계약구분정보        VARCHAR(20)  DEFAULT '',   --정상/환수/부활
 계약상세정보        VARCHAR(100) DEFAULT '',  --정상/환수/부활/실효후무효건환급…
 계약일자            VARCHAR(8),  
 계약자명            VARCHAR(60), 
 피보험자명          VARCHAR(60), 
 보종코드            VARCHAR(20) DEFAULT '', 
 상품명              VARCHAR(200), 
 납입방법            VARCHAR(20), 
 최종월도            VARCHAR(8),
 납입회차            INT DEFAULT 0,
 입금건수            INT DEFAULT 1,   --동양생명,흥국생명,메트라이프 -> 입금건수 반영, 나머지 원수사 = 1 설정 

 보험료대체여부      VARCHAR(1) DEFAULT 'N',    -- N:원장자료 사용, Y:계약마스터 [보험료]   대체
 환산성적대체여부    VARCHAR(1) DEFAULT 'N',    -- N:원장자료 사용, Y:계약마스터 [환산성적] 대체
 환수성적대체여부    VARCHAR(1) DEFAULT 'N',    -- N:원장자료 사용, Y:계약마스터 [환수성적] 대체
 부활성적대체여부    VARCHAR(1) DEFAULT 'N',    -- N:원장자료 사용, Y:계약마스터 [부활성적] 대체

 보험료              NUMERIC(18,0) DEFAULT 0, 
 환산성적            NUMERIC(18,0) DEFAULT 0, 
 환수성적            NUMERIC(18,0) DEFAULT 0, 
 부활성적            NUMERIC(18,0) DEFAULT 0,
 초회환산보험료		 NUMERIC(18,0) DEFAULT 0, 

 비고                VARCHAR(100)             --원장이름(검증용)
)
CREATE NONCLUSTERED INDEX AA_IDX on #결과(증권번호, 납입회차, 계약구분정보, 계약상세정보)

 CREATE TABLE #지사수수료정산 (
 증권번호            VARCHAR(20) NOT NULL, 
 회차                INT DEFAULT 0,
 계약구분정보        VARCHAR(20),   --정상/환수/부활
 계약상세정보        VARCHAR(100) DEFAULT '',  --정상/환수/부활/실효후무효건환급…

 성과지급율          NUMERIC(10,4) DEFAULT 0,
 수수료합계          NUMERIC(18,0) DEFAULT 0,  --원수사 -> MFS GA 지급하는 금액(성적 * 원수사 지급율)
 FP금액              NUMERIC(18,0) DEFAULT 0,
 FP지급율            NUMERIC(10,4) DEFAULT 0, 
 FP기준금액          NUMERIC(18,0) DEFAULT 0,  --MFS GA -> FP     지급하는 금액(성적 * MFS GA 지급율)
 FP기준지급율        NUMERIC(10,4) DEFAULT 0,  --MFS GA 지급율

 성과수수료          NUMERIC(18,0) DEFAULT 0, --S1008	[수수료] 성과
 모집유지수수료      NUMERIC(18,0) DEFAULT 0, --S1009	[수수료] 모집+유지
 기타수수료          NUMERIC(18,0) DEFAULT 0, --S1010	[수수료] 기타
 환수수수료          NUMERIC(18,0) DEFAULT 0, --S1012	[수수료] 환수 
 일반수수료          NUMERIC(18,0) DEFAULT 0, --S1011	[수수료] 일반
 일반성과수수료      NUMERIC(18,0) DEFAULT 0, --S1019	[수수료] 일반성과
 자동차수수료        NUMERIC(18,0) DEFAULT 0, --S1017	[수수료] 자동차
 자동차성과수수료    NUMERIC(18,0) DEFAULT 0, --S1018	[수수료] 자동차성과 

 점포코드            VARCHAR(10), 
 계약관리자          VARCHAR(10),   --FP코드
 계약일자            VARCHAR(8) ,  
 계약자명            VARCHAR(60), 
 피보험자명          VARCHAR(60), 
 보종코드            VARCHAR(20) DEFAULT '', 
 상품명              VARCHAR(200), 
 납입방법            VARCHAR(20), 
 최종월도            VARCHAR(8), 
 입금건수            INT DEFAULT 1,   --동양생명,흥국생명,메트라이프 -> 입금건수 반영, 나머지 원수사 = 1 설정 

 보험료              NUMERIC(18,0) DEFAULT 0, 
 환산성적            NUMERIC(18,0) DEFAULT 0, 
 환수성적            NUMERIC(18,0) DEFAULT 0, 
 부활성적            NUMERIC(18,0) DEFAULT 0, 
 초회환산보험료		 NUMERIC(18,0) DEFAULT 0, 

 비고                VARCHAR(100),             --원장이름(검증용)
 원증권번호          VARCHAR(20)
)
CREATE NONCLUSTERED INDEX AA_IDX on #지사수수료정산(증권번호, 회차, 계약구분정보, 계약상세정보)

CREATE TABLE #임시원장(
  증권번호       VARCHAR(20) NOT NULL, 
  회차           INT DEFAULT 0,
  계약구분정보   VARCHAR(20)  DEFAULT '',           
  계약상세정보   VARCHAR(100) DEFAULT '',
  보험료         NUMERIC(18,0) DEFAULT 0, 
  성적           NUMERIC(18,0) DEFAULT 0
)
CREATE NONCLUSTERED INDEX YY_IDX on #임시원장(증권번호, 회차, 계약구분정보, 계약상세정보)

CREATE TABLE #원장리스트(
  증권번호       VARCHAR(20) NOT NULL, 
  회차           INT DEFAULT 0,
  원장건수       INT DEFAULT 0,
  증권번호건수   INT DEFAULT 0,
  계약구분정보   VARCHAR(20)  DEFAULT '',            
  계약상세정보   VARCHAR(100) DEFAULT '',
  보험료최소값   NUMERIC(18,0) DEFAULT 0, 
  보험료최대값   NUMERIC(18,0) DEFAULT 0, 
  보험료합계     NUMERIC(18,0) DEFAULT 0,
  성적최소값     NUMERIC(18,0) DEFAULT 0, 
  성적최대값     NUMERIC(18,0) DEFAULT 0, 
  성적합계       NUMERIC(18,0) DEFAULT 0, 
  비고           VARCHAR(100) DEFAULT ''
)
CREATE NONCLUSTERED INDEX ZZ_IDX on #원장리스트(증권번호, 회차, 계약구분정보, 계약상세정보)
/***********************************************************************
            1.임시테이블 설정 (끝)
 ***********************************************************************/
 
BEGIN    
  
  PRINT '';
  
END


