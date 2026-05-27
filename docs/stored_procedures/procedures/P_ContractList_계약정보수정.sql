

/*
 -- 계약리스트에서 계약정보 수정,  계약상태_지사, 계약자명
 -- 2017.03.10 ic,Kim
*/

create proc [dbo].[P_ContractList_계약정보수정] 
 @보험사코드     varchar(10) ='',
 @증권번호       varchar(30) ='',
 @계약상태_지사  varchar(10) ='',
 @계약자명       varchar(30) ='',
 @작업사원코드   varchar(10) =''
as

 set nocount on;
  

	 update a 
		set 계약상태_지사 = @계약상태_지사 ,
			계약자명      = @계약자명 ,
			수정사원코드  = @작업사원코드,
			수정일자      = getdate()
	   from 계약마스터 a
	  where 보험사코드 = @보험사코드
		and 증권번호 = @증권번호 
	
 		 
