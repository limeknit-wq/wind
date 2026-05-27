

/*
  - 수입수수료 업로드 추출패턴 저장
  - IC,kim
  - 2016.03.02
  -- exec P_PayUpload_보험사별_수입_추출패턴 's','보험사코드','테이블명','','','','',''
*/
CREATE proc [dbo].[P_PayUpload_보험사별_수입_추출패턴]
 @구분         char(1)     = 'i', 
 @보험사코드   varchar(15) = '',
 @테이블명     varchar(80) = '',
 @항목명       varchar(50) = '', 
 @수입위치     int  = 0,
 @엑셀위치     int  = 0,  
 @엑셀항목명   varchar(80) = '',
 @등록사원코드 varchar(10)=''
 as
  set nocount on

 declare @ERR_메시지 nvarchar(100) = ''

 if @보험사코드 ='' or @테이블명 = '' begin
	      set @ERR_메시지 = '  보험사코드 or 테이블명은 필수 항목입니다.  확인후 다시 등록하세요 !! ' 
	      Raiserror(@ERR_메시지,16, 1, '', '', '')
	      return -1
 end

 if @구분='i' begin
      
		 update RAW_보험사별_수입_추출패턴
			set 수입위치   = @수입위치, 
				엑셀위치   = @엑셀위치,
				엑셀항목명 = @엑셀항목명,
				등록사원코드 = @등록사원코드,
				최종작업일 = getdate()
		  where 보험사코드 = @보험사코드
			and 테이블명 = @테이블명
			and 항목명 = @항목명 
  
	 if @@ROWCOUNT  = 0   -- 신규등록이면...
	    insert into RAW_보험사별_수입_추출패턴(보험사코드,테이블명,항목명,수입위치,엑셀위치,엑셀항목명,등록사원코드,최종작업일)
		values (@보험사코드,@테이블명,@항목명,@수입위치,@엑셀위치,@엑셀항목명,@등록사원코드,getdate())
		
 end 
 if @구분 = 'd' begin  
     delete RAW_보험사별_수입_추출패턴 where 보험사코드 = @보험사코드 and 테이블명 = @테이블명 and 항목명 = @항목명   
 end

 if @구분 = 's' begin  
	   select * from RAW_보험사별_수입_추출패턴 where 보험사코드 = @보험사코드 and 테이블명 =@테이블명 order by convert(int,수입위치) 
 end
  

