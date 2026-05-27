

CREATE PROC [dbo].[USP_DocumentReceiveSendingMgt_Save01]
/*========================================================*/
-- 작성일	:	2014.09.03
-- 작성자	:	OH.J.S 
-- 설명		:	문서수발대장 - 저장
-- 변경이력	:	
/*========================================================*/

 @APT_DATE			AS	NVARCHAR(8)
,@APT_CD_DEPT		AS	NVARCHAR(10)
,@APT_NO_EMP		AS	NVARCHAR(10)
,@APT_NM_KORNAME	AS	NVARCHAR(30)
,@DOC_TYPE			AS	NVARCHAR(10)
,@DOC_NUMBER		AS	NVARCHAR(20)
,@RLT_ORGAN			AS	NVARCHAR(50)
,@DOC_TITLE			AS	NVARCHAR(100)
,@ATTACH_CNT		AS	SMALLINT
,@RCV_NO_EMP		AS	NVARCHAR(10)
,@RCV_NM_KORNAME	AS	NVARCHAR(30)
,@RCV_DATE			AS	NVARCHAR(8)
,@YN_CONFIRM		AS	NVARCHAR(1)
,@KEEP_CD_DEPT		AS	NVARCHAR(10)
,@ETC_MEMO			AS	NVARCHAR(50)
,@NO_REGIST			AS	NVARCHAR(10)
AS

BEGIN
SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON;
-- 대칭키 오픈 후 암호화 저장방법 및 복호화 방법
OPEN SYMMETRIC KEY SSN_Key
DECRYPTION BY CERTIFICATE JuminNum;


	
	BEGIN
		INSERT INTO ET_DOCUMENT_RECEIVE
				(	APT_DATE
				,	APT_CD_DEPT
				,	APT_NO_EMP
				,	APT_NM_KORNAME
				,	DOC_TYPE
				,	DOC_NUMBER
				,	RLT_ORGAN
				,	DOC_TITLE
				,	ATTACH_CNT
				,	RCV_NO_EMP
				,	RCV_NM_KORNAME
				,	RCV_DATE
				,	YN_CONFIRM
				,	KEEP_CD_DEPT
				,	ETC_MEMO
				
				,	NO_REGIST
				,	DT_REGIST
				,	NO_MODIFY
				,	DT_MODIFY
				)
		VALUES	(	@APT_DATE
				,	@APT_CD_DEPT
				,	@APT_NO_EMP
				,	@APT_NM_KORNAME
				,	@DOC_TYPE
				,	@DOC_NUMBER
				,	@RLT_ORGAN
				,	@DOC_TITLE
				,	@ATTACH_CNT
				,	@RCV_NO_EMP
				,	@RCV_NM_KORNAME
				,	@RCV_DATE
				,	@YN_CONFIRM
				,	@KEEP_CD_DEPT
				,	@ETC_MEMO

				,	@NO_REGIST
				,	GETDATE()
				,	@NO_REGIST
				,	GETDATE()
				)
		;
	END

	

END

