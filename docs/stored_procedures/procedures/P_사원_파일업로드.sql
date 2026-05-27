
/*
 DESC : 사원, 멀티 파일 업로드
  182.162.100.32 번서버  D:/02.FSP/MetLife/@구분  에 들어간다.
  IC,Kim
  exec P_사원_파일업로드 'i',0, 'ENT', 'M431747' , '인사일정관리_양식.xlsx', '' ,'12307', 'ADMIN'
  SELECT * FROM 사원_파일업로드 ORDER BY 등록일자 DESC
  2019.04.25
*/
CREATE proc [dbo].[P_사원_파일업로드]
@GBN            varchar(1) = 'i',
@일련번호       varchar(10) = '0',
@구분           varchar(30)  ='ENT',  -- ENT: 위촉서류
@사원코드       varchar(10)  ='',
@FILE_NAME      varchar(100) ='',
@FILE_URL       varchar(100) ='',
@FILE_SIZE      varchar(10)  ='',
@등록사원코드   varchar(10) = '',
@코드분류	    varchar(20)  = '' --FC인사양식 (추가)
as

   set nocount on;
   
   if @GBN = 'i' begin
		if @구분 = 'Insa/FCinsa' --FC인사양식 파일첨부 (추가)
		begin
			if @GBN = 'i' 
				insert into 사원_보험사별위촉서류(보험사코드, 코드분류,파일명,파일사이즈,파일경로,등록사원코드)
				select @사원코드,@코드분류,@FILE_NAME,convert(numeric,@FILE_SIZE),@FILE_URL,@등록사원코드
				
			if @GBN = 'd'
				delete from 사원_보험사별위촉서류 where 일련번호 = @일련번호 

			return;
		end

        if not exists( select 1 from 사원_파일업로드 (nolock) WHERE 구분 = @구분
						       and 일련번호 = @일련번호
						       and 파일명 = @FILE_NAME ) 

		      insert into 사원_파일업로드(사원코드,구분,파일명, 파일경로,파일사이즈, 등록사원코드) 
			  select @사원코드, @구분,@FILE_NAME,@FILE_URL,convert(numeric,@FILE_SIZE),@등록사원코드   
			
   end

   if @GBN = 'd' begin

        delete A
	      from 사원_파일업로드 A
	      WHERE 일련번호 = convert(bigint,@일련번호)  

   end

   /*
   truncate table 사원_파일업로드

   select * from 사원_파일업로드
   
   insert into 사원_파일업로드(사원코드,구분,파일명, 파일경로, 등록사원코드) 
   select 신사번, 'ENT', 파일명, '/MetLife/ENT/','admin'
    from Met_JEO..tmp_위촉서류 where 파일명 is not null
 */