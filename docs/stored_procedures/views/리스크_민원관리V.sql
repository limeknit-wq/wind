 CREATE view [dbo].[리스크_민원관리V] 
as
 select  a.접수번호, a.접수일,a.진행상태,a.제출기일,a.민원구분,a.민원유형_대분류,a.민원유형_소분류,a.민원인,a.요청내용,a.관련사원코드, a.민원유형_상세사유, a.접수처담당자, a.접수서류첨부파일,a.접수서류첨부파일경로, a.처리요청첨부파일경로, a.답변서첨부파일경로
         ,a.증권번호,a.담당사원코드,a.접수처명,a.접수경로,a.처리결과,a.종결일자,a.처리내용,a.비고,a.등록사원코드,a.등록일자,a.수정사원코드,a.수정일자, a.처리요청첨부파일, a.답변서첨부파일, a.답변서등록일자
		 -- 공통코드 코드명
		 ,b.NM_CODE as 진행상태명
		 ,c.NM_CODE as 민원구분명
		 ,d.NM_CODE as 대분류명
		 ,e.NM_CODE as 소분류명
		 ,h.NM_CODE as 요청내용명
		 ,i.NM_CODE as 접수경로명
		 ,j.NM_CODE as 처리경과명
		 -- 사원 관련 정보
		 ,hu.사원명 as  담당사원명, hu.직상점포코드 as 담당사원_직상점포코드
		 ,hu2.사원명 as 관련사원명, hu2.직상점포코드 as 관련사원_직상점포코드
		 ,hu3.사원명 as 등록사원명
  from 리스크_민원관리 a 
	inner join 사원마스터v hu2 on a.관련사원코드 = hu2.사원코드  
	left outer join 사원마스터v hu on a.담당사원코드 = hu.사원코드
	left outer join 사원마스터v hu3 on a.등록사원코드 = hu3.사원코드 
    left outer join SY_HRCODE b(nolock) on a.진행상태 = b.CD_CODE and b.CL_CODE = 'IS142'  -- 진행상태
	left outer join SY_HRCODE c(nolock) on a.진행상태 = c.CD_CODE and c.CL_CODE = 'IS167'  -- 민원구분
	left outer join SY_HRCODE d(nolock) on a.진행상태 = d.CD_CODE and d.CL_CODE = 'IS211'  -- 대분류
	left outer join SY_HRCODE e(nolock) on a.진행상태 = e.CD_CODE and e.CL_CODE = 'IS212'  -- 소분류
	left outer join SY_HRCODE h(nolock) on a.진행상태 = h.CD_CODE and h.CL_CODE = 'IS168'  -- 요청내용
	left outer join SY_HRCODE i(nolock) on a.진행상태 = i.CD_CODE and i.CL_CODE = 'IS175'  -- 접수경로
	left outer join SY_HRCODE j(nolock) on a.진행상태 = j.CD_CODE and j.CL_CODE = 'IS213'  -- 처리결과
