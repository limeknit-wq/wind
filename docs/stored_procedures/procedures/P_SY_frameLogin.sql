
  

CREATE PROC [dbo].[P_SY_frameLogin]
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
 exec P_SY_frameLogin '001451','001451' ,'3333','ddd','F'
 
 exec P_SY_frameLogin 'admin','metlife' ,'3333','ddd'

 -- 접속로그...
 select * from SY_LOGIN_ACCESS_LOG where login_dt = '20160105'
*/

-- exec P_SY_frameLogin N'001367',NULL,NULL,NULL,N'T'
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
        @ERR_MSG            as varchar(300)
		 
BEGIN
SET QUOTED_IDENTIFIER ON
Set NOCOUNT on

  DECLARE @LOGIN_DT	 NVARCHAR(8) = convert(varchar(8),getdate(),112),
          @LOGIN_TM	 NVARCHAR(6) = replace(left(convert(varchar(12), getdate(),108),6),':','')
		   
			  	 
    SET @V_ID_USER = @ID_USER 
	
	IF UPPER(@ID_USER) = 'admin'
	BEGIN
		SET @ID_USER = 'ADMIN'		
	END  
	/*
	if (@ID_USER <> 'ADMIN')
	BEGIN  
	    set @ERR_MSG = '서버 점검중입니다.  내일아침 7시부터 사용가능합니다. '
		--EXEC dbo.USP_SY_Login_Access_Log_Save01 @LOGIN_DT,@LOGIN_TM, @ID_USER,@ACCESS_IP,@ACCESS_MAC,'F',@ERR_MSG
		Raiserror(@ERR_MSG,16, -1, '', '', '')
	    return -1 
	END
	*/

	--ID존재여부 확인 
	SET	@V_COUNT = (SELECT TOP 1 COUNT(*) 
					FROM	SY_SYSUSER A(nolock)
							INNER JOIN 사원마스터 B(nolock) ON A.NO_EMP = B.사원코드 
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
    FROM	SY_SYSUSER(nolock)
	WHERE	ID_USER = @ID_USER
	  and   YN_ONE = 'T'  -- 대표권한으로...로그인...
	 
	IF NOT EXISTS( 
					SELECT	'X' 
					FROM	사원_해촉자관리 (NOLOCK)
					WHERE	사원코드 = @ID_USER 
					AND		(사업단_처리상태 = '03' OR 본사_처리상태 = '01') -- HU261 : 01 = 신청, 02 = 사업단승인, 03 = 사업단반려 -- HU262 : 01 = 본사반려, 02 = 본사승인
	) --비밀번호 틀린경우
	BEGIN
		IF EXISTS( 
					SELECT	'X' 
					FROM	사원_해촉자관리 (NOLOCK)
					WHERE	사원코드 = @ID_USER 
					AND		(해촉구분 = '01' OR 해촉구분 = '02' OR 해촉구분 = '03') -- HU260 : 01 = 영업사원퇴사, 02 = 임직원퇴사, 03 = 임직원퇴사+협회말소
		) --비밀번호 틀린경우
		BEGIN
			SET @ERR_MSG = '해당 로그인 계정은 퇴사진행 계정이라 로그인이 불가능합니다.'
			
			RAISERROR(@ERR_MSG,16, 1, '', '', '')
			RETURN -1
		END   
	END

    -- 2024.06.03 유정목 추가 : 사원마스터 해촉/퇴직 구분 추가
    IF EXISTS(
                SELECT  'X'
                FROM    사원마스터 (NOLOCK)
                WHERE   사원코드 = @ID_USER
                AND     (재직구분 = '002' OR 재직구분 = '101')
				-- 2026.01.30 김범진 추가 : 메가솔로몬, 메가광주 사업단 합병으로 인한 퇴사 사원 예외사원 강제 로그인 요청
				AND		사원코드 NOT IN ('M050003','M050490','M000097','M000114','M000101','M000200')
    ) -- 해촉/퇴사된 경우
    BEGIN  
	    set @ERR_MSG = '사용이 중지된 ID입니다.'
		--EXEC dbo.USP_SY_Login_Access_Log_Save01 @LOGIN_DT,@LOGIN_TM, @ID_USER,@ACCESS_IP,@ACCESS_MAC,'F',@ERR_MSG
		Raiserror(@ERR_MSG,16, -1, '', '', '')
	    return -1  
	END

	IF @V_YN_USE <> 'T' AND	@ID_USER NOT IN ('M050003','M050490','M000097','M000114','M000101','M000200')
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
						select	'x' from SY_SYSUSER(nolock)
						where	ID_USER = @ID_USER 
						and		NO_PASSWORD =  HASHBYTES('SHA2_512',@NO_PASSWORD)  
						 -- and IMSI_PWD = @NO_PASSWORD
		) --비밀번호 틀린경우
		BEGIN
			--ERROR MSG 구분
			IF EXISTS(select 'x' from SY_SYSUSER(nolock) where ID_USER = @ID_USER AND ISNULL(NO_LOGINERROR,0) < 5) -- 20230424 정성욱과장요청으로 로직변경 AND ISNULL(NO_LOGINERROR,0) < 5) --비밀번호가 틀렸지만, 로그인실패횟수가 5회 미만인 경우
																												   -- 20230904 로직변경 AND ISNULL(NO_LOGINERROR,0) > 0) -- 기존 로직 (20230904 이전)
			BEGIN
				
				declare @오류횟수 int = 0;

				set @오류횟수 = isnull((select NO_LOGINERROR from SY_SYSUSER(nolock) where ID_USER = @ID_USER),0);

				--SET @ERR_MSG = 'LOGIN0003:비밀번호가 일치하지 않습니다. 일일 5회 이상 틀릴시 비밀번호가 잠기게 됩니다.재확인바랍니다.';
				set @ERR_MSG = '비밀번호가 일치하지 않습니다. 비밀번호는 대소문자가 구분되오니 확인 바랍니다.'+char(13)
							   +'5회 이상 틀릴시 비밀번호가 잠기게 됩니다.'+char(13)
							   +'현재 '+convert(varchar(1),@오류횟수)+'회 비밀번호오류, 재확인바랍니다.';

			END--END IF EXISTS
			ELSE IF EXISTS(select 'x' from SY_SYSUSER(nolock) where ID_USER = @ID_USER AND ISNULL(NO_LOGINERROR,0) >= 5)--비밀번호가 틀렸지만, 로그인실패횟수가 5회 이상인 경우
			BEGIN
				SET @ERR_MSG = 'LOGIN0002:5회 이상 비밀번호 입력이 틀려 해당 계정이 잠깁니다.';
			END --END ELSE IF EXISTS
			
			Raiserror(@ERR_MSG,16, -1, '', '', '');
			return -1;
		END  
		  
		  --최초 로그인시 초기 비밀번호(Met!주민번호뒷7자리) 변경.	
		/*  ELSE IF EXISTS(
					select 'x'
					from SY_SYSUSER SY
					LEFT OUTER JOIN 사원마스터 HU ON SY.ID_USER = HU.사원코드
					where ID_USER = @ID_USER
					  and NO_PASSWORD =  HASHBYTES('SHA2_512',@NO_PASSWORD)  
					  AND @NO_PASSWORD = 'Mega!'+SUBSTRING(HU.주민번호,7,13)
		  )
		  BEGIN
				SET @ERR_MSG = 'LOGIN0004:초기 비밀번호 변경을 해야 로그인이 가능합니다.';
				Raiserror(@ERR_MSG,16, -1, '', '', '');
				return -1;
		  END
		  */
		  --만료체크
		ELSE
		BEGIN
			if( 
					(
						select 
							CASE 
								--비밀번호갱신일자와 현재일자와의 일수 > 비밀번호갱신주기 가 true 이면 만료
								WHEN DATEDIFF(dd,DT_PASSWORD,GETDATE()) > CONVERT(BIGINT,NO_PASSPERIOD) THEN 'T' ELSE 'F'
							END 
						from	SY_SYSUSER (nolock)
						where	ID_USER = @ID_USER
						and		NO_PASSWORD =  HASHBYTES('SHA2_512',@NO_PASSWORD)
						 -- and IMSI_PWD = @NO_PASSWORD
					) = 'T'
			) 
			BEGIN
				set @ERR_MSG = 'LOGIN0001:해당 로그인 계정은 비밀번호가 만료되어 갱신이 필요합니다.'
			
				Raiserror(@ERR_MSG,16, 1, '', '', '')
				return -1 
			END
			-- select NO_LOGINERROR from SY_SYSUSER(nolock) where ID_USER = '130003'
			-- update SY_SYSUSER set NO_LOGINERROR = 5 where ID_USER = '130003'
			
			IF EXISTS(select 'x' from SY_SYSUSER(nolock) where ID_USER = @ID_USER AND ISNULL(NO_LOGINERROR,0) >= 5)
			BEGIN
				SET @ERR_MSG = 'LOGIN0002:5회 이상 비밀번호 입력이 틀려 해당 로그인 계정은 잠겼습니다.';
		
				Raiserror(@ERR_MSG,16, -1, '', '', '');
				return -1 
			END --END else IF EXISTS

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

	select a.사원코드 as NO_EMP
			, a.사원명 AS NM_KORNAME
			, a.주민번호
			, a.점포코드 AS CD_DEPT
			, 점포명 AS NM_DEPT
			, a.권한코드 AS CD_AUTHORITY
			, a.직책코드
	        , a.사원코드
			, a.사원명
			, a.점포코드
			, a.점포명
			, a.권한코드
			, a.권한명

			, a.조직권한코드
			, a.조직권한명
			, a.조직권한레벨
			, a.직책
			, a.NM_JOBRES
			, a.재직여부
			, a.퇴직여부
			
		   -- 채널,채널명,
		   , a.사업단
		   , a.사업단명
		   , a.본부
		   , a.본부명
		   , a.단축본부명--지사,지사명,
		   , a.지점
		   , a.지점명
		   , a.센터
		   , a.센터명
		   , a.팀
		   , a.팀명
		   , a.직상점포
		   /*, a.점포코드01
		   , a.점포명01
		   , a.점포코드02
		   , a.점포명02
		   , a.점포코드03
		   , a.점포명03
		   , a.점포코드04
		   , a.점포명04
		   */
		   , '' 점포코드01
		   , '' 점포명01
		   , '' 점포코드02
		   , '' 점포명02
		   , '' 점포코드03
		   , '' 점포명03
		   , '' 점포코드04
		   , '' 점포명04

		   , a.휴대폰 
		   , a.직급명_new
		   , (select max(메뉴버전) from SY_프로그램버전관리(nolock) ) as 메뉴버전

		   -- 멀티권한 체크
		     ,case when (select count(*) from SY_멀티권한V (nolock) where 사원코드 = a.사원코드 ) > 0 then 'T' else 'F' end as 멀티권한여부
		     ,case when exists (select 1 from SY_멀티권한V (nolock) where 사원코드 = a.사원코드 and 조직권한구분 ='01') then 'T' else 'F' end as 멀티권한_사업단
             ,case when exists (select 1 from SY_멀티권한V (nolock) where 사원코드 = a.사원코드 and 조직권한구분 ='02') then 'T' else 'F' end as 멀티권한_본부
		     ,case when exists (select 1 from SY_멀티권한V (nolock) where 사원코드 = a.사원코드 and 조직권한구분 ='04') then 'T' else 'F' end as 멀티권한_지점
		     ,case when exists (select 1 from SY_멀티권한V (nolock) where 사원코드 = a.사원코드 and 조직권한구분 ='05') then 'T' else 'F' end as 멀티권한_센터
		     ,case when exists (select 1 from SY_멀티권한V (nolock) where 사원코드 = a.사원코드 and 조직권한구분 ='06') then 'T' else 'F' end as 멀티권한_팀

		   ,a.사원구분
		   ,'' as DashBoard_권한
		   ,a.재직구분명
		   , CASE WHEN	ISNULL(D.생보협회등록일자,'') = '' AND ISNULL(D.손보협회등록일자,'') = ''  --둘다빈값
				  THEN	'N'
				  WHEN	(ISNULL(D.생보협회등록일자,'') <> '' AND ISNULL(D.생보협회말소일자,'') <> '')-- AND D.생보협회말소일자 < CONVERT(VARCHAR(8),GETDATE(),112))
				  		AND 
				  		(ISNULL(D.손보협회등록일자,'') <> '' AND ISNULL(D.손보협회말소일자,'') <> '')-- AND D.손보협회말소일자 < CONVERT(VARCHAR(8),GETDATE(),112))-- 말소일자 존재 / 현재날짜기준 말소됐으면 N
				  THEN	'N'
				  ELSE	'Y'
			END AS 협회등록상태_현재일자기준NO
		  , convert(varchar(6),dateadd(m,-1,getdate()),112) as 전월 
	  from 사원마스터V a(nolock)
	  left outer join 사원_상세2	d with(nolock) on a.사원코드 = d.사원코드
	  where a.ID_USER = @ID_USER
	 
END
  
