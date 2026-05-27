/*
작업내용 : 점포,점포변경이력, 사원,사원점포변경이력, 사용인코드,
           사원상세1,2 ,사원계좌정보등록...
		   일괄등록처리....
 작성자 : ic,KIM
 작성일 : 2016.06.07
*/ 
-- DROP PROC P_DB이관_00_점포인사정보일괄처리
/*
SELECT GETDATE();
EXEC P_DB이관_00_점포인사정보일괄처리;
SELECT GETDATE();
*/
CREATE PROC [dbo].[P_DB이관_00_점포인사정보일괄처리]
AS
 set nocount on

 exec [dbo].[P_DB이관_01_점포_인사정보]
 print 'ok - P_DB이관_01_점포_인사정보 ';
 
 exec [dbo].[P_DB이관_02_점포소속셋팅]
 print 'ok - P_DB이관_02_점포소속셋팅 ';
 
 exec [dbo].[P_DB이관_03_점포마스터생성]
 print 'ok - P_DB이관_03_점포마스터생성  -- 여기까지는 기존 인사자료에 영향없음, 임시로 받아놓음.';
 
 exec [dbo].[P_DB이관_04_점포변경이력셋팅]
 print 'ok - P_DB이관_04_점포변경이력셋팅'

 exec [dbo].P_DB이관_04_1_기존점포변경이력_추가셋팅
 print 'ok - P_DB이관_04_1_기존점포변경이력_추가셋팅';

 -- 처리시간 :  12:20 초.
 exec [dbo].[P_DB이관_05_사원정보관련셋팅]
 print 'ok - P_DB이관_05_사원정보관련셋팅';

  -- 처리시간 : 60 초.
 exec [dbo].[P_DB이관_06_사원정보관련셋팅2]
 print 'ok - P_DB이관_06_사원정보관련셋팅2';

 exec P_DB이관_07_점포마스터순서_셋팅
 print 'ok - P_DB이관_07_점포마스터순서셋팅 - 최종완료';

 exec P_DB이관_07_점포마스터순서2_재셋팅
 print 'ok - P_DB이관_07_점포마스터순서_재셋팅 - 최종완료 ';

 exec P_DB이관_08_점포변경최종반영_현시점기준
 print 'ok - P_DB이관_08_점포변경최종반영_현시점기준';

 exec P_DB이관_08_01_보수교육처리
 print 'P_DB이관_08_01_보수교육처리';

/*
작업내용 : K-TAMS 실디비에서 점포정보 가져와서 셋팅하기
           - OG_DEPT (조직)
		   - OG_BRANCH_TEAMGROUP (팀)
		   - IS_ACCCOMPANY (점포 - 사업장)
		   HU_PERSON 에 인사정보 등록
 작성자 : ic,KIM
 작성일 : 2016.06.07
*/
 -- ###  일일 조직등록 시작 ###############################################
-- DROP PROC P_DB이관_01_점포_인사정보
