

 
CREATE VIEW [dbo].[TBL_사용인코드_업로드V]
AS
  select 작업일자,작업구분,a.보험사코드,SNO,a.사용인코드,이름,생년월일,a.주민번호,a.위촉일자,
         a.해촉일자,위해촉상태,소속명,소속코드,작업처리상태,작업로그,작업자,c.NM_CODE as 보험사명,a.사원코드,a.시스템일자,
	     a.인사등록여부 , d.재직구분,
		 --(case when d.재직구분 in ('퇴직','해촉') then '해촉' else '위촉' end) 재직구분,
		 case when isnull(a.해촉일자,'') not in ('99991231','29991231','') then '해촉' else '위촉' end as 위해촉구분,
		 d.사업단명 사업단,d.본부명 본부,d.지점명 지점,d.센터명 센터, d.팀명 팀,d.직상점포코드,
		 case when e.사용인코드 is null then 'N' else 'Y' end as 사용인코드반영여부 ,
		 a.오류코드, f.NM_CODE as 오류코드명
   from dbo.TBL_사용인코드_업로드 AS a(nolock) 
      left outer join SY_HRCODE c(nolock) on a.보험사코드 = c.CD_CODE and c.CL_CODE='IS01' 
	  left outer join 사원마스터v d(nolock) on a.사원코드 = d.사원코드
	  left outer join 사원_사용인코드 e(nolock) on a.사원코드 = e.사원코드 and a.보험사코드 = e.보험사코드 and a.사용인코드 = e.사용인코드   
	  left outer join SY_HRCODE f on f.CL_CODE='HU240' and a.오류코드 = f.CD_CODE
	   
