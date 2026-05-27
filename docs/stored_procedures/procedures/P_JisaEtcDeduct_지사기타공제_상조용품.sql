-- =============================================
-- Author:		오종민
-- Create date: 2016.03.28
-- Description:	지사공제_기타공제1_상조용품 저장, 삭제

-- select * from 지사공제_기타공제1_상조용품
-- exec P_JisaEtcDeduct_MutualGoods_지사기타공제_상조용품 'i', '20160328', '0000000212', '0000000259', '120006', '120006', '1', '여기', '100000', '2500', '100000', '120006'

-- exec P_JisaEtcDeduct_지사기타공제_상조용품 'i', '20161201', '0000000072', '0000000754', '208775', null, '이정환', NULL,'익산실로암사랑병원', 100000, 500000, 150000, 'ADMIN'
-- =============================================
CREATE PROCEDURE [dbo].[P_JisaEtcDeduct_지사기타공제_상조용품](
	@구분			varchar(2) = 'i'
	, @업적년월     varchar(6) = ''
	, @신청일자		varchar(8) = ''
	, @지사			varchar(10) = ''
	, @지점			varchar(10) = ''
	, @접수사원코드	varchar(10) = ''
	, @받는사원코드	varchar(10) = ''
	, @받는사원명	varchar(30) = ''
	, @일련번호		bigint  = 0
	, @장소			varchar(100) = ''
	, @상조용품금액	NUMERIC(18, 0) = 0
	, @배송료		NUMERIC(18, 0) = 0
	, @공제대상금액	NUMERIC(18, 0) = 0
	, @등록사원코드	varchar(10) = ''
 
)
AS
BEGIN
	SET NOCOUNT ON;

	/*declare
		@n상조용품금액		numeric(18, 0)
		, @n배송료			numeric(18, 0)
		, @nMsg				varchar(100)

	begin try
		if @상조용품금액	= '' set @n상조용품금액		= 0 else set @n상조용품금액	= convert(numeric(18, 0), @상조용품금액)
		if @배송료			= '' set @n배송료			= 0	else set @n배송료		= convert(numeric(18, 0), @배송료)
	end try
	begin catch
	    select @nMsg  = '숫자 변환에 실패하였습니다.'
		raiserror(@nMsg, 16, 1, '', '', '')
		return
	end catch -- end of try~catch*/

	if @구분 = 'i'
	begin
 
		IF NOT EXISTS	(
				SELECT	1
				FROM	지사공제_기타공제1_상조용품
				where	업적년월 = @업적년월
				and     신청일자		= @신청일자
				and		지사			= @지사
				and		지점			= @지점
				and		접수사원코드	= @접수사원코드
				and		일련번호		= @일련번호
			)
		begin
	
			insert into 지사공제_기타공제1_상조용품(
				  업적년월  
				, 신청일자
				, 지사
				, 지점
				, 접수사원코드
				, 받는사원코드
				, 받는사원명
				, 장소
				, 상조용품금액
				, 배송료
				, 공제대상금액
				, 등록사원코드
				, 등록일자
				, 수정사원코드
				, 수정일자
			) values (	-- exec P_JisaEtcDeduct_지사기타공제_상조용품 'i', '20161201', '0000000072', '0000000754', '208775', null, '이정환', NULL,'익산실로암사랑병원', 100000, 500000, 150000, 'ADMIN'
				  @업적년월 
				, @신청일자					-- '20161201'
				, @지사						-- '0000000072'
				, @지점						-- '0000000754'
				, @접수사원코드				-- '208775'
				, @받는사원코드				--  null
				, @받는사원명				-- '이정환'
				, @장소						-- '익산실로암사랑병원'
				, @상조용품금액				-- 100000
				, @배송료					-- 500000
				, @상조용품금액 + @배송료	-- 150000
				, @등록사원코드
				, getdate()
				, @등록사원코드
				, getdate()
			)
 
		end

		ELSE
			BEGIN
			update	a
			set		장소			= @장소
					, 받는사원명	= @받는사원명
					, 상조용품금액	= @상조용품금액
					, 배송료		= @배송료
					, 공제대상금액	= @상조용품금액 + @배송료
					, 수정사원코드	= @등록사원코드
					, 수정일자		= getdate()
			from	지사공제_기타공제1_상조용품 a
			where	업적년월        = @업적년월
			and     신청일자		= @신청일자
			and		지사			= @지사
			and		지점			= @지점
			and		접수사원코드	= @접수사원코드
			and		일련번호		= @일련번호
		END	
	end -- end of if @구분 = 'i'

	if @구분 = 'd'
	begin
		delete	a
		from	지사공제_기타공제1_상조용품 a
		where   업적년월        = @업적년월 
		and 	신청일자		= @신청일자
		and		지사			= @지사
		and		지점			= @지점
	--	and		접수사원코드	= @접수사원코드
	--	and		받는사원코드	= @받는사원코드
		and		일련번호		= @일련번호
	end -- end of if @구분 = 'd'
END 


