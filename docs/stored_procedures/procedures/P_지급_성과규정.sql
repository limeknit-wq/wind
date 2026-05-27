
-- 신전산 MegaNet 반영 완료 
CREATE proc [dbo].[P_지급_성과규정](
	 @구분		varchar(1) = 'I' 
	,@SEQ		int	= 0
	,@본부		varchar(10)	= ''
	,@지사		varchar(10)	= ''
	,@지점		varchar(10)	= ''
	,@수수료명	varchar(100) = ''
	,@시작일자	varchar(8)	= ''
	,@종료일자	varchar(8)	= ''
	,@시작구간	varchar(13) = ''
	,@종료구간	varchar(13) = ''
	,@지급구분	varchar(20) = ''
	,@수수료율	varchar(13) = ''
	,@비고		varchar(100) = ''
	,@등록자		varchar(15) = ''
 )
 as
 begin
	set nocount on;

	declare
		 @n시작구간	int
		,@n종료구간	int
		,@n수수료율	int
		,@nMsg		varchar(100)

	if @구분 = 'I'    
    begin
		begin TRY
			IF @시작구간 = ''	SET @n시작구간 = 0	ELSE  SET @n시작구간	= CONVERT(int,@시작구간)
			IF @종료구간 = ''	SET @n종료구간 = 0	ELSE  SET @n종료구간	= CONVERT(int,@종료구간)
			IF @수수료율 = ''	SET @n수수료율 = 0	ELSE  SET @n수수료율	= CONVERT(int,@수수료율)
		end TRY
		begin CATCH
		    SELECT @nMsg  = '성과수수료 규정 등록에 실패 하였습니다.'
			Raiserror(@nMsg,16, 1, '', '', '')
			RETURN
		end CATCH --end of try~catch

		update a 
	    set  본부		= @본부
			,지사		= @지사
			,지점		= @지점
			,수수료명	= @수수료명
			,시작일자	= @시작일자
			,종료일자	= @종료일자
			,지급구분	= @지급구분
			,수수료율	= @n수수료율
			,시작구간	= @n시작구간
			,종료구간	= @n종료구간
			,비고		= @비고
			,등록자		= @등록자      
		from 지급_성과규정 a
		where SEQ = @SEQ
     
		if @@ROWCOUNT = 0 
			insert into 지급_성과규정(본부,지사,지점,수수료명,시작일자,종료일자,시작구간,종료구간,지급구분,수수료율,비고,종료구분,등록자)
			values(@본부,@지사,@지점,@수수료명,@시작일자,@종료일자,@n시작구간,@n종료구간,@지급구분,@n수수료율,@비고,'N',@등록자)

    end -- end of if : I

	if @구분 = 'D'
	begin
		delete 	지급_성과규정 where SEQ = @SEQ	
	end

end --end of procedure
