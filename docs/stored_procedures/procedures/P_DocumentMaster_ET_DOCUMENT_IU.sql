-- =============================================
-- Author:		S.H.J
-- Create date: 2016.03.04
-- Description:	문서수발대장 추가 수정
-- drop PROCEDURE P_DocumentMaster_ET_DOCUMENT_IU
-- sp_tablespec ET_DOCUMENT_SENDING
-- =============================================
 

-- select * from ET_DOCUMENT_RECEIVE 
CREATE PROCEDURE [dbo].[P_DocumentMaster_ET_DOCUMENT_IU]
 @TabGbn					AS	NVARCHAR(1)				-- 탭구분
,@MOD						AS  NVARCHAR(1)				-- I, U
,@SEQNO					AS	BIGINT					--	순서

,@APT_DATE				AS	NVARCHAR(8)				--	접수부 접수일자, 발신부 접수일자
,@APT_CD_DEPT			AS	NVARCHAR(10)			--	접수부 소속
,@APT_NO_EMP			AS	NVARCHAR(10)			--	접수부 사번
,@APT_NM_KORNAME		AS	NVARCHAR(30)			--	접수부 성명
,@DOC_TYPE				AS	NVARCHAR(10)			--	접수부 형태, 발신부 형태
,@DOC_NUMBER			AS	NVARCHAR(20)			--	접수부 문서번호, 발신부 문서번호, 내부 문서번호 
,@RLT_ORGAN				AS	NVARCHAR(50)			--	접수부 관계기관, 발신부 관계기관
,@DOC_TITLE				AS	NVARCHAR(100)			--	접수부 제목, 발신부 제목, 내부 제목
,@ATTACH_CNT			AS	SMALLINT				--	접수부 첨부, 발신부 첨부, 내부 첨부
,@RCV_NO_EMP			AS	NVARCHAR(10)			--	접수부 수령인 사번
,@RCV_NM_KORNAME		AS	NVARCHAR(30)			--	접수부 수령인 성명
,@RCV_DATE				AS	NVARCHAR(8)				--	접수부 수령인 수령일자
,@YN_CONFIRM			AS	NVARCHAR(1)				--	접수부 확인,발신부 확인, 내부 확인 
,@KEEP_CD_DEPT			AS	NVARCHAR(10)			--	접수부 최종보관부서
,@ETC_MEMO				AS	NVARCHAR(50)			--	접수부 비고,발신부 비고, 내부 비고

,@NO_EMP					AS	NVARCHAR(10)			--  등록자, 수정자 사번

,@SND_YEAR				AS	NVARCHAR(4)				--  발신부 발신년도
,@SEQ_NUM				AS	NVARCHAR(5)				--	발신부 순서 
,@CLASS_DOC1			AS	NVARCHAR(3)				--	발신부 1차분류
,@CLASS_DOC2			AS	NVARCHAR(3)				--	발신부 2차분류
,@CLASS_DOC3			AS	NVARCHAR(10)				--	발신부 3차분류
,@APT_NAME				AS	NVARCHAR(30)			--	발신부 접수 성명
,@SND_DATE				AS	NVARCHAR(8)	
,@SND_CD_DEPT			AS	NVARCHAR(10)	
,@SND_NO_EMP			AS	NVARCHAR(10)	
,@SND_NM_KORNAME	AS	NVARCHAR(30)	

,@DRF_DATE				AS	NVARCHAR(8)				--	내부 기안일자
,@DRF_CD_DEPT			AS	NVARCHAR(10)			--  내부 소속
,@DRF_NO_EMP			AS	NVARCHAR(10)			--	내부 사번
,@DRF_NM_KORNAME		AS	NVARCHAR(30)			--	내부 성명
,@APP_NO_EMP			AS	NVARCHAR(10)			--	내부	최종결재자 사번
,@APP_NM_KORNAME		AS	NVARCHAR(30)			--	내부 최종결재자 성명
,@APP_DATE				AS	NVARCHAR(8)				--	내부 최종결재자 결제일자
,@KEEP_BRANCH			AS	NVARCHAR(50)			--	내부 최종보관부서

 

AS
BEGIN		
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	set @SEQNO = isnull(@SEQNO,0)

	IF @TabGbn = '0'	-- 문서 수발 접수부
		IF NOT EXISTS	(
						SELECT	1
						FROM	ET_DOCUMENT_RECEIVE
						WHERE	APT_DATE	=	@APT_DATE
            			AND		SEQNO		=	@SEQNO
						)
			INSERT INTO ET_DOCUMENT_RECEIVE( 
                		 APT_DATE, APT_CD_DEPT, APT_NO_EMP, APT_NM_KORNAME, DOC_TYPE, DOC_NUMBER, RLT_ORGAN
						, DOC_TITLE, ATTACH_CNT, RCV_NO_EMP, RCV_NM_KORNAME, RCV_DATE, YN_CONFIRM
						, KEEP_CD_DEPT, ETC_MEMO, NO_REGIST, NO_MODIFY)
				 VALUES ( 
						@APT_DATE, @APT_CD_DEPT, @APT_NO_EMP, @APT_NM_KORNAME, @DOC_TYPE, @DOC_NUMBER , @RLT_ORGAN	
						, @DOC_TITLE, @ATTACH_CNT, @RCV_NO_EMP, @RCV_NM_KORNAME, @RCV_DATE, @YN_CONFIRM
						, @KEEP_CD_DEPT, @ETC_MEMO, @NO_EMP, @NO_EMP)
	
		 ELSE
			UPDATE	ET_DOCUMENT_RECEIVE
			   SET	DOC_TYPE			=	@DOC_TYPE
            		, DOC_NUMBER		=	@DOC_NUMBER
            		, RLT_ORGAN			=	@RLT_ORGAN
            		, DOC_TITLE			=	@DOC_TITLE
					, ATTACH_CNT		=	@ATTACH_CNT
					, RCV_NO_EMP		=	@RCV_NO_EMP
					, RCV_NM_KORNAME	=	@RCV_NM_KORNAME
					, RCV_DATE			=	@RCV_DATE
					, YN_CONFIRM		=	@YN_CONFIRM
					, KEEP_CD_DEPT		=	@KEEP_CD_DEPT
					, ETC_MEMO			=	@ETC_MEMO
					, NO_MODIFY			=	@NO_EMP
					, DT_MODIFY			=	GETDATE()
			 WHERE  APT_DATE			=	@APT_DATE
		   	 AND	SEQNO				=	@SEQNO


	IF @TabGbn = '1'	-- 문서 수발 발신부
		BEGIN
			IF @MOD = 'I'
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
							,	right(@CLASS_DOC3,2)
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

							,	@NO_EMP
							,	GETDATE()
							,	@NO_EMP
							,	GETDATE()
							)		
					END
									
			IF @MOD = 'U'	
				BEGIN		
					UPDATE	ET_DOCUMENT_SENDING
					SET		DOC_NUMBER		= @DOC_NUMBER
							, CLASS_DOC1	= @CLASS_DOC1
							, CLASS_DOC2	= @CLASS_DOC2
							, CLASS_DOC3	= right(@CLASS_DOC3,2)
							, DOC_TYPE		= @DOC_TYPE
							, RLT_ORGAN		= @RLT_ORGAN
							, DOC_TITLE		= @DOC_TITLE
							, ATTACH_CNT	= @ATTACH_CNT
							, APT_NAME		= @APT_NAME
							, APT_DATE		= @APT_DATE
							, YN_CONFIRM	= @YN_CONFIRM
							, ETC_MEMO		= @ETC_MEMO
							, NO_MODIFY		= @NO_EMP
							, DT_MODIFY		= GETDATE()
					WHERE	SND_YEAR		= @SND_YEAR
							AND SEQ_NUM		= @SEQ_NUM
				END
		END

	IF @TabGbn = '2'	-- 내부 결재문서
		IF NOT EXISTS	(
						SELECT	1
						FROM	ET_DOCUMENT_DRAFT
						WHERE	DRF_DATE		= @DRF_DATE
						AND		SEQNO			= @SEQNO
						)
			INSERT INTO ET_DOCUMENT_DRAFT( 
						 DRF_DATE, DRF_CD_DEPT, DRF_NO_EMP, DRF_NM_KORNAME, DOC_NUMBER, DOC_TITLE
						, ATTACH_CNT, APP_NO_EMP, APP_NM_KORNAME, APP_DATE, YN_CONFIRM, KEEP_BRANCH
						, ETC_MEMO, NO_REGIST, NO_MODIFY) 
				 VALUES ( 
						 @DRF_DATE
						,@DRF_CD_DEPT
						,@DRF_NO_EMP
						,@DRF_NM_KORNAME
						,@DOC_NUMBER
						,@DOC_TITLE
						,@ATTACH_CNT
						,@APP_NO_EMP
						,@APP_NM_KORNAME
						,@APP_DATE
						,@YN_CONFIRM
						,@KEEP_BRANCH
						,@ETC_MEMO
						,@NO_EMP
						,@NO_EMP
					 )
	
		 ELSE
				UPDATE	ET_DOCUMENT_DRAFT
				SET		DOC_NUMBER			= @DOC_NUMBER
						, DOC_TITLE			= @DOC_TITLE
						, ATTACH_CNT		= @ATTACH_CNT
						, APP_NO_EMP		= @APP_NO_EMP
						, APP_NM_KORNAME	= @APP_NM_KORNAME
						, APP_DATE			= @APP_DATE
						, YN_CONFIRM		= @YN_CONFIRM
						, KEEP_BRANCH		= @KEEP_BRANCH
						, ETC_MEMO			= @ETC_MEMO
						, NO_MODIFY			= @NO_EMP
						, DT_MODIFY			= GETDATE()

				WHERE	DRF_DATE			= @DRF_DATE
						AND SEQNO			= @SEQNO

		   
		 		
END

