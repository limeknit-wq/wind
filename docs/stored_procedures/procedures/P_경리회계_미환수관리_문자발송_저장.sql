









-- =============================================
-- Author:		Y.H.Y
-- Create date: 2019.06.05
-- Description:	경리회계 미환수관리 문자발송 저장
-- 참고사항   : 발송일자와 현재일자와 동일시 문자발송됨.

-- =============================================
CREATE PROCEDURE [dbo].[P_경리회계_미환수관리_문자발송_저장]
@MOD					AS VARCHAR(1)
, @사원코드				AS VARCHAR(10)
, @일련번호				AS BIGINT
, @발송일자				AS VARCHAR(8)
, @수신번호				AS VARCHAR(100)
, @발신번호				AS VARCHAR(16)
, @발송내용				AS VARCHAR(500)


AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	IF @MOD = 'I'
	BEGIN
		INSERT INTO MZFTSENDTRAN ( 
			SN, 
			SENDER_KEY, 
			CHANNEL, 
			SND_TYPE, 
			PHONE_NUM, 
			SMS_SND_NUM,
			SND_MSG, 
			REQ_DTM,
			REQ_DEPT_CD,
			REQ_USR_ID,
			SMS_SND_YN,
			TRAN_STS
			) VALUES ( 
			@사원코드+'_'+format(getdate(),'yyyyMMddHHmmsss'),  -- SN 
			'2be03054cd6f6a7cb56e04a81f64613a2a1c68b9',  -- SENDER_KEY 
			'C',  -- CHANNEL (채널) : [C: 친구톡] 
			'R',  -- SND_TYPE (친구톡 발송방식) : [P: Push(기본값), R: Realtime] 
			@수신번호,  -- PHONE_NUM (수신자휴대폰번호) 
			@발신번호,  -- SMS_SND_NUM (발신자휴대폰번호) , 친구톡 실패시 우회발송될 발신번호
			@발송내용, -- SND_MSG (발송메시지) 
			convert(varchar(8), getdate(), 112) + replace(convert(varchar(8), getdate(), 108), ':', ''),  -- REQ_DTM (발송요청일시) 
			'',
			@사원코드,
			'Y',
			'1'
		)
		
		INSERT INTO 
			Pay_미환수_문자발송
		( 
			사원코드, 발송일자, 수신번호, 발신번호, 발송내용, 발송시간
		) VALUES (
			@사원코드, @발송일자, @수신번호, @발신번호, @발송내용, GETDATE()
		)

	END--END IF @MOD = 'I'

	IF @MOD = 'U'
	BEGIN
		UPDATE 
			Pay_미환수_문자발송
		SET 
			발송일자   = @발송일자
			, 수신번호 = @수신번호
			, 발송내용 = @발송내용
			, 발송시간 = GETDATE()
		WHERE 일련번호 = @일련번호

	END--END IF @MOD = 'U'

	IF @MOD = 'D'
	BEGIN

		DELETE 
			Pay_미환수_문자발송 
		WHERE 일련번호 = @일련번호

		
	END--END IF @MOD = 'D'
   
   SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END

