-- =============================================
-- Author:박병섭
-- Create date: 2017.05.17
-- Description:	수수료추출패턴 

-- exec P_수수료추출패턴 's','0000000001', '','mega2014','admin'  
-- =============================================

CREATE proc [dbo].[P_수수료추출패턴]
 @구분         char(1)    = 'i', 
 @본부코드	   varchar(10) = '',
 @항목명       varchar(80) = '',
 @회사코드     varchar(20) = '',
 @사원코드     varchar(20) = '', 
 @엑셀         varchar(3) ='',
 @수수료       varchar(3) ='',
 @엑셀항목명   varchar(80) = '',
 @작업자       varchar(50)=''
 as

 --if(@사원코드 = '130001') select @회사코드 = 'gasys'

 if @구분='i' begin
  
     update 수수료추출패턴 
	    set 엑셀		= @엑셀,
		    수수료		= @수수료,
			엑셀항목명	= @엑셀항목명
	  where 본부코드	= @본부코드
	    and 항목명		= @항목명
		and 회사코드	= @회사코드
		--and 보험사코드 = @보험사코드		
		--and 사원코드 = @사원코드
  
	 if @@ROWCOUNT  = 0 
	    insert into 수수료추출패턴 (본부코드,항목명,회사코드,사원코드,엑셀,수수료,엑셀항목명,작업자,최종작업일)
		values ( @본부코드,@항목명,@회사코드,@사원코드,@엑셀,@수수료,@엑셀항목명,@작업자,getdate())
		
 end 
 
 if @구분 = 'd' begin  
	delete 수수료추출패턴 where 본부코드 = @본부코드 and 항목명 = @항목명   
 end
 
 if @구분 = 's' begin
	select * from 수수료추출패턴 where 본부코드 = @본부코드 order by convert(int,수수료)
 end
