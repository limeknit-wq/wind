/*
 -- 메뉴별 권한 부여자 체크
 -- IC,Kim
 -- 2016.11.02
*/

CREATE proc [dbo].[P_SysLoginUserList_메뉴권한부여]
 @메뉴코드   varchar(10) = ''
 as
  set nocount on;


select b.NM_PROGRAM 메뉴명,'' 사원코드, '권한그룹' 사원명, '' as 사업단명,c.권한명,
       case when a.YN_USE='1' then 'o' else 'x' end 사용여부,
	   case when a.BTN_SAVE='1' then 'o' else 'x' end 저장,
	   case when a.BTN_VIEW='1' then 'o' else 'x' end 조회,
	   case when a.BTN_NEW='1' then 'o' else 'x' end 신규,
	   case when a.BTN_DEL='1' then 'o' else 'x' end 삭제,
	   case when a.BTN_YN_01='1' then 'o' else 'x' end BTN_YN_01,
	   b.BTN_NAM_01,
	   case when a.BTN_YN_02='1' then 'o' else 'x' end BTN_YN_02,
	   b.BTN_NAM_02,
	   case when a.BTN_YN_03='1' then 'o' else 'x' end BTN_YN_03,
	   b.BTN_NAM_03,
	   case when a.BTN_YN_04='1' then 'o' else 'x' end BTN_YN_04,
	   b.BTN_NAM_04,
	   case when a.BTN_YN_05='1' then 'o' else 'x' end BTN_YN_05,
	   b.BTN_NAM_05,
	   case when a.BTN_YN_06='1' then 'o' else 'x' end BTN_YN_06,
	   b.BTN_NAM_06,
	   case when a.BTN_YN_07='1' then 'o' else 'x' end BTN_YN_07,
	   b.BTN_NAM_07,
	   case when a.BTN_YN_08='1' then 'o' else 'x' end BTN_YN_08,
	   b.BTN_NAM_08,
	   case when a.BTN_YN_09='1' then 'o' else 'x' end BTN_YN_09,
	   b.BTN_NAM_09,
	   case when a.BTN_YN_10='1' then 'o' else 'x' end BTN_YN_10,
	   b.BTN_NAM_10,
	   case when a.BTN_YN_11='1' then 'o' else 'x' end BTN_YN_11,
	   b.BTN_NAM_11,
	   case when a.BTN_YN_12='1' then 'o' else 'x' end BTN_YN_12,
	   b.BTN_NAM_12,
	   case when a.BTN_YN_13='1' then 'o' else 'x' end BTN_YN_13,
	   b.BTN_NAM_13,
	   case when a.BTN_YN_14='1' then 'o' else 'x' end BTN_YN_14,
	   b.BTN_NAM_14,
	   case when a.BTN_YN_15='1' then 'o' else 'x' end BTN_YN_15,
	   b.BTN_NAM_15,
	   case when a.BTN_YN_16='1' then 'o' else 'x' end BTN_YN_16,
	   b.BTN_NAM_16,
	   case when a.BTN_YN_17='1' then 'o' else 'x' end BTN_YN_17,
	   b.BTN_NAM_17,
	   case when a.BTN_YN_18='1' then 'o' else 'x' end BTN_YN_18,
	   b.BTN_NAM_18,
	   case when a.BTN_YN_19='1' then 'o' else 'x' end BTN_YN_19,
	   b.BTN_NAM_19,
	   case when a.BTN_YN_20='1' then 'o' else 'x' end BTN_YN_20,
	   b.BTN_NAM_20
  from SY_GROUP_MNU a(nolock)
       inner join SY_MENU_MST b(nolock) on a.CD_PROGRAM = b.CD_PROGRAM --and b.YN_USE ='1'
	   inner join SY_권한관리V c on a.CD_AUTHORITY = c.권한코드
where a.CD_PROGRAM = @메뉴코드 
union
select b.NM_PROGRAM 메뉴명,c.사원코드,c.사원명, c.사업단명,c.권한명,
       case when a.YN_USE='1' then 'o' else 'x' end 사용여부,
	   case when a.BTN_SAVE='1' then 'o' else 'x' end 저장,
	   case when a.BTN_VIEW='1' then 'o' else 'x' end 조회,
	   case when a.BTN_NEW='1' then 'o' else 'x' end 신규,
	   case when a.BTN_DEL='1' then 'o' else 'x' end 삭제,
	   case when a.BTN_YN_01='1' then 'o' else 'x' end BTN_YN_01,
	   b.BTN_NAM_01,
	   case when a.BTN_YN_02='1' then 'o' else 'x' end BTN_YN_02,
	   b.BTN_NAM_02,
	   case when a.BTN_YN_03='1' then 'o' else 'x' end BTN_YN_03,
	   b.BTN_NAM_03,
	   case when a.BTN_YN_04='1' then 'o' else 'x' end BTN_YN_04,
	   b.BTN_NAM_04,
	   case when a.BTN_YN_05='1' then 'o' else 'x' end BTN_YN_05,
	   b.BTN_NAM_05,
	   case when a.BTN_YN_06='1' then 'o' else 'x' end BTN_YN_06,
	   b.BTN_NAM_06,
	   case when a.BTN_YN_07='1' then 'o' else 'x' end BTN_YN_07,
	   b.BTN_NAM_07,
	   case when a.BTN_YN_08='1' then 'o' else 'x' end BTN_YN_08,
	   b.BTN_NAM_08,
	   case when a.BTN_YN_09='1' then 'o' else 'x' end BTN_YN_09,
	   b.BTN_NAM_09,
	   case when a.BTN_YN_10='1' then 'o' else 'x' end BTN_YN_10,
	   b.BTN_NAM_10,
	   case when a.BTN_YN_11='1' then 'o' else 'x' end BTN_YN_11,
	   b.BTN_NAM_11,
	   case when a.BTN_YN_12='1' then 'o' else 'x' end BTN_YN_12,
	   b.BTN_NAM_12,
	   case when a.BTN_YN_13='1' then 'o' else 'x' end BTN_YN_13,
	   b.BTN_NAM_13,
	   case when a.BTN_YN_14='1' then 'o' else 'x' end BTN_YN_14,
	   b.BTN_NAM_14,
	   case when a.BTN_YN_15='1' then 'o' else 'x' end BTN_YN_15,
	   b.BTN_NAM_15,
	   case when a.BTN_YN_16='1' then 'o' else 'x' end BTN_YN_16,
	   b.BTN_NAM_16,
	   case when a.BTN_YN_17='1' then 'o' else 'x' end BTN_YN_17,
	   b.BTN_NAM_17,
	   case when a.BTN_YN_18='1' then 'o' else 'x' end BTN_YN_18,
	   b.BTN_NAM_18,
	   case when a.BTN_YN_19='1' then 'o' else 'x' end BTN_YN_19,
	   b.BTN_NAM_19,
	   case when a.BTN_YN_20='1' then 'o' else 'x' end BTN_YN_20,
	   b.BTN_NAM_20
  from SY_USER_MNU a(nolock)
       inner join SY_MENU_MST b(nolock) on a.CD_PROGRAM = b.CD_PROGRAM --and b.YN_USE ='1'
	   inner join 사원마스터V c on a.no_emp = c.사원코드
where a.CD_PROGRAM = @메뉴코드 

