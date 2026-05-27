
-- 신전산 MegaNet 반영 완료

CREATE proc [dbo].[P_차등규정_항목적용기준]
    @구분       char(1) = 'i',
	@적용일자	varchar(8) ='',
	@본부	    varchar(10) ='',
	@지사	    varchar(10) ='',
	@지점	    varchar(10) ='',
	@평가항목	varchar(20)='',
	@평가기준	numeric(18,3)=0,
	@평가점수	int=0,
    @사용구분	varchar(1)='Y',
	@등록자	    varchar(15)='', 
	@비고	    varchar(100)=''
 as	

set nocount on

if @구분 = 'u'
   update 차등규정_항목적용기준 
      set 사용구분 = 'N' 
    where isnull(본부코드,'') = @본부
      and isnull(지사코드,'') = @지사
      and isnull(지점코드,'') = @지점
      and 평가항목 = @평가항목 
      and isnull(사용구분,'') = 'Y'

if @구분 = 'i'
    insert into 차등규정_항목적용기준
           (적용일자, 본부코드,지사코드, 지점코드, 평가항목, 평가기준, 평가점수, 사용구분, 등록자, 비고)	 
     values(@적용일자, @본부, @지사, @지점, @평가항목,@평가기준, @평가점수,'Y', @등록자, @비고)
 


