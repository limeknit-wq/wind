
 -- 신전산 MegaNet 반영 완료 
CREATE proc [dbo].[P_지급_관리자규정]
     @구분		char(1)		= 'I' 
    ,@SEQ		int			= 0
	,@시작일자	varchar(8)	= ''
	,@종료일자	varchar(8)	= ''
	,@본부		varchar(10)	= ''
	,@지사		varchar(10)	= ''
	,@지점		varchar(10)	= ''
	,@수수료명	varchar(50)	= ''
	,@생손보구분	varchar(15)	= ''
	,@직급코드	varchar(5)	= ''
	,@지급구분	varchar(20)	= ''
	,@시작구간	varchar(20)	= ''
	,@종료구간	varchar(20)	= ''
	,@수수료율	varchar(20)	= ''
	,@등록자	    varchar(15)	= ''
 as	
begin

	set nocount on

	declare
		 @n시작구간 int
		,@n종료구간 int
		,@n수수료율 float
		,@nMsg varchar(100)

	if @구분 = 'I'
	begin
		begin TRY
			IF @n시작구간 = ''	SET @n시작구간 = 0		ELSE  SET @n시작구간	= CONVERT(int,@시작구간)
			IF @n종료구간 = ''	SET @n종료구간 = 0		ELSE  SET @n종료구간	= CONVERT(int,@종료구간)
			IF @n수수료율 = ''	SET @n수수료율 = 0		ELSE  SET @n수수료율	= CONVERT(float,@수수료율)
		end TRY
		begin CATCH
		    SELECT @nMsg  = '관리자 수수료규정 등록에 실패 하였습니다.'
			Raiserror(@nMsg,16, 1, '', '', '')
			RETURN
		end CATCH

		update a set  
			 본부		= @본부
			,지사		= @지사
			,지점		= @지점
			,수수료명	= @수수료명
			,시작일자	= @시작일자
			,종료일자	= @종료일자
			,생손보구분	= @생손보구분
			,직급코드	= @직급코드
			,시작구간	= @n시작구간
			,종료구간	= @n종료구간
			,지급구분	= @지급구분
			,수수료율	= @n수수료율
			,등록자		= @등록자	   
		from	지급_관리자규정 a
		where	SEQ = @SEQ

	  if @@ROWCOUNT = 0 
	     insert into 지급_관리자규정(본부,지사,지점,수수료명,시작일자,종료일자,생손보구분,직급코드,시작구간,종료구간,지급구분,수수료율,등록자)	 
		 values(@본부,@지사,@지점,@수수료명,@시작일자,@종료일자,@생손보구분,@직급코드,@n시작구간,@n종료구간,@지급구분,@n수수료율,@등록자)
	end	 
	
   if @구분 = 'd'
    delete 지급_관리자규정 where SEQ = @SEQ		  	 

end
