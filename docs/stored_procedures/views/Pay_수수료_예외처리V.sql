

create view [dbo].[Pay_수수료_예외처리V]
as

select a.업적년월, a.일련번호, a.수금사원, b.사원명 as 수금사원명, a.예외구분, a.제휴사코드, 
       c.NM_CODE AS 제휴사명, c.STR_RELATION2 AS 제휴사구분, a.증권번호, 
       a.본부코드, d.점포명 AS 본부명, 
	   a.지사코드, e.점포명 AS 지사명, 
	   a.지점코드, f.점포명 AS 지점명, 
	   a.팀코드,   g.점포명 AS 팀명, 
	   a.지급구분, a.수수료명, a.지급액, 
	   a.사용인코드,a.수수료여부, a.비고, 
	   a.등록자, a.시스템일자
  from Pay_수수료_예외처리 a (nolock)

       LEFT OUTER JOIN 사원마스터 AS b WITH (nolock) ON a.수금사원 = b.사원코드
	   LEFT OUTER JOIN SY_HRCODE  AS c WITH (nolock) ON a.제휴사코드 = c.CD_CODE AND c.CL_CODE = 'IS01'

       LEFT OUTER JOIN 점포마스터 AS d WITH (nolock) ON a.본부코드 = d.점포코드
       LEFT OUTER JOIN 점포마스터 AS e WITH (nolock) ON a.지사코드 = e.점포코드
       LEFT OUTER JOIN 점포마스터 AS f WITH (nolock) ON a.지점코드 = f.점포코드
       LEFT OUTER JOIN 점포마스터 AS g WITH (nolock) ON a.팀코드 = g.점포코드
      
	  
	  
