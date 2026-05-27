






CREATE VIEW [dbo].[SY_권한관리V] AS
select 권한코드,권한명,권한분류,b.NM_CODE 조직권한, --b.STR_RELATION3 조직권한레벨,
        convert(int,권한분류) 조직권한레벨, 
	   a.사용여부
	   ,CASE WHEN 권한코드 IN ('99002','99004','99005','99006','99007','99008') THEN 'F' ELSE 'T' END AS 게시판권한사용여부
	   ,a.회사구분 , a.순서, a.구분1, a.구분1_순서, a.구분2, a.구분2_순서
  from SY_권한관리 a
  inner join SY_HRCODE b on b.CL_CODE='OG25' and CD_CODE <> '*' and a.권한분류 = b.CD_CODE
where a.사용여부 = 'T'









