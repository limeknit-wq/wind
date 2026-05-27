
/***********************************************************************
            지급수수료(증번별/인명별 수수료항목) 자료 이관

 1.내용 : 제오스페이스 DB --> MFS 이관 (지급수수료 최종결과 -> 명세서)
 2.기준/타켓 테이블 : 
     1.증권번호별 : Met_JEO..FP_Commission_INSURE_ContractAmount  -> Pay_지급수수료_증권번호별항목
     2.인명별     : Met_JEO..FP_Commission_PERSON_PaymentSum      -> Pay_지급수수료_인명별항목
 
     --분급대상자의 증권번호 저장
     3.증권번호별 : Met_JEO..FP_Commission_INSURE_ContractAmount  -> Pay_분급상세

	 4.커미션분급여부 : Met_JEO..FP_Commission_INSURE_StockPerson  -> Pay_지급수수료_커미션분급상세

 9.작업일자/자 : 2019.02.13 백성흠

 10.기타 참고사항

 -- select * from SY_HRCODE  where CL_CODE = 'IS900' AND STR_RELATION1 = 'MET'  --공용코드에서 지급수수료내용
 -- select * from Pay_지급수수료_증권번호별항목

 -- EXEC P_이관_수수료_31_증권번호별_인명별항목
************************************************************************/
CREATE PROC [dbo].[P_이관_수수료_31_증권번호별_인명별항목]
AS
SET NOCOUNT ON;

BEGIN
   --0. 속도때문에 이관후 작업...(제오 : 검증용 자료 저장)
   --TRUNCATE TABLE Pay_지급수수료_증권번호별항목_제오;
   --TRUNCATE TABLE Pay_지급수수료_인명별항목_제오;
   --TRUNCATE TABLE Pay_지급수수료_수수료합계_제오;
   --TRUNCATE TABLE Pay_지급수수료_커미션분급상세_제오;
   
   DELETE FROM Pay_지급수수료_증권번호별항목_제오 WHERE 지급년월 = '201906';
   DELETE FROM Pay_지급수수료_인명별항목_제오     WHERE 지급년월 = '201906';
   DELETE FROM Pay_지급수수료_수수료합계_제오     WHERE 지급년월 = '201906';
   DELETE FROM Pay_지급수수료_커미션분급상세_제오 WHERE 지급년월 = '201906';

   /***************************************************************************************
                             1.증권번호별 수수료 자료 이관 (시작)
   Met_JEO..FP_Commission_INSURE_ContractAmount  -> Pay_지급수수료_증권번호별항목_제오
   ****************************************************************************************/
   --1.자료 이관 저장
   INSERT INTO Pay_지급수수료_증권번호별항목_제오(지급년월, 수수료코드, 사원코드, 보험사코드, 증권번호, 계약상태, 회차, 수수료명, 지급액, 지급율, 유지지급율, 쉐어율, 쉐어ID, 
                                             비고, 등록자, 등록일자)
   SELECT CONVERT(VARCHAR(4),A.ApplyYear)+(CASE WHEN A.ApplyMonth <= 9 THEN '0'+CONVERT(VARCHAR(1),A.ApplyMonth) ELSE CONVERT(VARCHAR(2),A.ApplyMonth) END) AS 지급년월
          ,B.CD_CODE  AS 수수료코드
          ,A.EmpNo    AS 사원코드 
		  		  		  
		  , CONVERT(VARCHAR(2),C.InsureID) AS 보험사코드
		  , LTRIM(RTRIM(C.StockNumber))    AS 증권번호
		  , A.PaymentStatus                AS 계약상태
		  , A.LastPaymentTime              AS 회차
		  , LTRIM(RTRIM(A.CommissionType)) AS 수수료명

		  , ISNULL(A.Payment,0)            AS 지급액
		  , ISNULL(A.PayRate,0)            AS 지급율
		  , ISNULL(A.PersistPayRate,0)     AS 유지지급율
		  , ISNULL(E.ShareRate,0)          AS 쉐어율		
          , A.ShareID  AS 쉐어ID
   		  
		  ,'DATA이관'  AS 비고
	      ,'ADMIN'     AS 등록자
		  ,GETDATE()   AS 등록일자
    FROM Met_JEO..FP_Commission_INSURE_ContractAmount A
         LEFT OUTER JOIN SY_HRCODE B on A.CommissionType = B.NM_CODE AND B.CL_CODE = 'IS900' AND B.STR_RELATION1 = 'MET'   --수수료코드값
	     INNER JOIN      Met_JEO..FP_Contract_List C ON A.ContractID = C.ContractID
	     LEFT OUTER JOIN Met_JEO..FP_Contract_Share E ON A.ShareID = E.ShareID
   WHERE A.ApplyYear = '2019'
   AND A.ApplyMonth = '6'

   --2.보험사코드 UPDATE
   UPDATE A
      SET A.보험사코드 = B.CD_CODE
     FROM Pay_지급수수료_증권번호별항목_제오 A
  	    INNER JOIN SY_HRCODE B ON A.보험사코드 = LTRIM(RTRIM(B.STR_RELATION7)) AND B.CL_CODE = 'IS01'
    WHERE 지급년월 = '201906';
   /***************************************************************************************
                             1.증권번호별 수수료 자료 이관 (끝)
   Met_JEO..FP_Commission_INSURE_ContractAmount  -> Pay_지급수수료_증권번호별항목_제오
   ****************************************************************************************/


   /***************************************************************************************
                             2.인명별 수수료 자료 이관 (시작)
   Met_JEO..FP_Commission_PERSON_PaymentSum      -> Pay_지급수수료_인명별항목_제오
   ****************************************************************************************/
   --1.자료 이관 저장
   INSERT INTO Pay_지급수수료_인명별항목_제오(지급년월, 수수료코드, 사원코드, 기여자사원코드, 보험사코드, 수수료명, 구분, 지급액, 지급율, 비고, 등록자, 등록일자)
   SELECT CONVERT(VARCHAR(4),A.ApplyYear)+(CASE WHEN A.ApplyMonth <= 9 THEN '0'+CONVERT(VARCHAR(1),A.ApplyMonth) ELSE CONVERT(VARCHAR(2),A.ApplyMonth) END) AS 지급년월
          ,ISNULL(B.CD_CODE,'')  AS 수수료코드
          ,A.EmpNo    AS 사원코드 
		  		  
		  , A.RCEmpNo AS 기여자사원코드
		  , CONVERT(VARCHAR(2),A.InsureID) AS 보험사코드

		  , LTRIM(RTRIM(A.CommissionType)) AS 수수료명
		  , LTRIM(RTRIM(A.Gubun))          AS 구분
		  , ISNULL(A.PayAmount,0)          AS 지급액
		  , ISNULL(A.PayRate,0)            AS 지급율
		  		  
		  ,'DATA이관'  AS 비고
	      ,'ADMIN'     AS 등록자
		  ,GETDATE()   AS 등록일자
    FROM Met_JEO..FP_Commission_PERSON_PaymentSum A
         LEFT OUTER JOIN SY_HRCODE B on A.CommissionType = B.NM_CODE AND B.CL_CODE = 'IS900' AND B.STR_RELATION1 = 'MET'   --수수료코드값	     
   WHERE A.ApplyYear = '2019'
      AND A.ApplyMonth = '6'

   --2.보험사코드 UPDATE
   UPDATE A
      SET A.보험사코드 = B.CD_CODE
     FROM Pay_지급수수료_인명별항목_제오 A
  	      INNER JOIN SY_HRCODE B ON A.보험사코드 = LTRIM(RTRIM(B.STR_RELATION7)) AND B.CL_CODE = 'IS01'
    WHERE 지급년월 = '201906';
	   
   
   --4.Spin-off Bonus(손보) / Spin-off Bonus(생보) : 수수료코드(MT00016) 매칭 작업
   UPDATE Pay_지급수수료_인명별항목_제오 SET 수수료코드 = 'MT00016' 
    WHERE 수수료명 LIKE 'Spin-off Bonus%'
	 AND  ISNULL(수수료코드,'') = ''
	 AND  지급년월 = '201906';

   --5.MP Override(생보) : 수수료코드(MT00010) 매칭 작업
   UPDATE Pay_지급수수료_인명별항목_제오 SET 수수료코드 = 'MT00010' 
    WHERE 수수료명 = 'MP Override(생보)'
	 AND  ISNULL(수수료코드,'') = ''
	 AND  지급년월 = '201906';

   --6.MP Override(생보) : 수수료코드(MT00010) 매칭 작업
   UPDATE Pay_지급수수료_인명별항목_제오 SET 수수료코드 = 'MT00011' 
    WHERE 수수료명 = 'MP Override(손보)'
	 AND  ISNULL(수수료코드,'') = ''
	 AND  지급년월 = '201906';
   /***************************************************************************************
                             2.증권번호별 수수료 자료 이관 (끝)
   Met_JEO..FP_Commission_PERSON_PaymentSum      -> Pay_지급수수료_인명별항목_제오
   ****************************************************************************************/


   
   /***************************************************************************************
                             3.수수료 합산 자료 이관 (시작)
   Met_JEO..FP_Commission_INSURE_ContractAmountSum      -> Pay_지급수수료_수수료합계_제오
   ****************************************************************************************/
   --1.자료 이관 저장
   INSERT INTO Pay_지급수수료_수수료합계_제오(지급년월, 수수료코드, 사원코드, 보험사코드, 수수료명, 구분, 지급액, 비고, 등록자, 등록일자)
   SELECT CONVERT(VARCHAR(4),A.ApplyYear)+(CASE WHEN A.ApplyMonth <= 9 THEN '0'+CONVERT(VARCHAR(1),A.ApplyMonth) ELSE CONVERT(VARCHAR(2),A.ApplyMonth) END) AS 지급년월
          ,ISNULL(B.CD_CODE,'')  AS 수수료코드
          ,A.EmpNo    AS 사원코드 
		  		  
		  , CONVERT(VARCHAR(2),A.InsureID) AS 보험사코드

		  , LTRIM(RTRIM(A.CommissionType)) AS 수수료명
		  , LTRIM(RTRIM(A.Gubun))          AS 구분
		  , ISNULL(A.Amount,0)             AS 지급액
		  		  
		  ,'DATA이관'  AS 비고
	      ,'ADMIN'     AS 등록자
		  ,GETDATE()   AS 등록일자
    FROM Met_JEO..FP_Commission_INSURE_ContractAmountSum A
         LEFT OUTER JOIN SY_HRCODE B on A.CommissionType = B.NM_CODE AND B.CL_CODE = 'IS900'
   WHERE A.ApplyYear = '2019'
     AND A.ApplyMonth = '6'

   --2.보험사코드 UPDATE
   UPDATE A
      SET A.보험사코드 = B.CD_CODE
     FROM Pay_지급수수료_수수료합계_제오 A
  	      INNER JOIN SY_HRCODE B ON A.보험사코드 = LTRIM(RTRIM(B.STR_RELATION7)) AND B.CL_CODE = 'IS01'
    WHERE A.지급년월 = '201906';
	   
   --3.수수료코드 매칭 작업
   --------------------------------------------------------------------------------------//시작
   --1.Special Subsidy(HR00004) / Special Subsidy Plus(HR00005) 
   UPDATE Pay_지급수수료_수수료합계_제오 SET 수수료코드 = 'HR00004' WHERE 수수료명 = 'Special Subsidy' AND ISNULL(수수료코드,'') = '';
   UPDATE Pay_지급수수료_수수료합계_제오 SET 수수료코드 = 'HR00005' WHERE 수수료명 = 'Special Subsidy Plus' AND ISNULL(수수료코드,'') = '';

   --2.정착지원수수료(HR00001) 
   UPDATE Pay_지급수수료_수수료합계_제오 SET 수수료코드 = 'HR00001' WHERE 수수료명 = '정착지원수수료' AND ISNULL(수수료코드,'') = '';

   --3.FP정착지원금(HR00002) 
   UPDATE Pay_지급수수료_수수료합계_제오 SET 수수료코드 = 'HR00002' WHERE 수수료명 = 'FP정착지원금' AND ISNULL(수수료코드,'') = '';

   --4.교육수당(HR00003) 
   UPDATE Pay_지급수수료_수수료합계_제오 SET 수수료코드 = 'HR00003' WHERE 수수료명 = '교육수당' AND ISNULL(수수료코드,'') = '';
   
   --5.Spin-off Bonus(손보) / Spin-off Bonus(생보) : 수수료코드(MT00016) 매칭 작업
   UPDATE Pay_지급수수료_수수료합계_제오 SET 수수료코드 = 'MT00016' WHERE 수수료명 LIKE 'Spin-off Bonus%' AND  ISNULL(수수료코드,'') = '';
      
   --6.Acting MP 정착지원금 : 수수료코드(MT00100) 매칭 작업  --> MP Allowance 계산시  AMP정착지원금 받은 사원은 적립처리함
   UPDATE Pay_지급수수료_수수료합계_제오 SET 수수료코드 = 'MT00100' WHERE 수수료명 = 'Acting MP 정착지원금' AND  ISNULL(수수료코드,'') = '';
   
   --7.Acting MP Referral Bonus : 수수료코드(MT00101) 매칭 작업  --> Spin-Off 일시금 계산시  [Acting MP Referral Bonus] 받은 사원은 Spin-Off 일시금 제외
   UPDATE Pay_지급수수료_수수료합계_제오 SET 수수료코드 = 'MT00101' WHERE 수수료명 = 'Acting MP Referral Bonus' AND  ISNULL(수수료코드,'') = '';
   --------------------------------------------------------------------------------------//끝
   
   /*************************************************************
             수입수수료 수수료코드 매칭자료 (시작)
   **************************************************************/
   /*
   --1.한화생명(ISR107)
   UPDATE Pay_지급수수료_수수료합계_제오 SET 수수료코드 = 'C02105' WHERE 수수료코드 = '' AND 보험사코드 = 'ISR107' AND 수수료명 = '생산성';
   UPDATE Pay_지급수수료_수수료합계_제오 SET 수수료코드 = 'C02101' WHERE 수수료코드 = '' AND 보험사코드 = 'ISR107' AND 수수료명 = '초년도FYC(모집)';
   UPDATE Pay_지급수수료_수수료합계_제오 SET 수수료코드 = 'C02102' WHERE 수수료코드 = '' AND 보험사코드 = 'ISR107' AND 수수료명 = '초년도FYC(초년도고객)';
   UPDATE Pay_지급수수료_수수료합계_제오 SET 수수료코드 = 'C02104' WHERE 수수료코드 = '' AND 보험사코드 = 'ISR107' AND 수수료명 = 'RC(2차년도수수료)';
   UPDATE Pay_지급수수료_수수료합계_제오 SET 수수료코드 = 'C02130' WHERE 수수료코드 = '' AND 보험사코드 = 'ISR107' AND 수수료명 = '판매전략수수료';
   UPDATE Pay_지급수수료_수수료합계_제오 SET 수수료코드 = 'C04112' WHERE 수수료코드 = '' AND 보험사코드 = 'ISR107' AND 수수료명 = '생산성 환수';
   */ 
   /*************************************************************
             수입수수료 수수료코드 매칭자료 (끝)
   **************************************************************/

   /***************************************************************************************
                             3.수수료 합산 자료 이관 (끝)
   Met_JEO..FP_Commission_INSURE_ContractAmountSum      -> Pay_지급수수료_수수료합계_제오
   ****************************************************************************************/

      
   /***************************************************************************************
                             5.Pay_지급수수료_커미션분급상세 자료 이관 (시작)
   Met_JEO..FP_Commission_INSURE_StockPerson  -> Pay_지급수수료_커미션분급상세_제오
   ****************************************************************************************/
   --1.자료 이관 저장
   INSERT INTO Pay_지급수수료_커미션분급상세_제오(지급년월,사원코드,보험사코드,증권번호,쉐어구분,수금사원코드,공유율,분급총회차,비고,등록자,등록일자)
   SELECT CONVERT(VARCHAR(4),A.ApplyYear)+(CASE WHEN A.ApplyMonth <= 9 THEN '0'+CONVERT(VARCHAR(1),A.ApplyMonth) ELSE CONVERT(VARCHAR(2),A.ApplyMonth) END) AS 지급년월
          ,A.EmpNo    AS 사원코드 
		  ,c.CD_CODE AS 보험사코드
		  ,b.StockNumber AS 증권번호
		  ,LTRIM(RTRIM(A.ShareGubun)) AS 쉐어구분

		  , LTRIM(RTRIM(A.CollectEmpNo))   AS 수금사원코드
		  , ISNULL(A.FieldValue,0)         AS 공유율
		  , ISNULL(A.PaymentCount,0)       AS 분급총회차
		  		  
		  ,'DATA이관'  AS 비고
	      ,'ADMIN'     AS 등록자
		  ,GETDATE()   AS 등록일자
    FROM Met_JEO..FP_Commission_INSURE_StockPerson A
         INNER JOIN Met_JEO..FP_Contract_List b on a.ContractID = b.ContractID
  	     INNER JOIN SY_HRCODE c (NOLOCK) ON CONVERT(VARCHAR(10),b.insureID) = LTRIM(RTRIM(c.STR_RELATION7)) AND c.CL_CODE = 'IS01'
   WHERE A.ApplyYear = '2019'
     AND A.ApplyMonth = '6'
   /***************************************************************************************
                             5.Pay_지급수수료_커미션분급상세 자료 이관 (끝)
   Met_JEO..FP_Commission_INSURE_StockPerson  -> Pay_지급수수료_커미션분급상세_제오
   ****************************************************************************************/


   /***************************************************************************************
                             9.증권번호별 수수료 자료 이관 (시작)
   실자료 이관 :  Pay_지급수수료_인명별항목, Pay_지급수수료_증권번호별항목
   ****************************************************************************************/
   --0. 속도때문에 이관후 작업...
   --TRUNCATE TABLE Pay_지급수수료_증권번호별항목;
   --TRUNCATE TABLE Pay_지급수수료_인명별항목;
   --TRUNCATE TABLE Pay_지급수수료_수수료합계;
   --TRUNCATE TABLE Pay_지급수수료_커미션분급상세;

   DELETE FROM Pay_지급수수료_증권번호별항목 WHERE 지급년월 = '201906';
   DELETE FROM Pay_지급수수료_인명별항목     WHERE 지급년월 = '201906';
   DELETE FROM Pay_지급수수료_수수료합계     WHERE 지급년월 = '201906';
   DELETE FROM Pay_지급수수료_커미션분급상세 WHERE 지급년월 = '201906';

   --1.Pay_지급수수료_인명별항목 저장
   INSERT INTO Pay_지급수수료_인명별항목(지급년월, 수수료코드, 사원코드, 기여자사원코드, 보험사코드, 수수료명, 구분, 지급액, 지급율, 비고, 등록자, 등록일자)
   SELECT 지급년월, 수수료코드, 사원코드, 기여자사원코드, 보험사코드, 수수료명, 구분, 지급액, 지급율, 비고, 등록자, 등록일자
    FROM Pay_지급수수료_인명별항목_제오
   WHERE 지급년월 = '201906';

   --2.Pay_지급수수료_인명별항목 저장
   INSERT INTO Pay_지급수수료_증권번호별항목(지급년월, 수수료코드, 사원코드, 보험사코드, 증권번호, 계약상태, 회차, 수수료명, 지급액, 지급율, 유지지급율, 쉐어율, 쉐어ID, 
                                             비고, 등록자, 등록일자)
   SELECT 지급년월, 수수료코드, 사원코드, 보험사코드, 증권번호, 계약상태, 회차, 수수료명, 지급액, 지급율, 유지지급율, 쉐어율, 쉐어ID, 
          비고, 등록자, 등록일자
    FROM Pay_지급수수료_증권번호별항목_제오
   WHERE 지급년월 = '201906';

   --3.Pay_지급수수료_인명별항목 저장
   INSERT INTO Pay_지급수수료_수수료합계(지급년월, 수수료코드, 사원코드, 보험사코드, 수수료명, 구분, 지급액, 비고, 등록자, 등록일자)
   SELECT 지급년월, 수수료코드, 사원코드, 보험사코드, 수수료명, 구분, 지급액, 비고, 등록자, 등록일자
    FROM Pay_지급수수료_수수료합계_제오
   WHERE 지급년월 = '201906';

   --4.Pay_지급수수료_커미션분급상세 저장
   INSERT INTO Pay_지급수수료_커미션분급상세(지급년월,사원코드,보험사코드,증권번호,쉐어구분,수금사원코드,공유율,분급총회차,비고,등록자,등록일자)
   SELECT 지급년월,사원코드,보험사코드,증권번호,쉐어구분,수금사원코드,공유율,분급총회차,비고,등록자,등록일자
    FROM Pay_지급수수료_커미션분급상세_제오
   WHERE 지급년월 = '201906';
   /***************************************************************************************
                             9.증권번호별 수수료 자료 이관 (끝)
   ****************************************************************************************/

   /***************************************************************************************
                             80.분급대상자의 증권번호별 자료 생성 (시작)
    3.증권번호별 : Met_JEO..FP_Commission_INSURE_ContractAmount  -> Pay_분급상세
   ****************************************************************************************/
   --TRUNCATE TABLE Pay_분급상세;
   DELETE FROM Pay_분급상세 WHERE 지급년월 = '201906';

   /*
   --1.MT00001(Commission) : 1회차 지급율(60%/24 = 0.025) 자료만 추출
   INSERT Pay_분급상세
          (지급년월, 발생년월, 사원코드, 수수료코드, 보험사코드, 증권번호, 회차, 지급율, 유지지급율, 분급총회차, 분급회차, 분급총액, 분급액, 지급액, 실지급년월, 
           실지급일자, 완료여부, 제외여부, 작업구분, 공유율, 분급대상자, 비고, 등록자, 등록일자)
   SELECT 지급년월, 지급년월, 사원코드, 'MT00001', 보험사코드, 증권번호, 회차, 지급율, 유지지급율, 
          24 AS 분급총회차, 24 AS 분급회차, 0 AS 분급총액, 지급액, 지급액, '' AS 실지급년월, 
          '' AS 실지급일자, 'N' AS 완료여부, 'N' AS 제외여부, '이관' AS 작업구분, 100 AS 공유율,  '' AS 분급대상자,
		  비고, 등록자, GETDATE()
     FROM Pay_지급수수료_증권번호별항목 (NOLOCK)
	WHERE 수수료코드 IN ('MT00001','MT00023','MT00024')
      AND 회차 = 1
	  AND 지급율 = 0.025
	  AND 계약상태 = '정상'

  --2.분급대상자 설정
   UPDATE A
      SET A.분급대상자 = 'Y'
     FROM Pay_분급상세 A
	      INNER JOIN 계약마스터 C (NOLOCK) ON A.증권번호 = C.증권번호 AND A.보험사코드 = C.보험사코드
	      INNER JOIN 사원_FP입보관리 B (NOLOCK) ON A.사원코드 = B.사원코드 
		                                    AND B.가입방식 = 'R'   --분급대상
		                                    AND (LEFT(C.계약일자,6) BETWEEN LEFT(B.계약시작일,6) AND LEFT(ISNULL(B.계약종료일,'999912'),6))
   */

   --3.Met_JEO..FP_Commission_INSURE_StockPerson(사용자 Share정보 및 Commission 분급여부)
   --> Pay_분급상세 이관
   -------------------------------------------------------------------//시작
   --1.증권번호 임시저장
   SELECT b.StockNumber AS 증권번호,c.CD_CODE AS 보험사코드,a.empno AS 사원코드,
          MAX(a.FieldValue) AS 공유율,
          MIN(CONVERT(VARCHAR(4),A.ApplyYear)+ RIGHT('00'+CONVERT(VARCHAR(2),A.ApplyMonth),2)) AS 지급년월
     INTO #분급자료
     FROM Met_JEO..FP_Commission_INSURE_StockPerson a
          INNER JOIN Met_JEO..FP_Contract_List b on a.ContractID = b.ContractID
  	      INNER JOIN SY_HRCODE c (NOLOCK) ON CONVERT(VARCHAR(10),b.insureID) = LTRIM(RTRIM(c.STR_RELATION7)) AND c.CL_CODE = 'IS01'
     WHERE a.PaymentCount <> 1
	 AND   a.ApplyYear = '2019'
	 AND   a.ApplyMonth = '6'
     GROUP BY b.StockNumber,c.CD_CODE,a.empno

   --4.없는 증권번호 자료 저장
   ---------------------------------------------------------------------//시작
   /*
   --4-1.#분급자료 : 자료는 분급대상자 자료가 아님
   DELETE A  
     FROM Pay_분급상세 A
	      INNER JOIN #분급자료 B ON A.증권번호 = B.증권번호 AND A.보험사코드 = B.보험사코드 AND A.사원코드 = B.사원코드
                               AND A.분급대상자 <> 'Y'
   */

   --4-2.해촉자의 1/24 지급건 자료
   /*
   INSERT Pay_분급상세
          (지급년월, 발생년월, 사원코드, 수수료코드, 보험사코드, 증권번호, 회차, 지급율, 유지지급율, 분급총회차, 분급회차, 분급총액, 분급액, 지급액, 실지급년월, 
           실지급일자, 완료여부, 제외여부, 작업구분, 공유율, 분급대상자, 비고, 등록자, 등록일자)
   SELECT A.지급년월, A.지급년월, A.사원코드, '' AS 수수료코드, A.보험사코드, A.증권번호, 
          1 AS 회차, 0.025 AS 지급율, 0 AS 유지지급율, 
          24 AS 분급총회차, 24 분급회차, 0 AS 분급총액, 0 AS 지급액, 0 AS 지급액, '' AS 실지급년월, 
          '' AS 실지급일자, 'N' AS 완료여부, 'N' AS 제외여부, '이관' AS 작업구분, A.공유율, 'Y' AS 분급대상자,
		  '' AS 비고, 'ADMIN', GETDATE()
     FROM #분급자료 A
	      LEFT OUTER JOIN Pay_분급상세 B (NOLOCK) ON A.증권번호 = B.증권번호 AND A.보험사코드 = B.보험사코드 AND A.사원코드 = B.사원코드
                               --AND A.분급대상자 <> 'Y'
    WHERE B.증권번호 IS NULL
	*/
   --4-2.해촉자의 1/24 지급건 자료
   INSERT Pay_분급상세
          (지급년월, 발생년월, 사원코드, 수수료코드, 보험사코드, 증권번호, 회차, 지급율, 유지지급율, 분급총회차, 분급회차, 분급총액, 분급액, 지급액, 실지급년월, 
           실지급일자, 완료여부, 제외여부, 작업구분, 공유율, 분급대상자, 비고, 등록자, 등록일자)
   SELECT A.지급년월, A.지급년월, A.사원코드, '' AS 수수료코드, A.보험사코드, A.증권번호, 
          1 AS 회차, 0.025 AS 지급율, 0 AS 유지지급율, 
          24 AS 분급총회차, 24 분급회차, 0 AS 분급총액, 0 AS 지급액, 0 AS 지급액, '' AS 실지급년월, 
          '' AS 실지급일자, 'N' AS 완료여부, 'N' AS 제외여부, '이관' AS 작업구분, A.공유율, 'Y' AS 분급대상자,
		  '' AS 비고, 'ADMIN', GETDATE()
     FROM #분급자료 A
   -------------------------------------------------------------------//끝
   
   --5.공유율 반영
   UPDATE A 
      SET A.공유율 = B.공유율
	 FROM Pay_분급상세 A
	      INNER JOIN 수수료공유자 B (NOLOCK) ON A.증권번호 = B.증권번호 AND A.보험사코드 = B.보험사코드
		                                    AND A.사원코드 = B.사원코드

   DROP TABLE #분급자료;

  
   --6.타생(손)보 분급증번 저장
   -- Met_JEO..FP_Commission_INSURE_StockPerson (Pay_지급수수료_커미션분급상세)
   ---------------------------------------------------------------------//시작
   --1.자료 저장
    SELECT A.사원코드,A.보험사코드,A.증권번호, B.계약일자,A.공유율
      INTO #타생손보분급자료
      FROM 수수료공유자 A (NOLOCK) 
           INNER JOIN 계약마스터 B (NOLOCK) ON A.보험사코드 = B.보험사코드 AND A.증권번호 = B.증권번호
  	       INNER JOIN 사원_FP입보관리 C (NOLOCK) ON A.사원코드 = C.사원코드 AND C.가입방식 = 'R'   --분급대상
  	                                AND (LEFT(b.계약일자,6) BETWEEN LEFT(c.계약시작일,6) AND LEFT(ISNULL(c.계약종료일,'999912'),6))
     WHERE A.보험사코드 <> 'ISR112'

	 
	 --2.타생(손) 증번자료 삭제
	 DELETE A
	   FROM #타생손보분급자료 A
	       INNER JOIN Pay_분급상세 C (NOLOCK) ON A.증권번호 = C.증권번호 AND A.보험사코드 = C.보험사코드 AND A.사원코드 = C.사원코드
      WHERE A.보험사코드 <> 'ISR112'

     --3.타생(손) 자료는 회차별 자료 저장
     INSERT Pay_분급상세
            (지급년월, 발생년월, 사원코드, 수수료코드, 보험사코드, 증권번호, 회차, 지급율, 유지지급율, 분급총회차, 분급회차, 분급총액, 분급액, 지급액, 실지급년월, 
             실지급일자, 완료여부, 제외여부, 작업구분, 공유율, 분급대상자, 비고, 등록자, 등록일자)
     SELECT B.지급년월, B.지급년월, B.사원코드, '' AS 수수료코드, B.보험사코드, B.증권번호, 
            1 AS 회차, 0 AS 지급율, 0 AS 유지지급율, 
            12 AS 분급총회차, 12 분급회차, 0 AS 분급총액, 0 AS 지급액, 0 AS 지급액, '' AS 실지급년월, 
            '' AS 실지급일자, 'N' AS 완료여부, 'N' AS 제외여부, '이관' AS 작업구분, A.공유율, '' AS 분급대상자,
		    '' AS 비고, 'ADMIN', GETDATE()
	   FROM #타생손보분급자료 A
	        INNER JOIN Pay_지급수수료_커미션분급상세 B (NOLOCK) ON A.증권번호 = B.증권번호 AND A.보험사코드 = B.보험사코드 
			                                                    AND A.사원코드 = B.사원코드
            LEFT OUTER JOIN Pay_분급상세 C (NOLOCK) ON A.증권번호 = C.증권번호 AND A.보험사코드 = C.보험사코드 AND A.사원코드 = C.사원코드
      WHERE C.증권번호 IS  NULL

   DROP TABLE #타생손보분급자료
   -------------------------------------------------------------------//끝
   /***************************************************************************************
                             80.분급대상자의 증권번호별 자료 생성 (끝)
   ****************************************************************************************/
END
