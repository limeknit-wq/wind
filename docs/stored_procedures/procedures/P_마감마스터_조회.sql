


CREATE proc [dbo].[P_마감마스터_조회] 
@구분        varchar(1) = 's',
@마감년월    varchar(6) = ''
as
  set nocount on;

  if @구분 = 's'

	 select 본부코드, (select 점포명 from 점포마스터 where 점포코드 = a.본부코드) as 사업단명  
		, 마감년월, 계약마감, 예외처리마감, 수입수수료오픈일, 급여조직오픈일, 급여개인오픈일, 비고 
		, (select 사원명 from 사원마스터 where 사원코드 = a.작업자) as 작업자, convert(varchar(8), 수정일자, 112) as 수정일자 
		, convert(varchar(8), 시스템일자, 112) as 시스템일자  
		from 마감마스터 a  
		where 마감년월 = @마감년월
		order by 마감년월 desc  


