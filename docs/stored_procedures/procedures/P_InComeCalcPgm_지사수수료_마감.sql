
/***************************************************************/
-- 작성일	:	2016.02.25
-- 작성자	:	B.S.H
-- 설명		:	수입수수료 정산 조회 -> 소득정산 자료 마감

-- 변경이력	:	
-- 참고사항	: IS_ACCCOMPANY -> 점포마스터, HU_PERSON -> 사원마스터

-- PROC : EXEC [GaSysII]..[P_InComeCalcPgm_지사수수료_마감] '201510', 'AAKG', 'ISR101', 'BATCH', 'ADMIN'
-- Drop Proc P_InComeCalcPgm_지사수수료_마감
/***************************************************************/

CREATE PROC [dbo].[P_InComeCalcPgm_지사수수료_마감]
   @업적년월		AS	VARCHAR(10)
  ,@점포코드		AS	VARCHAR(10)
  ,@보험사코드		AS	VARCHAR(10)
  ,@작업구분        AS  VARCHAR(10)  --작업구분(BATCH:일괄마감-정산되는 소속사코드 일괄반영, MANUAL:개별마감-하나의 소속사코드만 반영)
  ,@작업자			AS	VARCHAR(10)			
AS
SET NOCOUNT ON 

BEGIN

    IF (@작업구분 = 'BATCH')  --BATCH:일괄마감-정산되는 소속사코드 일괄반영
	    BEGIN

		  if not exists(select 'x' from SY_마감관리_지사수수료_정산마감 where 업적년월 = @업적년월 ) 
		  begin      
			 insert into SY_마감관리_지사수수료_정산마감(업적년월,보험사코드,건별마감,수수료정산,수수료정산_지사오픈,등록사원코드,등록일자,수정사원코드,수정일자)
			 select @업적년월, cd_code,'X','F','F',@작업자,GETDATE() ,@작업자,GETDATE() from SY_HRCODE where CL_CODE ='IS01' and cd_code <> '*' and yn_use ='T'
		  end
		  else
		  begin
				   update a 
					  set 수수료정산			= 'T',
						  수정사원코드			= @작업자 ,
						  수정일자				= GETDATE()
					 from SY_마감관리_지사수수료_정산마감 a
					where 업적년월			= @업적년월
					  and 보험사코드		= @보험사코드 

				   
		  end
		
		
	    END
	
END







