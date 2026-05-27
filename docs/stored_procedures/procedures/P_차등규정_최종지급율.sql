
-- 신전산 MegaNet 반영 완료

create proc [dbo].[P_차등규정_최종지급율]
    @구분       char(1) = 'i',
	@적용일자	varchar(8) ='',
	@본부	    varchar(10) ='',
	@지사	    varchar(10) ='',
	@지점	    varchar(10) ='',
	@최종평가점수	varchar(20)='',
	@지급기준	varchar(20)='',
	@지급율		float = 0,
	@등록자	    varchar(15)  ='', 
	@비고	    varchar(100) =''
 as	

set nocount on

if @구분 = 'u'
   update 차등규정_최종지급율 
      set 사용구분 = 'N' 
    where isnull(본부코드,'') = @본부
      and isnull(지사코드,'') = @지사
      and isnull(지점코드,'') = @지점
      and isnull(사용구분,'') = 'Y'

if @구분 = 'i'
   insert into 차등규정_최종지급율(적용일자, 본부코드,지사코드,지점코드,최종평가점수,지급기준,지급율,사용구분,등록자, 비고)	 
    values(@적용일자, @본부, @지사, @지점, @최종평가점수,@지급기준,@지급율,'Y',@등록자, @비고)
 
