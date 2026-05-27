-- =============================================
-- Author:		오종민
-- Create date: 2017.07.17
-- Description:	Pay_예외처리 저장 및 삭제

-- select * from Pay_예외처리_수입 where 등록사원코드 = 'ADMIN'
-- exec P_Pay_예외처리_저장 'i', '20170701', 'ADMIN', 0, 'Y', '111242', '141210', 52380, 0, 'Y', 'N', 'N', '시책비환수', '12월 사무지원수수료 지급내역… ㅇㅇ 샘플지사장', 'Y', 'N', 'N', '4234442343', '교보생명'
-- =============================================
CREATE PROCEDURE [dbo].[P_Pay_예외처리_저장](
	@구분				varchar(2)		= 'i'
	, @업적년월			varchar(6)		= ''
	, @등록사원코드		varchar(10)		= ''
	, @일련번호			numeric(18, 0)	= 0
	, @엑셀등록여부		varchar(1)		= ''

	, @지사장사원코드	varchar(10)		= ''
	, @수금사원코드		varchar(10)		= ''
	, @지급액			numeric(18, 0)	= 0
	, @공제액			numeric(18, 0)	= 0
	, @과표여부			char(1)			= ''
	, @기지급공제여부	char(1)			= ''
	, @원천세공제여부	char(1)			= ''
	, @지급_공제항목	varchar(100)	= ''
	, @비고				varchar(300)	= ''
	, @해당사원직접반영	char(1)			= ''
	, @분담금반영여부	char(1)			= ''
	, @시책여부			char(1)			= ''
	, @증권번호			varchar(50)		= ''
	, @보험사명			varchar(50)		= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
		@n본부코드			varchar(10)
		, @n지사코드		varchar(10)
		, @n지점코드		varchar(10)
		, @n팀코드			varchar(10)

		, @n보험사코드		varchar(10)
		, @MSG              varchar(500)
		 
     -- 예외처리 마감여부 체크...
	 if  exists(select 1 from 마감마스터 where 업적년월 =@업적년월 and isnull(예외처리마감,'F') ='T') 
		BEGIN
				SET @MSG = '업적년월 [' + @업적년월 +  ']의 예외처리[수입]이 마감처리되었습니다. 관리자에게 문의하세요.';

				RAISERROR(@MSG,16,-1)
				RETURN
		END


	if (@구분 = 'i' and @수금사원코드 = '')
	begin
		Raiserror('존재하지 않는 수금사원코드는 등록할 수 없습니다.', 16, 1, '', '', '')
		return -1
	end

	if @구분 = 'i' and @수금사원코드 <> ''
	begin
		-- 사원코드로 조직정보 찾기..
		select	@n본부코드		= isnull(본부, '')
				, @n지사코드	= isnull(지사, '')
				, @n지점코드	= isnull(지점, '')
				, @n팀코드		= isnull(팀, '')
		from	사원마스터v (nolock)
		where	사원코드 = ltrim(rtrim(@수금사원코드))

		-- 보험사코드 구하기
		if @보험사명 <> ''
			select	@n보험사코드 = CD_CODE
			from	SY_HRCODE (nolock)
			where	CL_CODE = 'IS01'
			and		NM_CODE like @보험사명 + '%'

		-- 과표여부가 'N'일 경우 원천세공제여부, 분담금반영여부, 시책여부는 'N'처리
		if @과표여부 = 'N'
		begin
			select	@원천세공제여부	= 'N'
			select	@분담금반영여부	= 'N'
			select	@시책여부		= 'N'
		end
		
		if (isnull(@지급_공제항목,'') = '')
		begin
			Raiserror('  지급_공제항목명이 누락되어 등록할 수 없습니다.', 16, 1, '', '', '')
			return -1
		end

		update	a
		set		지사장코드			= @지사장사원코드
				, 수금사원			= @수금사원코드
				, 지급액			= ISNULL(@지급액,0)
				, 공제액			= ISNULL(@공제액,0)
				, 과표여부			= @과표여부
				, 기지급공제여부	= @기지급공제여부
				, 원천세공제여부	= @원천세공제여부
				, 지급_공제항목		= @지급_공제항목
				, 비고				= @비고
				, 해당사원직접반영	= @해당사원직접반영
				, 분담금반영여부	= @분담금반영여부
				, 시책여부			= @시책여부
				, 증권번호			= @증권번호
				, 보험사코드		= @n보험사코드
				, 보험사명			= @보험사명
				, 본부코드			= @n본부코드
				, 지사코드			= @n지사코드
				, 지점코드			= @n지점코드
				, 팀코드			= @n팀코드
				, 수정사원코드		= @등록사원코드
				, 수정일자			= getdate()
		from	Pay_예외처리_수입 as a
		where	업적년월			= @업적년월
		and		일련번호			= @일련번호
		and		예외처리구분		= '수입'

		if @@ROWCOUNT = 0
		begin
			if @수금사원코드 <> ''
				insert into Pay_예외처리_수입(
						업적년월, 예외처리구분, 엑셀등록여부, 지사장코드, 수금사원, 지급액, 공제액, 과표여부, 기지급공제여부
						, 원천세공제여부, 지급_공제항목, 비고, 해당사원직접반영, 분담금반영여부, 시책여부, 증권번호, 보험사코드, 보험사명
						, 본부코드, 지사코드, 지점코드, 팀코드, 등록사원코드, 등록일자)
				select	@업적년월, '수입', @엑셀등록여부, @지사장사원코드, ltrim(rtrim(@수금사원코드)), ISNULL(@지급액,0), ISNULL(@공제액,0), @과표여부, @기지급공제여부
						, @원천세공제여부, @지급_공제항목, @비고, @해당사원직접반영, @분담금반영여부, @시책여부, @증권번호, @n보험사코드, @보험사명
						, @n본부코드, @n지사코드, @n지점코드, @n팀코드, @등록사원코드, getdate()
		end
	end

	if @구분 = 'd'
	begin
		-- 이력에 수정사원 이력 남기는 용도
		update	a
		set		수정사원코드 = @등록사원코드
		,		수정일자	 = getdate()
		from	Pay_예외처리_수입 a
		where	일련번호 = @일련번호		

		delete	a
		from	Pay_예외처리_수입 a
		where	일련번호 = @일련번호
	end

	if @구분 = 'ad'
	begin
		-- 이력에 수정사원 이력 남기는 용도
		update	a
		set		수정사원코드 = @등록사원코드
		,		수정일자	 = getdate()
		from	Pay_예외처리_수입 a
		where	업적년월 = @업적년월
		and		예외처리구분 = '수입'
		and		등록사원코드 = @등록사원코드
	    
		delete	a
		from	Pay_예외처리_수입 a
		where	업적년월 = @업적년월
		and		예외처리구분 = '수입'
		and		등록사원코드 = @등록사원코드
	end
END
