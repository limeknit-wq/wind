

 


CREATE VIEW [dbo].[OG_DEPT_MST_2V]   -- 조직명셋팅...
AS
SELECT  a.CD_DEPT  , a.NM_DEPT,a.NM_DEPT_S,
        a.CD_DEPT00,  b.NM_DEPT as NM_DEPT00,
		a.CD_DEPT01,  c.NM_DEPT as NM_DEPT01,
        a.CD_DEPT02,  d.NM_DEPT as NM_DEPT02, 
		a.CD_DEPT03,  e.NM_DEPT as NM_DEPT03,
		a.CD_DEPT04,  f.NM_DEPT as NM_DEPT04,
		a.CD_DEPT05,  g.NM_DEPT as NM_DEPT05,  
		a.CD_DEPT06,  h.NM_DEPT as NM_DEPT06, 
		a.CD_DEPT07,  i.NM_DEPT as NM_DEPT07, 
		a.CD_DEPT08,  j.NM_DEPT as NM_DEPT08,  
		a.CD_DEPT09,  k.NM_DEPT as NM_DEPT09,
		a.CD_DEPT10,  l.NM_DEPT as NM_DEPT10,
		a.DT_FROM, a.DT_TO, --a.DT_CHANGE, a.CHANGEGBN, a.REMARK, 
		a.NO_REGIST,  a.DT_REGIST, a.NO_MODIFY, a.DT_MODIFY, --a.SEQNO
		a.NO_LEVEL,   a.YN_USE, a.CD_DIVISION,m.NM_DEPT as NM_DIVISION,a.NO_SORT
  FROM OG_DEPT_MST AS a (nolock) 
       LEFT OUTER JOIN OG_DEPT_MST AS b (nolock) ON isnull(a.CD_DEPT00,'') <> '' and a.CD_DEPT00 = b.CD_DEPT  --Lvl = 0
	   LEFT OUTER JOIN OG_DEPT_MST AS c (nolock) ON isnull(a.CD_DEPT01,'') <> '' and a.CD_DEPT01 = c.CD_DEPT  --Lvl = 1
	   LEFT OUTER JOIN OG_DEPT_MST AS d (nolock) ON isnull(a.CD_DEPT02,'') <> '' and a.CD_DEPT02 = d.CD_DEPT  --Lvl = 2
	   LEFT OUTER JOIN OG_DEPT_MST AS e (nolock) ON isnull(a.CD_DEPT03,'') <> '' and a.CD_DEPT03 = e.CD_DEPT  --Lvl = 3
	   LEFT OUTER JOIN OG_DEPT_MST AS f (nolock) ON isnull(a.CD_DEPT04,'') <> '' and a.CD_DEPT04 = f.CD_DEPT  --Lvl = 4
	   LEFT OUTER JOIN OG_DEPT_MST AS g (nolock) ON isnull(a.CD_DEPT05,'') <> '' and a.CD_DEPT05 = g.CD_DEPT  --Lvl = 5
	   LEFT OUTER JOIN OG_DEPT_MST AS h (nolock) ON isnull(a.CD_DEPT06,'') <> '' and a.CD_DEPT06 = h.CD_DEPT  --Lvl = 6
	   LEFT OUTER JOIN OG_DEPT_MST AS i (nolock) ON isnull(a.CD_DEPT07,'') <> '' and a.CD_DEPT07 = i.CD_DEPT  --Lvl = 7
	   LEFT OUTER JOIN OG_DEPT_MST AS j (nolock) ON isnull(a.CD_DEPT08,'') <> '' and a.CD_DEPT08 = j.CD_DEPT  --Lvl = 8
	   LEFT OUTER JOIN OG_DEPT_MST AS k (nolock) ON isnull(a.CD_DEPT09,'') <> '' and a.CD_DEPT09 = k.CD_DEPT  --Lvl = 9
	   LEFT OUTER JOIN OG_DEPT_MST AS l (nolock) ON isnull(a.CD_DEPT10,'') <> '' and a.CD_DEPT10 = l.CD_DEPT  --Lvl = 10	   
       LEFT OUTER JOIN OG_DEPT_MST AS m (nolock) ON isnull(a.CD_DIVISION,'') <> '' and a.CD_DIVISION = m.CD_DEPT  -- 상위 조직명
 where a.CD_DEPT00 is not null 
  -- and a.YN_USE = 'T'
  --  AND CONVERT(varchar(6),getdate(),112) between a.DT_FROM and a.DT_TO

 












