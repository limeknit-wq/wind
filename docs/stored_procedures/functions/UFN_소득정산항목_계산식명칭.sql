-- Type: SQL_SCALAR_FUNCTION
/*
  - 소득정산항목_계산식명칭을 코드에서 한글명칭으로
  - IC,kim  2016.03.18

  select dbo.UFN_소득정산항목_계산식명칭(보험사코드,항목구분코드,항목코드),* from 원수사별소득정산항목_계산식  where 보험사코드 ='ISR105' and 항목구분코드='C01' and 항목코드 = '109' 
  select dbo.UFN_소득정산항목_계산식명칭('ISR105','C01','109')
*/
 CREATE function [dbo].[UFN_소득정산항목_계산식명칭] (
 @보험사코드	AS  NVARCHAR(10), 
 @항목구분코드	AS	NVARCHAR(20),
 @항목코드		AS	NVARCHAR(20)
)
RETURNS VARCHAR(100)

AS
 
BEGIN

  declare @임시_계산식 Table
(
    코드   varchar(50),
	명칭    varchar(100)
)
	  declare @원문 varchar(50), @원문계산식 nvarchar(100), 
	          @코드 varchar(10), @명칭 varchar(80) 

	  select  @원문 = replace(replace(replace(replace(계산식,'+',','),'-',','),'*',','),' ',''),
	          @원문계산식 = 계산식
	     from 원수사별소득정산항목_계산식 where 보험사코드 =@보험사코드 and 항목구분코드=@항목구분코드 and 항목코드 = @항목코드
	  
	    if @원문 <> '' begin

				 insert into @임시_계산식
				 select INITEMGBCD+INITEMCD 코드,INITEMNM 명칭  
				   from is_incomeitemcode 
				  where ISRCORPCD=@보험사코드 --and INITEMGBCD=@항목구분코드 
				    and useyn = 'T' and yn_rate ='F'
					and (INITEMGBCD+INITEMCD) in ( SELECT VAL1 FROM  dbo.[FN_SPLIT](@원문,',')) 
	  
				-- 테이블의 필드명
				DECLARE BB CURSOR FOR 
				select 코드, 명칭 from @임시_계산식
	      
				OPEN BB;
	     		  
				FETCH BB INTO  @코드,@명칭;
	     
				while @@fetch_status <> -1
				begin
		    
				   set @원문계산식 = replace(@원문계산식,@코드,@명칭); 
		   
				   FETCH BB INTO  @코드,@명칭;
	     
				end
	     
				CLOSE BB;
				deallocate BB;  	   
	    end
	 
    RETURN @원문계산식;

END

