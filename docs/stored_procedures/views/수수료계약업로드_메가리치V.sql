





 -- 신전산 MegaNet 반영 완료

 
CREATE view [dbo].[수수료계약업로드_메가리치V]
as

select a.적용월, 
       a.수금사원, a.수수료직급, a.계약일자, a.보험사, a.증권번호, a.상품종류, a.보험료, a.환산보험료, 
       a.환산2차, a.환산3차, a.효율성적, a.상품명, a.납입방법, 
       a.납입기간, a.계약상태,   a.상태변경일자, a.종납회차, a.지급구분, a.분급회차, a.계약자, a.지급타입, a.등록자, 
       b.사원명, 
	   B.사업단 AS 본부코드, ISNULL(B.사업단명,'') AS 본부명, 
	   B.본부   AS 지사코드, ISNULL(B.본부명,'')   AS 지사명, 
	   B.지점   AS 지점코드, ISNULL(B.지점명,'')   AS 지점명, 
	   ISNULL(B.센터,'') AS 센터코드, ISNULL(B.센터명,'') AS 센터명,
	   ISNULL(B.팀,'')   AS 팀코드, ISNULL(B.팀명,'')   AS 팀명
  FROM 수수료계약업로드_메가리치 A (NOLOCK)
       LEFT OUTER JOIN 사원마스터V B (NOLOCK) ON A.수금사원 = B.사원코드
 
