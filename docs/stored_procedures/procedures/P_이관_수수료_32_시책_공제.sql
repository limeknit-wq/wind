

/***********************************************************************
            지급수수료(시책,물품시책,공제,선지급) 자료 이관

 1.내용 : 제오스페이스 DB --> MFS 이관 (기초데이터 EXCEL 입력)
 2.기준/타켓 테이블 : 
     1.증권번호별 : Met_JEO..FP_Commission_PERSON_PayEtc       -> Pay_지급수수료_예외처리_지급공제
     2.인명별     : Met_JEO..FP_Commission_PERSON_PayEtcDetail -> Pay_지급수수료_예외처리_시책상세
     

 9.작업일자/자 : 2019.05.02 백성흠

 10.기타 참고사항

 -- select * from SY_HRCODE  where CL_CODE = 'IS330'
 -- select * from Pay_지급수수료_증권번호별항목

 -- EXEC P_이관_수수료_32_시책_공제
************************************************************************/
CREATE PROC [dbo].[P_이관_수수료_32_시책_공제]
AS
SET NOCOUNT ON;

BEGIN
   --0. 속도때문에 이관후 작업...(제오 : 검증용 자료 저장)
   --TRUNCATE TABLE Pay_지급수수료_예외처리_시책상세_제오;
   --TRUNCATE TABLE Pay_지급수수료_예외처리_지급공제_제오;
   --TRUNCATE TABLE RAW_기타수수료_엑셀_제오;

   DELETE FROM Pay_지급수수료_예외처리_시책상세_제오 WHERE 지급년월 BETWEEN '201901' AND '201906';
   DELETE FROM Pay_지급수수료_예외처리_지급공제_제오 WHERE 지급년월 BETWEEN '201901' AND '201906';
   DELETE FROM RAW_기타수수료_엑셀_제오              WHERE 지급년월 BETWEEN '201901' AND '201906';

   /***************************************************************************************
                             1.시책 자료 이관 (시작)
   Met_JEO..FP_Commission_PERSON_PayEtcDetail -> Pay_지급수수료_예외처리_시책상세_제오
   ****************************************************************************************/
   --1.자료 이관 저장
   INSERT INTO Pay_지급수수료_예외처리_시책상세_제오(지급년월,구분코드,사원코드,구분명,보험사코드,보험사명,시책구분,시책내역,시책금액,비고,등록자,등록일자)
   SELECT CONVERT(VARCHAR(4),A.ApplyYear)+(CASE WHEN A.ApplyMonth <= 9 THEN '0'+CONVERT(VARCHAR(1),A.ApplyMonth) ELSE CONVERT(VARCHAR(2),A.ApplyMonth) END) AS 지급년월
          ,ISNULL(B.CD_CODE,'')         AS 구분코드
          ,LTRIM(RTRIM(A.EmpNo))        AS 사원코드 
		  ,LTRIM(RTRIM(A.Gubun))        AS 구분명
		  ,ISNULL(C.CD_CODE,'')         AS 보험사코드
		  ,LTRIM(RTRIM(A.InsureName))   AS 보험사명
		  ,LTRIM(RTRIM(A.PolicyGubun))  AS 시책구분
		  ,LTRIM(RTRIM(A.PolicyDetail)) AS 시책내역
		  ,CONVERT(NUMERIC(18,0),REPLACE(LTRIM(RTRIM(A.PolicyAmount)),',','')) AS 시책금액

		  ,'DATA이관'  AS 비고
	      ,'ADMIN'     AS 등록자
		  ,GETDATE()   AS 등록일자
    FROM Met_JEO..FP_Commission_PERSON_PayEtcDetail A
         LEFT OUTER JOIN SY_HRCODE B (NOLOCK) on A.Gubun = B.NM_CODE AND B.CL_CODE = 'IS330' --예외처리_지급_항목
		 LEFT OUTER JOIN SY_HRCODE C (NOLOCK) ON LTRIM(RTRIM(A.InsureName)) = C.NM_CODE AND C.CL_CODE = 'IS01'
   WHERE A.ApplyYear = '2019'
     AND A.ApplyMonth BETWEEN '1' AND '6'

   --2.보험사코드 UPDATE
   UPDATE A
      SET A.보험사코드 = ISNULL(C.CD_CODE,'')
     FROM Pay_지급수수료_예외처리_시책상세_제오 A
  	      INNER JOIN SY_HRCODE C (NOLOCK) ON A.보험사명 = LTRIM(RTRIM(C.STR_RELATION5)) AND C.CL_CODE = 'IS01'
    WHERE A.보험사코드 = ''

   --3.시책구분에 보험사명 잘못된 데이터값 조정작업
   UPDATE A
      SET A.보험사코드 = ISNULL(C.CD_CODE,'')
	     ,A.보험사명   = LTRIM(RTRIM(A.시책구분))
		 ,A.시책구분   = LTRIM(RTRIM(A.시책내역))
     FROM Pay_지급수수료_예외처리_시책상세_제오 A
  	      INNER JOIN SY_HRCODE C (NOLOCK) ON LTRIM(RTRIM(A.시책구분)) = LTRIM(RTRIM(C.STR_RELATION5)) AND C.CL_CODE = 'IS01'
    WHERE A.보험사코드 = ''
   /***************************************************************************************
                             1.시책 자료 이관 (끝)
   ****************************************************************************************/

   
   /***************************************************************************************
                             2.지급공제 자료 이관 (시작)
   Met_JEO..FP_Commission_PERSON_PayEtc       -> Pay_지급수수료_예외처리_지급공제_제오
   ****************************************************************************************/
   --1.자료 이관 저장
   INSERT INTO Pay_지급수수료_예외처리_지급공제_제오(지급년월,구분코드,사원코드,구분명,과표여부,기지급공제여부,원천세공제여부,보험사코드,지급공제항목,지급공제액,비고,등록자,등록일자)
   SELECT CONVERT(VARCHAR(4),A.ApplyYear)+(CASE WHEN A.ApplyMonth <= 9 THEN '0'+CONVERT(VARCHAR(1),A.ApplyMonth) ELSE CONVERT(VARCHAR(2),A.ApplyMonth) END) AS 지급년월
          ,ISNULL(B.CD_CODE,'')         AS 구분코드
          ,LTRIM(RTRIM(A.EmpNo))        AS 사원코드 
		  ,LTRIM(RTRIM(A.Gubun))        AS 구분명
		  
		  ,(CASE WHEN LTRIM(RTRIM(A.Gubun)) = '기타공제' THEN 'N' ELSE 'Y' END) AS 과표여부
		  ,'Y'  AS 기지급공제여부   --실지급액에서 해당 금액공제 해야 함으로
		  ,'N'  AS 원천세공제여부

		  ,(CASE WHEN LTRIM(RTRIM(A.EtcName)) = '동양생명' THEN 'ISR103'
				 WHEN LTRIM(RTRIM(A.EtcName)) = '교보생명' THEN 'ISR101'
				 WHEN LTRIM(RTRIM(A.EtcName)) = '삼성생명' THEN 'ISR108'
				 WHEN LTRIM(RTRIM(A.EtcName)) = '한화생명' THEN 'ISR107'
		         WHEN LTRIM(RTRIM(A.EtcName)) IN ('미래에셋','미래에셋생명') THEN 'ISR106'
				 WHEN LTRIM(RTRIM(A.EtcName)) IN ('푸르덴셜','푸르덴셜생명') THEN 'ISR121'
				 WHEN LTRIM(RTRIM(A.EtcName)) = '메리츠화재' THEN 'ISR205'
				 WHEN LTRIM(RTRIM(A.EtcName)) = '삼성화재' THEN 'ISR210'
				 WHEN LTRIM(RTRIM(A.EtcName)) = 'KB손보' THEN 'ISR201'
				 WHEN LTRIM(RTRIM(A.EtcName)) = '한화손보' THEN 'ISR206'				 
				 WHEN LTRIM(RTRIM(A.EtcName)) = '현대해상' THEN 'ISR207'
				 WHEN LTRIM(RTRIM(A.EtcName)) IN ('동부화재','DB손보') THEN 'ISR202'
				 ELSE 'ISR112'  --DEFAULT VALUE(메트라이프)
		         END) AS 보험사코드
		  ,LTRIM(RTRIM(A.EtcName))  AS 지급공제항목
		  ,A.EtcValue  AS 지급공제액

		  ,'DATA이관'  AS 비고
	      ,'ADMIN'     AS 등록자
		  ,GETDATE()   AS 등록일자
    FROM Met_JEO..FP_Commission_PERSON_PayEtc A
         LEFT OUTER JOIN SY_HRCODE B (NOLOCK) on A.Gubun = B.NM_CODE AND B.CL_CODE = 'IS330' --예외처리_지급_항목  
   WHERE A.ApplyYear = '2019'
     AND A.ApplyMonth BETWEEN '1' AND '6'
   /***************************************************************************************
                             2.지급공제 자료 이관 (끝)
   ****************************************************************************************/
    

   /***************************************************************************************
                             3.기타수수료(엑셀) 자료 이관 (시작)
   Met_JEO..FP_Commission_EXCEL_기타수수료       -> RAW_기타수수료_엑셀_제오
   ****************************************************************************************/
   --1.자료 이관 저장
   INSERT INTO RAW_기타수수료_엑셀_제오(지급년월, 사원코드
               ,Mentor자격수당,품위유지비,기타,Long_Run_Bonus,성과_Override,수금수당,경상비,FPTC,KB손보시책 
			   ,교육수당,동부화재시책,삼성화재시책,현대해상시책,메리츠화재시책,한화손보시책,Mentor_조직_육성_AA,복리후생,강사료,FP추천수당
			   ,TA,GB,Acting_MP_정착지원금,교보생명시책,푸르덴셜생명시책,한화생명시책,손보수당조정,동양생명시책,삼성생명시책,미래에셋시책,CM_Initial_Payment
			   ,CM_Acting_Bonus,CM_Override,Acting_MP_Referral_Bonus,MP자격수당,Special_Subsidy
			   ,CM_최저활동비,팀정착지원금,대체계약환수,대체계약환수_유지커미션,리쿠르팅프로모션지점경진
			   ,신인성과프로모션,미환수상환액,수당지급보류,시책비_환수,MP활동지원비,MB_분할환수,정착지원수수료,부임여비,Mentoring_Bonus추가지급,FP추천수당_분할환수			   
               ,MP후보자_정착지원금, Special_Subsidy_Plus, 본부장활동비, 동행월납Promotion, MP_Override2,PB2추가지급
               ,등록자, 등록일자)
   SELECT CONVERT(VARCHAR(4),A.ApplyYear)+(CASE WHEN A.ApplyMonth <= 9 THEN '0'+CONVERT(VARCHAR(1),A.ApplyMonth) ELSE CONVERT(VARCHAR(2),A.ApplyMonth) END) AS 지급년월
         , EmpNo AS 사원코드
		 , EtcCommission1  AS Mentor자격수당
		 , EtcCommission2  AS 품위유지비
		 , EtcCommission3  AS 기타
         , EtcCommission4  AS Long_Run_Bonus
         , EtcCommission5  AS 성과_Override
         , EtcCommission6  AS 수금수당
		 , EtcCommission7  AS 경상비           --수수료집계_사원(기타수수료 항목)
		 , EtcCommission8  AS FPTC             --수수료집계_사원(기타수수료 항목)
		 , EtcCommission9  AS KB손보시책
		 , EtcCommission10 AS 교육수당		 
		 , EtcCommission11 AS 동부화재시책
		 , EtcCommission12 AS 삼성화재시책
		 , EtcCommission13 AS 현대해상시책
		 , EtcCommission14 AS 메리츠화재시책
		 , EtcCommission15 AS 한화손보시책
		 , EtcCommission16 AS Mentor_조직_육성_AA
		 , EtcCommission17 AS 복리후생          --수수료집계_사원(기타수수료 항목)
		 , EtcCommission18 AS 강사료            --수수료집계_사원(기타수수료 항목)
		 , EtcCommission19 AS FP추천수당
         , EtcCommission20 AS TA
         , EtcCommission21 AS GB
		 , EtcCommission22 AS Acting_MP_정착지원금
		 , EtcCommission23 AS 교보생명시책
         , EtcCommission24 AS 푸르덴셜생명시책
         , EtcCommission25 AS 한화생명시책
         , EtcCommission26 AS 손보수당조정
         , EtcCommission27 AS 동양생명시책
         , EtcCommission28 AS 삼성생명시책
         , EtcCommission29 AS 미래에셋시책
         , EtcCommission30 AS CM_Initial_Payment
         , EtcCommission31 AS CM_Acting_Bonus
         , EtcCommission32 AS CM_Override
         , EtcCommission33 AS Acting_MP_Referral_Bonus
         , EtcCommission34 AS MP자격수당
         , EtcCommission35 AS Special_Subsidy
         , EtcCommission36 AS CM_최저활동비
         , EtcCommission37 AS 팀정착지원금
         , EtcCommission38 AS 대체계약환수
         , EtcCommission39 AS 대체계약환수_유지커미션
         , EtcCommission40 AS 리쿠르팅프로모션지점경진		          
         , EtcCommission41 AS 신인성과프로모션
         , EtcCommission42 AS 미환수상환액          --수수료집계_사원(기타수수료 항목)
         , EtcCommission43 AS 수당지급보류
         , EtcCommission44 AS 시책비_환수
         , EtcCommission45 AS MP활동지원비
         , EtcCommission46 AS MB_분할환수
         , EtcCommission47 AS 정착지원수수료
         , EtcCommission48 AS 부임여비
         , EtcCommission49 AS Mentoring_Bonus추가지급
         , EtcCommission50 AS FP추천수당_분할환수                  
         , EtcCommission51 AS MP후보자_정착지원금
         , EtcCommission52 AS Special_Subsidy_Plus
         , EtcCommission53 AS 본부장활동비
         , EtcCommission54 AS 동행월납Promotion
         , EtcCommission55 AS MP_Override2
		 , EtcCommission56 AS PB2추가지급
	      ,'ADMIN'     AS 등록자
		  ,GETDATE()   AS 등록일자
    FROM Met_JEO..FP_Commission_EXCEL_기타수수료 A
   WHERE A.ApplyYear = '2019'
     AND A.ApplyMonth BETWEEN '1' AND '6'
   /***************************************************************************************
                             3.지급공제 자료 이관 (끝)
   ****************************************************************************************/


   /***************************************************************************************
                             8.증권번호별 수수료 자료 이관 (시작)
   ****************************************************************************************/
   --0. 속도때문에 이관후 작업...
   -- TRUNCATE TABLE Pay_지급수수료_예외처리_시책상세;
   -- TRUNCATE TABLE Pay_지급수수료_예외처리_지급공제;
   -- TRUNCATE TABLE RAW_기타수수료_엑셀;

   DELETE FROM Pay_지급수수료_예외처리_시책상세 WHERE 지급년월 BETWEEN '201901' AND '201906';
   DELETE FROM Pay_지급수수료_예외처리_지급공제 WHERE 지급년월 BETWEEN '201901' AND '201906';
   DELETE FROM RAW_기타수수료_엑셀              WHERE 지급년월 BETWEEN '201901' AND '201906';

   --1.Pay_지급수수료_예외처리_시책상세 저장
   INSERT INTO Pay_지급수수료_예외처리_시책상세(지급년월,구분코드,사원코드,구분명,보험사코드,보험사명,시책구분,시책내역,시책금액,비고,등록자,등록일자)
   SELECT 지급년월,구분코드,사원코드,구분명,보험사코드,보험사명,시책구분,시책내역,시책금액,비고,등록자,등록일자
     FROM Pay_지급수수료_예외처리_시책상세_제오
	WHERE 지급년월 BETWEEN '201901' AND '201906';

   --2.Pay_지급수수료_예외처리_지급공제 저장
   INSERT INTO Pay_지급수수료_예외처리_지급공제(지급년월,구분코드,사원코드,구분명,과표여부,기지급공제여부,원천세공제여부,보험사코드,지급공제항목,지급공제액,비고,등록자,등록일자)
   SELECT 지급년월,구분코드,사원코드,구분명,과표여부,기지급공제여부,원천세공제여부,보험사코드,지급공제항목,지급공제액,비고,등록자,등록일자
    FROM Pay_지급수수료_예외처리_지급공제_제오
   WHERE 지급년월 BETWEEN '201901' AND '201906';

   --3.RAW_기타수수료_엑셀 저장
   INSERT INTO RAW_기타수수료_엑셀(지급년월, 사원코드, 기타, 수금수당, 경상비, FPTC, 교육수당, KB손보시책, 동부화재시책, 삼성화재시책, 현대해상시책, 메리츠화재시책, 한화손보시책, 
               Mentor_조직_육성_AA, 복리후생, 강사료, FP추천수당, Acting_MP_정착지원금, 교보생명시책, 푸르덴셜생명시책, 한화생명시책, 동양생명시책, 삼성생명시책, 미래에셋시책, 
               손보수당조정, GB, TA, CM_Initial_Payment, CM_Acting_Bonus, CM_Override, CM_최저활동비, Acting_MP_Referral_Bonus, MP자격수당, Special_Subsidy, 팀정착지원금, 대체계약환수, 
               대체계약환수_유지커미션, 리쿠르팅프로모션지점경진, 신인성과프로모션, 미환수상환액, 수당지급보류, 시책비_환수, MP활동지원비, Mentor자격수당, MB_분할환수, 
               정착지원수수료, 부임여비, Mentoring_Bonus추가지급, FP추천수당_분할환수, MP후보자_정착지원금, Special_Subsidy_Plus, 본부장활동비, 동행월납Promotion, MP_Override2, 
               품위유지비, Long_Run_Bonus, 성과_Override, PB2추가지급, 등록자, 등록일자)
   SELECT 지급년월, 사원코드, 기타, 수금수당, 경상비, FPTC, 교육수당, KB손보시책, 동부화재시책, 삼성화재시책, 현대해상시책, 메리츠화재시책, 한화손보시책, 
               Mentor_조직_육성_AA, 복리후생, 강사료, FP추천수당, Acting_MP_정착지원금, 교보생명시책, 푸르덴셜생명시책, 한화생명시책, 동양생명시책, 삼성생명시책, 미래에셋시책, 
               손보수당조정, GB, TA, CM_Initial_Payment, CM_Acting_Bonus, CM_Override, CM_최저활동비, Acting_MP_Referral_Bonus, MP자격수당, Special_Subsidy, 팀정착지원금, 대체계약환수, 
               대체계약환수_유지커미션, 리쿠르팅프로모션지점경진, 신인성과프로모션, 미환수상환액, 수당지급보류, 시책비_환수, MP활동지원비, Mentor자격수당, MB_분할환수, 
               정착지원수수료, 부임여비, Mentoring_Bonus추가지급, FP추천수당_분할환수, MP후보자_정착지원금, Special_Subsidy_Plus, 본부장활동비, 동행월납Promotion, MP_Override2, 
               품위유지비, Long_Run_Bonus, 성과_Override, PB2추가지급, 등록자, 등록일자
    FROM RAW_기타수수료_엑셀_제오
   WHERE 지급년월 BETWEEN '201901' AND '201906';
   /***************************************************************************************
                             8.증권번호별 수수료 자료 이관 (끝)
   ****************************************************************************************/
END

