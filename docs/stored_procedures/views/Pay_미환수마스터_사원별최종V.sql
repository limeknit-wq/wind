


CREATE view [dbo].[Pay_미환수마스터_사원별최종V]
as
SELECT a.미환수일자,a.사원코드,b.사원명,
       b.채널,b.채널명, b.본부, b.본부명,b.사업단,b.사업단명, b.지사, b.지사명, b.지점, b.지점명, b.팀, b.팀명,
	   b.직상점포코드,
       a.전일금액,a.환수금액,a.당일금액,a.비고,
	   a.등록사원코드, a.등록일자,
	   a.수정사원코드, a.수정일자
  FROM Pay_미환수마스터 a(nolock), 사원마스터V b(nolock)
 where a.사원코드 = b.사원코드 
   and a.미환수일자 = ( select max(미환수일자) from Pay_미환수마스터 where 사원코드 = a.사원코드) 




