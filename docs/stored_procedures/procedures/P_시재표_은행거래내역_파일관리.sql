
   /*
    -- 은행거래내용등록관리 => 파일 등록 및 삭제
	-- 2018.05,26
	-- IC,Kim
   */

 --  P_시재표_은행거래내역_파일관리 'd','3'

  create proc [dbo].[P_시재표_은행거래내역_파일관리] 
    @일련번호           bigint = 0, 
	@파일명             varchar(100) = '',
	@파일URL            varchar(300) = '',
	@작업사원코드       varchar(10) = ''
  as
     set nocount on;
	
	 declare @MSG varchar(100);
	    
	    update a
		    set 
			  파일명       = @파일명
			, 파일URL      = @파일URL
			, 수정사원코드 = @작업사원코드
			, 수정일자     = getdate()
         from 시재표_은행거래내역 a
	    where 일련번호 = @일련번호
 