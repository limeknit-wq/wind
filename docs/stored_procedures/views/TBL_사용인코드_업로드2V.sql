


 
CREATE VIEW [dbo].[TBL_사용인코드_업로드2V]
AS
  select 작업일자,작업구분,a.보험사코드,SNO,a.사용인코드,이름,생년월일,a.주민번호,a.위촉일자,
         a.해촉일자,위해촉상태,소속명,소속코드,작업처리상태,작업로그,작업자,c.NM_CODE as 보험사명,a.사원코드,a.시스템일자,
		 b.입사일자 as 입사일,
		 b.위촉일자 as 위촉일,
		 b.해촉일자 as 해촉일,
		 b.퇴직일자 as 퇴사일,
		 b.사업단 as 사업단코드, b.사업단명 ,
		 b.본부 본부코드,b.본부명, 
		 b.지점 지점코드,b.지점명,
		 b.센터 센터코드,b.센터명 ,
		 b.팀 팀코드 , b.팀명,
		 b.직상점포코드 ,
		 b.직급명_new as 직책명 , b.재직구분명 as 재직구분,
		 a.인사등록여부, 
		 case when d.사용인코드 is null then 'N' else 'Y' end as 사용인코드반영여부 ,
		 isnull(a.오류코드,'999') 오류코드, e.NM_CODE as 오류코드명
   from dbo.TBL_사용인코드_업로드 AS a(nolock)
        left outer join 사원마스터v b(nolock) on a.사원코드 = b.사원코드
		left outer join SY_HRCODE c(nolock) on a.보험사코드 = c.CD_CODE and c.CL_CODE = 'IS01'
		left outer join 사원_사용인코드 d(nolock) on a.사원코드 = d.사원코드 and a.보험사코드 = d.보험사코드 and a.사용인코드 = d.사용인코드 
		left outer join SY_HRCODE e on e.CL_CODE='HU240' and a.오류코드 = e.CD_CODE


