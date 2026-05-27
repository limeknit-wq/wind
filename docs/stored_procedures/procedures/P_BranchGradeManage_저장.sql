
  
/*
  설명     : 지사등급조회에서 저장하기....
  작업자   : IC,KIM
  작업일자 : 2016.04.27
*/
-- P_BranchGradeManage_저장  
CREATE proc [dbo].[P_BranchGradeManage_저장]
  @점포코드           nvarchar(10) = '',
  @지사등급           nvarchar(10) = '',
  @평가공제율         nvarchar(10) = '',
  @점포구분           nvarchar(10) = '',
  @도입점포코드       nvarchar(10) = '',
  @ov개시년월         nvarchar(6)  = '',
  @사용여부           nvarchar(1)  = '',
  @수수료대상유무     nvarchar(1)  = '',
  @소득정산대상유무   nvarchar(1)  = '',
  @화면표시여부       nvarchar(1)  = '',
  @본점합산여부       nvarchar(1)  = '',
  @본점여부           nvarchar(1)  = '',
  @등록자사원코드     nvarchar(10) = ''
as
  begin
  set nocount on
   
   

   update 점포마스터
     set 
	  지사등급         = @지사등급          
	 ,평가공제율       = @평가공제율        
	 ,점포구분         = @점포구분          
	 ,도입점포코드     = @도입점포코드      
	 ,ov개시년월       = @ov개시년월        
	 ,사용여부         = case when @사용여부         ='1' then 'T' else 'F' end          
	 ,수수료대상유무   = case when @수수료대상유무   ='1' then 'T' else 'F' end      
	 ,소득정산대상유무 = case when @소득정산대상유무 ='1' then 'T' else 'F' end   
	 ,화면표시여부     = case when @화면표시여부     ='1' then 'T' else 'F' end  
	 ,지점합산여부     = case when @본점합산여부     ='1' then 'T' else 'F' end  
	 ,직할여부         = case when @본점여부         ='1' then 'T' else 'F' end  
	 ,수정사원코드     = @등록자사원코드
	 ,수정일자         = getdate()
   where 점포코드 = @점포코드 

 end
  
