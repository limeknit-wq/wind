 

  /*
     예외처리 지급 마스터 등록
	 월별로 예외처리할 항목을 셋팅한다.., 
	 전월거 강제 등록처리도 한다 (구분 = c )
	 IC,KIM
	 2017.07.13
  */
  CREATE proc [dbo].[P_Pay_예외처리_지급_마스터]
  @구분           varchar(1) = 'i',
  @업적년월       varchar(6) = '',
  @항목구분       varchar(5) = '',

  @항목코드       int = 0,
  @지급일자       varchar(8) = '',
  @수당항목명     varchar(80) = '',
  @비고           varchar(300)='',
  @등록사원코드   varchar(10) = 'ADMIN'
  as

   set nocount on;
   
   declare @전월  varchar(6),
           @MSG   varchar(100)
   
   set @수당항목명 = replace(@수당항목명,' ','')

   if @구분 = 'i' begin  -- 등록, 수정
     
	  if Exists(select 'x' from Pay_예외처리_지급_마스터 where 항목코드 = @항목코드 )

	     update a
		    set 
				  업적년월     = @업적년월
				, 지급일자     = @지급일자
				, 항목구분     = @항목구분
				, 수당항목명   = @수당항목명
				, 비고         = @비고
				, 수정사원코드 = @등록사원코드
				, 수정일자     = getdate()
		   from Pay_예외처리_지급_마스터 a
		  where 항목코드 = @항목코드 
		  
      else 
	    begin
		  
		  if exists(select 'x' from Pay_예외처리_지급_마스터 where 업적년월=@업적년월 and 지급일자=@지급일자 and 항목구분=@항목구분 and 수당항목명 = @수당항목명)
		     begin
			    SET @MSG = '[' + @수당항목명 +  '] 이미 '+ @업적년월+'-'+@지급일자+' 에 등록된 항목이 있습니다. 확인하고 다시 등록하세요.';
			    RAISERROR(@MSG,16,-1)
			    RETURN
			 end
			 else
		        insert into Pay_예외처리_지급_마스터(업적년월,지급일자,항목구분,수당항목명,비고,등록사원코드,수정사원코드)
		        select @업적년월,@지급일자,@항목구분,@수당항목명,@비고,@등록사원코드,@등록사원코드

        end
   end 
   if @구분 = 'd' begin  -- 삭제
     
	  delete from Pay_예외처리_지급_마스터 where 항목코드 = @항목코드 
   end

   if @구분 = 'c' begin   -- 전월자료 강제생성

          set @전월 = convert(varchar(6),dateadd(mm,-1,@업적년월+'01'),112)
		  
		  -- 삭제
		  delete Pay_예외처리_지급_마스터 where 업적년월 = @업적년월
		  -- 등록
		  insert into Pay_예외처리_지급_마스터(업적년월,지급일자,항목구분,수당항목명,비고,등록사원코드,수정사원코드)
		  select @업적년월,@업적년월+'01',항목구분,수당항목명,비고,@등록사원코드,@등록사원코드
		    from Pay_예외처리_지급_마스터
			where 업적년월 = @전월


   end 
