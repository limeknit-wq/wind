


CREATE view [dbo].[Pay_미환수마스터V]
as
SELECT a.지급년월,a.사원코드,b.사원명,
       b.사업단,b.사업단명, b.본부, b.본부명,b.지점, b.지점명, b.센터 팀, b.센터명 팀명,
	   b.직상점포코드,
       --a.전일금액,
	   isnull((select sum(환수금액) from Pay_미환수마스터 (nolock) where 사원코드 = a.사원코드 and 지급년월 < a.지급년월),0) as 전일금액,  
	   a.환수금액,
	   isnull((select sum(환수금액) from Pay_미환수마스터 (nolock) where 사원코드 = a.사원코드 and 지급년월 < a.지급년월),0)+a.환수금액 as 당일금액,
	   a.비고,
	   a.등록자, a.등록일자,
	   a.수정자, a.수정일자
  FROM Pay_미환수마스터 a(nolock)
   inner join 사원마스터V b(nolock) on a.사원코드 = b.사원코드 
