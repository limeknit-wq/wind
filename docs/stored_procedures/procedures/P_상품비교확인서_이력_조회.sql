/*
  - 상품비교 확인서 이력조회 Proc
    조회

  IC,Kim
  2017.12.27
*/
-- P_상품비교확인서_이력_조회 '20171201','20171231','0000000001' 
CREATE proc [dbo].[P_상품비교확인서_이력_조회] 
  @시작일자         AS VARCHAR(8) = '' 
, @종료일자         AS VARCHAR(8) = ''
, @점포코드         as varchar(10) = ''
, @설계사원코드     AS VARCHAR(10) = ''
, @증권번호         AS VARCHAR(50) = '' 

, @고객명           AS VARCHAR(80) = ''

, @청약보험사       AS VARCHAR(10) = ''   -- gasys..SY_보험사코드.보험사코드
, @청약상품         AS VARCHAR(20) = ''   -- gasys..SY_상품비교정보.SEQ

as

set nocount on;
  
 select a.일련번호, a.설계신청번호,a.신청일자, a.고객명, a.고객생년월일,a.사업자번호,
        a.청약상품_보험사, a.청약상품명, a.비교상품군분류,
		a.증권번호, a.계약일자, 
		a.설계사원코드, a.설계사원명 ,a.본부명, a.지사명, a.지점명,a.팀명, a.생성여부		
   from 상품비교확인서_이력v a
   inner join F_ORG_TopDown(@점포코드) b on a.직상점포코드 = b.점포코드
   where 신청일자 between @시작일자 and @종료일자
     and 설계사원코드 like isnull(@설계사원코드,'') + '%'
	 and isnull(증권번호,'') like isnull(@증권번호,'')+'%'
	 and 고객명 like isnull(@고객명,'')+'%'
	 and 청약보험사 like isnull(@청약보험사,'')+'%'
	 and 청약상품 like '%'+isnull(@청약상품,'')+'%'  
order by 등록일자 desc
 
  
