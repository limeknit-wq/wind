




 CREATE view [dbo].[신계약마스터v] as
      select 
		  a.보험사코드
		, a.증권번호
		, a.접수상태
		, a.모집인사용인코드
		, a.모집인사원코드
		, hu.사원명 as 모집인사원명
		, a.원보험료
		, a.실납입보험료
		, a.월납P
		, a.월납환산P
		, a.환산P_1차년도
		, a.보험사환산P_1차년도
		, a.MC_1차년도
		, a.보험가입금액
		, a.계약일자
		, a.상품명
		, a.보종코드
		, a.보종상세
		, a.납입기간
		, a.납입기간종류
		, a.보험기간
		, a.보험기간종류
		, a.연금개시연령
		, a.납입방법
		, a.계약자구분
		, a.계약자명
		, a.계약자CEO명
		, a.계약자주민번호
		, a.계약자외국인구분
		, a.계약자연락처
		, a.계약자연락처2
		, a.계약자연락처3
		, a.계약자휴대폰번호
		, a.계약자휴대폰번호2
		, a.계약자휴대폰번호3
		, a.계약자이메일
		, a.계약자우편번호
		, a.계약자주소
		, a.계약자상세주소
		, a.주피보험자구분
		, a.주피보험자
		, a.주피보험자CEO명
		, a.주피보험자주민번호
		, a.주피보험자외국인구분
		, a.주피보험자연락처
		, a.주피보험자연락처2
		, a.주피보험자연락처3
		, a.주피보험자휴대폰번호
		, a.주피보험자휴대폰번호2
		, a.주피보험자휴대폰번호3
		, a.주피보험자이메일
		, a.주피보험자우편번호
		, a.주피보험자주소
		, a.주피보험자상세주소
		, a.자동이체은행명
		, a.자동이체계좌번호
		, a.자동이체예금주
		, a.이체일
		, a.계약상태
		, a.계약상태_원수사
		, a.계약상세상태
		, a.본인계약정보
		, a.갱신여부
		, a.모바일계약여부
		, a.만기기간
		, a.업로드구분
		, a.비고
		, a.계약반영여부
		, a.계약미반영사유
		, a.등록사원코드
		, a.등록일자
		, a.수정사원코드
		, a.수정일자

		, hu.재직구분
		, hu.직책코드_new as 직책코드
		, hu.직책명_new as 직책명
		, hu.위촉일자
		, hu.해촉일자  
		, hu.사업단, hu.사업단명, hu.본부,hu.본부명, hu.지점, hu.지점명, hu.센터,hu.센터명, hu.팀, hu.팀명
		, hu.직상점포코드 

		, s1.nm_code 보험사명
		, s2.NM_CODE as 계약상태명
		,isnull(hr.STR_RELATION5,'') as 상품종류
		,hr.NM_CODE as 보종명
	  from 신계약마스터 a(nolock)
      left outer join 사원마스터v hu(nolock) on a.모집인사원코드 = hu.사원코드
	  left outer join SY_HRCODE s1(nolock) on a.보험사코드 = s1.CD_CODE and s1.CL_CODE = 'IS01' -- 보험사코드  
	  LEFT OUTER JOIN SY_HRCODE s2(nolock) on a.계약상태 = s2.CD_CODE and s2.CL_CODE = 'IS139'
	  left outer join SY_HRCODE hr(nolock) on A.보종코드 = hr.CD_CODE and hr.CL_CODE ='IS22'    -- 보종코드  
