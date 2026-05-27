

create proc [dbo].[P_Pay_손해보험_기준율]
  @구분        char(1) = 'i',
  @업적년월    varchar(8)='', 
  @보험사명    varchar(50)='',
  @수수료명    varchar(100) = '',
  @구분코드    varchar(300) = '',
  @기준실적    numeric(10,3)=0
  as
    
 if @구분='i' begin
  
     update Pay_손해보험_기준율 
	    set 기준실적 = @기준실적
	  where 업적년월 = @업적년월
	    and 보험사   = @보험사명
	    and 수수료명 = @수수료명
        and 구분코드 = @구분코드 

	 if @@ROWCOUNT  = 0 
	    insert into Pay_손해보험_기준율 (업적년월,보험사,수수료명,구분코드,기준실적)
		values ( @업적년월,@보험사명,@수수료명,@구분코드,@기준실적)
		
 end 
 if @구분 = 'd' begin  
     delete Pay_손해보험_기준율 where 업적년월 = @업적년월 and 보험사 = @보험사명 and 수수료명 = @수수료명 and 구분코드 = @구분코드
 end
    
