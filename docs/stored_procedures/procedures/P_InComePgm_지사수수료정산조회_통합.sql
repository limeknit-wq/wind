
/***************************************************************
-- 작성일	:	2016.02.25
-- 작성자	:	B.S.H
-- 설명		:	원수사별 총소득 내역 조회 

-- 변경이력	:	
-- 참고사항	: IS_ACCCOMPANY -> 점포마스터, HU_PERSON -> 사원마스터

-- PROC : EXEC [GaSysII]..[P_InComePgm_지사수수료정산조회_통합] '201510', 'ISR101', '0000000001', 'ADMIN'

-- Drop Proc P_InComePgm_지사수수료정산조회_통합
***************************************************************/

CREATE PROCEDURE [dbo].[P_InComePgm_지사수수료정산조회_통합]
  @업적년월     VARCHAR(6),
  @보험사코드	VARCHAR(10),
  @조직코드     VARCHAR(10),
  @작업자	    VARCHAR(10)	
AS  

SET QUOTED_IDENTIFIER ON    
SET NOCOUNT ON  

DECLARE 
  @보험사명	  AS NVARCHAR(30) = '',
  @SQL01      AS NVARCHAR(300) = ''

BEGIN

   --test용으로 임시로 생성함(※추후 삭제 해야 함)
   SET @작업자 = 'ADMIN'


   --원수사코드, 원수사명 설정
   ---------------------------------------------------------------------//START
   SET @보험사명 = (SELECT LTRIM(RTRIM(STR_RELATION10)) from SY_HRCODE WHERE CD_CODE <> '*' AND CL_CODE = 'IS01' AND CD_CODE = @보험사코드)
   ---------------------------------------------------------------------//END

   
   --신 PROC : EXEC [GaSysII]..[P_InComePgm_S_교보생명] '201510', 'A000001', 'ADMIN'
   SET @SQL01 = 'P_InComePgm_S_'+ @보험사명 + ' '''+@업적년월+''''+','+''''+@조직코드+''''+','+''''+@작업자+''''
		
   EXEC(@SQL01);
END



