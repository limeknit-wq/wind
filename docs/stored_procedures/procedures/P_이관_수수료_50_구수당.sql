

/***********************************************************************
                         구수당 자료 이관

 1.내용 : 제오스페이스 DB --> MFS 이관 (지급수수료 최종결과 -> 명세서)
 2.기준 테이블 : Met_JEO..FP_Commission_PERSON_OldCommission -> Pay_지급수수료_커미션지급_구수당
                 Met_JEO..FP_Commission_PERSON_OldClawBack   -> Pay_지급수수료_커미션환수_구수당

				 Met_JEO..FP_Commission_PERSON_OldCommissionOV  -> Pay_지급수수료_커미션지급OV_구수당
                 Met_JEO..FP_Commission_PERSON_OldClawBackOV    -> Pay_지급수수료_환수OV_구수당
				 Met_JEO..FP_Commission_PERSON_OldPaymentSum    -> 수수료집계_사원_구수당

 3.타켓 테이블 : 수수료집계_사원

 9.작업일자/자 : 2019.05.16 백성흠

 10.기타 참고사항

 -- select * from 수수료집계_사원_구수당

 -- EXEC P_이관_수수료_50_구수당
************************************************************************/
CREATE PROC [dbo].[P_이관_수수료_50_구수당]
AS
SET NOCOUNT ON;

BEGIN
 --0. 속도때문에 이관후 작업...(제오 : 검증용 자료 저장)
 TRUNCATE TABLE 수수료집계_사원_구수당_제오;
 TRUNCATE TABLE Pay_지급수수료_환수OV_구수당_제오;
 TRUNCATE TABLE Pay_지급수수료_지급OV_구수당_제오;
 TRUNCATE TABLE Pay_지급수수료_환수_구수당_제오;
 TRUNCATE TABLE Pay_지급수수료_지급_구수당_제오;

   /***************************************************************************************
                             1.[수수료집계_사원_구수당_제오] 자료 이관 (시작)
   Met_JEO..FP_Commission_PERSON_OldPaymentSum      -> 수수료집계_사원_구수당_제오
   ****************************************************************************************/
 --1.자료 이관 저장
 INSERT INTO 수수료집계_사원_구수당_제오(지급년월, 사원코드, 구코드, 금월수당계, 세전선지급합계, 과세표준금액, 사업소득세, 지방소득세, 세금계, 공제계, 차인지급액, 실이체금액, 비고, 등록자, 등록일자)
 SELECT CONVERT(VARCHAR(4),ApplyYear)+(CASE WHEN ApplyMonth <= 9 THEN '0'+CONVERT(VARCHAR(1),ApplyMonth) ELSE CONVERT(VARCHAR(2),ApplyMonth) END) AS 지급년월
        ,EmpNo       AS 사원코드
		,UserCode    AS 구코드
						
        , ISNULL(CONVERT(NUMERIC(18,0),Amount),0)          AS 금월수당계
        , ISNULL(CONVERT(NUMERIC(18,0),Advance),0)         AS 세전선지급합계
		, ISNULL(CONVERT(NUMERIC(18,0),PreTax),0)          AS 과세표준금액
		, ISNULL(CONVERT(NUMERIC(18,0),Income),0)          AS 사업소득세
		, ISNULL(CONVERT(NUMERIC(18,0),InHabitants),0)     AS 지방소득세
		, ISNULL(CONVERT(NUMERIC(18,0),TaxSum),0)          AS 세금계
		, ISNULL(CONVERT(NUMERIC(18,0),DeductionSum),0)    AS 공제계
		, ISNULL(CONVERT(NUMERIC(18,0),GapAmount),0)       AS 차인지급액
		, ISNULL(CONVERT(NUMERIC(18,0),RealAmount),0)      AS 실이체금액
		
		,'DATA이관'  AS 비고
	    ,'ADMIN'   AS 등록자
		,GETDATE() AS 등록일자
  FROM Met_JEO..FP_Commission_PERSON_OldPaymentSum
   /***************************************************************************************
                             1.[수수료집계_사원_구수당_제오] 자료 이관 (끝)
   ****************************************************************************************/

   /***************************************************************************************
                             2.[Pay_지급수수료_환수OV_구수당_제오] 자료 이관 (시작)
   Met_JEO..FFP_Commission_PERSON_OldClawBackOV  -> Pay_지급수수료_환수OV_구수당_제오
   ****************************************************************************************/
 --1.자료 이관 저장
 INSERT INTO Pay_지급수수료_환수OV_구수당_제오(지급년월, 사원코드, 구코드, 증권번호, 계약년월, 수당구분, 모집FSR, 상품명, 계약자, 납입방법, 납입회차, 계약상태, SC, 적용율, 환수금액, 대체여부, 비고, 등록자, 등록일자)
 SELECT CONVERT(VARCHAR(4),ApplyYear)+(CASE WHEN ApplyMonth <= 9 THEN '0'+CONVERT(VARCHAR(1),ApplyMonth) ELSE CONVERT(VARCHAR(2),ApplyMonth) END) AS 지급년월
        ,EmpNo       AS 사원코드
		,UserCode    AS 구코드
						
        , ISNULL(StockNumber,'')        AS 증권번호
        , ISNULL(ContractDate,'')       AS 계약년월
		, ISNULL(CommissionGubun,'')    AS 수당구분
		, ISNULL(RecruitFSR,'')         AS 모집FSR
		, ISNULL(ProductName,'')        AS 상품명
		, ISNULL(Contractor,'')         AS 계약자
		, ISNULL(PaymentMethod,'')      AS 납입방법
		
		, PaymentTime                   AS 납입회차
		, ISNULL(Status,'')             AS 계약상태
		, ISNULL(CONVERT(NUMERIC(18,0),SC),0)     AS SC

		, ISNULL(ApplyRate,0)          AS 적용율
		, ISNULL(CONVERT(NUMERIC(18,0),ClawBackAmount),0)    AS 환수금액
        , ISNULL(SubstituteYN,'')      AS 대체여부
		
		,'DATA이관'  AS 비고
	    ,'ADMIN'   AS 등록자
		,GETDATE() AS 등록일자
  FROM Met_JEO..FP_Commission_PERSON_OldClawBackOV
   /***************************************************************************************
                             2.[Pay_지급수수료_환수OV_구수당_제오] 자료 이관 (끝)
   ****************************************************************************************/


   /***************************************************************************************
                             3.[Pay_지급수수료_지급OV_구수당_제오] 자료 이관 (시작)
   Met_JEO..FP_Commission_PERSON_OldCommissionOV  -> Pay_지급수수료_지급OV_구수당_제오
   ****************************************************************************************/
 --1.자료 이관 저장
 INSERT INTO Pay_지급수수료_지급OV_구수당_제오
            (지급년월, 사원코드, 구코드, 증권번호, 계약년월, 수당구분, 모집FSR, 상품명, 계약자, 납입방법, 납입회차, 계약상태, SC, 적용율, OVERRIDE산출액, 지급율, 지급금액, 비고, 등록자, 등록일자)
 SELECT CONVERT(VARCHAR(4),ApplyYear)+(CASE WHEN ApplyMonth <= 9 THEN '0'+CONVERT(VARCHAR(1),ApplyMonth) ELSE CONVERT(VARCHAR(2),ApplyMonth) END) AS 지급년월
        ,EmpNo       AS 사원코드
		,UserCode    AS 구코드
			
        , ISNULL(StockNumber,'')        AS 증권번호
        , ISNULL(ContractDate,'')       AS 계약년월
		, ISNULL(CommissionGubun,'')    AS 수당구분
		, ISNULL(RecruitFSR,'')         AS 모집FSR
		, ISNULL(ProductName,'')        AS 상품명
		, ISNULL(Contractor,'')         AS 계약자
		, ISNULL(PaymentMethod,'')      AS 납입방법
		
		, PaymentTime                   AS 납입회차
		, ISNULL(Status,'')             AS 계약상태
		, ISNULL(CONVERT(NUMERIC(18,0),SC),0)        AS SC
		, ISNULL(ApplyRate,0)                        AS 적용율
		, ISNULL(CONVERT(NUMERIC(18,0),OVAmount),0)  AS OVERRIDE산출액
        , ISNULL(PayRate,'')      AS 지급율
		, ISNULL(CONVERT(NUMERIC(18,0),Amount),0)    AS 지급금액

		,'DATA이관'  AS 비고
	    ,'ADMIN'     AS 등록자
		,GETDATE()   AS 등록일자
  FROM Met_JEO..FP_Commission_PERSON_OldCommissionOV
   /***************************************************************************************
                             3.[Pay_지급수수료_지급OV_구수당_제오] 자료 이관 (끝)
   ****************************************************************************************/


   /***************************************************************************************
                             4.[Pay_지급수수료_환수_구수당_제오] 자료 이관 (시작)
   Met_JEO..FP_Commission_PERSON_OldClawBack  -> Pay_지급수수료_환수_구수당_제오
   ****************************************************************************************/
 --1.자료 이관 저장
 INSERT INTO Pay_지급수수료_환수_구수당_제오
            (지급년월, 사원코드, 구코드, 증권번호, 계약년월, 수당구분, 상품명, 계약자, 납입방법, 납입회차, 계약상태, SC, 환수금액, 대체여부, 비고, 등록자, 등록일자)
 SELECT CONVERT(VARCHAR(4),ApplyYear)+(CASE WHEN ApplyMonth <= 9 THEN '0'+CONVERT(VARCHAR(1),ApplyMonth) ELSE CONVERT(VARCHAR(2),ApplyMonth) END) AS 지급년월
        ,EmpNo       AS 사원코드
		,UserCode    AS 구코드
			
        , ISNULL(StockNumber,'')        AS 증권번호
        , ISNULL(ContractDate,'')       AS 계약년월
		, ISNULL(CommissionGubun,'')    AS 수당구분
		, ISNULL(ProductName,'')        AS 상품명
		, ISNULL(Contractor,'')         AS 계약자
		, ISNULL(PaymentMethod,'')      AS 납입방법
		, PaymentTime                   AS 납입회차
		, ISNULL(Status,'')             AS 계약상태
		, ISNULL(CONVERT(NUMERIC(18,0),SC),0)     AS SC		
		, ISNULL(CONVERT(NUMERIC(18,0),ClawBackAmount),0)  AS 환수금액
		, ISNULL(SubstituteYN,'')      AS 대체여부

		,'DATA이관'  AS 비고
	    ,'ADMIN'     AS 등록자
		,GETDATE()   AS 등록일자
  FROM Met_JEO..FP_Commission_PERSON_OldClawBack
   /***************************************************************************************
                             4.[Pay_지급수수료_환수_구수당_제오] 자료 이관 (끝)
   ****************************************************************************************/


   /***************************************************************************************
                             5.[Pay_지급수수료_지급_구수당_제오] 자료 이관 (시작)
   Met_JEO..FP_Commission_PERSON_OldCommission  -> Pay_지급수수료_지급_구수당_제오
   ****************************************************************************************/
 --1.자료 이관 저장
 INSERT INTO Pay_지급수수료_지급_구수당_제오
            (지급년월, 사원코드, 구코드, 증권번호, 계약년월, 수당구분, 상품명, 계약자, 납입방법, 납입회차, 계약상태, 적용율, SC, 지급금액, 비고, 등록자, 등록일자)
 SELECT CONVERT(VARCHAR(4),ApplyYear)+(CASE WHEN ApplyMonth <= 9 THEN '0'+CONVERT(VARCHAR(1),ApplyMonth) ELSE CONVERT(VARCHAR(2),ApplyMonth) END) AS 지급년월
        ,EmpNo       AS 사원코드
		,UserCode    AS 구코드
			
        , ISNULL(StockNumber,'')        AS 증권번호
        , ISNULL(ContractDate,'')       AS 계약년월
		, ISNULL(CommissionGubun,'')    AS 수당구분
		, ISNULL(ProductName,'')        AS 상품명
		, ISNULL(Contractor,'')         AS 계약자
		, ISNULL(PaymentMethod,'')      AS 납입방법
		, PaymentTime                   AS 납입회차
		, ISNULL(Status,'')             AS 계약상태

		, ISNULL(PayRate,0)                       AS 적용율
		, ISNULL(CONVERT(NUMERIC(18,0),SC),0)     AS SC		
		, ISNULL(CONVERT(NUMERIC(18,0),Amount),0) AS 지급금액
		
		,'DATA이관'  AS 비고
	    ,'ADMIN'     AS 등록자
		,GETDATE()   AS 등록일자
  FROM Met_JEO..FP_Commission_PERSON_OldCommission
   /***************************************************************************************
                             5.[Pay_지급수수료_지급_구수당_제오] 자료 이관 (끝)
   ****************************************************************************************/


   /***************************************************************************************
                             9.[제오 -> 실제 테이블] 자료 이관 (시작)
   ****************************************************************************************/
   --0. 속도때문에 이관후 작업...
   TRUNCATE TABLE 수수료집계_사원_구수당;
   TRUNCATE TABLE Pay_지급수수료_환수OV_구수당;
   TRUNCATE TABLE Pay_지급수수료_지급OV_구수당;
   TRUNCATE TABLE Pay_지급수수료_환수_구수당;
   TRUNCATE TABLE Pay_지급수수료_지급_구수당;

   --1.[수수료집계_사원_구수당] 저장
   INSERT INTO 수수료집계_사원_구수당
               (지급년월, 사원코드, 구코드, 금월수당계, 세전선지급합계, 과세표준금액, 사업소득세, 지방소득세, 세금계, 공제계, 차인지급액, 실이체금액, 비고, 등록자, 등록일자)
   SELECT 지급년월, 사원코드, 구코드, 금월수당계, 세전선지급합계, 과세표준금액, 사업소득세, 지방소득세, 세금계, 공제계, 차인지급액, 실이체금액, 비고, 등록자, 등록일자
    FROM 수수료집계_사원_구수당_제오

   --2.[Pay_지급수수료_환수OV_구수당] 저장
   INSERT INTO Pay_지급수수료_환수OV_구수당
              (지급년월, 사원코드, 구코드, 증권번호, 계약년월, 수당구분, 모집FSR, 상품명, 계약자, 납입방법, 납입회차, 계약상태, SC, 적용율, 환수금액, 대체여부, 비고, 등록자, 등록일자)
   SELECT 지급년월, 사원코드, 구코드, 증권번호, 계약년월, 수당구분, 모집FSR, 상품명, 계약자, 납입방법, 납입회차, 계약상태, SC, 적용율, 환수금액, 대체여부, 비고, 등록자, 등록일자
    FROM Pay_지급수수료_환수OV_구수당_제오

   --3.[Pay_지급수수료_지급OV_구수당] 저장
   INSERT INTO Pay_지급수수료_지급OV_구수당
              (지급년월, 사원코드, 구코드, 증권번호, 계약년월, 수당구분, 모집FSR, 상품명, 계약자, 납입방법, 납입회차, 계약상태, SC, 적용율, OVERRIDE산출액, 지급율, 지급금액, 비고, 등록자, 등록일자)
   SELECT 지급년월, 사원코드, 구코드, 증권번호, 계약년월, 수당구분, 모집FSR, 상품명, 계약자, 납입방법, 납입회차, 계약상태, SC, 적용율, OVERRIDE산출액, 지급율, 지급금액, 비고, 등록자, 등록일자
    FROM Pay_지급수수료_지급OV_구수당_제오

   --4.[Pay_지급수수료_환수_구수당] 저장
   INSERT INTO Pay_지급수수료_환수_구수당
              (지급년월, 사원코드, 구코드, 증권번호, 계약년월, 수당구분, 상품명, 계약자, 납입방법, 납입회차, 계약상태, SC, 환수금액, 대체여부, 비고, 등록자, 등록일자)
   SELECT 지급년월, 사원코드, 구코드, 증권번호, 계약년월, 수당구분, 상품명, 계약자, 납입방법, 납입회차, 계약상태, SC, 환수금액, 대체여부, 비고, 등록자, 등록일자
    FROM Pay_지급수수료_환수_구수당_제오

   --5.[Pay_지급수수료_지급_구수당] 저장
   INSERT INTO Pay_지급수수료_지급_구수당
              (지급년월, 사원코드, 구코드, 증권번호, 계약년월, 수당구분, 상품명, 계약자, 납입방법, 납입회차, 계약상태, 적용율, SC, 지급금액, 비고, 등록자, 등록일자)
   SELECT 지급년월, 사원코드, 구코드, 증권번호, 계약년월, 수당구분, 상품명, 계약자, 납입방법, 납입회차, 계약상태, 적용율, SC, 지급금액, 비고, 등록자, 등록일자
    FROM Pay_지급수수료_지급_구수당_제오
   /***************************************************************************************
                             9.[제오 -> 실제 테이블] 자료 이관 (끝)
   ****************************************************************************************/

END
