/*-- 마감작업
 통합마감관리
 IC,Kim
 2022.02.03
*/

CREATE proc [dbo].[P_CloseMaster_마감관리]
@구분                varchar(1)='',
@조회년도			 varchar(4)='',
@마감아이디          int = 0,
@업적년월			 varchar(6)='',
 
@조직마감			 varchar(1)='',
@인사마감			 varchar(1)='',
@수수료마감		     varchar(1)='',  

@비고				 varchar(200)='',  
@등록사원			 varchar(10)='' 
as
 set nocount on;

 declare @pre_조직마감 varchar(1),
         @pre_인사마감 varchar(1)

 if @구분 = 's' 
  begin

    select a.* , CONVERT(NVARCHAR(22), DATEADD(d, 0, (a.등록일자)), 120) as 등록일
	         , CONVERT(NVARCHAR(22), DATEADD(d, 0, (a.수정일자)), 120) as 수정일
			 , b.사원명 as 수정자
	 from SY_마감_관리마스터 a
	  left outer join 사원마스터 b on a.수정사원코드 = b.사원코드
	 where 업적년월 like @조회년도+'%' 
	 order by 업적년월 desc 

   end

   /*
 if @구분 = 'd' 
    delete from SY_마감_관리마스터  where 업적년월 = @업적년월 

 if @구분 = 'i' begin

      if exists(select 1 from SY_마감_관리마스터 where 마감아이디 = @마감아이디)  
	  begin
	     
		 select @pre_조직마감 = 조직마감, @pre_인사마감= 인사마감
		   from SY_마감_관리마스터 
		  where 마감아이디 = @마감아이디

		  -- 조직마감전 = 'N' 이고, @조직마감 ='Y'마감 처리진행
		  if ( @pre_조직마감 ='N' and @조직마감 = 'Y' )
		  begin
		     exec P_CloseMaster_마감생성 'O','Y',@업적년월,@등록사원 
		  end

		   -- 인사마감전 = 'N' 이고, @인사마감 ='Y'마감 처리진행
		  if ( @pre_인사마감 ='N' and @인사마감 = 'Y' )
		  begin
		     exec P_CloseMaster_마감생성 'I','Y',@업적년월,@등록사원 
		  end

	     update a  -- 상태업데이트.
		   set		       
			   인사마감     = @인사마감
			  ,조직마감     = @조직마감 
			  ,비고         = @비고
			  ,수정사원코드 = @등록사원
			  ,수정일자     = getdate()
		 from SY_마감_관리마스터 a
		 where 마감아이디 = @마감아이디  

		   insert into 마감마스터_변경이력(마감아이디,업적년월,인사마감,계약마감,수수료마감, 비고,등록사원코드)
		   select @마감아이디, @업적년월, @인사마감, @조직마감,@수수료마감, @비고,@등록사원

      end
	  else  -- 신규등록...
	    if not exists(select 'x' from SY_마감_관리마스터 where 업적년월 = @업적년월 ) 
		begin
	      insert into SY_마감_관리마스터( 업적년월, 인사마감,조직마감,  비고,등록사원코드)		
		  select @업적년월, @인사마감, @조직마감, @비고,@등록사원
        end
 end
  */