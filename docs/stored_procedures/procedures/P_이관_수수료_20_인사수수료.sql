
/***********************************************************************
                         인사수수료 자료 이관

 1.내용 : 제오스페이스 DB --> MFS 이관 (인사수수료)
 2.기준 테이블 : DeskPlusCMS_Met..FP_Commission_PERSON_PersonSum
 3.타켓 테이블 : Pay_지급수수료_인사

 9.작업일자/자 : 2019.01.30 백성흠

 10.기타 참고사항
 --사용하지 않는 칼럼 (※FP_Commission_PERSON_InsureSum 참조)
 --EmpNo, NewCnt, Premium, CMIP, MainScore, RestorationScore, NetMainScore, NetMyMainScore, NetNextMainScoreSum, NetNextMyMainScoreSum, Car, General

 -- select * from SY_HRCODE  where CL_CODE = 'IS900' AND STR_RELATION1 = 'HR'  --공용코드에서 인사수수료내용
 -- select * from Pay_지급수수료_인사

 -- EXEC P_이관_수수료_20_인사수수료;
************************************************************************/
CREATE PROC [dbo].[P_이관_수수료_20_인사수수료]
AS
SET NOCOUNT ON;

BEGIN
 --0. 속도때문에 이관후 작업...(제오 : 검증용 자료 저장)
 --TRUNCATE TABLE Pay_지급수수료_인사_제오;
  DELETE FROM Pay_지급수수료_인사_제오 WHERE 지급년월 = '201906';

   /***************************************************************************************
                             1.[Pay_지급수수료_인사_제오] 자료 이관 (시작)
   Met_JEO..FP_Commission_PERSON_PersonSum      -> Pay_지급수수료_인사_제오
   ****************************************************************************************/
 --1.[SettlementSupportAmount -> 정착지원수수료] 자료 이관 저장
 INSERT INTO Pay_지급수수료_인사_제오(지급년월, 사원코드, 수수료코드, 예상금액, 확정금액, 대상여부, 마감여부, 관리자코드, 관리자승인일자, 관리자취소일자, 비고, 
                            등록자, 등록일자)
 SELECT CONVERT(VARCHAR(4),ApplyYear)+(CASE WHEN ApplyMonth <= 9 THEN '0'+CONVERT(VARCHAR(1),ApplyMonth) ELSE CONVERT(VARCHAR(2),ApplyMonth) END) AS 지급년월
        ,EmpNo    AS 사원코드 		
		,'HR00001' AS 수수료코드
		,ISNULL(SettlementSupportAmount,0) AS 예상금액 
		,ISNULL(SettlementSupportAmount,0) AS 확정금액 

        ,'Y' AS 대상여부 
		,'Y' AS 마감여부 
		,''  AS 관리자코드
		,''  AS 관리자승인일자
		,''  AS 관리자취소일자
		,'DATA이관'  AS 비고

	    ,'ADMIN'   AS 등록자
		,GETDATE() AS 등록일자
  FROM Met_JEO..FP_Commission_PERSON_PersonSum
  WHERE ISNULL(SettlementSupportAmount,0) <> 0
    AND ApplyYear = '2019'
	AND ApplyMonth = '6'

 --2.[FPSupportAmount -> FP정착지원금] 자료 이관 저장
 INSERT INTO Pay_지급수수료_인사_제오(지급년월, 사원코드, 수수료코드, 예상금액, 확정금액, 대상여부, 마감여부, 관리자코드, 관리자승인일자, 관리자취소일자, 비고, 
                            등록자, 등록일자)
 SELECT CONVERT(VARCHAR(4),ApplyYear)+(CASE WHEN ApplyMonth <= 9 THEN '0'+CONVERT(VARCHAR(1),ApplyMonth) ELSE CONVERT(VARCHAR(2),ApplyMonth) END) AS 지급년월
        ,EmpNo    AS 사원코드 		
		,'HR00002' AS 수수료코드
		,ISNULL(FPSupportAmount,0) AS 예상금액 
		,ISNULL(FPSupportAmount,0) AS 확정금액 

        ,'Y' AS 대상여부 
		,'Y' AS 마감여부 
		,''  AS 관리자코드
		,''  AS 관리자승인일자
		,''  AS 관리자취소일자
		,'DATA이관'  AS 비고

	    ,'ADMIN'   AS 등록자
		,GETDATE() AS 등록일자
  FROM Met_JEO..FP_Commission_PERSON_PersonSum
  WHERE ISNULL(FPSupportAmount,0) <> 0
    AND ApplyYear = '2019'
	AND ApplyMonth = '6'

 --3.[EnterAmount -> 교육수당] 자료 이관 저장
 INSERT INTO Pay_지급수수료_인사_제오(지급년월, 사원코드, 수수료코드, 예상금액, 확정금액, 대상여부, 마감여부, 관리자코드, 관리자승인일자, 관리자취소일자, 비고, 
                            등록자, 등록일자)
 SELECT CONVERT(VARCHAR(4),ApplyYear)+(CASE WHEN ApplyMonth <= 9 THEN '0'+CONVERT(VARCHAR(1),ApplyMonth) ELSE CONVERT(VARCHAR(2),ApplyMonth) END) AS 지급년월
        ,EmpNo    AS 사원코드 		
		,'HR00003' AS 수수료코드
		,ISNULL(EnterAmount,0) AS 예상금액 
		,ISNULL(EnterAmount,0) AS 확정금액 

        ,'Y' AS 대상여부 
		,'Y' AS 마감여부 
		,''  AS 관리자코드
		,''  AS 관리자승인일자
		,''  AS 관리자취소일자
		,'DATA이관'  AS 비고

	    ,'ADMIN'   AS 등록자
		,GETDATE() AS 등록일자
  FROM Met_JEO..FP_Commission_PERSON_PersonSum
  WHERE ISNULL(EnterAmount,0) <> 0
    AND ApplyYear = '2019'
	AND ApplyMonth = '6'

 --4.[SpecialSubsidyAmount -> SpecialSubsidy] 자료 이관 저장
 INSERT INTO Pay_지급수수료_인사_제오(지급년월, 사원코드, 수수료코드, 예상금액, 확정금액, 대상여부, 마감여부, 관리자코드, 관리자승인일자, 관리자취소일자, 비고, 
                            등록자, 등록일자)
 SELECT CONVERT(VARCHAR(4),ApplyYear)+(CASE WHEN ApplyMonth <= 9 THEN '0'+CONVERT(VARCHAR(1),ApplyMonth) ELSE CONVERT(VARCHAR(2),ApplyMonth) END) AS 지급년월
        ,EmpNo    AS 사원코드 
		
		,'HR00004' AS 수수료코드
		,ISNULL(SpecialSubsidyAmount,0) AS 예상금액 
		,ISNULL(SpecialSubsidyAmount,0) AS 확정금액 

        ,'Y' AS 대상여부 
		,'Y' AS 마감여부 
		,''  AS 관리자코드
		,''  AS 관리자승인일자
		,''  AS 관리자취소일자
		,'DATA이관'  AS 비고

	    ,'ADMIN'   AS 등록자
		,GETDATE() AS 등록일자
  FROM Met_JEO..FP_Commission_PERSON_PersonSum
  WHERE ISNULL(SpecialSubsidyAmount,0) <> 0
    AND ApplyYear = '2019'
	AND ApplyMonth = '6'

 --5.[SpecialSubsidyPlusAmount -> SpecialSubsidyPlus] 자료 이관 저장
 INSERT INTO Pay_지급수수료_인사_제오(지급년월, 사원코드, 수수료코드, 예상금액, 확정금액, 대상여부, 마감여부, 관리자코드, 관리자승인일자, 관리자취소일자, 비고, 
                            등록자, 등록일자)
 SELECT CONVERT(VARCHAR(4),ApplyYear)+(CASE WHEN ApplyMonth <= 9 THEN '0'+CONVERT(VARCHAR(1),ApplyMonth) ELSE CONVERT(VARCHAR(2),ApplyMonth) END) AS 지급년월
        ,EmpNo    AS 사원코드 
		
		,'HR00005' AS 수수료코드
		,ISNULL(SpecialSubsidyPlusAmount,0) AS 예상금액 
		,ISNULL(SpecialSubsidyPlusAmount,0) AS 확정금액 

        ,'Y' AS 대상여부 
		,'Y' AS 마감여부 
		,''  AS 관리자코드
		,''  AS 관리자승인일자
		,''  AS 관리자취소일자
		,'DATA이관'  AS 비고

	    ,'ADMIN'   AS 등록자
		,GETDATE() AS 등록일자
  FROM Met_JEO..FP_Commission_PERSON_PersonSum
  WHERE ISNULL(SpecialSubsidyPlusAmount,0) <> 0
    AND ApplyYear = '2019'
	AND ApplyMonth = '6'

 --6.[GuaranteeBonus -> 신인정착지원수당II/신인성과프로모션] 자료 이관 저장
 -- ※기간에 상관없이 수수료코드값이 동일사용.(한명의 사원이 2개 받을 수 없음)
 ------------------------------------------------------------------------------------//시작
 INSERT INTO Pay_지급수수료_인사_제오(지급년월, 사원코드, 수수료코드, 예상금액, 확정금액, 대상여부, 마감여부, 관리자코드, 관리자승인일자, 관리자취소일자, 비고, 
                            등록자, 등록일자)
 SELECT CONVERT(VARCHAR(4),ApplyYear)+(CASE WHEN ApplyMonth <= 9 THEN '0'+CONVERT(VARCHAR(1),ApplyMonth) ELSE CONVERT(VARCHAR(2),ApplyMonth) END) AS 지급년월
        ,EmpNo    AS 사원코드 
		
		,'HR00006' AS 수수료코드
		,ISNULL(GuaranteeBonus,0) AS 예상금액 
		,ISNULL(GuaranteeBonus,0) AS 확정금액 

        ,'Y' AS 대상여부 
		,'Y' AS 마감여부 
		,''  AS 관리자코드
		,''  AS 관리자승인일자
		,''  AS 관리자취소일자
		,'DATA이관'  AS 비고

	    ,'ADMIN'   AS 등록자
		,GETDATE() AS 등록일자
  FROM Met_JEO..FP_Commission_PERSON_PersonSum
  WHERE ISNULL(GuaranteeBonus,0) <> 0
    AND ApplyYear = '2019'
	AND ApplyMonth = '6'
 ------------------------------------------------------------------------------------//끝

 --7.[HMIPAmount -> 본부장IP] 자료 이관 저장
 INSERT INTO Pay_지급수수료_인사_제오(지급년월, 사원코드, 수수료코드, 예상금액, 확정금액, 대상여부, 마감여부, 관리자코드, 관리자승인일자, 관리자취소일자, 비고, 
                            등록자, 등록일자)
 SELECT CONVERT(VARCHAR(4),ApplyYear)+(CASE WHEN ApplyMonth <= 9 THEN '0'+CONVERT(VARCHAR(1),ApplyMonth) ELSE CONVERT(VARCHAR(2),ApplyMonth) END) AS 지급년월
        ,EmpNo    AS 사원코드 
		
		,'HR00007' AS 수수료코드
		,ISNULL(HMIPAmount,0) AS 예상금액 
		,ISNULL(HMIPAmount,0) AS 확정금액 

        ,'Y' AS 대상여부 
		,'Y' AS 마감여부 
		,''  AS 관리자코드
		,''  AS 관리자승인일자
		,''  AS 관리자취소일자
		,'DATA이관'  AS 비고

	    ,'ADMIN'   AS 등록자
		,GETDATE() AS 등록일자
  FROM Met_JEO..FP_Commission_PERSON_PersonSum
  WHERE ISNULL(HMIPAmount,0) <> 0
    AND ApplyYear = '2019'
	AND ApplyMonth = '6'
	 
 --8.[HMActCostAmount -> 본부장활동비] 자료 이관 저장
 INSERT INTO Pay_지급수수료_인사_제오(지급년월, 사원코드, 수수료코드, 예상금액, 확정금액, 대상여부, 마감여부, 관리자코드, 관리자승인일자, 관리자취소일자, 비고, 
                            등록자, 등록일자)
 SELECT CONVERT(VARCHAR(4),ApplyYear)+(CASE WHEN ApplyMonth <= 9 THEN '0'+CONVERT(VARCHAR(1),ApplyMonth) ELSE CONVERT(VARCHAR(2),ApplyMonth) END) AS 지급년월
        ,EmpNo    AS 사원코드 
		
		,'HR00008' AS 수수료코드
		,ISNULL(HMActCostAmount,0) AS 예상금액 
		,ISNULL(HMActCostAmount,0) AS 확정금액 

        ,'Y' AS 대상여부 
		,'Y' AS 마감여부 
		,''  AS 관리자코드
		,''  AS 관리자승인일자
		,''  AS 관리자취소일자
		,'DATA이관'  AS 비고

	    ,'ADMIN'   AS 등록자
		,GETDATE() AS 등록일자
  FROM Met_JEO..FP_Commission_PERSON_PersonSum
  WHERE ISNULL(HMActCostAmount,0) <> 0
    AND ApplyYear = '2019'
	AND ApplyMonth = '6'
   /***************************************************************************************
                             1.[Pay_지급수수료_인사_제오] 자료 이관 (끝)
   ****************************************************************************************/

   /***************************************************************************************
                             2.[Pay_지급수수료_인사] 자료 이관 (시작)
   실자료 이관 :  Pay_지급수수료_인사
   ****************************************************************************************/
   --0. 속도때문에 이관후 작업...
   --TRUNCATE TABLE Pay_지급수수료_인사;
   DELETE Pay_지급수수료_인사 WHERE 지급년월 = '201906'

   --1.Pay_지급수수료_인명별항목 저장
   INSERT INTO Pay_지급수수료_인사(지급년월, 사원코드, 수수료코드, 예상금액, 확정금액, 대상여부, 마감여부, 관리자코드, 관리자승인일자, 관리자취소일자, 비고, 
                              등록자, 등록일자)
   SELECT 지급년월, 사원코드, 수수료코드, 예상금액, 확정금액, 대상여부, 마감여부, 관리자코드, 관리자승인일자, 관리자취소일자, 비고, 
          등록자, 등록일자
     FROM Pay_지급수수료_인사_제오
	 WHERE 지급년월 = '201906'
   /***************************************************************************************
                             2.[Pay_지급수수료_인사] 자료 이관 (끝)
   ****************************************************************************************/
END