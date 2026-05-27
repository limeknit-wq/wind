-- =============================================
-- Author:		S.H.J
-- Create date: 2016.06.07
-- Description:	비밀번호 재발급 신청

-- drop proc P_PassWordLossRequestPgm_비밀번호재발급_신청

-- 2016.11.07  이은희사원 요청
-- 문자전송 없이 바로 화면에서 팝업으로 비밀번호 초기화 알려주기 
-- 2016.12.20 박종규 차장님 기존 TAMS 방식으로 변경

-- EXEC [P_PassWordLossRequestPgm_비밀번호재발급_저장] 'I',NULL,'20160902','207896','0000000268','120008','윤세현','0000000268','F','01032536564',NULL,'B','ADMIN',NULL,NULL,'d8MLCGyGBfGEK+8VbiObzECj3CHpfddeIPfwiu8apH0=','207896'
-- =============================================
CREATE PROCEDURE [dbo].[P_PassWordLossRequestPgm_비밀번호재발급_저장]
@MOD				AS NVARCHAR(2)
, @일련번호			AS BIGINT
, @신청일자			AS NVARCHAR(8)
, @본사승인         as varchar(2)
, @신청자_사원코드	AS NVARCHAR(10)
, @신청자_점포코드	AS NVARCHAR(10)
, @분실자_사원코드	AS NVARCHAR(10)
, @분실자_사원명	AS NVARCHAR(30)
, @분실자_점포코드	AS NVARCHAR(10)
, @분실자_재직여부	AS NVARCHAR(1)
, @회신연락처		AS NVARCHAR(20)

, @등록수정사번		AS NVARCHAR(10)

AS

DECLARE @비밀번호 VARCHAR(100);
declare @PRE_비밀번호 varchar(50)


-- select * from 사원_비밀번호재발급

BEGIN

	SET NOCOUNT ON;

	IF @MOD = 'I' begin
	   if exists(select 1 from 사원_비밀번호재발급 where 일련번호 = @일련번호 )
	      set @MOD = 'U';
	end


	select @분실자_점포코드 = 직상점포코드 from 사원마스터v where 사원코드 = @분실자_사원코드


	IF @MOD = 'I'
		BEGIN
			 INSERT INTO	사원_비밀번호재발급( 
									  신청일자
                                    , 본사승인
									, 신청자_사원코드
									, 신청자_점포코드
									, 분실자_사원코드
									, 분실자_사원명
									, 분실자_점포코드
									, 분실자_재직여부
									, 회신연락처
								
									, 등록사원코드
									, 등록일자
									, 수정사원코드
									, 수정일자
									) 
			
							VALUES ( 		
									  @신청일자
                                    , @본사승인 
									, @신청자_사원코드
									, @신청자_점포코드
									, @분실자_사원코드
									, @분실자_사원명
									, @분실자_점포코드
									, @분실자_재직여부
									, @회신연락처
			
									, @등록수정사번
									, GETDATE()
									, @등록수정사번
									, GETDATE()
									)
           END
	
	 IF @MOD = 'U'
	    BEGIN
		  
		  select @비밀번호 = right(주민번호,7) from 사원마스터 where 사원코드 = @분실자_사원코드
		  select @PRE_비밀번호 = NO_PASSWORD from SY_SYSUSER where no_emp =@분실자_사원코드

		  IF @본사승인 ='B' BEGIN
				-- 비밀번호 초기화
				UPDATE	SY_SYSUSER$$
		
				SET		--NO_BFPASSWORD$$	= @비밀번호 -- dbo.UFN_암호화함수(dbo.UFN_복호화함수(NO_PASSWORD,5897601),5897701) 
						--, NO_PASSWORD$$	= @비밀번호  -- dbo.UFN_암호화함수(@비밀번호,5897601)  
						  NO_BFPASSWORD	= @PRE_비밀번호 -- dbo.UFN_암호화함수(dbo.UFN_복호화함수(NO_PASSWORD,5897601),5897701) 
						, NO_PASSWORD	= @비밀번호 
				WHERE	ID_USER			= @분실자_사원코드
				AND		NO_EMP			= @분실자_사원코드 
           END
			-- 상태값변경..
			update 사원_비밀번호재발급
			   set 본사승인 = @본사승인 
			 where 일련번호 = @일련번호 


		END 
		--SET @비밀번호 = (select dbo.UFN_복호화함수(NO_PASSWORD,5897601) 복호화된비번 FROM SY_SYSUSER where id_user= @분실자_사원코드)
 
 /*
       --문자메세지 이력 저장(SMS)
		INSERT INTO dbo.SC_TRAN 
					( TR_SENDDATE	-- 메시지를 전송할 시간, 미래 시간을 넣으면 예약 발송됨..
					, TR_SENDSTAT	-- 발송상태(0:발송대기, 1:결과수신대기, 2:결과수신완료)
					, TR_MSGTYPE	-- 문자전송 형태 (0:일반메시지, 1:콜백 URL메시지, 2: 국제SMS, 3: PUSH)
					, TR_PHONE		-- 수신할 핸드폰 번호 (수신번호)
					, TR_CALLBACK	-- 송신자 전화번호(발신번호)
					, TR_MSG		-- 전송할 메시지
					, TR_ETC1
				
					) 
		VALUES		( GETDATE()
					, '0'			-- 발송상태(0:발송대기, 1:결과수신대기, 2:결과수신완료)
					, '0'			-- 문자전송 형태 (0:일반메시지, 1:콜백 URL메시지, 2: 국제SMS, 3: PUSH)
					, @회신연락처	-- 수신할 핸드폰 번호 (수신번호)
					, '15887855'		-- 송신자 전화번호(발신번호)
					, 'KTAMS 비밀번호는 "'+@비밀번호+'" 입니다.'		--'여기에 SMS 발신 내용을 쓰면 됩니다 크기는 VARCHAR(160) .'
					, 'ADMIN'		-- 송신자 사원코드
					);
*/
									 
/* 
		-- 비밀번호 변경
		UPDATE	SY_SYSUSER$$
		
		SET		NO_BFPASSWORD$$	=  dbo.UFN_암호화함수(dbo.UFN_복호화함수(NO_PASSWORD,5897601),5897701) 
				, NO_PASSWORD$$	= dbo.UFN_암호화함수(@비밀번호,5897601)  

		WHERE	ID_USER			= @분실자_사원코드
		AND		NO_EMP			= @분실자_사원코드*/
	 
		
	IF @MOD = 'D'
		BEGIN
			DELETE FROM 사원_비밀번호재발급
			WHERE		일련번호		= @일련번호
		END

END

