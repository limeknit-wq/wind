

		   
 CREATE view [dbo].[계약_수금_모집_관리자이력v] 
 as
    select  
	  a.보험사코드,d.NM_CODE 보험사명
	, a.증권번호
	, a.이관구분
	, a.시작년월
	, a.종료년월
	, a.일련번호
	, a.이관후_사원코드
	, a.이관전_사원코드
	, a.이관전_조직코드
	, a.이관전_기관코드
	, a.이관상세
	, a.이관일자
	, a.이관사유
	, a.등록사원코드
	, a.등록일자, f.사원명 as 등록사원명
	, a.수정사원코드, e.사원명 as 수정사원명
	, a.수정일자
	
	, b.사원명   이관후_사원명
	, b.채널     이관후_채널
    , b.채널명   이관후_채널명 
	, b.본부     이관후_본부
	, b.본부명   이관후_본부명
	, b.사업단   이관후_사업단
    , b.사업단명 이관후_사업단명
    , b.지사     이관후_지사
    , b.지사명   이관후_지사명
    , b.지점     이관후_지점
    , b.지점명   이관후_지점명
    , b.팀       이관후_팀
    , b.팀명     이관후_팀명
    
	, c.사원명   이관전_사원명
	, c.채널     이관전_채널
    , c.채널명   이관전_채널명 
	, c.본부     이관전_본부
	, c.본부명   이관전_본부명
	, c.사업단   이관전_사업단
    , c.사업단명 이관전_사업단명
    , c.지사     이관전_지사
    , c.지사명   이관전_지사명
    , c.지점     이관전_지점
    , c.지점명   이관전_지점명
    , c.팀       이관전_팀
    , c.팀명     이관전_팀명
    
	from 계약_수금_모집_관리자이력 a(nolock)
          left outer join 사원점포변경이력_시점별V b(nolock) on a.이관후_사원코드 = b.사원코드 and left(a.이관일자,6) between left(b.시작년월,6) and left(b.종료년월,6) 
          left outer join 사원점포변경이력_시점별V c(nolock) on a.이관전_사원코드 = c.사원코드 and left(a.이관일자,6) between left(c.시작년월,6) and left(c.종료년월,6) 
		  left outer join SY_HRCODE d(nolock) on d.CL_CODE='IS01' and a.보험사코드 = d.CD_CODE 
		  left outer join 사원마스터 e(nolock) on e.사원코드 = a.수정사원코드
		  left outer join 사원마스터 f(nolock) on f.사원코드 = a.등록사원코드




