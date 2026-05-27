 

-- =============================================
-- Author:  
-- Create date: 2015.05.26
-- Description:	사원출근교육정보

-- exec P_사원출근교육정보저장 'D', '0000008', '20150901'
-- select * from 사원출근교육정보
-- exec P_사원출근교육정보저장 'I', '0000008', '20150901', 'M610019', '출근', '참석', '',  '130001'
-- =============================================
CREATE PROCEDURE [dbo].[P_사원출근교육정보저장](
	  @구분		varchar(1)	= 'I'	-- I: insert , D:delete
	, @점포코드	varchar(10)	= ''   -- 사업단코드임...
	, @영업일	varchar(10)	= ''
	, @사원코드	varchar(15)	= ''
	, @출근구분	varchar(10)	= ''
	, @교육구분	varchar(10)	= ''
	, @비고		varchar(200) = ''
	, @등록자	varchar(15)  = ''
)
AS
BEGIN
	SET NOCOUNT ON;

	if @구분 = 'D' 
	begin
		delete	a
		 from	사원출근교육정보 as a
		where	a.본부코드	= @점포코드
		and		left(a.영업일, 6) = left(@영업일, 6)
	end -- end of if : D

	if @구분 = 'I' 
	begin
		-- 2020.10.07 손혜진 추가
		set @영업일 = left(replace(replace(replace(@영업일,'-',''),'.',''),'/',''),8);

		--if not exists (select 'x' from 사원출근교육정보 (nolock) where 본부코드 = @본부코드 and 영업일 = @영업일 and 사원코드 = @사원코드)
			insert into 사원출근교육정보(본부코드, 영업일, 사원코드, 출근구분, 교육구분, 비고, 등록자)
			select @점포코드, @영업일, @사원코드, @출근구분, @교육구분, @비고, @등록자
	end -- end of if : I
END