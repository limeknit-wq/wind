

/***********************************************************************
                         GA규정 자료 이관

 1.내용 : 제오스페이스 DB --> MFS 이관 (GA규정)
 2.기준 테이블 : 
 3.타켓 테이블 : 

 9.작업일자/자 : 2019.02.26 백성흠

 10.기타 참고사항    
	-.수수료코드 : MP Override(MT00009), PB I(MT00002)
	-.Seed구분   : Y/N
 
 -- 직책코드 : select * from sy_권한관리 where 사용여부 = 'T' 
 -- 수수료계산항목 : select *  from SY_HRCODE (NOLOCK) where CL_CODE = 'IS900' AND STR_RELATION1 = 'MET'  AND STR_RELATION5 = 'T'
 
 -- EXEC P_이관_수수료_01_GA규정_수수료기준유지율
************************************************************************/
CREATE PROC [dbo].[P_이관_수수료_01_GA규정_수수료기준유지율]
AS
SET NOCOUNT ON;

BEGIN
 --0. 속도때문에 이관후 작업...
 TRUNCATE TABLE Pay_수수료기준유지율;
  
 /************************************************************************
                       1.수수료 기준유지율 이관 (시작)
  수수료코드 : MP Override(MT00009)  변경이력 없음.
  1.2016.04(318) ~     --> 실제 업적년월은 -1 달 해야함.
 *************************************************************************/
 --1[FP_COM_DeptStandardPersistRate -> Pay_수수료기준유지율] 자료 이관 저장
 INSERT INTO Pay_수수료기준유지율(점포코드, 적용년월시작, 적용년월종료, 수수료코드, seed구분, 업적구간시작, 업적구간종료, 지급율, 등록자, 등록일자)
 SELECT '0000000001'        AS 점포코드      --0000000001	메트라이프 금융서비스(주)
        ,'201603'           AS 적용년월시작  --처음 START
        ,'999912'           AS 적용년월종료

		,B.CD_CODE          AS 수수료코드
		,LTRIM(RTRIM(A.PaymentType))  AS seed구분

		,A.StartEnterCount  AS 업적구간시작
		,A.EndEnterCount    AS 업적구간종료
		,A.PersistRate      AS 지급율
		,'ADMIN'            AS 등록자
		,GETDATE()          AS 등록일자
   FROM Met_JEO..FP_COM_DeptStandardPersistRate A
        LEFT OUTER JOIN SY_HRCODE   B ON LTRIM(RTRIM(A.CommissionType)) = B.NM_CODE AND B.CL_CODE = 'IS900' AND B.STR_RELATION1 = 'MET'   --수수료코드값		
  WHERE A.ClosingID = 0
    AND LTRIM(RTRIM(A.CommissionType)) = 'MP Override'
 /************************************************************************
                       1.수수료 기준유지율 이관 (끝)
 *************************************************************************/

 /************************************************************************
                       2.수수료 기준유지율 이관 (시작)  
  수수료코드 : PB I(MT00002) 변경이력 있음.
         1.2016.04(318) ~ 2018.05(349)
		 2.2018.06(350) ~ 
 *************************************************************************/ 
 --1.[FP_COM_DeptStandardPersistRate -> Pay_수수료기준유지율] 자료 이관 저장 
 -- 1. 2016.04(318) ~ 2018.05(349)  --> 실제 업적년월은 -1 달 해야함. 
 --StartEnterCount	EndEnterCount	PersistRate
 --13	                24	            87
 --25	                999	            85
 INSERT INTO Pay_수수료기준유지율(점포코드, 적용년월시작, 적용년월종료, 수수료코드, seed구분, 업적구간시작, 업적구간종료, 지급율, 등록자, 등록일자)
 SELECT '0000000001'        AS 점포코드    --0000000001	메트라이프 금융서비스(주)
        ,'201603'           AS 적용년월시작  --처음 START
        ,'201804'           AS 적용년월종료

		,B.CD_CODE          AS 수수료코드
		,LTRIM(RTRIM(A.PaymentType))  AS seed구분

		,A.StartEnterCount  AS 업적구간시작
		,A.EndEnterCount    AS 업적구간종료
		,A.PersistRate      AS 지급율
		,'ADMIN'            AS 등록자
		,GETDATE()          AS 등록일자
   FROM Met_JEO..FP_COM_DeptStandardPersistRate A
        LEFT OUTER JOIN SY_HRCODE   B ON LTRIM(RTRIM(A.CommissionType)) = B.NM_CODE AND B.CL_CODE = 'IS900' AND B.STR_RELATION1 = 'MET'   --수수료코드값		
		--INNER JOIN Met_JEO..FP_Contract_Closing D ON A.ClosingID = D.ClosingID
  WHERE A.ClosingID = 318
    AND LTRIM(RTRIM(A.CommissionType)) = 'PB I'
	AND LTRIM(RTRIM(A.PaymentType)) = 'N'

 -- 2. 2018.06(350) ~   --> 실제 업적년월은 -1 달 해야함. 
 --StartEnterCount	EndEnterCount	PersistRate
 --14	                25	            87
 --26	                999	            85
 INSERT INTO Pay_수수료기준유지율(점포코드, 적용년월시작, 적용년월종료, 수수료코드, seed구분, 업적구간시작, 업적구간종료, 지급율, 등록자, 등록일자)
 SELECT '0000000001'        AS 점포코드    --0000000001	메트라이프 금융서비스(주)
        ,'201805'           AS 적용년월시작 
        ,'999912'           AS 적용년월종료

		,B.CD_CODE          AS 수수료코드
		,LTRIM(RTRIM(A.PaymentType))  AS seed구분

		,(A.StartEnterCount - 1)  AS 업적구간시작  --수수료작업 = 업적년월 + 1 이므로 위촉차월수 = 업적년월 기준으로해야 함으로
		,(CASE WHEN A.EndEnterCount >= 99 THEN A.EndEnterCount ELSE (A.EndEnterCount - 1) END)   AS 업적구간종료
		,A.PersistRate      AS 지급율
		,'ADMIN'            AS 등록자
		,GETDATE()          AS 등록일자
   FROM Met_JEO..FP_COM_DeptStandardPersistRate A
        LEFT OUTER JOIN SY_HRCODE   B ON LTRIM(RTRIM(A.CommissionType)) = B.NM_CODE AND B.CL_CODE = 'IS900' AND B.STR_RELATION1 = 'MET'   --수수료코드값
		--INNER JOIN Met_JEO..FP_Contract_Closing D ON A.ClosingID = D.ClosingID
  WHERE A.ClosingID = 0
    AND LTRIM(RTRIM(A.CommissionType)) = 'PB I'
	AND LTRIM(RTRIM(A.PaymentType)) = 'N'


 -- 3. 2016.04(318) ~ 2016.12(326)  --> 실제 업적년월은 -1 달 해야함. 
 INSERT INTO Pay_수수료기준유지율(점포코드, 적용년월시작, 적용년월종료, 수수료코드, seed구분, 업적구간시작, 업적구간종료, 지급율, 등록자, 등록일자)
 SELECT '0000000001'        AS 점포코드    --0000000001	메트라이프 금융서비스(주)
        ,'201603'           AS 적용년월시작  --처음 START
        ,'201611'           AS 적용년월종료

		,B.CD_CODE          AS 수수료코드
		,LTRIM(RTRIM(A.PaymentType))  AS seed구분

		,A.StartEnterCount  AS 업적구간시작
		,A.EndEnterCount    AS 업적구간종료
		,A.PersistRate      AS 지급율
		,'ADMIN'            AS 등록자
		,GETDATE()          AS 등록일자
   FROM Met_JEO..FP_COM_DeptStandardPersistRate A
        LEFT OUTER JOIN SY_HRCODE   B ON LTRIM(RTRIM(A.CommissionType)) = B.NM_CODE AND B.CL_CODE = 'IS900' AND B.STR_RELATION1 = 'MET'   --수수료코드값		
		--INNER JOIN Met_JEO..FP_Contract_Closing D ON A.ClosingID = D.ClosingID
  WHERE A.ClosingID = 318
    AND LTRIM(RTRIM(A.CommissionType)) = 'PB I'
	AND LTRIM(RTRIM(A.PaymentType)) = 'Y'
	
 -- 4. 2017.01(327) ~   --> 실제 업적년월은 -1 달 해야함. 
 INSERT INTO Pay_수수료기준유지율(점포코드, 적용년월시작, 적용년월종료, 수수료코드, seed구분, 업적구간시작, 업적구간종료, 지급율, 등록자, 등록일자)
 SELECT '0000000001'        AS 점포코드    --0000000001	메트라이프 금융서비스(주)
        ,'201612'           AS 적용년월시작  --처음 START
        ,'999912'           AS 적용년월종료

		,B.CD_CODE          AS 수수료코드
		,LTRIM(RTRIM(A.PaymentType))  AS seed구분

		,A.StartEnterCount  AS 업적구간시작
		,A.EndEnterCount    AS 업적구간종료
		,A.PersistRate      AS 지급율
		,'ADMIN'            AS 등록자
		,GETDATE()          AS 등록일자
   FROM Met_JEO..FP_COM_DeptStandardPersistRate A
        LEFT OUTER JOIN SY_HRCODE   B ON LTRIM(RTRIM(A.CommissionType)) = B.NM_CODE AND B.CL_CODE = 'IS900' AND B.STR_RELATION1 = 'MET'   --수수료코드값		
		--INNER JOIN Met_JEO..FP_Contract_Closing D ON A.ClosingID = D.ClosingID
  WHERE A.ClosingID = 0
    AND LTRIM(RTRIM(A.CommissionType)) = 'PB I'
	AND LTRIM(RTRIM(A.PaymentType)) = 'Y'
 /************************************************************************
                       2.수수료 기준유지율 이관 (끝)
 *************************************************************************/     
END




