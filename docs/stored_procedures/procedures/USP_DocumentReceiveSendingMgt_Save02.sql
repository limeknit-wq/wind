/****** Object:  StoredProcedure [dbo].[USP_DocumentReceiveSendingMgt_Save02]    Script Date: 2016-02-17 오후 5:45:47 ******/

/*========================================================*/
-- 작성일	:	2015.01.19
-- 작성자	:	OH.J.S 
-- 설명		:	문서수발대장 - 저장(문서발신부)
-- 변경이력	:	
/*========================================================*/
-- USP_DocumentReceiveSendingMgt_Save02 '2016',NULL,'02021','02','02','01','20160201','0000000209','120006','홍길동','01','0','0',0,'0','0','N','000','120006'
-- select top 3 * from ET_DOCUMENT_SENDING order by dt_regist desc

CREATE PROC [dbo].[USP_DocumentReceiveSendingMgt_Save02]
 @SND_YEAR			AS	NVARCHAR(4)
,@SEQ_NUM			AS	NVARCHAR(5)
,@DOC_NUMBER		AS	NVARCHAR(10)
,@CLASS_DOC1		AS	NVARCHAR(1)
,@CLASS_DOC2		AS	NVARCHAR(2)
,@CLASS_DOC3		AS	NVARCHAR(2)
,@SND_DATE			AS	NVARCHAR(8)
,@SND_CD_DEPT		AS	NVARCHAR(10)
,@SND_NO_EMP		AS	NVARCHAR(10)
,@SND_NM_KORNAME	AS	NVARCHAR(30)
,@DOC_TYPE			AS	NVARCHAR(10)
,@RLT_ORGAN			AS	NVARCHAR(50)
,@DOC_TITLE			AS	NVARCHAR(100)
,@ATTACH_CNT		AS	SMALLINT
,@APT_NAME			AS	NVARCHAR(30)
,@APT_DATE			AS	NVARCHAR(8)
,@YN_CONFIRM		AS	NVARCHAR(1)
,@ETC_MEMO			AS	NVARCHAR(50)
,@NO_REGIST			AS	NVARCHAR(10)

AS

BEGIN

 SET NOCOUNT ON;
-- 대칭키 오픈 후 암호화 저장방법 및 복호화 방법
--OPEN SYMMETRIC KEY SSN_Key
--DECRYPTION BY CERTIFICATE JuminNum;


	BEGIN
	 
		IF NOT EXISTS	(
						SELECT	1
						FROM	ET_DOCUMENT_SENDING
						WHERE	SND_YEAR = @SND_YEAR
						)
			SET	@SEQ_NUM = '00001';
		ELSE
			--신규 문서번호 생성
			SELECT	@SEQ_NUM	= DBO.UFN_LPAD('',5-LEN(CAST(ISNULL(CAST(CAST(MAX(SEQ_NUM) AS NUMERIC(5)) + 1 AS NVARCHAR(5)), '0') AS NUMERIC(10)) + 1),'0')
								+ CAST(CAST(MAX(SEQ_NUM) AS NUMERIC(5)) + 1 AS NVARCHAR(5))
			FROM	ET_DOCUMENT_SENDING
			WHERE	SND_YEAR = @SND_YEAR
			;
			 

		--신규등록
		INSERT INTO ET_DOCUMENT_SENDING
				(	SND_YEAR
				,	SEQ_NUM

				,	DOC_NUMBER
				,	CLASS_DOC1
				,	CLASS_DOC2
				,	CLASS_DOC3
				,	SND_DATE
				,	SND_CD_DEPT
				,	SND_NO_EMP
				,	SND_NM_KORNAME
				,	DOC_TYPE
				,	RLT_ORGAN
				,	DOC_TITLE
				,	ATTACH_CNT
				,	APT_NAME
				,	APT_DATE
				,	YN_CONFIRM
				,	ETC_MEMO
				
				,	NO_REGIST
				,	DT_REGIST
				,	NO_MODIFY
				,	DT_MODIFY
				)
		VALUES	(	@SND_YEAR
				,	@SEQ_NUM
				,	@DOC_NUMBER
				,	@CLASS_DOC1
				,	@CLASS_DOC2
				,	@CLASS_DOC3
				,	@SND_DATE
				,	@SND_CD_DEPT
				,	@SND_NO_EMP
				,	@SND_NM_KORNAME
				,	@DOC_TYPE
				,	@RLT_ORGAN
				,	@DOC_TITLE
				,	@ATTACH_CNT
				,	@APT_NAME
				,	@APT_DATE
				,	@YN_CONFIRM
				,	@ETC_MEMO

				,	@NO_REGIST
				,	GETDATE()
				,	@NO_REGIST
				,	GETDATE()
				)
		;
	END

END

