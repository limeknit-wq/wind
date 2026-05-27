


 
CREATE VIEW [dbo].[사원점포변경이력_시점별V]
AS
SELECT  a.사원코드, hu.사원명,
        --a.지점 as 점포코드, 
		--g.점포명 as 점포명,
		ISNULL(f.점포코드,d.점포코드) as 점포코드 ,isnull(f.점포명,d.점포명) as 점포명,
		a.회사코드,    b.점포명 as 회사명,
		'' 채널, '' 채널명,
		a.채널 as 사업단,        c.점포명 as 사업단명,
        a.본부,        d.점포명 as 본부명, d.점포명_단축 as 단축본부명,
		 
		a.지사 as 지점,        f.점포명 as 지점명,
		isnull(a.지점,'') as 센터,   isnull(g.점포명,'') as 센터명,  
		a.팀,                  h.점포명 as 팀명, 
		'' 점포코드01,  '' 점포명01, 
		'' 점포코드02,  '' 점포명02,  
		'' 점포코드03,  '' 점포명03,
		'' 점포코드04,  '' 점포명04,
		a.멘토사원코드, a.MP사원코드,a.EP사원코드,  	       
		a.시작년월, a.종료년월, a.변경일자, a.변경구분, a.변경사유, 
		a.일련번호 ,a.직상점포코드, 
		a.등록사원코드,   a.등록일자,   ISNULL(S01.사원명,'') AS 등록사원명,
		a.수정사원코드,   a.수정일자,   ISNULL(S02.사원명,'') AS 수정사원명,
		mnt.사원코드 +' '+mnt.사원명 as 멘토명,
		isnull(dbo.UFN_GET_NMCODE('IS10', a.직급코드),'') 직급 ,a.직급코드,
		a.직책코드, hu2.권한명 as 직책, a.직책위임월
   FROM 사원점포변경이력 AS a (nolock) 
       INNER JOIN 사원마스터 AS hu (nolock) ON a.사원코드 = hu.사원코드
       LEFT OUTER JOIN 점포마스터 AS b (nolock) ON isnull(a.회사코드,'') <> ''   and a.회사코드   = b.점포코드   --Lvl = 0
	   LEFT OUTER JOIN 점포마스터 AS c (nolock) ON isnull(a.채널,'') <> ''        and a.채널       = c.점포코드   --Lvl = 1
	   LEFT OUTER JOIN 점포마스터 AS d (nolock) ON isnull(a.본부,'') <> ''        and a.본부       = d.점포코드   --Lvl = 2
	   LEFT OUTER JOIN 점포마스터 AS e (nolock) ON isnull(a.사업단,'') <> ''      and a.사업단     = e.점포코드   --Lvl = 3
	   LEFT OUTER JOIN 점포마스터 AS f (nolock) ON isnull(a.지사,'') <> ''        and a.지사       = f.점포코드   --Lvl = 4
	   LEFT OUTER JOIN 점포마스터 AS g (nolock) ON isnull(a.지점,'') <> ''        and a.지점       = g.점포코드   --Lvl = 5
	   LEFT OUTER JOIN 점포마스터 AS h (nolock) ON isnull(a.팀,'') <> ''          and a.팀         = h.점포코드   --Lvl = 6
	  /* LEFT OUTER JOIN 점포마스터 AS i (nolock) ON isnull(a.점포코드01,'') <> ''  and a.점포코드01 = i.점포코드   --Lvl = 7
	   LEFT OUTER JOIN 점포마스터 AS j (nolock) ON isnull(a.점포코드02,'') <> ''  and a.점포코드02 = j.점포코드   --Lvl = 8
	   LEFT OUTER JOIN 점포마스터 AS k (nolock) ON isnull(a.점포코드03,'') <> ''  and a.점포코드03 = k.점포코드   --Lvl = 9
	   LEFT OUTER JOIN 점포마스터 AS l (nolock) ON isnull(a.점포코드04,'') <> ''  and a.점포코드04 = l.점포코드   --Lvl = 10
	   */
	   left outer join 사원마스터 as mnt (nolock) on a.멘토사원코드 = mnt.사원코드 
	   left outer join sy_권한관리 as hu2 (nolock) on a.직책코드 = hu2.권한코드

	   left outer join 사원마스터 as S01 (nolock) on a.등록사원코드 = S01.사원코드 
	   left outer join 사원마스터 as S02 (nolock) on a.수정사원코드 = S02.사원코드 

	  -- LEFT OUTER JOIN 점포마스터 AS m (nolock) ON hu.점포코드 = m.점포코드   --Lvl = 10 
  -- where CONVERT(varchar(6),getdate(),112) between a.시작년월 and a.종료년월

   





