

  

CREATE PROC [dbo].[P_SY_frameLogin_로그인실패카운트_저장]
/*========================================================*/
-- 작성일	:	2019.05.07
-- 작성자	:	Y.H.Y
-- 설명		:	로그인 실패횟수 update 처리(5회 이상 실패시 계정 lock)
-- 변경이력	:	


/*========================================================*/
 @ID_USER			AS	VARCHAR(15),	-- 사용자ID
 @NO_PASSWORD	    AS	VARCHAR(100),	-- 사용자PW 
 @ACCESS_IP			AS	VARCHAR(30) = '',    -- 접속자 IP (ACCESS LOG 용)
 @ACCESS_MAC		AS	VARCHAR(50) = '',     -- 접속자 MAC  
 @AutoLoginYN		AS	VARCHAR(1) = 'F',	-- 자동로그인여부(전체 새로고침할때 필요)
 @MOBILEYN          AS  varchar(1) = '',     -- M : 모바일로그인, 
 @MOBILEDEVICE      AS  VARCHAR(100) =''  -- 접속디바이스 정보 
AS

DECLARE @TODAY	AS VARCHAR(8)
        
		 
BEGIN
SET QUOTED_IDENTIFIER ON
Set NOCOUNT on

	BEGIN
		IF(@AutoLoginYN = 'F') -- 자동 로그인일때는 체크 X
		BEGIN 
			if not exists( 
					select 'x' from SY_SYSUSER (nolock)
					where ID_USER = @ID_USER 
						and NO_PASSWORD =  HASHBYTES('SHA2_512',@NO_PASSWORD)  
			) --비밀번호 틀린경우
			BEGIN
				if exists( 
					select 'x' from SY_SYSUSER  (nolock)
					where ID_USER = @ID_USER 
						--and ISNULL(NO_LOGINERROR,0) <= 5 
				) --에러 실패횟수가 5번 이상으로 잠긴 경우에는 더이상 에러실패횟수를 초기화 또는 +1 카운트 진행하지 않는다. 
				  --임시비밀번호 발급 팝업창에서 진행을 한다.
				BEGIN		
				UPDATE A  -- 에러로그 카운트...
				SET NO_LOGINERROR = CASE 
										--5월1일 로그인 2번 실패 후 5월 2일 로그인 실패시 1으로 초기화 후 COUNT진행.
										WHEN (NO_LOGINERROR_DATE != convert(varchar(8),getdate(),112)) THEN 1 ELSE ISNULL(NO_LOGINERROR,0)+1
									END,
					NO_LOGINERROR_DATE = convert(varchar(8),getdate(),112)
				FROM SY_SYSUSER$$ A
				WHERE 	ID_USER = @ID_USER
				END
			END

			if exists( 
					select 'x' from SY_SYSUSER (nolock)
					where ID_USER = @ID_USER 
						and NO_PASSWORD =  HASHBYTES('SHA2_512',@NO_PASSWORD)  
                        and ISNULL(NO_LOGINERROR,0) < 5 
			)--로그인 성공인 경우 암호화 설정처리 안된 비밀번호(IMSI_PWD) update 처리.
			BEGIN
			UPDATE A  -- 에러로그 카운트...
			SET IMSI_PWD = @NO_PASSWORD
				,NO_LOGINERROR = 0
			FROM SY_SYSUSER$$ A
			WHERE 	ID_USER = @ID_USER
			END
		END
	END
END 




