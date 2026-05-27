
-- 신전산 MegaNet 반영 완료

create proc [dbo].[P_차등규정_전체적용율]
    @구분        char(1) = 'i', 
	@적용일자	varchar(8) ='',
	@본부	    varchar(10) ='',
	@지사	    varchar(10) ='',
	@지점	    varchar(10) ='',
	@평가항목	varchar(20)='',
	@항목가중치	float=0,
	@등록자	    varchar(15)  ='', 
	@비고	    varchar(100) =''
 as	
 set nocount on
  
  if @구분 = 'u'
    update 차등규정_전체적용율
       set 사용구분 = 'N' 
	 where isnull(본부코드,'') = @본부
	   and isnull(지사코드,'') = @지사
	   and isnull(지점코드,'') = @지점
	   and isnull(사용구분,'') = 'Y'

   if @구분 = 'i'    
      insert into 차등규정_전체적용율(적용일자, 본부코드,지사코드,지점코드,평가항목,항목가중치,사용구분,등록자, 비고)	 
      values(@적용일자, @본부, @지사, @지점, @평가항목,@항목가중치,'Y',@등록자, @비고)
  
