


CREATE PROC [dbo].[USP_SY_Login_Access_Log_Save01]
/*========================================================*/
-- 작성일	:	2012.07.02
-- 작성자	:	OH.J.S
-- 설명		:	시스템 로그인 접속 정보 저장
-- 변경이력	:	
/*========================================================*/
 @LOGIN_DT		AS	NVARCHAR(8)
,@LOGIN_TM		AS	NVARCHAR(6)
,@ID_USER		AS	NVARCHAR(10)
,@ACCESS_IP		AS	NVARCHAR(30)
,@ACCESS_MAC    as  nvarchar(50)
,@LOGINYN       AS  NVARCHAR(1)
,@ERRORMSG      AS  NVARCHAR(50)
 ,@MOBILEYN      AS  VARCHAR(1)     -- M : 모바일로그인,
 ,@MOBILEDEVICE  AS  VARCHAR(100)   -- 접속디바이스 정보 (안드로이드, 아이폰 ?)
AS
DECLARE	@NO_EMP		AS	NVARCHAR(10) =''
,		@CD_DEPT	AS	NVARCHAR(10) =''
;

BEGIN
SET QUOTED_IDENTIFIER ON
Set NOCOUNT on
 
	SELECT	@NO_EMP		= HU.사원코드
	,		@CD_DEPT	= HU.점포코드
	FROM	SY_SYSUSER AS SY (NOLOCK)
	LEFT OUTER JOIN 
            사원마스터 AS HU (NOLOCK)
    ON	    SY.NO_EMP = HU.사원코드
	WHERE	ID_USER = @ID_USER;
 
	-- 신규 등록한다.
	INSERT INTO SY_LOGIN_ACCESS_LOG
			(	LOGIN_DT
			,	LOGIN_TM
			,	ID_USER
			,	NO_EMP
			,	CD_DEPT
			,   LOGINYN
			,   MOBILEYN
			,   MOBILEDEVICE
			,   ERRORMSG
			,	ACCESS_IP
			,   ACCESS_MAC
			,	DT_REGIST
			)
	VALUES	(	@LOGIN_DT
			,	@LOGIN_TM
			,	@ID_USER
			,	@NO_EMP
			,	@CD_DEPT
			,   @LOGINYN
		    ,   @MOBILEYN   -- 모바일로그인여부
			,   @MOBILEDEVICE  -- 안드로이드 / 아이폰 ?
			,   @ERRORMSG
			,	@ACCESS_IP
            ,   @ACCESS_MAC
			,	GETDATE()
			)
	;

END


