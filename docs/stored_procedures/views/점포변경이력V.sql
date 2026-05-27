





 
CREATE VIEW [dbo].[점포변경이력V]  -- 현재시점
AS
SELECT  a.일련번호,
        a.점포코드,    m.점포명, a.직상점포코드, m.사용여부, m.순서1, m.순서2,-- m.순서3,
		a.순서 as 순서3,
		m.점포분류,
        a.회사코드,    b.점포명 as 회사명,
		a.채널 as 사업단,      c.점포명 as 사업단명,
        a.본부,                d.점포명 as 본부명, 
		--a.사업단,      e.점포명 as 사업단명,
		a.지사 as 지점,        f.점포명 as 지점명,
		a.지점 as 센터,        g.점포명 as 센터명, 
		a.팀,          h.점포명 as 팀명, 
		a.점포코드01,  i.점포명 as 점포명01, 
		a.점포코드02,  j.점포명 as 점포명02,  
		a.점포코드03,  k.점포명 as 점포명03,
		a.점포코드04,  l.점포명 as 점포명04,
		a.점포구분,
		a.Mentor사번, a.MP사번, a.EP사번,
		a.시작년월, a.종료년월, a.개편일자, a.개편구분, a.개편사유, a.등록사원코드,  a.등록일자, a.수정사원코드, a.수정일자
  FROM 점포변경이력 AS a (nolock) 
       LEFT OUTER JOIN 점포마스터 AS b (nolock) ON isnull(a.회사코드,'') <> ''    and a.회사코드   = b.점포코드   --Lvl = 0
	   LEFT OUTER JOIN 점포마스터 AS c (nolock) ON isnull(a.채널,'') <> ''        and a.채널       = c.점포코드   --Lvl = 1
	   LEFT OUTER JOIN 점포마스터 AS d (nolock) ON isnull(a.본부,'') <> ''        and a.본부       = d.점포코드   --Lvl = 2
	   LEFT OUTER JOIN 점포마스터 AS e (nolock) ON isnull(a.사업단,'') <> ''      and a.사업단     = e.점포코드   --Lvl = 3
	   LEFT OUTER JOIN 점포마스터 AS f (nolock) ON isnull(a.지사,'') <> ''        and a.지사       = f.점포코드   --Lvl = 4
	   LEFT OUTER JOIN 점포마스터 AS g (nolock) ON isnull(a.지점,'') <> ''        and a.지점       = g.점포코드   --Lvl = 5
	   LEFT OUTER JOIN 점포마스터 AS h (nolock) ON isnull(a.팀,'') <> ''          and a.팀         = h.점포코드   --Lvl = 6
	   LEFT OUTER JOIN 점포마스터 AS i (nolock) ON isnull(a.점포코드01,'') <> ''  and a.점포코드01 = i.점포코드   --Lvl = 7
	   LEFT OUTER JOIN 점포마스터 AS j (nolock) ON isnull(a.점포코드02,'') <> ''  and a.점포코드02 = j.점포코드   --Lvl = 8
	   LEFT OUTER JOIN 점포마스터 AS k (nolock) ON isnull(a.점포코드03,'') <> ''  and a.점포코드03 = k.점포코드   --Lvl = 9
	   LEFT OUTER JOIN 점포마스터 AS l (nolock) ON isnull(a.점포코드04,'') <> ''  and a.점포코드04 = l.점포코드   --Lvl = 10
	   LEFT OUTER JOIN 점포마스터 AS m (nolock) ON a.점포코드 = m.점포코드   --Lvl = 10
 where CONVERT(varchar(8),getdate(),112) between a.시작년월 and a.종료년월 

  












