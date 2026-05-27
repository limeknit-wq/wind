




CREATE VIEW [dbo].[지급_유지규정_메가에프V]
AS			   			   	
	select	a.SEQ,a.본부,c.점포명 as 본부명,a.지사,d.점포명 as 지사명,a.지점,e.점포명 as 지점명
			,a.센터,h.점포명 as 센터명
			,a.팀,f.점포명 as 팀명
			,a.사원코드,g.사원명
			,a.보험사코드,b.NM_CODE as 보험사명,b.STR_RELATION2 as 보험사구분
			,a.규정타입, ISNULL(Y.NM_CODE,'') AS 규정타입명,a.규정타입적용
			,a.상품구분, a.납입시작, a.납입종료, a.납입주기, a.상품코드, a.상품명, a.지급기준
			,a.시작일자,a.종료일자,a.보험보증,a.초회지급기준,a.수수료직급
			
			,round(isnull(a.총지급회차,0),3) as 총지급회차
			,round(isnull(a.선지급월,0),3) as 선지급월
			,round(isnull(a.연체,0),3) as 연체
			,round(isnull(a.수금이관,0),3) as 수금이관
			,round(isnull(a.초회수수료율,0),3) as 초회수수료율
			,round(isnull(a.지급율01,0),3) as 지급율01
			,round(isnull(a.지급율02,0),3) as 지급율02
			,round(isnull(a.지급율03,0),3) as 지급율03
			,round(isnull(a.지급율04,0),3) as 지급율04
			,round(isnull(a.지급율05,0),3) as 지급율05
			,round(isnull(a.지급율06,0),3) as 지급율06
			,round(isnull(a.지급율07,0),3) as 지급율07
			,round(isnull(a.지급율08,0),3) as 지급율08
			,round(isnull(a.지급율09,0),3) as 지급율09
			,round(isnull(a.지급율10,0),3) as 지급율10
			,round(isnull(a.지급율11,0),3) as 지급율11
			,round(isnull(a.지급율12,0),3) as 지급율12
			,round(isnull(a.지급율13,0),3) as 지급율13
			,round(isnull(a.지급율14,0),3) as 지급율14
			,round(isnull(a.지급율15,0),3) as 지급율15
			,round(isnull(a.지급율16,0),3) as 지급율16
			,round(isnull(a.지급율17,0),3) as 지급율17
			,round(isnull(a.지급율18,0),3) as 지급율18
			,round(isnull(a.지급율19,0),3) as 지급율19
			,round(isnull(a.지급율20,0),3) as 지급율20
			,round(isnull(a.지급율21,0),3) as 지급율21
			,round(isnull(a.지급율22,0),3) as 지급율22
			,round(isnull(a.지급율23,0),3) as 지급율23
			,round(isnull(a.지급율24,0),3) as 지급율24
			,round(isnull(a.지급율25,0),3) as 지급율25
			,round(isnull(a.지급율26,0),3) as 지급율26
			,round(isnull(a.지급율27,0),3) as 지급율27
			,round(isnull(a.지급율28,0),3) as 지급율28
			,round(isnull(a.지급율29,0),3) as 지급율29
			,round(isnull(a.지급율30,0),3) as 지급율30
			,round(isnull(a.지급율31,0),3) as 지급율31
			,round(isnull(a.지급율32,0),3) as 지급율32
			,round(isnull(a.지급율33,0),3) as 지급율33
			,round(isnull(a.지급율34,0),3) as 지급율34
			,round(isnull(a.지급율35,0),3) as 지급율35
			,round(isnull(a.지급율36,0),3) as 지급율36
			,round(isnull(a.지급율37,0),3) as 지급율37
			,round(isnull(a.지급율38,0),3) as 지급율38
			,round(isnull(a.지급율39,0),3) as 지급율39
			,round(isnull(a.지급율40,0),3) as 지급율40
			,round(isnull(a.지급율41,0),3) as 지급율41
			,round(isnull(a.지급율42,0),3) as 지급율42
			,round(isnull(a.지급율43,0),3) as 지급율43
			,round(isnull(a.지급율44,0),3) as 지급율44
			,round(isnull(a.지급율45,0),3) as 지급율45
			,round(isnull(a.지급율46,0),3) as 지급율46
			,round(isnull(a.지급율47,0),3) as 지급율47
			,round(isnull(a.지급율48,0),3) as 지급율48
			,round(isnull(a.지급율49,0),3) as 지급율49
			,round(isnull(a.지급율50,0),3) as 지급율50
			,round(isnull(a.지급율51,0),3) as 지급율51
			,round(isnull(a.지급율52,0),3) as 지급율52
			,round(isnull(a.지급율53,0),3) as 지급율53
			,round(isnull(a.지급율54,0),3) as 지급율54
			,round(isnull(a.지급율55,0),3) as 지급율55
			,round(isnull(a.지급율56,0),3) as 지급율56
			,round(isnull(a.지급율57,0),3) as 지급율57
			,round(isnull(a.지급율58,0),3) as 지급율58
			,round(isnull(a.지급율59,0),3) as 지급율59
			,round(isnull(a.지급율60,0),3) as 지급율60

			,round(isnull(a.초회수수료율,0)
			+isnull(a.지급율01,0)+isnull(a.지급율02,0)+isnull(a.지급율03,0)+isnull(a.지급율04,0)+isnull(a.지급율05,0)+isnull(a.지급율06,0)
			+isnull(a.지급율07,0)+isnull(a.지급율08,0)+isnull(a.지급율09,0)+isnull(a.지급율10,0)+isnull(a.지급율11,0)+isnull(a.지급율12,0)
			+isnull(a.지급율13,0)+isnull(a.지급율14,0)+isnull(a.지급율15,0)+isnull(a.지급율16,0)+isnull(a.지급율17,0)+isnull(a.지급율18,0)
			+isnull(a.지급율19,0)+isnull(a.지급율20,0)+isnull(a.지급율21,0)+isnull(a.지급율22,0)+isnull(a.지급율23,0)+isnull(a.지급율24,0)
			+isnull(a.지급율25,0)+isnull(a.지급율26,0)+isnull(a.지급율27,0)+isnull(a.지급율28,0)+isnull(a.지급율29,0)+isnull(a.지급율30,0)
			+isnull(a.지급율31,0)+isnull(a.지급율32,0)+isnull(a.지급율33,0)+isnull(a.지급율34,0)+isnull(a.지급율35,0)+isnull(a.지급율36,0)
			+isnull(a.지급율37,0)+isnull(a.지급율38,0)+isnull(a.지급율39,0)+isnull(a.지급율40,0)+isnull(a.지급율41,0)+isnull(a.지급율42,0)
			+isnull(a.지급율42,0)+isnull(a.지급율43,0)+isnull(a.지급율44,0)+isnull(a.지급율45,0)+isnull(a.지급율46,0)+isnull(a.지급율47,0)
			+isnull(a.지급율48,0)+isnull(a.지급율49,0)+isnull(a.지급율50,0)+isnull(a.지급율51,0)+isnull(a.지급율52,0)+isnull(a.지급율53,0)
			+isnull(a.지급율54,0)+isnull(a.지급율55,0)+isnull(a.지급율55,0)+isnull(a.지급율56,0)+isnull(a.지급율57,0)+isnull(a.지급율58,0)
			+isnull(a.지급율59,0)+isnull(a.지급율60,0)
			,3) as 총지급율

			,a.구분
			,a.종료구분
			,a.등록자
			,S.사원명 AS 등록자명
	from	지급_유지규정_메가에프 AS A (NOLOCK)
			LEFT OUTER JOIN SY_HRCODE	AS B (NOLOCK) ON A.보험사코드 = B.CD_CODE AND B.CL_CODE = 'IS01'
			LEFT OUTER JOIN 점포마스터	AS C (NOLOCK) ON A.본부 = C.점포코드
			LEFT OUTER JOIN 점포마스터	AS D (NOLOCK) ON A.지사 = D.점포코드
			LEFT OUTER JOIN 점포마스터	AS E (NOLOCK) ON A.지점 = E.점포코드
			LEFT OUTER JOIN 점포마스터	AS H(NOLOCK) ON  A.센터 = h.점포코드
			LEFT OUTER JOIN 점포마스터	AS F (NOLOCK) ON A.팀 = F.점포코드
			LEFT OUTER JOIN 사원마스터	AS G (NOLOCK) ON A.사원코드 = G.사원코드
			LEFT OUTER JOIN 사원마스터	AS S (NOLOCK) ON A.등록자 = S.사원코드
			LEFT OUTER JOIN SY_HRCODE	AS Y (NOLOCK) ON A.규정타입 = Y.CD_CODE AND Y.CL_CODE = 'IS500' --건별예외규정(FP유지규정)
