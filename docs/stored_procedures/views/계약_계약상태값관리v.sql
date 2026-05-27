
 CREATE view [dbo].[계약_계약상태값관리v]
 as
  select a.일련번호, a.보험사코드,(select NM_CODE from SY_HRCODE (nolock) where CL_CODE = 'IS01' and cd_code=a.보험사코드) 보험사명,a.구분,
         a.원수사계약상태,a.계약상태,b.NM_CODE 계약상태명,a.계약상세,c.NM_CODE 계약상세상태명,a.담당자,a.비고,a.등록일자 
    from 계약_계약상태값관리 a(nolock), SY_HRCODE b(nolock), SY_HRCODE c(nolock)
   where a.계약상태 = b.CD_CODE 
     and b.CL_CODE='IS139' 
     and b.CD_CODE <> '*'
     and b.STR_RELATION1 = c.CL_CODE
     and c.CD_CODE <> '*'
     and a.계약상세 = c.CD_CODE
