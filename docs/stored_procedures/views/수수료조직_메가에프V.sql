


-- 신전산 MegaNet 반영 완료

create view [dbo].[수수료조직_메가에프V]
as
 SELECT a.마감월, a.사원코드, b.사원명, 시작일자, 종료일자, SEQ, 
        생보관리자코드1, 
		(select 사원명 from 사원마스터(nolock) where 사원코드 = a.생보관리자코드1) as 생보소장명,
		생보관리자코드2, 
		(select 사원명 from 사원마스터(nolock) where 사원코드 = a.생보관리자코드2) as 생보지점장명,
		생보관리자코드3, 
		(select 사원명 from 사원마스터(nolock) where 사원코드 = a.생보관리자코드3) as 생보지사장명,
		생보관리자코드4, 
		(select 사원명 from 사원마스터(nolock) where 사원코드 = a.생보관리자코드4) as 생보H지사장명,
		생보관리자코드5, 
		(select 사원명 from 사원마스터(nolock) where 사원코드 = a.생보관리자코드5) as 생보본부장명,
		생보관리자코드6, 
		(select 사원명 from 사원마스터(nolock) where 사원코드 = a.생보관리자코드6) as 생보S본부장명,
		생보관리자코드7, 
		(select 사원명 from 사원마스터(nolock) where 사원코드 = a.생보관리자코드7) as 생보사업단장명,
		손보관리자코드1, 
		(select 사원명 from 사원마스터(nolock) where 사원코드 = a.손보관리자코드1) as 손보소장명,
		손보관리자코드2, 
		(select 사원명 from 사원마스터(nolock) where 사원코드 = a.손보관리자코드2) as 손보지점장명,
		손보관리자코드3, 
		(select 사원명 from 사원마스터(nolock) where 사원코드 = a.손보관리자코드3) as 손보지사장명,
		손보관리자코드4, 
		(select 사원명 from 사원마스터(nolock) where 사원코드 = a.손보관리자코드4) as 손보H지사장명,
		손보관리자코드5, 
		(select 사원명 from 사원마스터(nolock) where 사원코드 = a.손보관리자코드5) as 손보본부장명,
		손보관리자코드6, 
		(select 사원명 from 사원마스터(nolock) where 사원코드 = a.손보관리자코드6) as 손보S본부장명,
		손보관리자코드7, 
		(select 사원명 from 사원마스터(nolock) where 사원코드 = a.손보관리자코드7) as 손보사업단장명,
		a.비고, a.등록사원코드, a.등록일자, a.수정사원코드, a.수정일자
   FROM 수수료조직_메가에프 a(nolock), 사원마스터 b(nolock)
  where a.사원코드 = b.사원코드
