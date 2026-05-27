-- =============================================
-- Author:		S.H.J	
-- Create date: 2016.06.03
-- Description:	사용자관리 조회

-- exec P_SysUserList_사용자관리_조회 '','','','','F' -- 16630
-- exec P_SysUserList_사용자관리_조회 '0000000010','','','','F' -- 16630
-- =============================================
CREATE PROCEDURE [dbo].[P_SysUserList_사용자관리_조회]
 @지점		AS NVARCHAR(10)
,@사원코드	AS NVARCHAR(10)
,@아이디	AS NVARCHAR(15)
,@사원명	AS NVARCHAR(30)
,@퇴직여부	AS NVARCHAR(1)
 
AS
BEGIN
	
   SET NOCOUNT ON;
   
   if isnull(@지점,'') = '' set @지점 = '0000000000'
    
		   SELECT   CD.사업단명
		    ,       CD.본부명
		    , 	    CD.지점
			,		CD.지점명
			,		SS.ID_USER									-- 사용자ID
			,		SS.NO_EMP									-- 사원번호
			,		HM.사원명									-- 사용자명
			,		''					AS 부서					-- dbo.UFN_GET_NMCODE('IS08', HP.CD_DEPT)		AS NM_DEPT
			,		HM.직위코드									-- IS09
			,		HM.직책코드									-- IS10
			,		HM.입사일자
	
			,		SS.YN_ADMIN									-- 관리자유무

			,		SS.CD_AUTHORITY								-- 권한그룹(대표)
			,       SS.CD_ORG_AUTHORITY                         -- 조직권한그룹  -- SELECT * FROM SY_권한관리V 
			,       (select top 1 권한명 from SY_권한관리V where 권한코드 = SS.CD_AUTHORITY) as AuthName
			,       (select top 1 조직권한 from SY_권한관리V where 권한분류 = SS.CD_ORG_AUTHORITY) as AuthOrgName
			,       SS.CD_AUTHORITY2                            -- 권한2
			,       SS.CD_ORG_AUTHORITY2                        -- 조직권한2
			,       SS.CD_AUTHORITY3                            -- 권한3
			,       SS.CD_ORG_AUTHORITY3                        -- 조직권한3

			,		HM.퇴직여부			

			,		SS.NO_PASSWORD   	AS NO_PASSWORD			-- 패스워드(사용자입력)
			,		SS.NO_BFPASSWORD	AS NO_BFPASSWORD		-- 패스워드 확인(사용자입력)

			--,       DBO.UFN_복호화함수(SS.NO_PASSWORD,5897601) as  DescPWD -- 복호화된 비번
			,       SS.NO_PASSWORD as  DescPWD -- 복호화된 비번

			,		SS.YN_USE									-- 사용유무

			,		SS.NO_PASSWORD		AS NO_CRYP_PASSWORD		-- 비밀번호(암호화)
			,		SS.NO_PASSWORD   	AS NO_DECRYP_PASSWORD	-- 비밀번호확인(복호화)

			,		SS.DT_PASSWORD								-- 비밀번호갱신일자
			,		SS.NO_PASSPERIOD							-- 비밀번호 갱신주기		
			,       right(isnull(HM.주민번호,''),7) as 주민번호뒷자리 
			,       left(isnull(HM.주민번호,''),6) as 주민번호앞자리 
	        ,       IMSI_PWD

			FROM 	SY_SYSUSER SS
					LEFT OUTER JOIN	사원마스터V	HM	ON SS.NO_EMP = HM.사원코드 
													AND	ISNULL(HM.퇴직여부, 'F') LIKE @퇴직여부 +'%' 
													AND	HM.사원명	LIKE @사원명 + '%'	
					inner join F_ORG_TopDown_현시점(@지점) CD on HM.직상점포코드 = CD.점포코드  
					-- INNER JOIN		점포마스터	CD	ON HM.팀 = CD.점포코드
			
			WHERE	SS.ID_USER	LIKE @아이디 + '%'
			AND     SS.NO_EMP	LIKE @사원코드 + '%'
			AND		HM.사원명	LIKE '%'+ @사원명 + '%'
			and     SS.ID_USER not in ('ADMIN','130002')
			order by CD.순서3
	
	--AND		HM.지점		LIKE '0000000010' + '%'

END

