


CREATE view [dbo].[Pay_예외처리_수입V] 
as
	select	a.업적년월, a.일련번호, a.예외처리구분
			, a.수금사원, b.사원명 as 수금사원명, a.지사장코드, d.사원명 as 지사장명
			, a.지급액, a.공제액, upper(a.과표여부) as 과표여부, upper(a.기지급공제여부) as 기지급공제여부, upper(a.원천세공제여부) as 원천세공제여부
			, upper(a.지급_공제항목) as 지급_공제항목, a.비고, upper(a.해당사원직접반영) as 해당사원직접반영, upper(a.분담금반영여부) as 분담금반영여부
			, upper(a.시책여부) as 시책여부, a.증권번호, a.보험사코드, s1.NM_CODE as 보험사명
			,b.사업단 as 사업단코드, b.사업단명, b.본부 as 본부코드, b.본부명, b.지점 as 지점코드, b.지점명, b.센터 as 센터코드, b.센터명, b.팀 as 팀코드, b.팀명
			, a.등록사원코드, a.등록일자, a.수정사원코드, a.수정일자
	from	Pay_예외처리_수입 as a (nolock)

			left outer join 사원마스터v as b (nolock)
			on isnull(a.수금사원, '') = b.사원코드

			left outer join SY_HRCODE as s1 (nolock)
			on a.보험사코드 = s1.CD_CODE
			and s1.CL_CODE = 'IS01'

			left outer join 사원마스터 as d (nolock)
			on a.지사장코드 = d.사원코드

