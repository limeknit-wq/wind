
  

CREATE PROC [dbo].[P_SY_frameLogin_test]
/*========================================================*/
-- 작성일	:	2016.01.05
-- 작성자	:	KIC
-- 설명		:	로그인 사용자 정보 조회
-- 변경이력	:	
/*
	
 기존 :	exec [USP_Smart_login]	 'TESTER' , 'hPVkezLaRFzfQGqBfOe7Gg==', '', '' 

 declare @RESULT int, @RESULT_MSG varchar(200)   
 -- exec [USP_Smart_login]	 'TESTER' , 'hPVkezLaRFzfQGqBfOe7Gg==', '', '' 
 select @RESULT ,@RESULT_MSG


 -- 변경 
 exec P_SY_frameLogin 'ADMIN','1111' ,'3333','ddd'

 -- 접속로그...
 select * from SY_LOGIN_ACCESS_LOG where login_dt = '20160105'
*/

/*========================================================*/
 @ID_USER			AS	VARCHAR(15),	-- 사용자ID
 @NO_PASSWORD	    AS	VARCHAR(100),	-- 사용자PW 
 @ACCESS_IP			AS	VARCHAR(30) = '',    -- 접속자 IP (ACCESS LOG 용)
 @ACCESS_MAC		AS	VARCHAR(50) = '',     -- 접속자 MAC  
 @AutoLoginYN		AS	VARCHAR(1) = 'F',	-- 자동로그인여부(전체 새로고침할때 필요)
 @MOBILEYN          AS  varchar(1) = '',     -- M : 모바일로그인, 
 @MOBILEDEVICE      AS  VARCHAR(100) =''  -- 접속디바이스 정보 
AS

DECLARE @V_CD_COMPANY_TMP	AS VARCHAR(10),
        @V_COUNT			AS INT,
		@V_NO_PASSWORD		AS VARCHAR(100),
        @V_YN_USE			AS VARCHAR(1),
        @V_ID_USER			AS VARCHAR(10),
		@DT_PASSWORD        VARCHAR(8),  -- 비밀번호갱신일자
		@NO_PASSPERIOD      VARCHAR(8),  -- 비밀번호갱신주기
        @ERR_MSG            as varchar(100)
		 
BEGIN
SET QUOTED_IDENTIFIER ON
Set NOCOUNT on

  DECLARE @LOGIN_DT	 NVARCHAR(8) = convert(varchar(8),getdate(),112),
          @LOGIN_TM	 NVARCHAR(6) = replace(left(convert(varchar(12), getdate(),108),6),':','')
		   
			  	 
    SET @V_ID_USER = @ID_USER 
	
	IF UPPER(@ID_USER) = 'TESTER'
	BEGIN
		SET @ID_USER = 'ADMIN'		
	END  

	--ID존재여부 확인 
	SET	@V_COUNT = (SELECT TOP 1 COUNT(*) 
					FROM	SY_SYSUSER A
							INNER JOIN 사원마스터 B ON A.NO_EMP = B.사원코드 
					WHERE	ID_USER = @ID_USER)
	 
	      	 
	   
	IF @V_COUNT = 0
	BEGIN  
	    set @ERR_MSG = '존재하지 않는 ID입니다. '
		--EXEC dbo.USP_SY_Login_Access_Log_Save01 @LOGIN_DT,@LOGIN_TM, @ID_USER,@ACCESS_IP,@ACCESS_MAC,'F',@ERR_MSG
		Raiserror(@ERR_MSG,16, -1, '', '', '')
	    return -1 
	END
	
	--사용자 확인
	SELECT	@V_YN_USE		 = YN_USE         -- 사용여부
	     ,	@DT_PASSWORD     = DT_PASSWORD    -- 비밀번호갱신일자
		 ,  @NO_PASSPERIOD   = NO_PASSPERIOD  -- 비밀번호갱신주기	 
    FROM	SY_SYSUSER
	WHERE	ID_USER = @ID_USER
	  and   YN_ONE = 'T'  -- 대표권한으로...로그인...
	 
	   
	  	
	IF @V_YN_USE <> 'T'
	BEGIN  
	    set @ERR_MSG = '사용이 중지된 ID입니다.'
		--EXEC dbo.USP_SY_Login_Access_Log_Save01 @LOGIN_DT,@LOGIN_TM, @ID_USER,@ACCESS_IP,@ACCESS_MAC,'F',@ERR_MSG
		Raiserror(@ERR_MSG,16, -1, '', '', '')
	    return -1  
	END
		
  -- 비밀번호 ,체크
   IF(@AutoLoginYN = 'F') -- 자동 로그인일때는 체크 X
   BEGIN 
   		    if not exists( 
						select 'x' from SY_SYSUSER 
						where ID_USER = @ID_USER 
						  and NO_PASSWORD =  HASHBYTES('SHA2_512',@NO_PASSWORD)  
				) --비밀번호 틀린경우
			BEGIN

				--ERROR MSG 구분
				IF EXISTS(select 'x' from SY_SYSUSER where ID_USER = @ID_USER AND NO_LOGINERROR < 5)--비밀번호가 틀렸지만, 로그인실패횟수가 5회 미만인 경우
				BEGIN
					SET @ERR_MSG = 'LOGIN0003:비밀번호가 일치하지 않습니다. 
일일 5회 이상 틀릴시 비밀번호가 잠기게 됩니다.
재확인바랍니다.';
				END--END IF EXISTS
				ELSE IF EXISTS(select 'x' from SY_SYSUSER where ID_USER = @ID_USER AND NO_LOGINERROR >= 5)--비밀번호가 틀렸지만, 로그인실패횟수가 5회 이상인 경우
				BEGIN
					SET @ERR_MSG = 'LOGIN0002:일일 5회 이상 비밀번호 입력이 틀려 해당 계정은 잠기게 됩니다.';
				END --END ELSE IF EXISTS
				
				Raiserror(@ERR_MSG,16, -1, '', '', '');
				return -1;
			END  

		  --만료체크
		  ELSE if ( 
							(
							select 
								CASE 
									--비밀번호갱신일자와 현재일자와의 일수 > 비밀번호갱신주기 가 true 이면 만료
									WHEN DATEDIFF(dd,DT_PASSWORD,GETDATE()) > CONVERT(BIGINT,NO_PASSPERIOD) THEN 'T' ELSE 'F'
								END 
							from SY_SYSUSER 
							where ID_USER = @ID_USER
							  and NO_PASSWORD =  HASHBYTES('SHA2_512',@NO_PASSWORD)
							 ) = 'T'
						) 
			BEGIN
				set @ERR_MSG = 'LOGIN0001:해당 로그인 계정은 비밀번호가 만료되어 갱신이 필요합니다.'
				
				Raiserror(@ERR_MSG,16, 1, '', '', '')
				return -1  
			END
	END		
	
	-- 변경기간체크... 6개월단위..
	
	
	  
/*
   if not  exists( select 'x' from SY_LOGIN_ACCEPT_IP b
	               where yn_use = 'T'
	                 and replace(@ACCESS_IP,',','') between replace(b.ip_fr,'.','') and replace(b.ip_to,'.','')
      ) begin
	     SET @ERR_MSG = '지정된 IP가 아닙니다. 전산실에 문의하세요!'; 
		  --EXEC dbo.USP_SY_Login_Access_Log_Save01 @LOGIN_DT,@LOGIN_TM, @ID_USER,@ACCESS_IP,@ACCESS_MAC,'F',@ERR_MSG;
		 
		 Raiserror(@ERR_MSG,16, -1, '', '', '');
		 return -1;

	  end
*/

 
	
	 
/*========================================================*/ 
-- 설명		:	시스템 로그인 접속 정보 저장 
/*========================================================*/ 

  EXEC dbo.USP_SY_Login_Access_Log_Save01 @LOGIN_DT,@LOGIN_TM, @ID_USER,@ACCESS_IP,@ACCESS_MAC,'T','', @MOBILEYN, @MOBILEDEVICE
  exec P_출석관리 @ID_USER,@LOGIN_DT,0

	-- 사용자 정보조회  ///////////////////////////////////////////////////////////
	
	select 사원코드 as NO_EMP, 사원명 AS NM_KORNAME,  주민번호,점포코드 AS CD_DEPT,점포명 AS NM_DEPT,권한코드 AS CD_AUTHORITY,직책코드,
	       사원코드, 사원명,점포코드,점포명,권한코드,권한명,조직권한코드,조직권한명,조직권한레벨,직책,NM_JOBRES,재직여부,퇴직여부,
		   채널,채널명,본부,본부명,단축본부명,사업단,사업단명,지사,지사명,지점,지점명,팀,팀명,직상점포,점포코드01,점포명01,
		   점포코드02,점포명02,점포코드03,점포명03,점포코드04,점포명04,
		   휴대폰 ,
		   (select max(메뉴버전) from SY_프로그램버전관리 ) as 메뉴버전  ,
		   case when (select count(*) from SY_멀티조직권한관리V where 사원코드 = a.사원코드 ) > 0 then 'T' else 'F' end as 멀티권한여부 	       
	  from 사원마스터V a
	 where a.ID_USER = @ID_USER
	   

	/*
	-- 지점장일 경우 CD_COMPANY 값을 CD_DEPT를 기준으로 조회한다.
	SELECT @V_CD_COMPANY_TMP = CASE WHEN P.CD_JOBRES = 'E00' THEN (SELECT CD_COMPANY FROM OG_DEPT_MST WHERE CD_DEPT = P.CD_DEPT) ELSE P.CD_COMPANY END
	FROM HU_PERSON_MST P
	WHERE NO_EMP = @ID_USER;

	SELECT	@V_ID_USER AS NO_EMP
	,		SS.YN_ADMIN
	,		SS.CD_AUTHORITY                                                -- 권한코드
	,		dbo.UFN_GET_NMCODE('IS10', HP.CD_JOBRES)	AS NM_JOBRES       -- 권한명
	,		dbo.UFN_GET_NMCODE('IS09', HP.CD_JOBPOS)	AS NM_JOBPOS       -- 직책명	
	,		HP.NM_KORNAME
	,		DP.CD_DEPT	
	,		DP.NM_DEPT
	FROM	SY_SYSUSER SS
			--인사기본
			INNER JOIN HU_PERSON_MST HP
				ON SS.NO_EMP = HP.NO_EMP
			--소속사정보
			--LEFT OUTER JOIN IS_ACCCOMPANY AC
			--	ON	@V_CD_COMPANY_TMP = AC.CD_COMPANY
			--지점
			LEFT OUTER JOIN OG_DEPT_MST DP
				ON	HP.CD_DEPT = DP.CD_DEPT
	WHERE  SS.ID_USER = @ID_USER;
	*/
	 
END
 
