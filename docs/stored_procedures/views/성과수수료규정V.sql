





CREATE VIEW [dbo].[성과수수료규정V]
AS	   select
         a.SEQ,a.본부,c.점포명 AS 본부명,a.지사,d.점포명 AS 지사명,a.지점,e.점포명 AS 지점명, a.보험사구분,  a.상품구분,
		 a.수수료명, a.시작일자,a.종료일자,a.시작구간,a.종료구간,a.지급구분, a.율구분,  a.수수료율,a.비고,a.종료구분,a.등록자,
		 (select 사원명 from 사원마스터 (NOLOCK) where 사원코드 = a.등록자) 등록자명	
          from 성과수수료규정 a (NOLOCK)
		  LEFT OUTER JOIN
				점포마스터 C (NOLOCK)
		  ON A.본부 = C.점포코드  
		  LEFT OUTER JOIN
				점포마스터 D (NOLOCK)
		  ON A.지사 = D.점포코드  
		  LEFT OUTER JOIN
				점포마스터 E (NOLOCK)
		  ON A.지점 = E.점포코드  



