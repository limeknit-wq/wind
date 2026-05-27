-- =============================================
-- Author:		 
-- Create date: 2016.06.03
-- Description:	사용자관리_저장

-- select * from SY_SYSUSER
-- =============================================
CREATE PROCEDURE [dbo].[P_SysUserList_사용자관리_저장]
 
 @ID_USER         		AS     NVARCHAR(15)
,@NO_EMP          		AS     NVARCHAR(10) 
,@NO_PASSWORD           AS     VARCHAR(100)
,@CD_AUTHORITY    		AS     NVARCHAR(10)  -- 권한그룹(대표)
,@CD_ORG_AUTHORITY      AS     NVARCHAR(10)  -- 조직권한그룹(대표)
,@CD_AUTHORITY2         AS     NVARCHAR(10)  -- 권한2
,@CD_ORG_AUTHORITY2     AS     NVARCHAR(10)  -- 조직권한2
,@CD_AUTHORITY3         AS     NVARCHAR(10)  -- 권한3
,@CD_ORG_AUTHORITY3     AS     NVARCHAR(10)  -- 조직권한3

,@YN_ADMIN        		AS     NVARCHAR(1)
,@YN_USE          		AS     NVARCHAR(1)

,@NO_REGIST       		AS     NVARCHAR(10)

AS
BEGIN
  
	SET NOCOUNT ON;

	IF EXISTS	(	SELECT	NO_EMP
					FROM	SY_SYSUSER
					WHERE	NO_EMP = @NO_EMP
				)
		BEGIN
			UPDATE	SY_SYSUSER$$ 
			SET		ID_USER			=	@ID_USER 		           
			       , NO_BFPASSWORD = (select top 1 NO_PASSWORD from SY_SYSUSER$$ where	ID_USER = @ID_USER) -- dbo.UFN_암호화함수(@NO_BFPASSWORD,5897601)  -- 이전비밀번호
				   , NO_PASSWORD 	= HASHBYTES('SHA2_512',@NO_PASSWORD)
				   , IMSI_PWD       = @NO_PASSWORD
		    ,		CD_AUTHORITY      = @CD_AUTHORITY		 -- 권한그룹(대표)
	        ,       CD_ORG_AUTHORITY  = @CD_ORG_AUTHORITY    -- 조직권한그룹
	        ,       CD_AUTHORITY2     = @CD_AUTHORITY2       -- 권한2
	        ,       CD_ORG_AUTHORITY2 = @CD_ORG_AUTHORITY2   -- 조직권한2
	        ,       CD_AUTHORITY3     = @CD_AUTHORITY3       -- 권한3
	        ,       CD_ORG_AUTHORITY3 = @CD_ORG_AUTHORITY3   -- 조직권한3 

			,		YN_ADMIN		=	@YN_ADMIN
			,		YN_USE			=	@YN_USE
			,		NO_MODIST		=	@NO_REGIST
			,		DT_MODIFY		=	GETDATE()
			WHERE	NO_EMP = @NO_EMP
			;

			/* 2020.06.12 손혜진 주석처리 : 백지수 과장 요청 - 소속조직레벨과 권한레벨이 안맞을 수 있음, 사업단에서 관리할 사항
			-- 2020.06.09 손혜진추가 : 권한보다 상위 조직인 경우 해당 하위 조직 전체가 조회 가능해지는 문제로 강등처리
			-- 1. 권한은 팀레벨, 소속은 지점이상 => 강제로 FC 로 강등.------------------
			 -- select a2.CD_AUTHORITY, a2.CD_ORG_AUTHORITY ,a.*
			update a2 
			  set  CD_AUTHORITY= '00090' , CD_ORG_AUTHORITY = '99'
			from 사원마스터v a
			 inner join SY_SYSUSER$$ a2 on a.사원코드 = a2.ID_USER
			 inner join 점포마스터v b on a.직상점포코드 = b.점포코드 
			where a.권한코드 in ('00060','00061','00062','00063')  -- 팀레벨
			  and b.점포레벨 < 6  -- 지점이상인 경우...
			  and a.사원코드 = @NO_EMP


			-- 2. 권한은 센터레벨, 소속은 지점이상 => 강제로 FC 로 강등. --------------
			 -- select a2.CD_AUTHORITY, a2.CD_ORG_AUTHORITY 
			 update a2 
				set  CD_AUTHORITY= '00090' , CD_ORG_AUTHORITY = '99'
			   from 사원마스터v a
				 inner join SY_SYSUSER$$ a2 on a.사원코드 = a2.ID_USER
				 inner join 점포마스터v b on a.직상점포코드 = b.점포코드 
			 where a.권한코드 in ('00050','00051','00052','00053')  -- 센터레벨
			   and b.점포레벨 < 5  -- 지점이상인 경우...
			   and a.사원코드 = @NO_EMP

  
			 -- 3. 권한은 지점레벨, 소속은 본부이상 => 강제로 FC 로 강등.--------------
			 -- select a2.CD_AUTHORITY, a2.CD_ORG_AUTHORITY ,a.*
				update a2 
				   set  CD_AUTHORITY= '00090' , CD_ORG_AUTHORITY = '99'
			   from 사원마스터v a
				 inner join SY_SYSUSER$$ a2 on a.사원코드 = a2.ID_USER
				 inner join 점포마스터v b on a.직상점포코드 = b.점포코드 
				where a.권한코드 in ('00040','00041','00042','00043')  -- 지점레벨
				  and b.점포레벨 < 4  -- 지점이상인 경우...
				  and a.사원코드 = @NO_EMP
			  -- 지점스탭이라 놔둠...M430309 : 송미숙 , 지점스텝
			  */
		END
		/*
		ELSE BEGIN

		  INSERT INTO	SY_SYSUSER$$
						(	ID_USER
						,	NO_EMP
						--,	NO_PASSWORD
						--,	NO_BFPASSWORD
						,	DT_PASSWORD
						,	NO_PASSPERIOD

						,	CD_AUTHORITY
						,   CD_ORG_AUTHORITY
						,	CD_AUTHORITY2
						,   CD_ORG_AUTHORITY2
						,	CD_AUTHORITY3
						,   CD_ORG_AUTHORITY3

						,	YN_ADMIN
						,	YN_USE
						,	NO_REGIST
						,	DT_REGIST
						,	NO_MODIST
						,	DT_MODIFY
						)
				VALUES	(	@ID_USER
						,	@NO_EMP
						--,	@NO_PASSWORD
						--,	@NO_PASSWORD
						,	CONVERT(NVARCHAR(8), getDate(), 112)
						,	'90'
						,	@CD_AUTHORITY
						,   @CD_ORG_AUTHORITY
						,	@CD_AUTHORITY2
						,   @CD_ORG_AUTHORITY2
						,	@CD_AUTHORITY3
						,   @CD_ORG_AUTHORITY3
						,	@YN_ADMIN
						,	@YN_USE
						,	@NO_REGIST
						,	getDate()
						,	@NO_REGIST
						,	getDate()
						)

              -- 비번 반영...암호화형태로,
			  update a 
				set no_password$$ =  dbo.UFN_암호화함수(right(b.주민번호,7),5897601) 
			   from SY_SYSUSER$$ a, 사원마스터 b
			  where  isnull(b.주민번호,'') <> ''
				and a.no_emp = b.사원코드 
				and a.ID_USER = @ID_USER

		END
		*/
END

