

/***********************************************************************
                         GA규정 자료 이관

 1.내용 : 제오스페이스 DB --> MFS 이관 (GA규정)
 2.기준 테이블 : 
 3.타켓 테이블 : 

 9.작업일자/자 : 2019.02.12 백성흠

 10.기타 참고사항    
	-.수수료코드 : 
	    신인정착지원수당 I,타생보M.B,타생보TA,Mentoring Bonus,MP Override,PB II

 -- select *  from SY_HRCODE (NOLOCK) where	CL_CODE = 'IS900' AND STR_RELATION1 = 'MET'  AND STR_RELATION5 = 'T' --수수료계산항목
 
 -- EXEC P_이관_수수료_01_GA규정_수수료성과지급율
************************************************************************/
CREATE PROC [dbo].[P_이관_수수료_01_GA규정_수수료성과지급율]
AS
SET NOCOUNT ON;

BEGIN
 --0. 속도때문에 이관후 작업...
 TRUNCATE TABLE Pay_수수료성과지급율;

 /************************************************************************
                       1.수수료별 성과지급율 이관 (시작)
  MP Override 제외한 나머지 수수료항목은 변경이력 없음.
 *************************************************************************/
 --1.[FP_COM_CommissionPerformance -> Pay_수수료성과지급율] 자료 이관 저장 
 INSERT INTO Pay_수수료성과지급율(점포코드, 적용년월시작, 적용년월종료, 수수료코드, 업적구간시작, 업적구간종료, 지급율, 등록자, 등록일자)
 SELECT '0000000001'        AS 점포코드    --0000000001	메트라이프 금융서비스(주)
        ,'201603'           AS 적용년월시작
        ,'999912'           AS 적용년월종료

		,B.CD_CODE          AS 수수료코드
		
		,A.StartAmount      AS 적용년월시작
		,A.EndAmount        AS 적용년월종료
		,A.PayRate          AS 지급율
		,'ADMIN'            AS 등록자
		,GETDATE()          AS 등록일자
   FROM Met_JEO..FP_COM_CommissionPerformance A
        LEFT OUTER JOIN SY_HRCODE B ON LTRIM(RTRIM(A.CommissionType)) = B.NM_CODE AND B.CL_CODE = 'IS900' AND B.STR_RELATION1 = 'MET'   --수수료코드값
  WHERE A.ClosingID = 0
    AND LTRIM(RTRIM(A.CommissionType)) <> 'MP Override'
 /************************************************************************
                       1.수수료별 성과지급율 이관 (끝)
 *************************************************************************/

 /************************************************************************
                       2.수수료별 성과지급율 이관 (시작)  
  MP Override (MT00009) 변경이력: 
         1.2016.04(318) ~ 2016.05(319)
         2.2016.06(320) ~ 2016.10(324)
         3.2016.11(325) ~ 2017.01(327)
         4.2017.02(329) ~ 2017.07(337)
		 5.2017.08(339) ~ 
 *************************************************************************/ 
 --1.[FP_COM_CommissionPerformance -> Pay_수수료성과지급율] 자료 이관 저장 
 -- 1. 2016.04(318) ~ 2016.05(319)  --> 실제 업적년월은 -1 달 해야함.
 INSERT INTO Pay_수수료성과지급율(점포코드, 적용년월시작, 적용년월종료, 수수료코드, 업적구간시작, 업적구간종료, 지급율, 등록자, 등록일자)
 SELECT '0000000001'        AS 점포코드    --0000000001	메트라이프 금융서비스(주)
        ,'201603'           AS 적용년월시작  --처음 START
        ,'201604'           AS 적용년월종료

		,B.CD_CODE          AS 수수료코드
		
		,A.StartAmount      AS 적용년월시작
		,A.EndAmount        AS 적용년월종료
		,A.PayRate          AS 지급율
		,'ADMIN'            AS 등록자
		,GETDATE()          AS 등록일자
   FROM Met_JEO..FP_COM_CommissionPerformance A
        LEFT OUTER JOIN SY_HRCODE B ON LTRIM(RTRIM(A.CommissionType)) = B.NM_CODE AND B.CL_CODE = 'IS900' AND B.STR_RELATION1 = 'MET'   --수수료코드값
		--INNER JOIN Met_JEO..FP_Contract_Closing C ON A.ClosingID = C.ClosingID
  WHERE A.ClosingID = 319
    AND LTRIM(RTRIM(A.CommissionType)) = 'MP Override'
  
 -- 2. 2016.06(320) ~ 2016.10(324)  --> 실제 업적년월은 -1 달 해야함.
 INSERT INTO Pay_수수료성과지급율(점포코드, 적용년월시작, 적용년월종료, 수수료코드, 업적구간시작, 업적구간종료, 지급율, 등록자, 등록일자)
 SELECT '0000000001'        AS 점포코드    --0000000001	메트라이프 금융서비스(주)
        ,'201605'           AS 적용년월시작 
        ,'201609'           AS 적용년월종료

		,B.CD_CODE          AS 수수료코드
		
		,A.StartAmount      AS 적용년월시작
		,A.EndAmount        AS 적용년월종료
		,A.PayRate          AS 지급율
		,'ADMIN'            AS 등록자
		,GETDATE()          AS 등록일자
   FROM Met_JEO..FP_COM_CommissionPerformance A
        LEFT OUTER JOIN SY_HRCODE B ON LTRIM(RTRIM(A.CommissionType)) = B.NM_CODE AND B.CL_CODE = 'IS900' AND B.STR_RELATION1 = 'MET'   --수수료코드값
		--INNER JOIN Met_JEO..FP_Contract_Closing C ON A.ClosingID = C.ClosingID
  WHERE A.ClosingID = 324
    AND LTRIM(RTRIM(A.CommissionType)) = 'MP Override'

 -- 3. 2016.11(325) ~ 2017.01(327)  --> 실제 업적년월은 -1 달 해야함.
 INSERT INTO Pay_수수료성과지급율(점포코드, 적용년월시작, 적용년월종료, 수수료코드, 업적구간시작, 업적구간종료, 지급율, 등록자, 등록일자)
 SELECT '0000000001'        AS 점포코드    --0000000001	메트라이프 금융서비스(주)
        ,'201610'           AS 적용년월시작 
        ,'201612'           AS 적용년월종료

		,B.CD_CODE          AS 수수료코드
		
		,A.StartAmount      AS 적용년월시작
		,A.EndAmount        AS 적용년월종료
		,A.PayRate          AS 지급율
		,'ADMIN'            AS 등록자
		,GETDATE()          AS 등록일자
   FROM Met_JEO..FP_COM_CommissionPerformance A
        LEFT OUTER JOIN SY_HRCODE B ON LTRIM(RTRIM(A.CommissionType)) = B.NM_CODE AND B.CL_CODE = 'IS900' AND B.STR_RELATION1 = 'MET'   --수수료코드값
		--INNER JOIN Met_JEO..FP_Contract_Closing C ON A.ClosingID = C.ClosingID
  WHERE A.ClosingID = 327
    AND LTRIM(RTRIM(A.CommissionType)) = 'MP Override'

 -- 4. 2017.02(329) ~ 2017.07(337)  --> 실제 업적년월은 -1 달 해야함.
 INSERT INTO Pay_수수료성과지급율(점포코드, 적용년월시작, 적용년월종료, 수수료코드, 업적구간시작, 업적구간종료, 지급율, 등록자, 등록일자)
 SELECT '0000000001'        AS 점포코드    --0000000001	메트라이프 금융서비스(주)
        ,'201701'           AS 적용년월시작 
        ,'201706'           AS 적용년월종료

		,B.CD_CODE          AS 수수료코드
		
		,A.StartAmount      AS 적용년월시작
		,A.EndAmount        AS 적용년월종료
		,A.PayRate          AS 지급율
		,'ADMIN'            AS 등록자
		,GETDATE()          AS 등록일자
   FROM Met_JEO..FP_COM_CommissionPerformance A
        LEFT OUTER JOIN SY_HRCODE B ON LTRIM(RTRIM(A.CommissionType)) = B.NM_CODE AND B.CL_CODE = 'IS900' AND B.STR_RELATION1 = 'MET'   --수수료코드값
		--INNER JOIN Met_JEO..FP_Contract_Closing C ON A.ClosingID = C.ClosingID
  WHERE A.ClosingID = 337
    AND LTRIM(RTRIM(A.CommissionType)) = 'MP Override'

 -- 5. 2017.08(339) ~   --> 실제 업적년월은 -1 달 해야함.
 INSERT INTO Pay_수수료성과지급율(점포코드, 적용년월시작, 적용년월종료, 수수료코드, 업적구간시작, 업적구간종료, 지급율, 등록자, 등록일자)
 SELECT '0000000001'        AS 점포코드    --0000000001	메트라이프 금융서비스(주)
        ,'201707'           AS 적용년월시작 
        ,'999912'           AS 적용년월종료

		,B.CD_CODE          AS 수수료코드
		
		,A.StartAmount      AS 적용년월시작
		,A.EndAmount        AS 적용년월종료
		,A.PayRate          AS 지급율
		,'ADMIN'            AS 등록자
		,GETDATE()          AS 등록일자
   FROM Met_JEO..FP_COM_CommissionPerformance A
        LEFT OUTER JOIN SY_HRCODE B ON LTRIM(RTRIM(A.CommissionType)) = B.NM_CODE AND B.CL_CODE = 'IS900' AND B.STR_RELATION1 = 'MET'   --수수료코드값
		--INNER JOIN Met_JEO..FP_Contract_Closing C ON A.ClosingID = C.ClosingID
  WHERE A.ClosingID = 0
    AND LTRIM(RTRIM(A.CommissionType)) = 'MP Override'
 /************************************************************************
                       2.수수료별 성과지급율 이관 (끝)
 *************************************************************************/     
END


