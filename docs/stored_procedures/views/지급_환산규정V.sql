

CREATE VIEW [dbo].[지급_환산규정V]
AS			   			   	
	select	a.SEQ, a.시작일자,a.종료일자
	        ,A.본부, ISNULL(C.점포명,'') AS 본부명
			,A.지사, ISNULL(D.점포명,'') AS 지사명
			,A.지점, ISNULL(E.점포명,'') AS 지점명
			,a.보험사코드, B.NM_CODE AS 보험사명, (CASE WHEN LTRIM(RTRIM(B.STR_RELATION2)) = 'L' THEN '생보' ELSE '손보' END) AS 보험사구분

			,a.상품구분,a.납입시작,a.납입종료,a.납입주기,a.보험료시작, a.보험료종료, a.상품코드,a.상품명,a.지급기준
			,round(isnull(a.조정율,0),2)  as 조정율
			,round(isnull(a.조정율2,0),2) as 조정율2
			,round(isnull(a.조정율3,0),2) as 조정율3
			,a.종료구분,a.등록자
			,(select 사원명 from 사원마스터 (NOLOCK) where 사원코드 = a.등록자) AS 등록자명

			,case when isnull(a.지점,'') <> '' then ISNULL(C.점포명,'')+'>'+ISNULL(D.점포명,'')+'>'+ISNULL(E.점포명,'')
				  when isnull(a.지사,'') <> '' then ISNULL(C.점포명,'')+'>'+ISNULL(D.점포명,'')
				  when isnull(a.본부,'') <> '' then ISNULL(C.점포명,'')
			 end as 영업조직
	from	[dbo].[지급_환산규정] a (nolock)
			LEFT OUTER JOIN	SY_HRCODE B (NOLOCK) ON A.보험사코드 = B.CD_CODE AND B.CL_CODE = 'IS01'
			LEFT OUTER JOIN	점포마스터 C (NOLOCK) ON A.본부 = C.점포코드
			LEFT OUTER JOIN	점포마스터 D (NOLOCK) ON A.지사 = D.점포코드
			LEFT OUTER JOIN	점포마스터 E (NOLOCK) ON A.지점 = E.점포코드
