

CREATE proc [dbo].[P_SY_본부스텝정보조회]
    @본부코드 varchar(10) = ''
 as
   set nocount on;

   set @본부코드 = isnull(@본부코드,'0000000001')
 
   select * , case when 색상 = 'T' then '#d6e7d1ff' else 'white' end as bgcolor
    from SY_본부스텝정보 a  -- where 본부 = @본부코드
   order by 순서 
   

