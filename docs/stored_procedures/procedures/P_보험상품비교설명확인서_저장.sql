
/*
 -- drop table 보험상품비교설명확인서_목록
 create table 보험상품비교설명확인서_목록(
  -- 목록일련번호			bigint not null identity(1,1),
  신청년월              varchar(6) not null,
  신청년월일련번호      int not null,         -- 신청년월의 Max+1  :  201704-1 , 201704-124  이렇게...
  신청일자              varchar(8) not null,
  설계사원코드          varchar(10) not null,
  
  계약자                varchar(50) null,
  생년월일              varchar(8) null,
  보험사코드            varchar(10) null,
  보험상품              varchar(100) null,
  비교설명확인          varchar(1) null,
  출력여부              varchar(1) null default 'F',
  출력일자              varchar(8) null,
  확인사원코드          varchar(10) null,
  확인일자              varchar(8) null,
  친권자1               varchar(50) null,
  친권자2               varchar(50) null,

  등록사원코드          varchar(10) null,
  등록일자              datetime default getdate(),
  수정사원코드          varchar(10) null,
  수정일자              datetime default getdate(),
  primary key( 신청년월, 신청년월일련번호 )
 )
 */


 /*
  -- 보험상품비교설명서 등록화면
  -- 조회,수정,삭제
  -- 임준용  2017.09.12

 */

 


 CREATE proc [dbo].[P_보험상품비교설명확인서_저장]
  @처리구분              varchar(5)='',
 -- @신청년월              varchar(6) ,
  @신청일자              varchar(8)='' ,
  @신청년월일련번호      int=0,         -- 신청년월의 Max+1  :  201704-1 , 201704-124  이렇게...  
  @설계사원코드          varchar(10)='',
 
  @계약자                varchar(50)='',
  @생년월일              varchar(8)='',
  @보험사코드            varchar(10)='',
  @보험상품              varchar(100)='',
  @증권번호              varchar(50)='',
  @계약일자              varchar(8)='',
  --@비교설명확인          varchar(1),
  --@출력여부              varchar(1),
  @출력일자              varchar(8)='' ,
  --@확인사원코드          varchar(10) ,
  --@확인일자              varchar(8) ,
 -- @친권자1               varchar(50) null,
 -- @친권자2               varchar(50) null,
  @사업자번호            varchar(15) ='',
  @등록사원코드          varchar(10) =''
as
begin
   set nocount on;
     
   declare
    @신청년월 varchar(6) = left(@신청일자,6)	 

   if @처리구분 = 'I'   -- 등록, 수정
    begin
        if not exists(select 'x' from 보험상품비교설명확인서_목록 where 신청년월 = @신청년월 and 신청년월일련번호 = @신청년월일련번호 )
        begin
            -- 새번호 생성
			--set @신청년월일련번호 = (select isnull(max(신청년월일련번호),0)+1 from 보험상품비교설명확인서_목록 where 신청년월 = @신청년월 )
            
            insert into 보험상품비교설명확인서_목록(
			신청년월         
			,신청년월일련번호 
			,신청일자         
			,설계사원코드     
		
			,계약자           
			,생년월일         
			,보험사코드       
			,보험상품         
			,증권번호      
			,계약일자          
			,출력일자
            ,사업자번호
		
			,등록사원코드     
			,등록일자         
			,수정사원코드     
			,수정일자         
			)
			select   @신청년월
				   , @신청년월일련번호
				   , @신청일자 
				   , @설계사원코드
				   , @계약자
				   , @생년월일
				   , @보험사코드
				   , @보험상품 
				   , @증권번호
				   , @계약일자
				   , @출력일자
                   , @사업자번호
				   , @등록사원코드
				   , getdate()
				   , @등록사원코드
				   , getdate()
        end
       else
       begin
		   update a 
		      set 신청일자      = @신청일자,
			      설계사원코드  = @설계사원코드,
				  계약자        = @계약자,
				  생년월일      = @생년월일,
				  보험사코드    = @보험사코드, 
				  보험상품      = @보험상품,
				  사업자번호    = @사업자번호,

				  증권번호      = @증권번호,
				  계약일자      = @계약일자,
				  출력일자      = @출력일자,
				  수정사원코드  = @등록사원코드,
				  수정일자      = getdate()
			 from 보험상품비교설명확인서_목록 a
			where 신청년월 = @신청년월
			  and 신청년월일련번호 = @신청년월일련번호
        end

        -- select  @신청년월 as 신청년월 ,@신청년월일련번호 as 신청년월일련번호
	end

    -- 출력여부 설정
    if @처리구분 = 'PEND'
    begin
        update  a 
        set     a.출력여부     = 'T',
                a.출력일자     = convert(varchar(8),getdate(),112),
                a.수정사원코드 = @등록사원코드,
                a.수정일자     = getdate()
			 from 보험상품비교설명확인서_목록 a
			where 신청년월 = @신청년월
			  and 신청년월일련번호 = @신청년월일련번호
    end

    if @처리구분 = 'D'   -- 삭제
    begin
        delete 보험상품비교설명확인서_상세
         where 신청년월 = @신청년월
           and 신청년월일련번호 = @신청년월일련번호

        delete 보험상품비교설명확인서_목록 
         where 신청년월 = @신청년월
           and 신청년월일련번호 = @신청년월일련번호
	  end
end