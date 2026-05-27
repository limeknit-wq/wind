-- =============================================
-- Author:		오종민
-- Create date: 2016.04.07
-- Description:	위험충당금환급 조회, 입력, 수정 및 삭제

-- 2016.10.05 배출지사 위험충당금 조회 추가  S.H.J 

-- select * from 위험충당금환급 where 기준년월 = '201604'
-- exec P_RiskAllowancesReturnPay_위험충당금환급 's', '201604', '', '201303'
-- exec P_RiskAllowancesReturnPay_위험충당금환급 't', '201604'
-- =============================================
CREATE PROCEDURE [dbo].[P_RiskAllowancesReturnPay_위험충당금환급](
	@구분				varchar(2) = 'i'
	, @기준년월			varchar(10) = ''
	, @점포코드			varchar(10) = ''
	, @업적년월			varchar(6) = ''
	, @적립일자			varchar(8) = ''
	, @지급일자			varchar(8) = ''
	, @수수료송금액		varchar(50) = ''
	, @위험충당적립액	varchar(50) = ''
	, @적립이자율		varchar(30) = ''
	, @적립이자금액		varchar(50) = ''
	, @적립금환급액		varchar(50) = ''
	, @계좌번호			varchar(20) = ''
	, @은행명			varchar(30) = ''
	, @예금주			varchar(30) = ''
	, @등록사원코드		varchar(10) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
		@n수수료송금액		numeric(18, 0)
		, @n위험충당적립액	numeric(18, 0)
		, @n적립이자율		numeric(10, 4)
		, @n적립이자금액	numeric(18, 0)
		, @n적립금환급액	numeric(18, 0)
		, @nMsg				varchar(100)

	begin try
		if @수수료송금액	= '' set @n수수료송금액		= 0	else set @n수수료송금액		= convert(numeric(18, 0), @수수료송금액)
		if @위험충당적립액	= '' set @n위험충당적립액	= 0	else set @n위험충당적립액	= convert(numeric(18, 0), @위험충당적립액)
		if @적립이자율		= '' set @n적립이자율		= 0	else set @n적립이자율		= isnull(convert(numeric(10, 4), @적립이자율), 0) / 100
		if @적립이자금액	= '' set @n적립이자금액		= 0	else set @n적립이자금액		= convert(numeric(18, 0), @적립이자금액)
		if @적립금환급액	= '' set @n적립금환급액		= 0	else set @n적립금환급액		= convert(numeric(18, 0), @적립금환급액)
	end try
	begin catch
	    select @nMsg  = '숫자 변환에 실패하였습니다.'
		raiserror(@nMsg,16, 1, '', '', '')
		return
	end catch -- end of try~catch


    if @구분 = 's' -- 조회
	begin
		select	a.기준년월, a.점포코드, b.점포명, a.업적년월, a.적립일자, a.지급일자
				, a.수수료송금액, a.위험충당적립액, a.적립이자율, a.적립이자금액, a.적립금환급액
				, a.계좌번호, a.은행명, a.예금주
		from	위험충당금환급 a
				inner join 점포마스터 b (nolock)
				on a.점포코드 = b.점포코드
		where	a.기준년월 = @기준년월
		and		a.업적년월 = @업적년월
		order by b.순서1
	end -- end of if @구분 = 's'

	if @구분 = 's1' -- 배출지사 위험충당금 조회
	begin
		SELECT	AA.ACCYYMM	AS 적립월
		,		OC.점포명	AS 배출지사
		,		OD.점포명   
		,		SUM(AA.RESERVEAMOUNT1)		AS 위험충당금
		FROM	(
				SELECT	AA.ACCYYMM
				,		CASE WHEN AA.CD_OUT_COMPANY <> AA.CD_COMPANY THEN OC.점포코드 ELSE '' END	AS CD_OUT_COMPANY
				,		AA.CD_COMPANY
				,		AA.RESERVEAMOUNT1				AS RESERVEAMOUNT1
				FROM	IS_PAYINGOUT					AA
						LEFT OUTER JOIN 점포마스터	OC	ON	AA.CD_OUT_COMPANY = OC.점포코드
		
				WHERE	AA.ACCYYMM = @적립일자 -- '201304'
				)	AA
				LEFT OUTER JOIN 점포마스터	OC	ON	AA.CD_OUT_COMPANY = OC.점포코드
				LEFT OUTER JOIN 점포마스터	OD	ON	AA.CD_COMPANY = OD.점포코드

		WHERE	AA.CD_OUT_COMPANY =  @점포코드--'0000000333'
		GROUP BY AA.ACCYYMM, OC.점포명, OD.점포명
	end

	if @구분 = 't' -- 누적합계
	begin
		select	A.점포코드, B.점포명, A.수수료송금액, A.위험충당적립액, A.적립이자금액, A.적립금환급액
				, isnull(C.위험충당선지급액, 0) as 위험충당선지급액, C.비고
		from	(select	a.점포코드
						, isnull(sum(a.수수료송금액), 0) as 수수료송금액, isnull(sum(a.위험충당적립액), 0) as 위험충당적립액
						, isnull(sum(a.적립이자금액), 0) as 적립이자금액, isnull(sum(a.적립금환급액), 0) as 적립금환급액
				 from	위험충당금환급 a
				 where	a.기준년월 <= @기준년월
				 group by a.점포코드) A
				left outer join 점포마스터 B (nolock)
				on A.점포코드 = B.점포코드
				left outer join 위험충당금선지급 C (nolock)
				on A.점포코드 = C.점포코드
		order by B.순서1
	end

	if @구분 = 'c' -- 차수 계산
	begin
		select	count(distinct 기준년월) as 차수
		from	위험충당금환급
		where	기준년월 <= @기준년월
	end -- end of if @구분 = 'c'


	if @구분 = 'i' -- 입력 및 수정
	begin
		update	a
		set		업적년월			= @업적년월
				, 적립일자			= @적립일자
				, 지급일자			= @지급일자
				, 수수료송금액		= @n수수료송금액
				, 위험충당적립액	= @n위험충당적립액
				, 적립이자율		= @n적립이자율
				, 적립이자금액		= @n적립이자금액
				, 적립금환급액		= @n적립금환급액
				, 계좌번호			= @계좌번호
				, 은행명			= @은행명
				, 예금주			= @예금주
				, 수정사원코드		= @등록사원코드
				, 수정일자			= getdate()
		from	위험충당금환급 a
		where	기준년월 = @기준년월
		and		점포코드 = @점포코드

		if @@ROWCOUNT = 0
		begin
			insert into 위험충당금환급(기준년월, 점포코드, 업적년월, 적립일자, 지급일자
						, 수수료송금액, 위험충당적립액, 적립이자율, 적립이자금액, 적립금환급액
						, 계좌번호, 은행명, 예금주, 등록사원코드)
			select	@기준년월, @점포코드, @업적년월, @적립일자, @지급일자
					, @n수수료송금액, @n위험충당적립액, @n적립이자율, @n적립이자금액, @n적립금환급액
					, @계좌번호, @은행명, @예금주, @등록사원코드
		end
	end -- end of if @구분 = 'i'

	if @구분 = 'ai' -- 일괄생성
	begin
		declare @n적립이자율2 numeric(10, 4)

		-- 위험충당금환급 기등록 데이터 삭제
		if exists (select 'X' from 위험충당금환급 where 기준년월 = @기준년월)
		begin
			delete	a
			from	위험충당금환급 a
			where	기준년월 = @기준년월
		end

		-- 적립이자율 구하기
		select	@n적립이자율2 = NUM_RELATION1
		from	SY_HRCODE
		where	CL_CODE = 'IS105'
		and		CD_CODE = '1'

		-- 위험충당금환급 등록
		insert into 위험충당금환급(기준년월, 점포코드, 업적년월, 적립일자, 지급일자
					, 수수료송금액, 위험충당적립액, 적립이자율
					, 적립이자금액, 적립금환급액
					, 계좌번호, 은행명, 예금주, 등록사원코드)
		select	@기준년월, BP.점포코드, BP.업적년월, BP.출금일자, convert(varchar(8), getdate(), 112)
				, BP.보낸돈, BP.적립금합계, @n적립이자율2
				, floor(BP.적립금합계 * @n적립이자율2), BP.적립금합계 + floor(BP.적립금합계 * @n적립이자율2)
				, AM.ACCOUNTNUM, AM.BANKNM, AM.DEPOSITOR, @등록사원코드
		from	수수료지사별출금 BP
				left outer join 점포마스터 AC
				on BP.점포코드 = AC.점포코드
				left outer join 점포_계좌정보 CA
				on BP.점포코드 = CA.CD_COMPANY
				and CA.ACC_ITEMCD = 'A04'
				and CA.YN_USE = 'T'
				left outer join 점포_계좌마스터 AM
				on CA.ACCOUNTNUM = AM.ACCOUNTNUM 
		where	BP.업적년월 = @업적년월
	end

	if @구분 = 'd' -- 삭제
	begin
		delete	a
		from	위험충당금환급 a
		where	기준년월 = @기준년월
		and		점포코드 = @점포코드
	end -- end of if @구분 = 'd'
END

