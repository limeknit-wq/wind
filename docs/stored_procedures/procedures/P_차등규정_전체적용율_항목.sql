
-- 신전산 MegaNet 반영 완료

create proc [dbo].[P_차등규정_전체적용율_항목]
@본부코드  varchar(15) = '',
@지사코드  varchar(15) = '',
@지점코드  varchar(15) = '' 
as
set nocount on

 
select b.평가항목 as 항목명, isnull(b.항목가중치,0) as 항목가중치  
  from 차등규정_전체적용율 b
 where b.SEQ = ( select max(SEQ) from 차등규정_전체적용율 where 평가항목 = b.평가항목)
   and b.사용구분 = 'Y'
   and b.본부코드 = @본부코드
   and isnull(b.지사코드,'') = @지사코드 
   and isnull(b.지점코드,'') = @지점코드
