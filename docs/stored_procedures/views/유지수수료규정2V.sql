

CREATE VIEW [dbo].[유지수수료규정2V]
AS			   			   	
   select a.SEQ,a.본부,c.점포명 본부명,a.지사,d.점포명 지사명,a.지점,e.점포명 지점명,a.보험사코드,b.NM_CODE 보험사명
			, CASE WHEN ISNULL(B.STR_RELATION2,'') = 'L' THEN '생보'
				   WHEN ISNULL(B.STR_RELATION2,'') = 'N' THEN '손보'
				   ELSE ''
			  END AS 보험사구분
			, a.상품구분, a.납입시작, a.납입종료, a.납입주기, a.상품코드, a.상품명, a.지급기준,
		  a.시작일자, a.종료일자, a.총지급회차, a.총지급율, a.선지급월, a.연체, a.수금이관, a.보험보증, a.초회수수료율,a.초회지급기준,
		  a.지급율01, a.지급율02, a.지급율03, a.지급율04, a.지급율05, a.지급율06, a.지급율07, a.지급율08, a.지급율09, a.지급율10, a.지급율11, a.지급율12, 
		  a.지급율13, a.지급율14, a.지급율15, a.지급율16, a.지급율17, a.지급율18, a.지급율19, a.지급율20, a.지급율21, a.지급율22, a.지급율23, a.지급율24, 
		  a.지급율25, a.지급율26, a.지급율27, a.지급율28, a.지급율29, a.지급율30, a.지급율31, a.지급율32, a.지급율33, a.지급율34, a.지급율35, a.지급율36, 
		  a.종료구분,  a.등록자,(select 사원명 from 사원마스터 where 사원코드 = a.등록자) 등록자명									       
   from		유지수수료규정2 a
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

