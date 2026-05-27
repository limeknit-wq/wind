
/*
  - 사용인코드 업로드 오류매칭 처리
  - 2017.08.29
  - IC,Kim
*/
create proc [dbo].[P_TBL_사용인코드_오류매칭]
@작업년월    varchar(6) = '',
@오류코드    varchar(3) = '',
@처리사원코드 varchar(15) = ''
as
     set nocount on;

   -- 1. 사용인코드상이, 오류매칭 완료후, 상태변경 

	 if @오류코드 = '001' begin	

		update a set 오류코드 = NULL,
		             작업자  = @처리사원코드
		  from TBL_사용인코드_업로드 a 
		   inner join 사원_사용인코드 b on a.보험사코드 = b.보험사코드 and a.사원코드 = b.사원코드 and a.사용인코드 = b.사용인코드  and 오류코드 ='001'
		where a.작업일자 like @작업년월+'%'

	 end	 



   -- 2. B코드여부확인 : 002 인사정보는 틀린데, 사용인코드가 매칭이 되는 경우... B코드여부 확인
	 
      if @오류코드 = '002' begin	

	    update a 
	       set 오류코드 = NULL ,
		       작업자  = @처리사원코드
		  from TBL_사용인코드_업로드 a  
	           inner join 사원_사용인코드 b on a.보험사코드 = b.보험사코드 and a.사용인코드 = b.사용인코드 and a.사원코드 = b.사원코드 and 오류코드 ='002'
		 where 작업일자 like @작업년월+'%'
          
      end


  -- 3. 인사정보&코드비매칭 : 003 사원매칭(x) , 사용인코드매칭(x)
    
	if @오류코드 = '003' begin	

        update a set 오류코드 = NULL, 
		             사원코드 = b.사원코드,
		             작업자  = @처리사원코드 
	   from TBL_사용인코드_업로드 a	 
	     inner join 사원_사용인코드 b on a.보험사코드 = b.보험사코드 and a.사용인코드 = b.사용인코드 and 오류코드='003'
	  where 작업일자  like @작업년월+'%'	
	   -- and isnull(인사등록여부,'') <> 'Y' 
	   -- and a.사원코드 is null

	end	 
	 
 -- 4. 해촉일자추가 : 004 해촉일자반영건...  
    
	if @오류코드 = '004' begin	

      update a set 오류코드 = NULL, 
	             --사원코드 = b.사원코드,
	             작업자  = @처리사원코드 
	   from TBL_사용인코드_업로드 a	 
	     inner join 사원_사용인코드 b on a.보험사코드 = b.보험사코드 and a.사용인코드 = b.사용인코드
		                                and isnull(b.종료일자,'99991231') not in ('','29991231','99991231') 
										and 오류코드='004'
	  where 작업일자  like @작업년월+'%'	
	   -- and isnull(인사등록여부,'') <> 'Y' 
	   -- and a.사원코드 is null

	end	 
	 
  -- 5. 위해촉여부확인 : 005 , 원수사 원장은 위촉코드인데 구코드에 들어가 있는경우

   if @오류코드 = '005' begin	

	  update a set 오류코드 = NULL,  
	               작업자  = @처리사원코드 
		      from TBL_사용인코드_업로드 a
	               inner join 사원_사용인코드 b on a.보험사코드 = b.보험사코드 and a.사원코드 = b.사원코드  and a.사용인코드 = b.사용인코드 and 오류코드='005'
		where 작업일자  like @작업년월+'%'	
		 and isnull(b.종료일자,'') not in ('','29991231','99991231')
		 and isnull(a.해촉일자,'') not in  ('','29991231','99991231') 

   end