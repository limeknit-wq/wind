 

/*
exec P_사원_사용인코드 'i','55934','130452','00023','20150520','99991231','68514737','41204','' 
*/

-- select * from 사원_사용인코드 

 
   
CREATE procedure [dbo].[P_사원_사용인코드](
      @구분			varchar(1) = ''
	, @일련번호		varchar(10) = ''
	, @사원코드		varchar(10) = ''
	, @보험사코드	varchar(20) = ''
	, @시작일자		varchar(10) = ''
	, @종료일자		varchar(10) = ''
	, @사용인코드	varchar(30) = ''
	, @등록자		varchar(9) = ''
	, @비고			varchar(100) = ''
	, @대표코드여부 varchar(1) = ''
)
as
begin
	declare
		@전일	varchar(10)
		, @당일 varchar(10)
		, @사용인체크_사원코드 varchar(10)
		, @MSG varchar(100)

	set @시작일자 = replace(@시작일자,'-','')
	set @시작일자 = replace(@시작일자,'/','')
	select @시작일자 = CASE WHEN ISDATE(@시작일자) = 0 THEN CONVERT(NVARCHAR(8), GETDATE(), 112) ELSE @시작일자 END


	set @사용인코드 = replace(@사용인코드,' ','')
    set @사용인코드 = rtrim(ltrim(@사용인코드))
    set @사용인코드 = replace(replace(replace(@사용인코드,char(13),''),char(10),''),char(9),'')

	set @종료일자 = replace(@종료일자,'-','')
	set @종료일자 = replace(@종료일자,'/','')
	select @종료일자 = CASE WHEN ISDATE(@종료일자) = 0 THEN '99991231' ELSE @종료일자 END

	select @전일 = convert(varchar(10), dateadd(day, -1, convert(varchar(10),@시작일자,112)), 112), @당일 = @시작일자
  
   -- if @보험사코드 = 'ISR108' -- 삼성생명이면 
	  -- set @사용인코드 = convert(varchar(20), convert(int, @사용인코드))

	if @구분 = 'i'
	begin 
		if @사원코드 = ''
		begin
			Raiserror('사원코드가 없습니다. 다시 확인후 등록하세요....!',16, 1, '', '', '')
			return
		end

		if @사용인코드 = ''
		begin
			Raiserror('사용인코드가 없습니다. 다시 확인후 등록하세요....!',16, 1, '', '', '')
			return
		end

		  
	   if @사용인코드 like '0%' begin
	      Raiserror('사용인코드 앞자리에 0 을 붙여서 등록할수 없습니다. 다시 확인후 등록하세요....!',16, 1, '', '', '')
          return
	   end

	   if ISNULL(@일련번호,0) = '0' begin
	     if Exists(select 'x' from 사원_사용인코드 where 보험사코드 = @보험사코드 and 사용인코드 = @사용인코드 and 사원코드 = @사원코드)
		   begin
			--DECLARE @MSG VARCHAR(max)
			set @MSG = '해당 사원의 《'+ @사용인코드+ '》 사용인코드가 이미 존재합니다. 전체항목을 눌러 확인하세요.'
			if (@사용인코드 not like '%[가-힣]%') begin  -- 한글들어오는거 제외....
			    Raiserror(@MSG,16, 1, '', '', '')
				return;
			end
           end
       end



		--// 사용인코드 중복수정 방지를 위해 체크////////////////////
		select @사용인체크_사원코드 = 사원코드 from 사원_사용인코드 
		 where 사용인코드 = @사용인코드
		   and 사용인코드 not in ('0','1')
		   and 사원코드 not in (@사원코드) 
		   and 해촉일자 ='99991231'
		   and 보험사코드 = @보험사코드 

        if @사용인체크_사원코드 is not null begin
		  if (@사용인코드 not like '%[가-힣]%') begin -- 한글제외...
		    set @MSG = ' 이미 사용하고 있는 사용인코드 입니다.[사원코드 : ' + @사용인체크_사원코드 + '], 다시 확인후 등록하세요....!'
		    Raiserror( @MSG,16, 1, '', '', '');
			return
          end
		end  --//////////////////////////////////////////////////////

		--// 사용인코드 중복수정 방지를 위해 체크////////////////////
		select @사용인체크_사원코드 = 사원코드 from 사원_사용인코드 
		 where 사용인코드 = @사용인코드
		   and 사용인코드 not in ('0','1')
		   and 사원코드 in (@사원코드) 
		   and 해촉일자 <>'99991231'
		   and 보험사코드 = @보험사코드 

        if @사용인체크_사원코드 is not null begin
		  if (@사용인코드 not like '%[가-힣]%') begin -- 한글제외...
		    set @MSG = ' 이미 해촉된 사용인코드 입니다.[사원코드 : ' + @사용인체크_사원코드 + '], 다시 확인후 등록하세요....!'
		    Raiserror( @MSG,16, 1, '', '', '');
			return
          end
		end  --//////////////////////////////////////////////////////

		-- 먼저 등록코드 수정인지 체크
		update	a
		set		  사용인코드	= @사용인코드
				, 위촉일자	    = @시작일자
				, 해촉일자	    = @종료일자
				, 수정사원코드	= @등록자
				, 비고		    = @비고
				, 수정일자      = getdate()
				, 대표코드여부  = @대표코드여부
		from	사원_사용인코드 a
		where	사원코드	= @사원코드
		and		보험사코드	= @보험사코드
		and		일련번호	= @일련번호
		
  
		if @@ROWCOUNT = 0
		begin
			if Exists (select 'x' from 사원_사용인코드 where 보험사코드 = @보험사코드 and 사용인코드 = @사용인코드 and 사용인코드 not in ('0','1') )
			begin
				if (@사용인코드 not like '%[가-힣]%')
				begin  -- 한글들어오는거 제외....
					Raiserror('사용인코드가 이미 존재합니다. 다시 확인하세요....!',16, 1, '', '', '')
					return
				end
			end

			if (@종료일자 = '') set @종료일자 = '99991231'
			if (@시작일자 = '') set @시작일자 = convert(varchar(8), getdate(), 112)
		    
			insert 사원_사용인코드(사원코드, 보험사코드, 위촉일자, 해촉일자, 사용인코드, 등록사원코드, 비고, 대표코드여부)
			values (@사원코드, @보험사코드, @시작일자, @종료일자, @사용인코드, @등록자, @비고, @대표코드여부)
		end
	end

	if @구분 = 'd'
	begin
		delete 사원_사용인코드 where 사원코드 = @사원코드   and 일련번호 = @일련번호
	end
    

end