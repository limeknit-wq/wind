



  CREATE view [dbo].[Pay_예외처리_지급V]
  as
  select a.업적년월,a.사원코드, hu.사원명, b.지급일자, a.항목코드, b.항목구분, b.수당항목명, b.수당항목명+' ['+b.지급일자+']'+b.항목구분 AS 항목 
         ,a.금액 , c.nm_code 항목구분명
		 ,hu.사업단,   hu.본부,   hu.지점,  hu.팀
		 ,hu.사업단명, hu.본부명, hu.지점명,hu.팀명
		 ,hu.직상점포코드
		 ,a.수정사원코드, a.수정일자
		 ,a.비고
    from Pay_예외처리_지급 a(nolock) 
    inner join Pay_예외처리_지급_마스터 b(nolock) on a.업적년월 = b.업적년월 and a.항목코드 = b.항목코드 
	inner join 사원마스터_시점별V hu(nolock) on a.사원코드 = hu.사원코드 and a.업적년월 between hu.시작년월 and hu.종료년월 
	left outer join sy_hrcode c(nolock) on b.항목구분 = c.cd_code and c.cl_code='IS310'

