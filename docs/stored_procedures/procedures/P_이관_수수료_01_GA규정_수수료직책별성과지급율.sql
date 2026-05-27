


/***********************************************************************
                         GA규정 자료 이관

 1.내용 : 제오스페이스 DB --> MFS 이관 (GA규정)
 2.기준 테이블 : 
 3.타켓 테이블 : 

 9.작업일자/자 : 2019.02.26 백성흠

 10.기타 참고사항    
	-.수수료코드 : PB I
	-.직책코드   : 독립(00032),일반(00027),CM(00030),Mentee(00025),Mentor(00023),MP(00021)
 
 -- 직책코드 : select * from sy_권한관리 where 사용여부 = 'T' 
 -- 수수료계산항목 : select *  from SY_HRCODE (NOLOCK) where CL_CODE = 'IS900' AND STR_RELATION1 = 'MET'  AND STR_RELATION5 = 'T'
 
 -- EXEC P_이관_수수료_01_GA규정_수수료직책별성과지급율
************************************************************************/
CREATE PROC [dbo].[P_이관_수수료_01_GA규정_수수료직책별성과지급율]
AS
SET NOCOUNT ON;

BEGIN
 --0. 속도때문에 이관후 작업...
 TRUNCATE TABLE Pay_수수료직책별성과지급율;
  
 /************************************************************************
                       1.수수료 직책별 성과지급율 이관 (시작)
  직책코드 : CM(00030)  변경이력 없음.
  1.2017.07(337) ~     --> 실제 업적년월은 -1 달 해야함.
 *************************************************************************/
 --1[FP_COM_TitlePerformance -> Pay_수수료직책별성과지급율] 자료 이관 저장
 INSERT INTO Pay_수수료직책별성과지급율(점포코드, 적용년월시작, 적용년월종료, 수수료코드, 직책코드, 업적구간시작, 업적구간종료, 지급율, 등록자, 등록일자)
 SELECT '0000000001'        AS 점포코드    --0000000001	메트라이프 금융서비스(주)
        ,'201706'           AS 적용년월시작
        ,'999912'           AS 적용년월종료

		,B.CD_CODE          AS 수수료코드
		,C.권한코드         AS 직책코드

		,A.StartAmount      AS 적용년월시작
		,A.EndAmount        AS 적용년월종료
		,A.PayRate          AS 지급율
		,'ADMIN'            AS 등록자
		,GETDATE()          AS 등록일자
   FROM Met_JEO..FP_COM_TitlePerformance A
        LEFT OUTER JOIN SY_HRCODE   B ON LTRIM(RTRIM(A.CommissionType)) = B.NM_CODE AND B.CL_CODE = 'IS900' AND B.STR_RELATION1 = 'MET'   --수수료코드값
		LEFT OUTER JOIN SY_권한관리 C ON LTRIM(RTRIM(A.DutyType)) = LTRIM(RTRIM(C.권한명)) AND C.사용여부 = 'T'   --직책코드
  WHERE A.ClosingID = 0
    AND LTRIM(RTRIM(A.DutyType)) = 'CM'
 /************************************************************************
                       1.수수료 직책별 성과지급율 이관 (끝)
 *************************************************************************/

 /************************************************************************
                       2.수수료 직책별 성과지급율 이관 (시작)  
  직책코드 : CM(00030) 을 제외한 변경이력 없음.
         1.2016.04(318) ~ 2016.07(321)
		 2.2016.08(322) ~ 
 *************************************************************************/ 
 --1.[FP_COM_TitlePerformance -> Pay_수수료직책별성과지급율] 자료 이관 저장 
 -- 1. 2016.04(318) ~ 2016.07(321))  --> 실제 업적년월은 -1 달 해야함.
 INSERT INTO Pay_수수료직책별성과지급율(점포코드, 적용년월시작, 적용년월종료, 수수료코드, 직책코드, 업적구간시작, 업적구간종료, 지급율, 등록자, 등록일자)
 SELECT '0000000001'        AS 점포코드    --0000000001	메트라이프 금융서비스(주)
        ,'201603'           AS 적용년월시작  --처음 START
        ,'201606'           AS 적용년월종료

		,B.CD_CODE          AS 수수료코드
		,C.권한코드         AS 직책코드

		,A.StartAmount      AS 적용년월시작
		,A.EndAmount        AS 적용년월종료
		,A.PayRate          AS 지급율
		,'ADMIN'            AS 등록자
		,GETDATE()          AS 등록일자
   FROM Met_JEO..FP_COM_TitlePerformance A
        LEFT OUTER JOIN SY_HRCODE   B ON LTRIM(RTRIM(A.CommissionType)) = B.NM_CODE AND B.CL_CODE = 'IS900' AND B.STR_RELATION1 = 'MET'   --수수료코드값
		LEFT OUTER JOIN SY_권한관리 C ON LTRIM(RTRIM(A.DutyType)) = LTRIM(RTRIM(C.권한명)) AND C.사용여부 = 'T'   --직책코드
		--INNER JOIN Met_JEO..FP_Contract_Closing D ON A.ClosingID = D.ClosingID
  WHERE A.ClosingID = 319
    AND LTRIM(RTRIM(A.DutyType)) <> 'CM'

 -- 2. 2016.08(322) ~    --> 실제 업적년월은 -1 달 해야함.
 INSERT INTO Pay_수수료직책별성과지급율(점포코드, 적용년월시작, 적용년월종료, 수수료코드, 직책코드, 업적구간시작, 업적구간종료, 지급율, 등록자, 등록일자)
 SELECT '0000000001'        AS 점포코드    --0000000001	메트라이프 금융서비스(주)
        ,'201607'           AS 적용년월시작 
        ,'999912'           AS 적용년월종료

		,B.CD_CODE          AS 수수료코드
		,C.권한코드         AS 직책코드

		,A.StartAmount      AS 적용년월시작
		,A.EndAmount        AS 적용년월종료
		,A.PayRate          AS 지급율
		,'ADMIN'            AS 등록자
		,GETDATE()          AS 등록일자
   FROM Met_JEO..FP_COM_TitlePerformance A
        LEFT OUTER JOIN SY_HRCODE   B ON LTRIM(RTRIM(A.CommissionType)) = B.NM_CODE AND B.CL_CODE = 'IS900' AND B.STR_RELATION1 = 'MET'   --수수료코드값
		LEFT OUTER JOIN SY_권한관리 C ON LTRIM(RTRIM(A.DutyType)) = LTRIM(RTRIM(C.권한명)) AND C.사용여부 = 'T'   --직책코드
		--INNER JOIN Met_JEO..FP_Contract_Closing D ON A.ClosingID = D.ClosingID
  WHERE A.ClosingID = 0
    AND LTRIM(RTRIM(A.DutyType)) <> 'CM'
 /************************************************************************
                       2.수수료 직책별 성과지급율 이관 (끝)
 *************************************************************************/     
END



