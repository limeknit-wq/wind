



CREATE VIEW [dbo].[관리자수수료규정V]
AS	   

	select	a.SEQ,a.본부,c.점포명 AS 본부명, a.지사, d.점포명 AS 지사명,a.지점,e.점포명 AS 지점명,a.보험사코드
			,isnull(F.NM_CODE,'') as 보험사명,
			a.수수료명,a.직급코드,b.NM_CODE AS 직급명,a.시작일자,a.종료일자,a.시작구간,a.종료구간,a.생손보구분, a.상품구분, a.지급구분,a.수수료율,a.비고,a.종료구분
			,a.등록자
			,(case when a.등록자 in ('130001','adm1n','admin')
				   then '관리자'
				   else (select 사원명 from 사원마스터 (nolock) where 사원코드 = a.등록자) 
					end) AS 등록자명
			,a.시스템일자
			--, CASE WHEN ISNULL(F.STR_RELATION2,'') = 'L' THEN '생보'
			--	 WHEN ISNULL(F.STR_RELATION2,'') = 'N' THEN '손보'
			--	 ELSE ''
			--  END AS 보험사구분
     from 관리자수수료규정 a (nolock)
	 left outer join
			SY_HRCODE f (nolock)
	on		a.보험사코드 = f.CD_CODE
	and		f.CL_CODE = 'IS01'
	 LEFT OUTER JOIN
			SY_HRCODE B (nolock) 
	ON		A.직급코드 = B.CD_CODE AND B.CL_CODE = 'IS10' 
	LEFT OUTER JOIN 
			점포마스터 C (nolock)
	ON		A.본부 = C.점포코드
	LEFT OUTER JOIN 
			점포마스터 D (nolock)
	ON		A.지사 = D.점포코드
	LEFT OUTER JOIN 
			점포마스터 E (nolock)
	ON		A.지점 = E.점포코드

