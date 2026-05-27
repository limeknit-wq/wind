-- =============================================
-- Author:		오종민
-- Create date: 2016.04.06
-- Description:	지사_적립금 및 위험충당금 저장

-- select * from 수수료지사별출금 where ACCYYMM = '201510'

-- 2017.01.06 신규일때 지급차수 1 로 입력
-- =============================================
CREATE PROCEDURE [dbo].[P_JisaReserve_지사적립위험충당금_처리](
	@구분				varchar(2) = 'i'
	, @업적년월			varchar(8) = ''
	, @점포코드			varchar(10) = ''
	, @지급차수			varchar(3) = ''

	, @출금일자			varchar(8) = ''
	, @총수수료			varchar(50) = ''

	, @비례율			varchar(50) = ''
	, @비례금액			varchar(50) = ''
	, @자본적립율		varchar(50) = ''
	, @자본적립금액		varchar(50) = ''

	, @위험충당율		varchar(50) = ''
	, @위험충당금액		varchar(50) = ''
	, @위험충당율2		varchar(50) = ''
	, @위험충당금액2	varchar(50) = ''
	
	, @배출금액			varchar(50) = ''

	, @세금율			varchar(50) = ''
	, @세금				varchar(50) = ''
	, @본사운영경비		varchar(50) = ''
	, @전산운영비		varchar(50) = ''
	, @지사경비			varchar(50) = ''

	, @기타공제1		varchar(50) = ''
	, @기타공제2		varchar(50) = ''

	, @차입금이자율		varchar(50) = ''
	, @차입금이자		varchar(50) = ''

	, @보낸돈			varchar(50) = ''
	, @적립금합계		varchar(50) = ''

	, @계좌번호			varchar(100) = ''
	, @예금주			varchar(30) = ''
	, @은행명			varchar(30) = ''

	, @등록사원코드		varchar(10) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
		@n총수수료			numeric(18, 0)

		, @n비례율			numeric(10, 4)
		, @n비례금액		numeric(18, 0)
		, @n자본적립율		numeric(10, 4)
		, @n자본적립금액	numeric(18, 0)

		, @n위험충당율		numeric(10, 4)
		, @n위험충당금액	numeric(18, 0)
		, @n위험충당율2		numeric(10, 4)
		, @n위험충당금액2	numeric(18, 0)

		, @n배출금액		numeric(18, 0)

		, @n세금율			numeric(10, 4)
		, @n세금			numeric(18, 0)
		, @n본사운영경비	numeric(18, 0)
		, @n전산운영비		numeric(18, 0)
		, @n지사경비		numeric(18, 0)

		, @n기타공제1		numeric(18, 0)
		, @n기타공제2		numeric(18, 0)

		, @n차입금이자율	numeric(10, 4)
		, @n차입금이자		numeric(18, 0)

		, @n보낸돈			numeric(18, 0)
		, @n적립금합계		numeric(18, 0)
		, @nMsg				varchar(100)

	begin try
		if @총수수료		= '' set @n총수수료			= 0	else set @n총수수료			= convert(numeric(18, 0), @총수수료)

		if @비례율			= '' set @n비례율			= 0	else set @n비례율			= isnull(convert(numeric(10, 4), @비례율), 0) / 100
		if @비례금액		= '' set @n비례금액			= 0	else set @n비례금액			= convert(numeric(18, 0), @비례금액)
		if @자본적립율		= '' set @n자본적립율		= 0	else set @n자본적립율		= isnull(convert(numeric(10, 4), @자본적립율), 0) / 100
		if @자본적립금액	= '' set @n자본적립금액		= 0	else set @n자본적립금액		= convert(numeric(18, 0), @자본적립금액)

		if @위험충당율		= '' set @n위험충당율		= 0	else set @n위험충당율		= isnull(convert(numeric(10, 4), @위험충당율), 0) / 100
		if @위험충당금액	= '' set @n위험충당금액		= 0	else set @n위험충당금액		= convert(numeric(18, 0), @위험충당금액)
		if @위험충당율2		= '' set @n위험충당율2		= 0	else set @n위험충당율2		= isnull(convert(numeric(10, 4), @위험충당율2), 0) / 100
		if @위험충당금액2	= '' set @n위험충당금액2	= 0	else set @n위험충당금액2	= convert(numeric(18, 0), @위험충당금액2)

		if @배출금액		= '' set @n배출금액			= 0	else set @n배출금액			= convert(numeric(18, 0), @배출금액)

		if @세금율			= '' set @n세금율			= 0	else set @n세금율			= isnull(convert(numeric(10, 4), @세금율), 0) / 100
		if @세금			= '' set @n세금				= 0	else set @n세금				= convert(numeric(18, 0), @세금)
		if @본사운영경비	= '' set @n본사운영경비		= 0	else set @n본사운영경비		= convert(numeric(18, 0), @본사운영경비)
		if @전산운영비		= '' set @n전산운영비		= 0	else set @n전산운영비		= convert(numeric(18, 0), @전산운영비)
		if @지사경비		= '' set @n지사경비			= 0	else set @n지사경비			= convert(numeric(18, 0), @지사경비)

		if @기타공제1		= '' set @n기타공제1		= 0	else set @n기타공제1		= convert(numeric(18, 0), @기타공제1)
		if @기타공제2		= '' set @n기타공제2		= 0	else set @n기타공제2		= convert(numeric(18, 0), @기타공제2)

		if @차입금이자율	= '' set @n차입금이자율		= 0	else set @n차입금이자율		= isnull(convert(numeric(10, 4), @차입금이자율), 0) / 100
		if @차입금이자		= '' set @n차입금이자		= 0	else set @n차입금이자		= convert(numeric(18, 0), @차입금이자)

		if @보낸돈			= '' set @n보낸돈			= 0	else set @n보낸돈			= convert(numeric(18, 0), @보낸돈)
		if @적립금합계		= '' set @n적립금합계		= 0	else set @n적립금합계		= convert(numeric(18, 0), @적립금합계)
	end try
	begin catch
	    select @nMsg  = '업로드에 실패하였습니다.'
		raiserror(@nMsg,16, 1, '', '', '')
		return
	end catch -- end of try~catch


	if @구분 = 'i'
	begin
		
		IF NOT EXISTS	(
				SELECT	1
				FROM	수수료지사별출금
				WHERE	업적년월 = @업적년월
				AND		점포코드 = @점포코드
				AND		지급차수 = @지급차수
		)

		BEGIN
			insert into 수수료지사별출금(
						업적년월, 점포코드, 지급차수, 출금일자, 총수수료
						, 비례율, 비례금액, 자본적립율, 자본적립금액
						, 위험충당율, 위험충당금액, 위험충당율2, 위험충당금액2
						, 배출금액, 세금율, 세금
						, 본사운영경비, 전산운영비, 지사경비, 기타공제1, 기타공제2
						, 차입금이자율, 차입금이자, 보낸돈, 적립금합계
						, 계좌번호, 예금주, 은행명, 등록사원코드, 수정사원코드)
			select	@업적년월, @점포코드, 1, @출금일자, @n총수수료
					, @n비례율, @n비례금액, @n자본적립율, @n자본적립금액
					, @n위험충당율, @n위험충당금액, @n위험충당율2, @n위험충당금액2
					, @n배출금액, @n세금율, @n세금
					, @n본사운영경비, @n전산운영비, @n지사경비, @n기타공제1, @n기타공제2
					, @n차입금이자율, @n차입금이자, @n보낸돈, @n적립금합계
					, @계좌번호, @예금주, @은행명, @등록사원코드, @등록사원코드

			--소득정산 지급총액 테이블의 송금처리 등록
			UPDATE	IS_INCOMETOTAL
			SET		SENDYN = 'T'
			WHERE	ACCYYMM = @업적년월
			AND		CD_COMPANY = @점포코드 

			
		END
		ELSE
		begin
			update	a
			set		출금일자		= @출금일자
					, 총수수료		= @n총수수료

					, 비례율		= @n비례율
					, 비례금액		= @n비례금액
					, 자본적립율	= @n자본적립율
					, 자본적립금액	= @n자본적립금액

					, 위험충당율	= @n위험충당율
					, 위험충당금액	= @n위험충당금액
					, 위험충당율2	= @n위험충당율2
					, 위험충당금액2	= @n위험충당금액2

					, 배출금액		= @n배출금액

					, 세금율		= @n세금율
					, 세금			= @n세금
					, 본사운영경비	= @n본사운영경비
					, 전산운영비	= @n전산운영비
					, 지사경비		= @n지사경비

					, 기타공제1		= @n기타공제1
					, 기타공제2		= @n기타공제2

					, 차입금이자율	= @n차입금이자율
					, 차입금이자	= @n차입금이자

					, 보낸돈		= @n보낸돈
					, 적립금합계	= @n적립금합계

					, 계좌번호		= @계좌번호
					, 예금주		= @예금주
					, 은행명		= @은행명

					, 수정사원코드	= @등록사원코드
					, 수정일자		= getdate()
			from	수수료지사별출금 a
			where	업적년월 = @업적년월
			and		점포코드 = @점포코드
			and		지급차수 = @지급차수


		end
	end -- end of if @구분 = 'i'

	if @구분 = 'd'
	begin
		delete	a
		from	수수료지사별출금 a
		where	업적년월 = @업적년월
		and		점포코드 = @점포코드
		and		지급차수 = @지급차수

		--소득정산 지급총액 테이블의 송금처리 등록
			UPDATE	IS_INCOMETOTAL
			SET		SAVEYN = 'F'
			WHERE	ACCYYMM = @업적년월
			AND		CD_COMPANY = @점포코드 


	end -- end of if @구분 = 'd'
END

