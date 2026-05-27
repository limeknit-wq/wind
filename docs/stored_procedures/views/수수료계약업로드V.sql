



 -- 신전산 MegaNet 반영 완료

 
CREATE view [dbo].[수수료계약업로드V]
as

select a.적용월, 
       a.수금사원, a.수수료직급, a.계약일자, a.보험사, a.증권번호, a.상품종류, a.보험료, a.환산보험료, 
       a.환산2차, a.환산3차, a.효율성적, a.상품명, a.납입방법, 
       a.납입기간, a.계약상태,   a.상태변경일자, a.종납회차, a.지급구분, a.분급회차, a.계약자, a.지급타입, a.등록자, 
       b.사원명, 
	   b.사업단 AS 본부코드, ISNULL(b.사업단명,'') AS 본부명, 
	   b.본부   AS 지사코드, ISNULL(b.본부명,'') AS 지사명, 
	   b.지점   AS 지점코드, ISNULL(b.지점명,'') AS 지점명, 
	   b.센터     AS 팀코드,   ISNULL(b.센터명,'')   AS 팀명
  from 수수료계약업로드 a (nolock)
       left outer join 사원마스터V b (nolock) on a.수금사원 = b.사원코드
 
