

 CREATE view [dbo].[상품비교확인서_이력v] 
 as
  select a.일련번호, a.신청년월, a.신청년월일련번호, a.신청일자, a.설계사원코드, a.신청년월+'-'+convert(varchar(10),a.신청년월일련번호) as 설계신청번호,
         a.증권번호,a.계약일자,a.고객명, a.고객생년월일, a.사업자번호, a.청약보험사,a.생성여부,a.법인여부,a.비고,a.등록사원코드,a.등록일자,
         hu.사원명 as 설계사원명, hu.본부명, hu.지사명, hu.지점명,hu.팀명,hu.본부, hu.지사, hu.지점, hu.팀,hu.직상점포코드,
		 a.청약상품,  m.상품명 as 청약상품명,e.nm_code as 청약상품_보험사,
		 isnull(m.대분류,'')+' > ' +isnull(m.중분류,'')+' > '+isnull(m.변액여부,'')+' > '+isnull(m.구분상세A,'')+' > '+isnull(m.구분상세B,'') as 비교상품군분류,
		 a.유사상품1, m1.상품명 as 유사상품명1, e1.nm_code as 유상상품1_보험사,
		 a.유사상품2, m2.상품명 as 유사상품명2, e2.nm_code as 유상상품2_보험사 
    from 상품비교확인서_이력 a
   inner join 사원마스터v hu on a.설계사원코드 = hu.사원코드
   left outer join gasys..SY_상품비교정보 m on a.청약상품 = m.SEQ 
   left outer join gasys..SY_상품비교정보 m1 on a.유사상품1 = m1.SEQ 
   left outer join gasys..SY_상품비교정보 m2 on a.유사상품2 = m2.SEQ 
   left outer join sy_hrcode e on a.청약보험사  = e.str_relation8  and e.cl_code = 'IS01'
   left outer join sy_hrcode e1 on m1.보험사코드 = e1.str_relation8 and e1.cl_code = 'IS01'
   left outer join sy_hrcode e2 on m2.보험사코드 = e2.str_relation8 and e2.cl_code = 'IS01'
