

   /*
     - 증명서 결재라인 셋팅
	 - 점포별 셋팅가능.
	 - IC,kim 2016.03.15
	 P_OrgCmpPgm_증명서결재라인 's','0000000'
   */
   CREATE proc [dbo].[P_OrgCmpPgm_증명서결재라인]
	   @구분           nvarchar(1) = 's',
	   @점포코드       nvarchar(10) = '',
	   @일련번호       int = 0,
	   @결재구분       nvarchar(10) = '',
	   @시작일자       nvarchar(8)  = '',
	   @종료일자       nvarchar(8)  = '',
	   @결재라인       nvarchar(10)  = '',
	   @결재사원코드   nvarchar(10)  = '',
	   @등록사원코드   nvarchar(10)  = ''
   as
      set nocount on
    

  if @구분 = 's'
   -- truncate table 증명서결제라인
   select a.점포코드,a.결재구분,b.점포명,a.일련번호,a.시작일자,a.종료일자,a.결재라인,a.결재사원코드 as 사원코드,c.사원명,c.직책 
     from 사원_증명서결재라인 a
          inner join 점포마스터 b on a.점포코드 = b.점포코드 
	      inner join 사원마스터v c on a.결재사원코드 = c.사원코드 
	where a.점포코드 = @점포코드 
	 -- and convert(varchar(8),getdate(),112) between a.시작일자 and a.종료일자 
   order by 종료일자 desc
 
 
  if @구분 = 'i' begin
    if (@일련번호 > 0)
	   update a 
			set 시작일자 = @시작일자, 종료일자 = @종료일자 ,
			    결재라인 = @결재라인, 결재구분 = @결재구분,
			    결재사원코드 = @결재사원코드 ,
				수정사원코드 = @등록사원코드,수정일자 = getdate() 
		   from 사원_증명서결재라인 a
		  where 점포코드 = @점포코드 
			and 일련번호 = @일련번호
    else begin
			 -- 기자료 있으면, 종료일자 셋팅...
		   update a
			  set 종료일자 = convert(char(8),DATEADD(DAY,-1,@시작일자),112),
			      수정사원코드 = @등록사원코드,수정일자 = getdate() ,
				  결재라인 = @결재라인 
			 from 사원_증명서결재라인 a
			where a.점포코드 = @점포코드
			  and a.일련번호 = ( select max(일련번호) from 사원_증명서결재라인 b
								  where b.점포코드 = a.점포코드)

			 insert into 사원_증명서결재라인(점포코드,결재구분,시작일자,종료일자,결재라인,결재사원코드,등록사원코드)
			 select @점포코드,@결재구분,@시작일자,'99991231',@결재라인,@결재사원코드,@등록사원코드
			  
    end
  end

  if @구분 = 'd'
     delete 사원_증명서결재라인 where 점포코드 = @점포코드 and 일련번호 = @일련번호 
	  
