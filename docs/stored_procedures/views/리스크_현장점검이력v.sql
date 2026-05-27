

CREATE view [dbo].[리스크_현장점검이력v] 
as
select 
  a.일련번호
, a.이력등록일
, a.진행상태
, a.검사시작일
, a.검사종료일
, a.검사종류
, a.검사기관
, a.검사원
, a.점검중점사항
, a.점검대상_시작일자
, a.점검대상_종료일자
, a.대상단위 
, a.지점
, a.사원코드
, a.결과통보일
, a.개선계획제출일
, a.서류첨부명
, a.서류첨부경로

 , case when 대상단위 = '01' then c.사업단   else b.사업단   end as 대상_사업단
 , case when 대상단위 = '01' then c.사업단명 else b.사업단명 end as 대상_사업단명
 , case when 대상단위 = '01' then c.본부     else b.본부     end as 대상_본부
 , case when 대상단위 = '01' then c.본부명   else b.본부명   end as 대상_본부명
 , case when 대상단위 = '01' then c.지점     else a.지점     end as 대상_지점
 , case when 대상단위 = '01' then c.지점명   else b.지점명   end as 대상_지점명

, b.사원명
/*, b.사업단 as 사원_사업단, b.사업단명 as 사원_사업단명
, b.본부 as 사원_본부, b.본부명 as 사원_본부명
, b.지점 as 사원_지점, b.지점명 as 사원_지점명 */
, b.위촉일자
, b.해촉일자
, b.재직구분명 
/*, c.사업단 as 지점_사업단, c.사업단명 as 지점_사업단명
, c.본부 as 지점_본부, c.본부명 as 지점_본부명
, c.지점 as 지점_지점, c.지점명 as 지점_지점명*/
 from 리스크_현장점검이력 a(nolock)
  left outer join 사원마스터v b on a.사원코드 = b.사원코드
  left outer join 점포마스터V c on a.지점     = c.점포코드 
