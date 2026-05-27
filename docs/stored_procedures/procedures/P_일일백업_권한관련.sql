 
 /*
 
 일일 백업작업
 -- 최장 10일간 
 1.권한별 메뉴
 2.사용자별메뉴
 3.사용자관리
 */

CREATE proc [dbo].[P_일일백업_권한관련]
  @작업일 varchar(8)=''
as

set nocount on;

-- 0.temp db log 줄이기
 
 --dbcc shrinkfile (templog,1) 

  
-- 1. 권한별 메뉴...
-- 10일 이전자료 삭제.
delete from SY_GROUP_MNU_BACKUP where BACKUP_DATE < convert(varchar(8),dateadd(d,-10,getdate()),112)

INSERT INTO SY_GROUP_MNU_BACKUP(
  CD_AUTHORITY
, CD_PROGRAM
, YN_USE
, BTN_SAVE
, BTN_NEW
, BTN_DEL
, BTN_VIEW
, BTN_PRT
, BTN_EXCEL
, BTN_YN_01
, BTN_YN_02
, BTN_YN_03
, BTN_YN_04
, BTN_YN_05
, BTN_YN_06
, BTN_YN_07
, BTN_YN_08
, BTN_YN_09
, BTN_YN_10
, BTN_YN_11
, BTN_YN_12
, BTN_YN_13
, BTN_YN_14
, BTN_YN_15
, BTN_YN_16
, BTN_YN_17
, BTN_YN_18
, BTN_YN_19
, BTN_YN_20
, REG_NOEMP
, REG_DATE
, EDT_NOEMP
, EDT_DATE
)
SELECT * FROM SY_GROUP_MNU a
 where not exists(select 1 from SY_GROUP_MNU_BACKUP where BACKUP_DATE = convert(varchar(8),getdate(),112))

  
-- 2. 사원별 메뉴 


-- 10일전 자료 삭제
delete from SY_USER_MNU_BACKUP where BACKUP_DATE < convert(varchar(8),dateadd(d,-10,getdate()),112)

INSERT INTO SY_USER_MNU_BACKUP(
  NO_EMP
, CD_PROGRAM
, YN_USE
, YN_MNU
, BTN_SAVE
, BTN_NEW
, BTN_DEL
, BTN_VIEW
, BTN_PRT
, BTN_EXCEL
, BTN_YN_01
, BTN_YN_02
, BTN_YN_03
, BTN_YN_04
, BTN_YN_05
, BTN_YN_06
, BTN_YN_07
, BTN_YN_08
, BTN_YN_09
, BTN_YN_10
, BTN_YN_11
, BTN_YN_12
, BTN_YN_13
, BTN_YN_14
, BTN_YN_15
, BTN_YN_16
, BTN_YN_17
, BTN_YN_18
, BTN_YN_19
, BTN_YN_20
, MNU_MEMO
, REG_NOEMP
, REG_DATE
, EDT_NOEMP
, EDT_DATE
)
SELECT * FROM SY_USER_MNU a
 where not exists(select 1 from SY_USER_MNU_BACKUP where BACKUP_DATE = convert(varchar(8),getdate(),112))

  
-- 3. 권한테이블

delete from SY_SYSUSER_BACKUP where BACKUP_DATE < convert(varchar(8),dateadd(d,-20,getdate()),112)

 insert into SY_SYSUSER_BACKUP( 
 ID_USER
, NO_EMP
, NO_PASSWORD
, NO_BFPASSWORD
, DT_PASSWORD
, NO_PASSPERIOD
, CD_AUTHORITY
, CD_ORG_AUTHORITY
, CD_AUTHORITY2
, CD_ORG_AUTHORITY2
, CD_AUTHORITY3
, CD_ORG_AUTHORITY3
, YN_ADMIN
, YN_USE
, YN_ONE
, NO_REGIST
, DT_REGIST
, NO_MODIST
, DT_MODIFY
)
 SELECT * FROM SY_SYSUSER a
 where not exists(select 1 from SY_SYSUSER_BACKUP where BACKUP_DATE = convert(varchar(8),getdate(),112))
   
