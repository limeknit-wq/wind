

CREATE VIEW [dbo].[지급_유지규정V]
AS			   			   	
   select a.SEQ
          
	      ,A.본부, ISNULL(C.점포명,'') AS 본부명
		  ,A.지사, ISNULL(D.점포명,'') AS 지사명
		  ,A.지점, ISNULL(E.점포명,'') AS 지점명

		  ,a.보험사코드, B.NM_CODE AS 보험사명, (CASE WHEN LTRIM(RTRIM(B.STR_RELATION2)) = 'L' THEN '생보' ELSE '손보' END) AS 보험사구분
		  
		  ,a.상품구분, a.납입시작, a.납입종료, a.납입주기, a.상품코드, a.상품명, a.지급기준
		  ,a.시작일자,a.종료일자,a.보험보증,a.초회지급기준,a.수수료직급
		  ,floor(isnull(a.총지급회차,0)) as 총지급회차
		  ,floor(isnull(a.선지급월,0)) as 선지급월
		  ,round(isnull(a.연체,0),2) as 연체
		  ,round(isnull(a.수금이관,0),2) as 수금이관
		  ,round(isnull(a.초회수수료율,0),2) as 초회수수료율
		  ,round(isnull(a.지급율01,0),2) as 지급율01
		  ,round(isnull(a.지급율02,0),2) as 지급율02
		  ,round(isnull(a.지급율03,0),2) as 지급율03
		  ,round(isnull(a.지급율04,0),2) as 지급율04
		  ,round(isnull(a.지급율05,0),2) as 지급율05
		  ,round(isnull(a.지급율06,0),2) as 지급율06
		  ,round(isnull(a.지급율07,0),2) as 지급율07
		  ,round(isnull(a.지급율08,0),2) as 지급율08
		  ,round(isnull(a.지급율09,0),2) as 지급율09
		  ,round(isnull(a.지급율10,0),2) as 지급율10
		  ,round(isnull(a.지급율11,0),2) as 지급율11
		  ,round(isnull(a.지급율12,0),2) as 지급율12
		  ,round(isnull(a.지급율13,0),2) as 지급율13
		  ,round(isnull(a.지급율14,0),2) as 지급율14
		  ,round(isnull(a.지급율15,0),2) as 지급율15
		  ,round(isnull(a.지급율16,0),2) as 지급율16
		  ,round(isnull(a.지급율17,0),2) as 지급율17
		  ,round(isnull(a.지급율18,0),2) as 지급율18
		  ,round(isnull(a.지급율19,0),2) as 지급율19
		  ,round(isnull(a.지급율20,0),2) as 지급율20
		  ,round(isnull(a.지급율21,0),2) as 지급율21
		  ,round(isnull(a.지급율22,0),2) as 지급율22
		  ,round(isnull(a.지급율23,0),2) as 지급율23
		  ,round(isnull(a.지급율24,0),2) as 지급율24
		  ,round(isnull(a.지급율25,0),2) as 지급율25
		  ,round(isnull(a.지급율26,0),2) as 지급율26
		  ,round(isnull(a.지급율27,0),2) as 지급율27
		  ,round(isnull(a.지급율28,0),2) as 지급율28
		  ,round(isnull(a.지급율29,0),2) as 지급율29
		  ,round(isnull(a.지급율30,0),2) as 지급율30
		  ,round(isnull(a.지급율31,0),2) as 지급율31
		  ,round(isnull(a.지급율32,0),2) as 지급율32
		  ,round(isnull(a.지급율33,0),2) as 지급율33
		  ,round(isnull(a.지급율34,0),2) as 지급율34
		  ,round(isnull(a.지급율35,0),2) as 지급율35
		  ,round(isnull(a.지급율36,0),2) as 지급율36

		  ,round(isnull(a.초회수수료율,0)
		  +isnull(a.지급율01,0)
		  +isnull(a.지급율02,0)
		  +isnull(a.지급율03,0)
		  +isnull(a.지급율04,0)
		  +isnull(a.지급율05,0)
		  +isnull(a.지급율06,0)
		  +isnull(a.지급율07,0)
		  +isnull(a.지급율08,0)
		  +isnull(a.지급율09,0)
		  +isnull(a.지급율10,0)
		  +isnull(a.지급율11,0)
		  +isnull(a.지급율12,0)
		  +isnull(a.지급율13,0)
		  +isnull(a.지급율14,0)
		  +isnull(a.지급율15,0)
		  +isnull(a.지급율16,0)
		  +isnull(a.지급율17,0)
		  +isnull(a.지급율18,0)
		  +isnull(a.지급율19,0)
		  +isnull(a.지급율20,0)
		  +isnull(a.지급율21,0)
		  +isnull(a.지급율22,0)
		  +isnull(a.지급율23,0)
		  +isnull(a.지급율24,0)
		  +isnull(a.지급율25,0)
		  +isnull(a.지급율26,0)
		  +isnull(a.지급율27,0)
		  +isnull(a.지급율28,0)
		  +isnull(a.지급율29,0)
		  +isnull(a.지급율30,0)
		  +isnull(a.지급율31,0)
		  +isnull(a.지급율32,0)
		  +isnull(a.지급율33,0)
		  +isnull(a.지급율34,0)
		  +isnull(a.지급율35,0)
		  +isnull(a.지급율36,0),2) as 총지급율

		  ,a.구분,a.종료구분
		  ,a.등록자
		  ,(select 사원명 from 사원마스터 (NOLOCK) where 사원코드 = a.등록자) AS 등록자명									       
     from [dbo].[지급_유지규정] a   
	      LEFT OUTER JOIN SY_HRCODE B (NOLOCK) ON A.보험사코드 = B.CD_CODE AND B.CL_CODE = 'IS01'
		  LEFT OUTER JOIN 점포마스터 C (NOLOCK) ON A.본부 = C.점포코드
		  LEFT OUTER JOIN 점포마스터 D (NOLOCK) ON A.지사 = D.점포코드
		  LEFT OUTER JOIN 점포마스터 E (NOLOCK) ON A.지점 = E.점포코드

	 
