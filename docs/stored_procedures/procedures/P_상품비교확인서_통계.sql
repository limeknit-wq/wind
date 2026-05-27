/*
  상품비교확인서 통계
  IC,Kim
  2018.01.02
*/
-- P_상품비교확인서_통계 '20','0000000001','20171201','20171231'
CREATE proc P_상품비교확인서_통계
@통계구분    varchar(2) = '10',
@점포코드    varchar(10) = '',
@시작일자    varchar(8)  = '',
@종료일자    varchar(8)  = ''
as

set nocount on;

--  상품비교확인서 통계  /////////////////
/* 
  select a.* from 상품비교확인서_이력v a
      inner join F_ORG_TopDown('0000000001') b on a.직상점포코드 = b.점포코드
    where 신청일자 between '20171201' and '20171231'
*/

if @통계구분 = '10' 
 -- 지사별 확인서 생성통계	
  select a.본부명,a.지사명,count(*) 건수 from 상품비교확인서_이력v a
      inner join F_ORG_TopDown(@점포코드) b on a.직상점포코드 = b.점포코드
    where 신청일자 between @시작일자 and @종료일자 
	group by a.본부명, a.지사명
	order by a.본부명, a.지사명

if @통계구분 = '20' 
 -- 보험사별
  select a.청약상품_보험사,count(*) 건수 from 상품비교확인서_이력v a
      inner join F_ORG_TopDown(@점포코드) b on a.직상점포코드 = b.점포코드
    where 신청일자 between @시작일자 and @종료일자
	group by a.청약상품_보험사

if @통계구분 = '30' 
 -- 상품별 
  select a.청약상품_보험사, a.청약상품명,count(*) 건수 from 상품비교확인서_이력v a
      inner join F_ORG_TopDown(@점포코드) b on a.직상점포코드 = b.점포코드
    where 신청일자 between @시작일자 and @종료일자
	group by a.청약상품_보험사, a.청약상품명
	
if @통계구분 = '40' 
 -- 일자별
   select a.신청일자,count(*) 건수 from 상품비교확인서_이력v a
      inner join F_ORG_TopDown(@점포코드) b on a.직상점포코드 = b.점포코드
    where 신청일자 between @시작일자 and @종료일자
	group by a.신청일자

if @통계구분 = '50' 
 -- 년월별...
  select a.신청년월,count(*) 건수 from 상품비교확인서_이력v a
      inner join F_ORG_TopDown(@점포코드) b on a.직상점포코드 = b.점포코드
    where 신청일자 between @시작일자 and @종료일자
	group by a.신청년월

