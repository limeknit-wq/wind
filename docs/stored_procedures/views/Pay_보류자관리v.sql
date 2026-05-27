

CREATE view [dbo].[Pay_보류자관리v] as
	select	a.일련번호,a.사원코드, c.사원명, a.보류구분, b.NM_CODE as 보류구분명, a.보류시작일, a.보류종료일, a.보류여부, a.보류사유
			, c.사업단명, c.본부명, c.지점명, c.센터명, c.직상점포코드
			, a.등록사원코드, a.등록일자, a.수정사원코드, a.수정일자
	from	Pay_보류자관리 as a (nolock)
			left outer join SY_HRCODE as b (nolock)
			on b.CL_CODE = 'IS632'
			and a.보류구분 = b.CD_CODE
			
			left outer join 사원마스터v as c (nolock)
			on a.사원코드 = c.사원코드 

