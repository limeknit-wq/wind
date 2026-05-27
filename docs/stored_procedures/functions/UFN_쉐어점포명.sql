-- Type: SQL_SCALAR_FUNCTION

 /*
   임대료 관리에서,  쉐어점포명을 가져오는 Func
   2019.03.06
   IC,Kim

   select dbo.UFN_쉐어점포명(20) 
 */
CREATE FUNCTION [dbo].[UFN_쉐어점포명]

(
 @임대료_일련번호	AS  int
--@쉐어계약시작일    as  varchar(8),
--@쉐어계약종료일    as varchar(8)
)
RETURNS VARCHAR(200)

AS
 
BEGIN

    DECLARE @RTN_VAL  AS VARCHAR(200) = ''; 
	 
	with 쉐어점포(점포명) as (
	  select isnull(b.점포명,'') 점포명
		from 점포_임대료_쉐어 a
			inner join 점포마스터 b on a.쉐어점포코드 = b.점포코드 
	   where 임대료_일련번호 = @임대료_일련번호
	--	  and convert(varchar(8),getdate(),112) between 쉐어계약시작일 and 쉐어계약종료일
		 ) 
	  select @RTN_VAL = 쉐어점포명 from ( 
	      select   top 1 STUFF(( select ',' + 점포명 from 쉐어점포 for xml path('')),1,1,'')  as 쉐어점포명  
	      from 쉐어점포 as A
	  ) A 
	 

    RETURN @RTN_VAL;

END
  