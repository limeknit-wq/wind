


CREATE view [dbo].[계약_장기신계약업로드_시점별조직V]
as
select
  a.보험사코드
, c.NM_CODE 보험사명
, a.증권번호
, a.접수상태
, a.모집인사용인코드
, a.모집인사원코드
, b.사원명 as 모집인사원명
, a.원보험료
, a.월납P
, a.월납환산P
, a.환산P_1차년도
, a.환산P_2차년도
, a.환산P_3차년도
, a.환산보험료
, a.환산성적
, a.보험가입금액
, a.정산_보험료
, a.정산_월납P
, a.정산_월납환산P
, a.정산_환산성적
, a.정산_보험가입금액
, a.계약일자
, a.계약자명
, a.주피보험자
, a.상품명
, a.보종코드
, a.납입기간
, a.만기기간
, a.납입방법
, a.계약자주민번호
, a.계약자연락처
, a.계약자주소
, a.주피보험자주민번호
, a.주피보험자연락처
, a.주피보험자주소
, a.자동이체은행명
, a.자동이체계좌번호
, a.자동이체예금주
, a.이체일
, a.계약반영여부
, a.계약미반영사유
, a.등록사원코드
, a.등록일자
, a.수정사원코드
, a.수정일자
, a.계약상태
, a.계약상태_원수사

, b.점포코드 
, b.사업단
, b.사업단명
, b.단축본부명
, b.본부
, b.본부명
, b.지점
, b.지점명
, b.센터
, b.센터명 
, b.팀
, b.팀명
, b.직상점포코드
, b.점포코드01
, b.점포명01
from 계약_장기신계약업로드 as a (nolock)
left outer join 사원마스터V as b (nolock) on a.모집인사원코드 = b.사원코드 
		          --and left(a.계약일자,6) between left(b.시작년월,6) and left(b.종료년월,6) 
-- left outer join 사원점포변경이력_시점별V as b (nolock) on a.모집인사원코드 = b.사원코드 
--		          and left(a.계약일자,6) between left(b.시작년월,6) and left(b.종료년월,6) 
 left outer join SY_HRCODE as c (nolock) on CL_CODE='IS01' and a.보험사코드 = c.CD_CODE
  where ISNULL(a.계약상태,'') in ('','C01')
