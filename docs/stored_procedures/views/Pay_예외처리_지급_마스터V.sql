


CREATE view [dbo].[Pay_예외처리_지급_마스터V]
as
select a.*,b.nm_code as 항목구분명
  from Pay_예외처리_지급_마스터 a
  inner join SY_HRCODE b on a.항목구분 = b.cd_code and b.CL_CODE ='IS330'


