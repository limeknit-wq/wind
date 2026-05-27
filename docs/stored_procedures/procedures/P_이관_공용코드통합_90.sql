


/******************************************************************
   구전산(메가) --> 신전산 메가(MegaNet) 공용코드 이관 작업 - 통합

-- 수입수수료 등록화면 : 보험사별 원장테이블 생성 및 자료 이관

-- EXEC P_이관_공용코드통합_90 '200001', '201911';

-- 2019.12.24 백성흠

-- select top 10 * from MEGA.mega.dbo.공용코드
*******************************************************************/
CREATE PROC [dbo].[P_이관_공용코드통합_90]
  @시작년월   varchar(6)
 ,@종료년월   varchar(6)
AS
SET NOCOUNT ON;

BEGIN
   
   --1.[공용코드] 예외처리구분 자료 이관
   --------------------------------------------------------------------------------------------------//시작      
   --이관 완료 했으므로 주석처리
   --1.기존 자료 삭제   
   DELETE FROM SY_HRCODE WHERE CL_CODE = 'IS320' AND CD_CODE <> '*';

   --2.기존 자료 저장
   INSERT SY_HRCODE(CL_CODE, CD_CODE, NM_CODE, NM_REMARK, YN_USE, 
               STR_RELATION1, STR_RELATION2, STR_RELATION3, STR_RELATION4, STR_RELATION5,
			   STR_RELATION6, STR_RELATION7, STR_RELATION8, STR_RELATION9, STR_RELATION10, 
			   NUM_RELATION1, NUM_RELATION2, NUM_RELATION3, NUM_RELATION4, 
			   YN_SYSTEM, NO_SORT, 
			   NO_REGIST, DT_REGIST, NO_MODIST, DT_MODIFY)
   SELECT 'IS320' AS CL_CODE, 상세코드 AS CD_CODE, LTRIM(RTRIM(상세명칭)) AS NM_CODE, LTRIM(RTRIM(비고)) AS NM_REMARK, 'T' AS YN_USE, 
          LTRIM(RTRIM(구분1)) AS STR_RELATION1, LTRIM(RTRIM(구분2)) AS STR_RELATION2, LTRIM(RTRIM(구분3)) AS STR_RELATION3, LTRIM(RTRIM(구분4)) AS STR_RELATION4, LTRIM(RTRIM(구분5)) AS STR_RELATION5,
		  LTRIM(RTRIM(구분6)) AS STR_RELATION6, '' AS NSTR_RELATION7, '' AS NSTR_RELATION8, '' AS NSTR_RELATION9, '' AS NSTR_RELATION10, 
		  0 AS NNUM_RELATION1, 0 AS NUM_RELATION2, 0 AS NUM_RELATION3, 0 AS NUM_RELATION4, 
		  NULL AS YN_SYSTEM, 0 AS NO_SORT, 
		  등록자 AS NO_REGIST, 시스템일자 AS DT_REGIST,  등록자 AS NO_MODIST, 시스템일자 AS DT_MODIFY
    FROM MEGA.mega.dbo.공용코드
	WHERE 대표코드 = '00020'   --예외처리구분
	-- 77건
   
   -- update statistics SY_HRCODE;   
   --------------------------------------------------------------------------------------------------//끝 
END

/*

CREATE NONCLUSTERED INDEX [IX_증번관리_사용인보험사] ON [dbo].[증번관리]
(
	[사용인코드] ASC,
	[보험사코드] ASC
)WITH (PAD_INDEX = ON, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90) ON [PRIMARY]
GO


*/
