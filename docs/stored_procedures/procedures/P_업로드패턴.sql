

create proc [dbo].[P_업로드패턴](
	@구분			varchar(1)	= 'i'
	, @업무구분		varchar(50)	= ''
	, @보험사코드	varchar(10)	= ''
	, @항목명		varchar(50)	= ''
	, @엑셀			varchar(3)	= ''
	, @추출			varchar(3)	= ''
	, @엑셀항목명	varchar(50)	= ''
	, @작업자		varchar(50)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	if @구분 = 'i'
	begin
		update	a
		set		엑셀		= @엑셀
		,		추출		= @추출
		,		엑셀항목명	= @엑셀항목명
		,		작업자		= @작업자
		,		최종작업일	= getdate()
		from	업로드패턴 as a
		where	구분		= @업무구분
		and		보험사코드	= @보험사코드
		and		항목명		= @항목명

		if @@ROWCOUNT = 0
		begin
			--if not Exists (select 'X' from 업로드패턴 where 보험사코드 =@보험사코드 and 항목명 = @항목명 and 구분= @업무구분) begin
			insert into 업로드패턴(구분, 보험사코드, 항목명, 엑셀, 추출, 엑셀항목명, 작업자, 최종작업일)
			values (@업무구분, @보험사코드, @항목명, @엑셀, @추출, @엑셀항목명, @작업자, getdate())
			--end
		end
	end

	if @구분 = 's'
	begin
		select	*
		from	업로드패턴
		where	구분		= @업무구분
		and		보험사코드	= @보험사코드
		order by 추출
	end

	if @구분 = 'd'
	begin
	     delete	a
		 from	업로드패턴 as a
		 where	구분		= @업무구분
		 and	보험사코드	= @보험사코드
		 and	항목명		= @항목명
	end
END