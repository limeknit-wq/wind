 

 -- P_OrgRecuritRul_점포_경과차별리쿠르팅비율 'i','201605','K7','4','200101','999912','0.22','0.112','15','120006'

 /*
   점포_경과차별리쿠르팅비율 조회, 등록 , 수정, 삭제
   IC,kim 
   2016.05.13
   P_OrgRecuritRul_점포_경과차별리쿠르팅비율 's','201603'
 */
 -- EXEC P_OrgRecuritRul_점포_경과차별리쿠르팅비율 's','201603',NULL

 CREATE proc [dbo].[P_OrgRecuritRul_점포_경과차별리쿠르팅비율]
  @GBN              varchar(1) = '',
  @기준년월         nvarchar(6) = '',
  @점포등급코드     nvarchar(2) = '', 
  @경과차년도코드   nvarchar(2) = '',
  @시작년월         nvarchar(6) = '',
  @종료년월         nvarchar(6) = '',    
  @리쿠르팅비율     nvarchar(10) = '',  --numeric(10,6) = '0.0',
  @캠페인비율       nvarchar(10) = '',  --numeric(10,6) = '0.0',
  @일련번호         nvarchar(10) = '',
  @등록사원코드     nvarchar(10) = ''
  as
  BEGIN

   SET NOCOUNT ON;   
    
   if(@GBN = 's') begin
	    if(@점포등급코드 is NULL) set @점포등급코드=''

	    select *
		  from 점포_경과차별리쿠르팅비율
		 where @기준년월 between 시작년월 and 종료년월
		   and 점포등급코드 like @점포등급코드+'%'     
		   order by 점포등급코드, 경과차년도코드
   end
   if(@GBN = 'a') begin 
	    select 점포등급코드,경과차년도코드,시작년월,종료년월,일련번호,리쿠르팅비율,캠페인비율,
		       (select 사원명 from 사원마스터 where 사원코드 = a.수정사원코드) 등록사원코드,등록일자,수정일자
		  from 점포_경과차별리쿠르팅비율 a
		 where 점포등급코드 = @점포등급코드
		   and 경과차년도코드 = @경과차년도코드
		   order by 종료년월 desc
   end 
   if(@GBN = 'i') begin
 
	     if Exists(select 'x' from 점포_경과차별리쿠르팅비율 
		     where 점포등급코드 = @점포등급코드 
			   and 경과차년도코드 = @경과차년도코드
			   and 시작년월 = @시작년월
			   and 종료년월 = @종료년월
			   and 일련번호 = @일련번호) begin

             update 점포_경과차별리쿠르팅비율
			    set 리쿠르팅비율 = @리쿠르팅비율,
				    캠페인비율   = @캠페인비율,
					수정사원코드 = @등록사원코드,
					수정일자     = getdate()
			  where 점포등급코드 = @점포등급코드 
			    and 경과차년도코드 = @경과차년도코드
			    and 시작년월 = @시작년월
			    and 종료년월 = @종료년월
				and 일련번호 = @일련번호
            end
          else
		    begin
			   -- 이력생성을 위해, 기존자료 날짜변경..
			   update a
			      set 종료년월 = convert(char(6),DATEADD(month,-1,@시작년월+'01'),112)
			     from 점포_경과차별리쿠르팅비율 a
			    where 점포등급코드   = @점포등급코드 
			      and 경과차년도코드 = @경과차년도코드
				  and 일련번호 = (select max(일련번호) 
				                    from 점포_경과차별리쿠르팅비율
								   where 점포등급코드   = a.점포등급코드
								     and 경과차년도코드 = a.경과차년도코드 )

                 -- 신규등록..
                 insert into 점포_경과차별리쿠르팅비율(
				             점포등급코드,경과차년도코드,시작년월,종료년월,
				             리쿠르팅비율,캠페인비율,등록사원코드,등록일자,수정사원코드,수정일자)
				      select @점포등급코드,@경과차년도코드,@시작년월,@종료년월,
				             @리쿠르팅비율,@캠페인비율,@등록사원코드,getdate(),@등록사원코드,getdate() 

			end
		 
     end
 
	  if(@GBN = 'd') begin
	     delete from 점포_경과차별리쿠르팅비율
		 where 일련번호 = @일련번호
      end
	 
 END
