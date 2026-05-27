 
/*
  항목별 마감처리
  2017.10.20
  IC,Kim
*/
CREATE proc P_Pay_항목별_마감처리 
@업적년월       varchar(8)='', 
@항목구분       varchar(30)='',
@마감구분       varchar(1)='T',
@등록사원코드   varchar(10)
as
  

  set nocount on;
     
	 set @마감구분 = isnull(@마감구분,'T')

	 if not exists(select 1 from 마감마스터 where 업적년월 =@업적년월) begin

	    if @항목구분 = '지사분담금' 
			insert into 마감마스터 (업적년월,지사분담금마감,등록사원코드,수정사원코드)
			select @업적년월,@마감구분,@등록사원코드,@등록사원코드 
 
         if @항목구분 = '예외처리_지급' 
			insert into 마감마스터 (업적년월,예외처리마감_지급,등록사원코드,수정사원코드)
			select @업적년월,@마감구분,@등록사원코드,@등록사원코드 

	 end
	 else begin
	   
	    if @항목구분 = '지사분담금' 
			 update a
				set 지사분담금마감 = 'T',
					수정사원코드 = @등록사원코드 ,
					수정일자     = getdate()
			  from 마감마스터 a 
			  where 업적년월 = @업적년월 

        if @항목구분 = '예외처리_지급' 
			 update a
				set 예외처리마감_지급 = 'T',
					수정사원코드 = @등록사원코드 ,
					수정일자     = getdate()
			  from 마감마스터 a 
			  where 업적년월 = @업적년월 
	  end
	   