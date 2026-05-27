

/***************************************************************
-- 작성일	:	2016.02.25
-- 작성자	:	B.S.H
-- 설명		:	원수사별 총소득 내역 조회 

-- 변경이력	:	
-- 참고사항	: IS_ACCCOMPANY -> 점포마스터, HU_PERSON -> 사원마스터

-- PROC : EXEC P_InComePgm_S_지사수수료정산조회_통합_팀별 '201712','ISR108','0000000008','','ADMIN','00'

-- Drop Proc P_InComePgm_S_지사수수료정산조회_통합_팀별
***************************************************************/

CREATE PROCEDURE [dbo].[P_InComePgm_S_지사수수료정산조회_통합_팀별]
  @업적년월     VARCHAR(6),
  @보험사코드	VARCHAR(10),
  @조직코드     VARCHAR(10),  --조직(본부,지사,지점,팀)
  @사원코드		VARCHAR(10),  --조회 사원
  @작업자	    VARCHAR(10),  --작업자
  @작업자권한	VARCHAR(10)	  --작업자의 권한
AS  

SET QUOTED_IDENTIFIER ON    
SET NOCOUNT ON  

DECLARE 
  @점포레벨   AS NVARCHAR(2)   = '',   --지점 -> 점포레벨 : 5, 팀 -> 점포레벨 : 6
  @보험사명	  AS NVARCHAR(30)  = '',
  @SQL01      AS NVARCHAR(300) = '',
  @SP명       AS NVARCHAR(100) = ''

BEGIN

   --원수사코드, 원수사명 설정
   ---------------------------------------------------------------------//START
   SET @보험사명 = (SELECT LTRIM(RTRIM(STR_RELATION10)) from SY_HRCODE WHERE CD_CODE <> '*' AND CL_CODE = 'IS01' AND CD_CODE = @보험사코드)
   ---------------------------------------------------------------------//END

   SELECT @SP명 = 'P_InComePgm_S_팀별_'+ @보험사명 ;

   IF EXISTS(SELECT 'X' FROM sysobjects WHERE type = 'P' and name = @SP명)
   BEGIN
        --조회하고자 하는 조직코드의 레벨을 찾는다.(지점 -> 점포레벨 : 5, 팀 -> 점포레벨 : 6)
		SELECT @점포레벨 = CONVERT(VARCHAR(2),레벨) FROM F_ORG_TopDown_과거시점조직연동(@조직코드, @업적년월) WHERE lvl = 0;
           
        --신 PROC : EXEC [GaSysII]..[P_InComePgm_S_팀별_교보생명] '201610', '0000000001', '5','', 'ADMIN'
        SET @SQL01 = 'P_InComePgm_S_팀별_'+ @보험사명 + ' '''+@업적년월+''''+','+''''+@조직코드+''''+','+''''+@점포레벨+''''+','+''''+@사원코드+''''+','+''''+@작업자+''''+','+''''+@작업자권한+''''
		
        EXEC(@SQL01);
    END
    ELSE
    BEGIN
    	RAISERROR('해당 보험사에 대한 로직이 없습니다...',16, 1, '', '', '')
    	RETURN
    END
END






