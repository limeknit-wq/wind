
CREATE PROC [dbo].[P_SY_문자발송처리]
/*========================================================*/
-- 작성일	:	2016.06.23
-- 작성자	:	IC,KIM
-- 설명		:	문자전송 , 구분값에 따라, 기본 문자발송외 처리작업...
-- 변경이력	:	  
/*========================================================*/
 @수신자			AS	NVARCHAR(2000)	    -- 수신자  @NUM_LIST			
,@발신자			AS	NVARCHAR(200)	    -- 발신자  @CALLBACK				
,@발송메시지		AS	NVARCHAR(200)	    -- 메세지  @SMS_MSG
,@발송사원코드			AS	NVARCHAR(50)	-- @NO_EMP

 --- 추가항목, 처리업무에 맞게..아래에 추가할것.
,@구분              AS  NVARCHAR(2)         -- 처리구분(처리메뉴)  01:비밀번호초기화, 02:인사자료?,  03:기념일?,04:기타..,05:  계속추가할것...
,@일련번호			AS	BIGINT = 0          -- 전송대상 일련번호
,@처리번호          AS  NVARCHAR(20) = ''   -- 처리작업용 번호...
AS

BEGIN
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON

	--문자전송
	INSERT INTO SDK_SMS_SEND   -- ktams_sms.dbo.SDK_SMS_SEND : 나중에 SMS서버로 변경할것...
			(	[USER_ID]
			,	[SUBJECT]
			,	SMS_MSG
			,	CALLBACK_URL
			,	NOW_DATE
			,	SCHEDULE_TYPE
			,	SEND_DATE
			,	CALLBACK
			,	DEST_INFO
			,	CDR_ID
			)   
	VALUES	(	'OOGA'
			,	@발송사원코드
			,	@발송메시지
			,	''  
			,	CONVERT(CHAR(8), GETDATE(), 112) + REPLACE(CONVERT(CHAR(8),GETDATE(), 108), ':', '') 
			,	0
			,	CONVERT(CHAR(8), GETDATE(), 112) + REPLACE(CONVERT(CHAR(8),GETDATE(), 108), ':', '')
			,	@발신자
			,	@수신자
			,	''
			)
	; 
  
	--문자전송 결과 처리 @GBN 별로 처리
	-- @GBN = '01' : 비밀번호 재발급...
	IF @구분 ='01' BEGIN  
			UPDATE 사원_비밀번호재발급
			   SET 문자발송여부	= 'T'
			 WHERE 일련번호 = @일련번호
	END

	 
END

