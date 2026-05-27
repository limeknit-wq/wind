



 


 

CREATE VIEW [dbo].[점포마스터V]
AS
SELECT  a.점포코드,    a.점포명,a.점포명_단축,a.점포명_풀네임,a.홈피게시명,
        z.시작년월,
		z.종료년월,
        '0000000000' 회사코드,    '메가(주)' as 회사명,
		c.점포코드 사업단,   
		c.점포명 as 사업단명,
        z.본부,        d.점포명 as 본부명, d.점포명_단축 as 단축본부명,
		--'' 사업단,      -- e.점포명
		--'' as 사업단명,
		z.지사 as 지점,        f.점포명 as 지점명,
		z.지점 as 센터,        g.점포명 as 센터명,  
		z.팀,          h.점포명 as 팀명, 
		'' 점포코드01,  --i.점포명
		'' as 점포명01, 
		'' 점포코드02,  --j.점포명
		'' as 점포명02,  
		'' 점포코드03, -- k.점포명
		'' as 점포명03,
		'' 점포코드04,  --l.점포명
		'' as 점포명04,
		 
	a.점포분류,
	a.점포레벨,
	a.트리레벨,
	z.직상점포코드,
	a.지역코드,
	a.레벨위치,
	a.개설일자,
	a.폐쇄일자,
	a.최종개편일,
	a.최종개편사유,
	a.해외여부,
	a.그룹지점코드,
	a.섹션코드,
	a.계정구분,
	a.사용여부,   -- YN_USE
	a.화면표시여부,
	a.실적포함여부,
	 
	a.점포구분,
	a.폐점여부,
	a.입보확약서,
	a.주소,
	a.우편번호,
	a.휴대폰,
	a.전화번호,
	a.팩스번호,
	a.설립승인일,
	a.협회신고일,
	a.협회폐쇄일,
	a.협회지점번호,
	a.협회등록지점장코드,
	n.사원명 as 협회등록지점장명,
	n.휴대폰1+n.휴대폰2+n.휴대폰3 as 협회등록지점장휴대폰,
	a.사용인감번호,
	a.협회신고명,
	a.직할점포코드,
	a.직할여부,
	a.지점합산여부,
	a.본지사계약,
	a.수수료대상유무,    -- ACCAUTHORITY 
	a.소득정산대상유무,  -- YN_INCOME
	a.점포영업유무, 
	a.심사대상유무,
	a.지사등급,
	a.평가공제율,
	a.도입점포코드,
	a.ov개시년월,
	a.점포유형,
	a.지사버전정산대상,
	a.배출이전계약적용,
	a.과거조직코드,
	a.과거점포코드,
	a.과거직할점포코드,
	a.승감격여부,
	a.승감격일자,
	a.순서1,
	a.순서2,
	--a.순서3,
	z.순서 as 순서3,  -- 점포변경이력에서 순서를 가져온다.
	a.순서4,
	a.본지사계약제출지점장,
	a.등록사원코드,
	a.등록일자,
	a.수정사원코드,
	a.수정일자,
	m.점포명 as 직상점포명,
	a.대표자명 ,
	a.TM영업여부,
	a.관리책임자,
	a.책임자생년월일,
	a.협회신고구분,
	a.분담금대상여부,
	a.정산방식,
	a.협회등록유무,
	a.파트마감여부,
	a.OM,
	p.사원명 as OM명,
	p2.사원코드 as MP,
	p3.사원명 as MP명,
	a.모점포코드, 
	a.점포분할일자 ,
	a.사업단구분코드,
	a.평수 ,
	a.사업단고유코드 ,
	a.비고
  FROM 점포마스터 AS a with(index=idx_점포마스터_시작년월_종료년월_사용여부_회사코드 nolock)
       inner join 점포변경이력 as z (nolock) on a.점포코드 = z.점포코드    -- 점포변경이력 
		             and z.종료년월 = ( select max(종료년월) from 점포변경이력 (nolock) where 점포코드 = a.점포코드 )
      -- LEFT OUTER JOIN 점포마스터 AS b (nolock) ON isnull(z.회사코드,'') <> ''     and z.회사코드   = b.점포코드  --Lvl = 0
	   LEFT OUTER JOIN 점포마스터 AS c (nolock) ON isnull(z.채널,'') <> ''         and z.채널       = c.점포코드  --Lvl = 1
	   LEFT OUTER JOIN 점포마스터 AS d (nolock) ON isnull(z.본부,'') <> ''         and z.본부       = d.점포코드  --Lvl = 2
	   --LEFT OUTER JOIN 점포마스터 AS e (nolock) ON isnull(z.사업단,'') <> ''       and z.사업단     = e.점포코드  --Lvl = 3
	   LEFT OUTER JOIN 점포마스터 AS f (nolock) ON isnull(z.지사,'') <> ''         and z.지사       = f.점포코드  --Lvl = 4
	   LEFT OUTER JOIN 점포마스터 AS g (nolock) ON isnull(z.지점,'') <> ''         and z.지점       = g.점포코드  --Lvl = 5
	   LEFT OUTER JOIN 점포마스터 AS h (nolock) ON isnull(z.팀,'') <> ''	       and z.팀         = h.점포코드  --Lvl = 6
	   --LEFT OUTER JOIN 점포마스터 AS i (nolock) ON isnull(z.점포코드01,'') <> ''   and z.점포코드01 = i.점포코드  --Lvl = 7
	   --LEFT OUTER JOIN 점포마스터 AS j (nolock) ON isnull(z.점포코드02,'') <> ''   and z.점포코드02 = j.점포코드  --Lvl = 8
	   --LEFT OUTER JOIN 점포마스터 AS k (nolock) ON isnull(z.점포코드03,'') <> ''   and z.점포코드03 = k.점포코드  --Lvl = 9
	  -- LEFT OUTER JOIN 점포마스터 AS l (nolock) ON isnull(z.점포코드04,'') <> ''   and z.점포코드04 = l.점포코드  --Lvl = 10	   
       LEFT OUTER JOIN 점포마스터 AS m (nolock) ON isnull(a.직상점포코드,'') <> '' and a.직상점포코드 = m.점포코드  -- 상위 조직명
	   left outer join 사원마스터 as n (nolock) on a.협회등록지점장코드 = n.사원코드  -- 협회등록지점장명
	   left outer join 사원마스터 p(nolock) on a.OM = p.사원코드 
	   left outer join 점포_수수료지사장이력 p2(nolock) on a.점포코드 = p2.점포코드 and p2.일련번호 = (select max(일련번호) from 점포_수수료지사장이력 where 점포코드 = p2.점포코드)
	   left outer join 사원마스터 p3(nolock) on p2.사원코드 = p3.사원코드 
 -- where a.회사코드 is not null 
  -- and a.사용여부 = 'T'
  -- AND CONVERT(varchar(6),getdate(),112) between a.개설일자 and a.폐쇄일자
    




















