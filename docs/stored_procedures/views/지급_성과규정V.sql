

CREATE VIEW [dbo].[지급_성과규정V]
AS	   

	select	a.SEQ
	        ,A.본부, ISNULL(C.점포명,'') AS 본부명
	        ,A.지사, ISNULL(D.점포명,'') AS 지사명
	        ,A.지점, ISNULL(E.점포명,'') AS 지점명
			,a.수수료명 ,a.시작일자 ,a.종료일자 ,a.시작구간 ,a.종료구간 ,a.지급구분 ,a.수수료율 ,a.비고 ,a.종료구분 ,a.등록자
			,F.사원명 AS 등록자명
	from 지급_성과규정 as a
	     LEFT OUTER JOIN 점포마스터 C (NOLOCK) ON A.본부 = C.점포코드
	     LEFT OUTER JOIN 점포마스터 D (NOLOCK) ON A.지사 = D.점포코드
	     LEFT OUTER JOIN 점포마스터 E (NOLOCK) ON A.지점 = E.점포코드

		 LEFT OUTER JOIN 사원마스터 F (NOLOCK) ON A.등록자 = F.사원코드		
