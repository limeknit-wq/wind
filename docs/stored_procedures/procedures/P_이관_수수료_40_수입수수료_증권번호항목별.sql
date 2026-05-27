

/***********************************************************************
             수입수수료(증번별/수수료항목별) 자료 이관

 1.내용 : 제오스페이스 DB --> MFS 이관 (수입수수료)
 2.기준/타켓 테이블 : 
     1.증권번호별 : Met_JEO..FP_Commission_INSURE_Stock           -> Pay_수입수수료_증권번호별_제오
     2.인명별     : Met_JEO..FP_Commission_INSURE_StockAmountNew  -> Pay_수입수수료_수수료항목_제오
	 3.인명별     : Met_JEO..FP_Commission_INSURE_StockPersonSaveAmount  -> Pay_수입수수료_수수료적립_제오
     4.증권번호별 : FP_Commission_INSURE_StockPersonAmount   -> Pay_증권번호별수수료_제오

 9.작업일자/자 : 2019.04.10 백성흠

 10.기타 참고사항

 -- select * from SY_HRCODE  where CL_CODE = 'IS900' AND STR_RELATION1 = 'MET'  --공용코드에서 지급수수료내용
 -- select * from Pay_수입수수료_증권번호별_제오
 -- select * from Pay_수입수수료_수수료항목_제오
 -- select * from Pay_수입수수료_수수료적립_제오

 -- EXEC P_이관_수수료_40_수입수수료_증권번호항목별
************************************************************************/
CREATE PROC [dbo].[P_이관_수수료_40_수입수수료_증권번호항목별]
AS
SET NOCOUNT ON;

BEGIN
   --0. 속도때문에 이관후 작업...(제오 : 검증용 자료 저장)
   -- TRUNCATE TABLE Pay_수입수수료_증권번호별_제오;
   -- TRUNCATE TABLE Pay_수입수수료_수수료항목_제오;
   -- TRUNCATE TABLE Pay_수입수수료_수수료적립_제오;
   -- TRUNCATE TABLE Pay_증권번호별수수료_제오;
   
   DELETE FROM Pay_수입수수료_증권번호별_제오  WHERE 지급년월 BETWEEN '201901' AND '201906';
   DELETE FROM Pay_수입수수료_수수료항목_제오  WHERE 지급년월 BETWEEN '201901' AND '201906';
   DELETE FROM Pay_수입수수료_수수료적립_제오  WHERE 지급년월 BETWEEN '201901' AND '201906';
   DELETE FROM Pay_증권번호별수수료_제오       WHERE 지급년월 BETWEEN '201901' AND '201906';

   /***************************************************************************************
                             1.증권번호별 수수료 자료 이관 (시작)
   Met_JEO..FP_Commission_INSURE_Stock  -> Pay_수입수수료_증권번호별_제오
   ****************************************************************************************/
   --1.자료 이관 저장
   INSERT INTO Pay_수입수수료_증권번호별_제오
              (증번ID, 지급년월, 보험사코드, 증권번호, 사용인코드, 상품코드, 계약자명, 보험료, 환산보험료, 상품명, 상품구분, 계약일자, 납입회차, 납입방법, 납입상태, 
               시스템납입상태, 지급액, 성적, 환수율, BC, 손보구분코드, Factor1, Factor2, Factor3, Factor4, Factor5, Factor6, Factor7, Factor8, Factor9, Factor10, Factor11, Factor12, Factor13, Factor14, 
               Factor15, Factor16, Factor17, Factor18, Factor19, Factor20, Factor21, Factor22, Factor23, Factor24, Factor25, Factor26, Factor27, Factor28, Factor29, Factor30, 
			   구분, 엑셀파일명, 성적2차, 보험사지급액, 납기, 상품그룹, 보험사성적, 
			   비고, 등록자, 등록일자)
   SELECT StockID 
		  ,(CONVERT(VARCHAR(4), ApplyYear) + RIGHT('00' + CONVERT(VARCHAR(2), ApplyMonth), 2)) AS 지급년월
		  , B.CD_CODE AS 보험사코드
		  , StockNumber
		  , InsureEmpNo
		  , ProductCode
		  , Contractor
		  , Premium
		  , CMIP     AS 환산보험료
		  , ProductName
		  , ProductType
		  , LEFT(ContractDate,10)  AS 계약일자
		  , LastPaymentTime
		  , PaymentMethod
		  , PaymentStatus
		  , PaymentProcess
		  , Amount     AS 지급액
		  , Score      AS 성적
		  , CancelRate AS 환수율
		  , BC
		  , DamageGubun
		  , Factor1, Factor2, Factor3, Factor4, Factor5, Factor6, Factor7, Factor8, Factor9, Factor10
		  , Factor11, Factor12, Factor13, Factor14, Factor15, Factor16, Factor17, Factor18, Factor19, Factor20
		  , Factor21, Factor22, Factor23, Factor24, Factor25, Factor26, Factor27, Factor28, Factor29, Factor30
		  , Gubun     AS 구분
		  , ExcelFileName
		  , Score1
		  , OriginalAmount AS 보험사지급액
		  , Period
		  , ProductGroup
		  , OriginalScore  AS 보험사성적
		     		  
		  ,'DATA이관'  AS 비고
	      ,'ADMIN'     AS 등록자
		  ,GETDATE()   AS 등록일자
		
     FROM Met_JEO..FP_Commission_INSURE_Stock A
	      INNER JOIN SY_HRCODE B ON CONVERT(VARCHAR, A.InsureID) = ISNULL(B.STR_RELATION7, '') AND	B.CL_CODE = 'IS01'
    where a.ApplyYear = '2019' 
	and (a.ApplyMonth between '1' and '6')
   /***************************************************************************************
                             1.증권번호별 수수료 자료 이관 (끝)
   ****************************************************************************************/
   
   /***************************************************************************************
                             2.수수료항목별합계 자료 이관 (시작)
   Met_JEO..FP_Commission_INSURE_StockAmountNew  -> Pay_수입수수료_수수료항목_제오
   ****************************************************************************************/
   --1.자료 이관 저장
   INSERT INTO Pay_수입수수료_수수료항목_제오(증번ID,지급년월,보험사코드,증권번호,회차,수수료코드,수수료명,지급구분,보험사지급액,실지급액,FP기준금액,비고,등록자,등록일자)
   SELECT A.StockID
         , ISNULL(B.지급년월,'')   AS 지급년월
		 , ISNULL(B.보험사코드,'') AS 보험사코드
		 , ISNULL(B.증권번호,'')   AS 증권번호
		 , B.납입회차              AS 회차
		 , ''                      AS 수수료코드
         , A.AmountName            AS 수수료명
		 , A.PaymentType           AS 지급구분
		 , A.AmountOriginalValue   AS 보험사지급액
		 , A.AmountValue           AS 실지급액
		 , A.AmountOriginalValue   AS FP기준금액   --보험사지급액 = FP기준금액

		 ,'DATA이관'  AS 비고
	     ,'ADMIN'     AS 등록자
		 ,GETDATE()   AS 등록일자
    FROM Met_JEO..FP_Commission_INSURE_StockAmountNew A
         INNER JOIN Pay_수입수수료_증권번호별_제오 B ON A.StockID = B.증번ID
    WHERE B.지급년월 between '201901' and '201906';

   --업적년월 UPDATE
   UPDATE A
      SET A.업적년월 = (CONVERT(VARCHAR(6),DATEADD(MM,-1,A.지급년월+'01'),112))
     FROM Pay_수입수수료_수수료항목_제오 A
	 WHERE 지급년월 <> ''
	   AND 지급년월 between '201901' and '201906';
   /***************************************************************************************
                             2.수수료항목별합계 자료 이관 (끝)
   ****************************************************************************************/

   /***************************************************************************************
                             3.Pay_수입수수료_수수료적립 자료 이관 (시작)
   Met_JEO..FP_Commission_INSURE_StockPersonSaveAmount  -> Pay_수입수수료_수수료적립_제오
   ****************************************************************************************/
   --1.자료 이관 저장
   INSERT INTO Pay_수입수수료_수수료적립_제오(증번ID,지급년월,사원코드,보험사코드,증권번호,수수료코드,수수료명,지급구분,적립액,비고,등록자,등록일자)
   SELECT A.StockID
         , (CONVERT(VARCHAR(4), A.ApplyYear) + RIGHT('00' + CONVERT(VARCHAR(2), A.ApplyMonth), 2)) AS 지급년월
		 , A.EmpNo                 AS 사원코드
		 , ISNULL(B.보험사코드,'') AS 보험사코드
		 , ISNULL(B.증권번호,'')   AS 증권번호
		 , ''                      AS 수수료코드

         , A.AmountName            AS 수수료명   --장기비례수수료,..
		 , A.Gubun                 AS 지급구분   --타원수사적립/타원수사적립지급
		 , A.SaveAmount            AS 적립액

		 ,'DATA이관'  AS 비고
	     ,'ADMIN'     AS 등록자
		 ,GETDATE()   AS 등록일자
    FROM Met_JEO..FP_Commission_INSURE_StockPersonSaveAmount A
         LEFT OUTER JOIN Pay_수입수수료_증권번호별_제오 B ON A.StockID = B.증번ID
    where a.ApplyYear = '2019' 
	and (a.ApplyMonth between '1' and '6')
   /***************************************************************************************
                             2.수수료항목별합계 자료 이관 (끝)
   ****************************************************************************************/
   
   /*************************************************************
             수입수수료 수수료코드 매칭자료 (시작)
   **************************************************************/
   --1.한화생명(ISR107)
   UPDATE Pay_수입수수료_수수료항목_제오 SET 수수료코드 = 'C02105' WHERE 수수료코드 = '' AND 보험사코드 = 'ISR107' AND 수수료명 IN ('생산성','생산성(PDB)');
   UPDATE Pay_수입수수료_수수료항목_제오 SET 수수료코드 = 'C02101' WHERE 수수료코드 = '' AND 보험사코드 = 'ISR107' AND 수수료명 = '초년도FYC(모집)';
   UPDATE Pay_수입수수료_수수료항목_제오 SET 수수료코드 = 'C02102' WHERE 수수료코드 = '' AND 보험사코드 = 'ISR107' AND 수수료명 = '초년도FYC(초년도고객)';
   UPDATE Pay_수입수수료_수수료항목_제오 SET 수수료코드 = 'C02104' WHERE 수수료코드 = '' AND 보험사코드 = 'ISR107' AND 수수료명 = 'RC(2차년도수수료)';
   UPDATE Pay_수입수수료_수수료항목_제오 SET 수수료코드 = 'C02130' WHERE 수수료코드 = '' AND 보험사코드 = 'ISR107' AND 수수료명 = '판매전략수수료';
   UPDATE Pay_수입수수료_수수료항목_제오 SET 수수료코드 = 'C02106' WHERE 수수료코드 = '' AND 보험사코드 = 'ISR107' AND 수수료명 = 'OA';
   UPDATE Pay_수입수수료_수수료항목_제오 SET 수수료코드 = 'C04112' WHERE 수수료코드 = '' AND 보험사코드 = 'ISR107' AND 수수료명 IN ('생산성 환수','생산성(PDB)환수');
   UPDATE Pay_수입수수료_수수료항목_제오 SET 수수료코드 = 'C04116' WHERE 수수료코드 = '' AND 보험사코드 = 'ISR107' AND 수수료명 IN ('선지급커미션환수');
   UPDATE Pay_수입수수료_수수료항목_제오 SET 수수료코드 = 'C04108' WHERE 수수료코드 = '' AND 보험사코드 = 'ISR107' AND 수수료명 IN ('OA환수');

   --2.미래에셋생명(ISR106)
   UPDATE Pay_수입수수료_수수료항목_제오 SET 수수료코드 = 'C02101' WHERE 수수료코드 = '' AND 보험사코드 = 'ISR106' AND 수수료명 = '성과수수료';
   UPDATE Pay_수입수수료_수수료항목_제오 SET 수수료코드 = 'C02108' WHERE 수수료코드 = '' AND 보험사코드 = 'ISR106' AND 수수료명 IN ('계약관리수수료');
   UPDATE Pay_수입수수료_수수료항목_제오 SET 수수료코드 = 'C02111' WHERE 수수료코드 = '' AND 보험사코드 = 'ISR106' AND 수수료명 = 'GA관리수수료';
   UPDATE Pay_수입수수료_수수료항목_제오 SET 수수료코드 = 'C02125' WHERE 수수료코드 = '' AND 보험사코드 = 'ISR106' AND 수수료명 = '우수GA수수료';
   UPDATE Pay_수입수수료_수수료항목_제오 SET 수수료코드 = 'C02126' WHERE 수수료코드 = '' AND 보험사코드 = 'ISR106' AND 수수료명 = '계약유지수수료';
   UPDATE Pay_수입수수료_수수료항목_제오 SET 수수료코드 = 'C02307' WHERE 수수료코드 = '' AND 보험사코드 = 'ISR106' AND 수수료명 = '계약관리추가지급';

   --3.교보생명(ISR101)
   UPDATE Pay_수입수수료_수수료항목_제오 SET 수수료코드 = 'C02104' WHERE 수수료코드 = '' AND 보험사코드 = 'ISR101' AND 수수료명 = '고객설계커미션';
   UPDATE Pay_수입수수료_수수료항목_제오 SET 수수료코드 = 'C02109' WHERE 수수료코드 = '' AND 보험사코드 = 'ISR101' AND 수수료명 IN ('계약유지커미션');
   UPDATE Pay_수입수수료_수수료항목_제오 SET 수수료코드 = 'C02111' WHERE 수수료코드 = '' AND 보험사코드 = 'ISR101' AND 수수료명 IN ('성과커미션','성과보너스');
   UPDATE Pay_수입수수료_수수료항목_제오 SET 수수료코드 = 'C02115' WHERE 수수료코드 = '' AND 보험사코드 = 'ISR101' AND 수수료명 IN ('Loyal Office 커미션','Loyal Office Commission');
   UPDATE Pay_수입수수료_수수료항목_제오 SET 수수료코드 = 'C02116' WHERE 수수료코드 = '' AND 보험사코드 = 'ISR101' AND 수수료명 IN ('OA','Office Allowances');
   /*************************************************************
             수입수수료 수수료코드 매칭자료 (끝)
   **************************************************************/

   /***************************************************************************************
                             4.증권번호별 수수료 자료 이관 (시작)
   
   --※[Pay_증권번호별수수료_제오] 현재 사용하는 테이블에 최대한 이전 자료 저장함.
   ****************************************************************************************/
   --1.Pay_증권번호별수수료_제오 저장
   INSERT INTO Pay_증권번호별수수료_제오
              (지급년월, 업적년월, 점포코드, 보험사코드, 증권번호, 납입회차, FP코드, 
			   납입방법, 보종코드, 상품명, 계약일자, 계약자명,
			   보험료, 초회환산보험료, 환산성적,
			   계약구분정보, 계약상세정보, 			   
		       원수사계약정보, 원수사계약상세정보,
			   수수료합계, FP금액, FP기준금액,
               원증권번호, 증번ID, 분급회차,공유율, 지점장사원코드,비고, 등록자, 등록일자)
   SELECT (CONVERT(VARCHAR(4), A.ApplyYear) + RIGHT('00' + CONVERT(VARCHAR(2), A.ApplyMonth), 2)) AS 지급년월
		  ,(CONVERT(VARCHAR(6),DATEADD(MM,-1,(CONVERT(VARCHAR(4), A.ApplyYear) + RIGHT('00' + CONVERT(VARCHAR(2), A.ApplyMonth), 2))+'01'),112)) AS 업적년월
		  ,'' AS 점포코드
          ,B.CD_CODE AS 보험사코드
		  ,A.StockNumber AS 증권번호
		  ,A.LastPaymentTime AS 납입회차
		  ,A.EmpNo AS FP코드
		  ,'' AS 납입방법
		  ,'' AS 보종코드
		  ,'' AS 상품명		  
		  ,'' AS 계약일자
		  ,'' AS 계약자명
		  ,A.CMIP AS 보험료
		  ,A.score  AS 초회환산보험료
		  ,0        AS 환산성적
		 
		  ,(CASE WHEN A.PaymentStatus = '자동차'     THEN 'CAR'
		         WHEN A.PaymentStatus = '일반'       THEN 'C13'
				 WHEN A.PaymentStatus IN ('신규','신계약')  THEN 'C01'
				 WHEN A.PaymentStatus LIKE '%해약%'  THEN 'C08'
				 WHEN A.PaymentStatus LIKE '%실효%'  THEN 'C08'
				 WHEN A.PaymentStatus = '부활'       THEN 'C09'
				 WHEN A.PaymentStatus LIKE '감액%'   THEN 'C10'
				 WHEN A.PaymentStatus LIKE '승환%'   THEN 'C11'
				 WHEN A.PaymentStatus LIKE '%증액%'  THEN 'C12'
				 WHEN A.PaymentStatus LIKE '%해지%'  THEN 'C15'
				 WHEN A.PaymentStatus LIKE '%취소%'  THEN 'C15'
				 WHEN A.PaymentStatus LIKE '%철회%'  THEN 'C15'
				 ELSE (CASE WHEN A.OriginalPayAmount >=0 
				            THEN 'C02'  --유지
							ELSE 'C08'  --환수
							END)
				 END )     AS 계약구분정보 
		  ,A.PaymentStatus        AS 계약상세정보

		  ,A.PaymentStatus        AS 원수사계약정보
		  ,''  AS 원수사계약상세정보
		 
		  ,A.OriginalPayAmount AS 수수료합계
		  ,0                   AS FP금액
		  ,A.OriginalPayAmount AS FP기준금액  --수수료합계 = FP기준금액
		  
		  ,A.StockNumber    AS 원증권번호
		  ,A.StockID   AS 증번ID

		  ,A.SeqNo AS 분급회차
		  ,A.RATE      AS 공유율
		  ,LTRIM(RTRIM(A.BMEmpNo)) AS 지점장사원코드
		  ,''          AS 비고
	      ,'ADMIN'     AS 등록자
		  ,GETDATE()   AS 등록일자
     FROM Met_JEO..FP_Commission_INSURE_StockPersonAmount A
	      INNER JOIN SY_HRCODE B ON CONVERT(VARCHAR, A.InsureID) = ISNULL(B.STR_RELATION7, '') AND	B.CL_CODE = 'IS01'
     where a.ApplyYear = '2019' 
	 and (a.ApplyMonth between '1' and '6')

	--SET IDENTITY_INSERT Pay_증권번호별수수료 OFF;	

   --추가정보 반영
   -------------------------------------------------------//시작
   UPDATE A
      SET A.납입방법 = B.납입방법
	     ,A.보종코드 = (CASE WHEN (B.보험사코드 = 'ISR207' AND DATALENGTH(B.상품명) < 7) THEN B.상품명   ELSE B.상품코드 END)
		 ,A.상품명   = (CASE WHEN (B.보험사코드 = 'ISR207' AND DATALENGTH(B.상품명) < 7) THEN B.상품코드 ELSE B.상품명   END)
		 ,A.계약일자   = REPLACE(REPLACE(B.계약일자,'-',''),'/','')
		 ,A.계약자명   = B.계약자명
		 ,A.환산성적   = B.보험사성적
		 ,A.비고   = B.엑셀파일명
     FROM Pay_증권번호별수수료_제오 A
	      INNER JOIN Pay_수입수수료_증권번호별_제오 B ON A.증번ID = B.증번ID
    WHERE A.지급년월 between '201901' and '201906';

   --FP지급액 설정
   SELECT 지급년월,증번ID,SUM(실지급액) AS 실지급액
     INTO #지급액합계
     FROM Pay_수입수수료_수수료항목_제오
	WHERE 지급년월 between '201901' and '201906'
	GROUP BY 지급년월,증번ID

   UPDATE A
      SET A.FP금액 = (CASE WHEN A.공유율 = 0 THEN 0 ELSE ROUND(B.실지급액 * (A.공유율/100.0),0,1) END)
     FROM Pay_증권번호별수수료_제오 A
	      INNER JOIN #지급액합계 B ON A.증번ID = B.증번ID AND A.지급년월 = B.지급년월 AND B.실지급액 <> 0
    WHERE A.지급년월 between '201901' and '201906'

   DROP TABLE #지급액합계;
   -------------------------------------------------------//끝
   /***************************************************************************************
                             4.증권번호별 수수료 자료 이관 (끝)
   ****************************************************************************************/

   /***************************************************************************************
                             5.Pay_수입수수료_보험사지급율 자료 이관 (시작)
   Met_JEO..FP_Commission_INSURE_Factor  -> Pay_수입수수료_보험사지급율
   ****************************************************************************************/
   TRUNCATE TABLE Pay_수입수수료_보험사지급율;

   --1.자료 이관 저장 : (업적년월 = 지급년월 - 1달)
   INSERT INTO Pay_수입수수료_보험사지급율
              (지급년월,업적년월,보험사코드,팩터코드,팩터명,원수사지급율,지급율,FC지급율,OA여부,사용여부,비고,등록자,등록일자)
   SELECT  (CONVERT(VARCHAR(4), A.ApplyYear) + RIGHT('00' + CONVERT(VARCHAR(2), A.ApplyMonth), 2)) AS 지급년월
		  ,(CONVERT(VARCHAR(6),DATEADD(MM,-1,(CONVERT(VARCHAR(4), A.ApplyYear) + RIGHT('00' + CONVERT(VARCHAR(2), A.ApplyMonth), 2))+'01'),112)) AS 업적년월
		  , B.CD_CODE AS 보험사코드
		  , A.FactorCode AS 팩터코드
		  , LTRIM(RTRIM(A.FactorName)) AS 팩터이름 
		  , A.FactorOriginalValue  AS 원수사지급율
		  , A.FactorValue          AS 지급율
		  , A.FCFactorValue        AS FC지급율
		  , A.OfficeYN             AS OA여부
		  , A.EnableUse            AS 사용여부
		     		  
		  , A.Remark  AS 비고
	      ,'ADMIN'     AS 등록자
		  ,GETDATE()   AS 등록일자
     FROM Met_JEO..FP_Commission_INSURE_Factor A
	      INNER JOIN SY_HRCODE B ON CONVERT(VARCHAR, A.InsureID) = ISNULL(B.STR_RELATION7, '') AND	B.CL_CODE = 'IS01'

   --교보생명(신계약성과지급율) 이관처리(성과환수시 지급당월업적의 성과지급율 참고함)
   -----------------------------------------------------------------------------//시작
   --1.기존 자료 삭제
   DELETE FROM IS_INCOMERESULT WHERE CD_COMPANY = '0000000001' AND ISRCORPCD = 'ISR101' AND INITEMGBCD = 'C01' AND INITEMCD = '145';  --신계약지급율

   --2.신계약성과지급율 자료 저장
   INSERT IS_INCOMERESULT(ACCYYMM,CD_COMPANY,ISRCORPCD,INITEMGBCD,INITEMCD,CONTACTAMT,NO_REGIST,DT_REGIST,NO_MODIFY,DT_MODIFY)
   SELECT 업적년월      AS ACCYYMM
          ,'0000000001' AS CD_COMPANY
		  ,'ISR101' AS ISRCORPCD
		  ,'C01'    AS INITEMGBCD
		  ,'145'    AS INITEMCD
		  ,(원수사지급율/100.0) AS CONTACTAMT
		  ,'ADMIN' AS NO_REGIST
		  ,GETDATE()
		  ,'ADMIN' AS NO_MODIFY
		  ,GETDATE()
     FROM Pay_수입수수료_보험사지급율 
	WHERE 보험사코드 = 'ISR101' 
	  AND 팩터코드 = 'F03'
   -----------------------------------------------------------------------------//끝

   --한화생명(생산성지급율(원수사),생산성지급율(MFS) ) 이관처리(생산성(PDB) 환수 지급당월업적의 생산성지급율 참고함)
   -----------------------------------------------------------------------------//시작
   --1.기존 자료 삭제
   DELETE FROM IS_INCOMERESULT
    WHERE CD_COMPANY = '0000000001' AND ISRCORPCD = 'ISR107' 
	 AND INITEMGBCD = 'C01' 
	 AND INITEMCD IN ('145','148');  --145(생산성지급율(원수사)), 148(생산성지급율(MFS))

   --2.145(생산성지급율(원수사)) 자료 저장
   INSERT IS_INCOMERESULT(ACCYYMM,CD_COMPANY,ISRCORPCD,INITEMGBCD,INITEMCD,CONTACTAMT,NO_REGIST,DT_REGIST,NO_MODIFY,DT_MODIFY)
   SELECT 업적년월      AS ACCYYMM
          ,'0000000001' AS CD_COMPANY
		  ,'ISR107' AS ISRCORPCD
		  ,'C01'    AS INITEMGBCD
		  ,'145'    AS INITEMCD
		  ,(지급율/100.0) AS CONTACTAMT
		  ,'ADMIN' AS NO_REGIST
		  ,GETDATE()
		  ,'ADMIN' AS NO_MODIFY
		  ,GETDATE()
     FROM Pay_수입수수료_보험사지급율 
	WHERE 보험사코드 = 'ISR107' 
	  AND 팩터코드 = 'B05'

   --3.148(생산성지급율(MFS)) 자료 저장
   INSERT IS_INCOMERESULT(ACCYYMM,CD_COMPANY,ISRCORPCD,INITEMGBCD,INITEMCD,CONTACTAMT,NO_REGIST,DT_REGIST,NO_MODIFY,DT_MODIFY)
   SELECT 업적년월      AS ACCYYMM
          ,'0000000001' AS CD_COMPANY
		  ,'ISR107' AS ISRCORPCD
		  ,'C01'    AS INITEMGBCD
		  ,'148'    AS INITEMCD
		  ,(지급율/100.0) AS CONTACTAMT
		  ,'ADMIN' AS NO_REGIST
		  ,GETDATE()
		  ,'ADMIN' AS NO_MODIFY
		  ,GETDATE()
     FROM Pay_수입수수료_보험사지급율 
	WHERE 보험사코드 = 'ISR107' 
	  AND 팩터코드 = 'B05'
   -----------------------------------------------------------------------------//끝


   --삼성생명(성과지급률(원수사)) 이관처리
   -----------------------------------------------------------------------------//시작
   --1.기존 자료 삭제
   DELETE FROM IS_INCOMERESULT
    WHERE CD_COMPANY = '0000000001' AND ISRCORPCD = 'ISR108' 
	 AND INITEMGBCD = 'C01' 
	 AND INITEMCD IN ('110','118');  --110(성과지급률(원수사)), 118(성과지급률(MFS))

   --2.110(성과지급률(원수사)) 자료 저장
   INSERT IS_INCOMERESULT(ACCYYMM,CD_COMPANY,ISRCORPCD,INITEMGBCD,INITEMCD,CONTACTAMT,NO_REGIST,DT_REGIST,NO_MODIFY,DT_MODIFY)
   SELECT 업적년월      AS ACCYYMM
          ,'0000000001' AS CD_COMPANY
		  ,'ISR108' AS ISRCORPCD
		  ,'C01'    AS INITEMGBCD
		  ,'110'    AS INITEMCD
		  ,(원수사지급율/100.0) AS CONTACTAMT
		  ,'ADMIN' AS NO_REGIST
		  ,GETDATE()
		  ,'ADMIN' AS NO_MODIFY
		  ,GETDATE()
     FROM Pay_수입수수료_보험사지급율 
	WHERE 보험사코드 = 'ISR108' 
	  AND 팩터코드 = 'U02'
	 -- AND 업적년월 <= '201905'

   --3.118(성과지급률(MFS)) 자료 저장
   INSERT IS_INCOMERESULT(ACCYYMM,CD_COMPANY,ISRCORPCD,INITEMGBCD,INITEMCD,CONTACTAMT,NO_REGIST,DT_REGIST,NO_MODIFY,DT_MODIFY)
   SELECT 업적년월      AS ACCYYMM
          ,'0000000001' AS CD_COMPANY
		  ,'ISR108' AS ISRCORPCD
		  ,'C01'    AS INITEMGBCD
		  ,'118'    AS INITEMCD
		  ,(지급율/100.0) AS CONTACTAMT
		  ,'ADMIN' AS NO_REGIST
		  ,GETDATE()
		  ,'ADMIN' AS NO_MODIFY
		  ,GETDATE()
     FROM Pay_수입수수료_보험사지급율 
	WHERE 보험사코드 = 'ISR108' 
	  AND 팩터코드 = 'U02'
	   --AND 업적년월 <= '201905'
   -----------------------------------------------------------------------------//끝
   /***************************************************************************************
                             5.Pay_수입수수료_보험사지급율 자료 이관 (끝)
   ****************************************************************************************/

   /***************************************************************************************
                             8.증권번호별 수수료 자료 이관 (시작)
   ****************************************************************************************/
   --0. 속도때문에 이관후 작업...
   -- TRUNCATE TABLE Pay_수입수수료_수수료항목;
   -- TRUNCATE TABLE Pay_수입수수료_증권번호별;
   -- TRUNCATE TABLE Pay_수입수수료_수수료적립;
   -- TRUNCATE TABLE Pay_증권번호별수수료;

   DELETE FROM Pay_수입수수료_수수료항목 WHERE 지급년월 between '201901' and '201905';
   DELETE FROM Pay_수입수수료_증권번호별 WHERE 지급년월 between '201901' and '201905';
   DELETE FROM Pay_수입수수료_수수료적립 WHERE 지급년월 between '201901' and '201905';
   DELETE FROM Pay_증권번호별수수료      WHERE 지급년월 between '201901' and '201905';


   --1.Pay_수입수수료_수수료항목 저장
   INSERT INTO Pay_수입수수료_수수료항목(증번ID,지급년월,업적년월,보험사코드,증권번호,회차,수수료코드,수수료명,지급구분,보험사지급액,실지급액,FP기준금액,비고,등록자,등록일자)
   SELECT 증번ID,지급년월,업적년월,보험사코드,증권번호,회차,수수료코드,수수료명,지급구분,보험사지급액,실지급액,FP기준금액,비고,등록자,등록일자
    FROM Pay_수입수수료_수수료항목_제오
   WHERE 지급년월 between '201901' and '201905';

   --2.Pay_수입수수료_증권번호별 저장
   INSERT INTO Pay_수입수수료_증권번호별
              (증번ID, 지급년월, 보험사코드, 증권번호, 사용인코드, 상품코드, 계약자명, 보험료, 환산보험료, 상품명, 상품구분, 계약일자, 납입회차, 납입방법, 납입상태, 
               시스템납입상태, 지급액, 성적, 환수율, BC, 손보구분코드, Factor1, Factor2, Factor3, Factor4, Factor5, Factor6, Factor7, Factor8, Factor9, Factor10, Factor11, Factor12, Factor13, Factor14, 
               Factor15, Factor16, Factor17, Factor18, Factor19, Factor20, Factor21, Factor22, Factor23, Factor24, Factor25, Factor26, Factor27, Factor28, Factor29, Factor30, 
			   구분, 엑셀파일명, 성적2차, 보험사지급액, 납기, 상품그룹, 보험사성적, 
			   비고, 등록자, 등록일자)
   SELECT 증번ID, 지급년월, 보험사코드, 증권번호, 사용인코드, 상품코드, 계약자명, 보험료, 환산보험료, 상품명, 상품구분, 계약일자, 납입회차, 납입방법, 납입상태, 
          시스템납입상태, 지급액, 성적, 환수율, BC, 손보구분코드, Factor1, Factor2, Factor3, Factor4, Factor5, Factor6, Factor7, Factor8, Factor9, Factor10, Factor11, Factor12, Factor13, Factor14, 
          Factor15, Factor16, Factor17, Factor18, Factor19, Factor20, Factor21, Factor22, Factor23, Factor24, Factor25, Factor26, Factor27, Factor28, Factor29, Factor30, 
		  구분, 엑셀파일명, 성적2차, 보험사지급액, 납기, 상품그룹, 보험사성적, 
		  비고, 등록자, 등록일자
    FROM Pay_수입수수료_증권번호별_제오
   WHERE 지급년월 between '201901' and '201905';

   --3.Pay_수입수수료_수수료적립 저장
   INSERT INTO Pay_수입수수료_수수료적립(지급년월, 사원코드, 보험사코드, 증권번호, 수수료코드, 수수료명, 지급구분, 적립액, 증번ID, 비고, 등록자, 등록일자)
   SELECT 지급년월, 사원코드, 보험사코드, 증권번호, 수수료코드, 수수료명, 지급구분, 적립액, 증번ID, 비고, 등록자, 등록일자
    FROM Pay_수입수수료_수수료적립_제오
	 WHERE 지급년월 between '201901' and '201905';

   --4.Pay_증권번호별수수료 저장
   INSERT INTO Pay_증권번호별수수료(지급년월, 업적년월, 점포코드, 보험사코드, 증권번호, 납입회차, FP코드, 납입방법, 보종코드, 상품명, 계약일자, 계약자명,
		                            보험료, 초회환산보험료, 환산성적, 계약구분정보, 계약상세정보, 원수사계약정보, 원수사계약상세정보, 수수료합계, FP금액, FP기준금액,
                                    원증권번호, 증번ID, 분급회차,공유율, 지점장사원코드,비고, 등록자, 등록일자)
   SELECT 지급년월, 업적년월, 점포코드, 보험사코드, 증권번호, 납입회차, FP코드, 납입방법, 보종코드, 상품명, 계약일자, 계약자명,
		  보험료, 초회환산보험료, 환산성적, 계약구분정보, 계약상세정보, 원수사계약정보, 원수사계약상세정보, 수수료합계, FP금액, FP기준금액,
          원증권번호, 증번ID, 분급회차,공유율, 지점장사원코드,비고, 등록자, 등록일자
    FROM Pay_증권번호별수수료_제오
   WHERE 지급년월 between '201901' and '201905';
   /***************************************************************************************
                             8.증권번호별 수수료 자료 이관 (끝)
   ****************************************************************************************/


   /***************************************************************************************
                             99.검증쿼리 (시작)
   ****************************************************************************************/
   /*
   select '1_원본',count(*) cnt, sum(Amount) 지급액 , sum(OriginalAmount) 보험사지급액 from met_jeo..FP_Commission_INSURE_Stock   
   select '1_검증',count(*) cnt, sum(지급액) 지급액 , sum(보험사지급액) 보험사지급액    from Pay_수입수수료_증권번호별_제오
   select '1_이관',count(*) cnt, sum(지급액) 지급액 , sum(보험사지급액) 보험사지급액    from Pay_수입수수료_증권번호별

   
   select '2_원본',count(*) cnt, sum(AmountOriginalValue) 지급액 , sum(AmountValue) 실지급액 from met_jeo..FP_Commission_INSURE_StockAmountNew
   select '2_검증',count(*) cnt, sum(보험사지급액) 보험사지급액, sum(실지급액) 실지급액, sum(FP기준금액) FP기준금액  from Pay_수입수수료_수수료항목_제오
   select '2_이관',count(*) cnt, sum(보험사지급액) 보험사지급액, sum(실지급액) 실지급액, sum(FP기준금액) FP기준금액  from Pay_수입수수료_수수료항목

   select '3_원본',count(*) cnt, sum(SaveAmount) 적립액 from met_jeo..FP_Commission_INSURE_StockPersonSaveAmount
   select '3_검증',count(*) cnt, sum(적립액) 적립액     from Pay_수입수수료_수수료적립_제오
   select '3_이관',count(*) cnt, sum(적립액) 적립액     from Pay_수입수수료_수수료적립
   */
   /***************************************************************************************
                             99.검증쿼리 (끝)
   ****************************************************************************************/
END

