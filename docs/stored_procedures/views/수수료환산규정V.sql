





CREATE VIEW [dbo].[수수료환산규정V]
AS			   			   	
   select a.SEQ,a.본부,c.점포명 본부명,a.지사,d.점포명 지사명,a.지점,e.점포명 지점명,a.보험사코드,b.NM_CODE 보험사명
		  , CASE WHEN ISNULL(A.보험사코드,'') = '' THEN A.보험사구분
				 WHEN ISNULL(B.STR_RELATION2,'') = 'L' THEN '생보'
				 WHEN ISNULL(B.STR_RELATION2,'') = 'N' THEN '손보'
				 ELSE ''
			END AS 보험사구분
		  ,a.상품구분,a.납입시작,a.납입종료,a.납입주기, a.상품코드,a.상품명,
          a.지급기준,a.시작일자,a.종료일자,a.조정율,a.종료구분,a.등록자,(select 사원명 from 사원마스터 where 사원코드 = a.등록자) 등록자명	        
   from 수수료환산규정 a  
	LEFT OUTER JOIN   
			 SY_HRCODE b
	ON		A.보험사코드 = B.CD_CODE AND B.CL_CODE = 'IS01'
	LEFT OUTER JOIN
			점포마스터 C
	ON		A.본부 = C.점포코드
	LEFT OUTER JOIN
			점포마스터 D
	ON		A.지사 = D.점포코드
	LEFT OUTER JOIN
			점포마스터 E
	ON		A.지점 = E.점포코드


