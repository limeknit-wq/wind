  

CREATE PROC [dbo].[P_SY_frameLogin_GNX]
/*========================================================*/
-- 작성일	:	2019.05.24
-- 작성자	:	KIC
-- 설명		:	지넥슨, 상품비교 관련, 로그인 사용자 정보 조회
-- 변경이력	:	
/*
	 
 -- 변경 
 exec P_SY_frameLogin '001451','001451' ,'3333','ddd','F'
 
 exec P_SY_frameLogin_GNX 'admin' ,'metlife1'

 -- 접속로그...
 select * from SY_LOGIN_ACCESS_LOG where login_dt = '20160105'
*/

/*========================================================*/
 @ID_USER			AS	VARCHAR(15),	-- 사용자ID
 @NO_PASSWORD	    AS	VARCHAR(100) 	-- 사용자PW  
AS

DECLARE @V_CD_COMPANY_TMP	AS VARCHAR(10),
        @V_COUNT			AS INT,
		@V_NO_PASSWORD		AS VARCHAR(100),
        @V_YN_USE			AS VARCHAR(1),
        @V_ID_USER			AS VARCHAR(10),
		@DT_PASSWORD        VARCHAR(8),  -- 비밀번호갱신일자
		@NO_PASSPERIOD      VARCHAR(8),  -- 비밀번호갱신주기
        @ERR_MSG            as varchar(150)
		 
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
		Raiserror(@ERR_MSG,16, -1, '', '', '')
	    return -1  
	END
		


  -- 비밀번호 ,체크 
   		    if not exists( 
						select 'x' from SY_SYSUSER 
						where ID_USER = @ID_USER 
						  and NO_PASSWORD =  HASHBYTES('SHA2_512',@NO_PASSWORD)   
				) --비밀번호 틀린경우
			BEGIN
			  
				set @ERR_MSG = 'LOGIN0001: 해당 로그인 계정은 아이디와 비밀번호 맞지 않습니다 !.'
				
				Raiserror(@ERR_MSG,16, 1, '', '', '')
				return -1  
	    	END
	 		
	 
	 
/*========================================================*/ 
-- 설명		:	시스템 로그인 접속 정보 저장 
/*========================================================*/ 

  EXEC dbo.USP_SY_Login_Access_Log_Save01 @LOGIN_DT,@LOGIN_TM, @ID_USER,'','','T','', 'G', '' 

	-- 사용자 정보조회  ///////////////////////////////////////////////////////////
	
	select 사원코드 as NO_EMP, 사원명 AS NM_KORNAME 
	  from 사원마스터V a
	 where a.ID_USER = @ID_USER
	   
 
	 
END
 
