




/*
  - 사원점포변경 이력에 따른 시점별 조직연동 : 계약마스터 조회View

  select * from 계약_일반계약업로드_시점별조직V where 모집인사원코드 ='202294' 
*/
CREATE view [dbo].[계약_일반계약업로드_시점별조직V]
as
select 
  a.보험사코드
, c.NM_CODE 보험사명
, a.증권번호
, a.업로드구분
, a.영수일자
, a.원보험료
, a.접수상태 
, a.모집인사용인코드
, a.모집인사원코드
, b.사원명 as 모집인사원명 
, a.상품코드
, a.상품명
, a.계약일자
, a.계약자명
, a.보종코드
, a.납입주기
, a.배서구분
, a.회차
, a.계약반영여부
, a.계약미반영사유
, a.등록사원코드
, a.등록일자
, a.수정사원코드
, a.수정일자

, b.채널
, b.채널명 
, b.단축본부명
, b.본부
, b.본부명
, b.사업단
, b.사업단명
, b.지사
, b.지사명
, b.지점
, b.지점명
, b.팀
, b.팀명
, b.점포코드01
, b.점포명01
, b.직상점포코드
 from 계약_일반계약업로드 as a (nolock)  
 left outer join 사원마스터V as b (nolock) on a.모집인사원코드 = b.사원코드 
 --left outer join 사원점포변경이력_시점별V as b (nolock) on a.모집인사원코드 = b.사원코드 
 --		          and left(a.계약일자,6) between left(b.시작년월,6) and left(b.종료년월,6) 
 left outer join SY_HRCODE as c (nolock) on CL_CODE='IS01' and a.보험사코드 = c.CD_CODE




