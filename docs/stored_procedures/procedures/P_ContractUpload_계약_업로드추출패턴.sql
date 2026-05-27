-- =============================================
-- Author:		오종민
-- Create date: 2016.03.07
-- Description:	계약업로드 추출패턴
--  select 'ISR103' , '계약수금동시반영', '','','Y','','','','admin' ,'admin' 
-- exec P_ContractUpload_계약_업로드추출패턴 's', 'ISR105', '신계약', '장기', '대상'
-- exec P_ContractUpload_계약_업로드추출패턴 's', 'ISR103', '계약수금동시반영', '', ''
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractUpload_계약_업로드추출패턴](
	@구분			varchar(2) = 's'
	, @보험사코드	varchar(15) = ''
	, @업로드구분	varchar(30) = ''
	, @계약구분		varchar(10) = ''
	, @상세구분		varchar(10) = ''
	, @항목명		varchar(100) = ''
	, @위치			varchar(100) = ''
	, @엑셀위치		varchar(100) = ''
	, @엑셀항목명	varchar(1000) = ''
	, @등록사원코드	varchar(50) = ''
)
AS
BEGIN
	SET NOCOUNT ON;


	declare
		@n상세구분	varchar(10)

	if @업로드구분 = '수금'
	begin
		set @계약구분 = isnull(@계약구분, '')
		set @n상세구분 = '%' + @상세구분 + '%'
	end -- end of if @업로드구분 = '수금'
	else
	begin
		if @업로드구분 = '신계약'
		begin 
		    set @상세구분 = '접수'  -- 신계약 접수/정산 => 접수로 통일해서 사용. 5/26
			set @n상세구분 = '%' + @상세구분 + '%'
		end -- end of if @업로드구분 = '신계약'
		else
		begin
			set @n상세구분 = '%%'
		end -- end of else
	end -- end of else


    if @구분 = 's'
	begin

	  if @업로드구분 = '계약수금동시반영'
	     begin
		    if not exists( select 'x' from 계약_업로드추출패턴 where 보험사코드 = @보험사코드 and 업로드구분 = '계약수금동시반영' )
			  select	'계약수금동시반영' 업로드구분, '' 계약구분, '' 상세구분, 'N' 항목명, '' 위치, '' 엑셀위치, '' 엑셀항목명, @보험사코드 as 보험사코드 , '' 수정일자, '' 수정사원명
			else
			  select	업로드구분, 계약구분, 상세구분, 항목명, 위치, 엑셀위치, 엑셀항목명, 보험사코드 , a.수정일자, b.사원명 as 수정사원명 
				from	계약_업로드추출패턴 a
				left outer join 사원마스터 b on a.수정사원코드 = b.사원코드 
				where	보험사코드 = @보험사코드
				and		업로드구분 = '계약수금동시반영'  

		  end
	  else
			select	업로드구분, 계약구분, 상세구분, 항목명, 위치, 엑셀위치, 엑셀항목명, 보험사코드, a.수정일자, b.사원명 as 수정사원명 
			  from	계약_업로드추출패턴 a
			    left outer join 사원마스터 b on a.수정사원코드 = b.사원코드 
			where	보험사코드 = @보험사코드
			and		업로드구분 = @업로드구분
			and		계약구분 = @계약구분
			and		상세구분 like @n상세구분
			order by convert(int, 위치)
	end -- end of if : s

	if @구분 = 'i'
	begin
		update	a
		set		위치			= @위치
				, 엑셀위치		= @엑셀위치
				, 엑셀항목명	= @엑셀항목명
				, 수정사원코드	= @등록사원코드
				, 수정일자		= getdate()
		from	계약_업로드추출패턴 a
		where	보험사코드		= @보험사코드
		and		업로드구분		= @업로드구분
		and		계약구분		= @계약구분
		and		상세구분		= @상세구분
		and		항목명			= @항목명

		if @@ROWCOUNT = 0
		begin
			insert into 계약_업로드추출패턴(보험사코드, 업로드구분, 계약구분, 상세구분, 항목명, 위치, 엑셀위치, 엑셀항목명, 등록사원코드, 수정사원코드)
			values (@보험사코드, @업로드구분, @계약구분, @상세구분, @항목명, @위치, @엑셀위치, @엑셀항목명, @등록사원코드, @등록사원코드)
			--select 'ISR103' , '계약수금동시반영', '','','Y','','','','admin' ,'admin' 

		end
	end -- end of if : i

	if @구분 = 'd'
	begin
		delete	a
		from	계약_업로드추출패턴 a
		where	보험사코드	= @보험사코드
		and		업로드구분	= @업로드구분
		and		계약구분	= @계약구분
		and		상세구분	= @상세구분
		and		항목명		= @항목명
	end -- end of if : d
END

