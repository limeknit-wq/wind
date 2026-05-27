




CREATE view [dbo].[Pay_수수료적립V]
as 
SELECT   a.적립일자,a.사원코드,b.사원명, b.사업단, b.사업단명, b.본부
        , b.본부명, b.지점, b.지점명, b.센터, b.센터명, b.팀
        , b.팀명,b.직상점포코드,a.적립구분
	    ,isnull((select sum(금액) from Pay_수수료적립 (nolock) where 사원코드 = a.사원코드 and 적립일자 < a.적립일자),0) as 전월잔액
	    ,a.금액
	    ,isnull((select sum(금액) from Pay_수수료적립 (nolock) where 사원코드 = a.사원코드 and 적립일자 < a.적립일자),0) + a.금액 as 당월잔액
	    ,a.재지급일,a.비고
        ,a.본부코드 as 적립_본부코드
	    ,a.등록사원코드,a.등록일자
	    ,a.수정사원코드,a.수정일자
  FROM Pay_수수료적립 a(nolock)
   inner join 사원마스터V b (nolock) on a.사원코드 = b.사원코드 
  where a.금액 <> 0







