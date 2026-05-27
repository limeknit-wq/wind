




CREATE view [dbo].[SY_멀티조직권한관리V]
as
 select   hu.사원명, hu.권한명, hu.권한코드, hu.조직권한코드, hu.직상점포코드  --, s1.사업단명, s1.본부명, s1.지점명,s1.센터명, s1.팀명, s1.순서3
          , hu.사업단명, hu.본부명, hu.지점명,hu.센터명, hu.팀명

		  , a.일련번호
		  , a.사원코드
		  , a.조직권한구분 
		  , a.직책구분
		  , a.사업단
		  , a.본부
		  , a.지점
		  , a.시작년월
		  , a.종료년월
		  , a.등록사원코드
		  , a.등록일자
		  , a.수정사원코드
		  , a.수정일자
  from SY_멀티조직권한관리 a (nolock)
 inner join 사원마스터v hu (nolock) on a.사원코드 = hu.사원코드 
 --left outer join sy_권한관리 g1 on a.직책구분 = g1.권한코드 
 --left outer join 점포마스터v s1 on a.지점 = s1.점포코드 
 where convert(varchar(6),getdate(),112) between a.시작년월 and a.종료년월 
