/*
-- 신계약 접수/정산 조회
-- 2016.05.15
-- IC,Kim
*/
-- exec P_NewReceiptionDataPgm_신계약접수_조회 'S', '0000000001', '', '20170101', '20170131', '', ''
-- select * from 계약_장기계약업로드
-- select * from FAV4_CONTRACT_PAYTYPE
CREATE PROCEDURE [dbo].[P_NewReceiptionDataPgm_신계약접수_조회](
	  @조회구분			varchar(2)	= ''
	, @점포코드			varchar(10)	= ''
	, @납입주기			varchar(10)	= ''
	, @계약시작일		varchar(8)	= ''
	, @계약종료일		varchar(8)	= ''
	, @보험사코드		varchar(10)	= ''
	, @모집인사원코드	varchar(10)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;
	
	select @납입주기		= isnull(@납입주기, '')
	select @보험사코드		= isnull(@보험사코드, '')
	select @모집인사원코드	= isnull(@모집인사원코드, '')

	if @조회구분 = 'A'
	begin
		select	convert(varchar(22), max(a.등록일자), 120) as 최종작업일자
		from	계약_장기신계약업로드_시점별조직V as a (nolock)

				inner join F_ORG_TopDown_과거시점조직연동(@점포코드, left(@계약종료일, 6)) as c
				on a.팀 = c.점포코드
		where	a.모집인사원코드 like @모집인사원코드 + '%'
	end

	if @조회구분 = 'S'
	begin
		-- 첫번째탭, 장기신계약조회 --------------------------------------
		select	a.본부명, a.단축본부명, a.지사명, a.지점명, a.팀명, a.본부, a.지사, a.지점, a.팀
				, a.작업일자, a.보험사코드
				, a.증권번호, a.접수상태, F4.CD_PAYTYPE as 정산타입
				, a.모집인사용인코드, a.모집인사원코드, a.모집인사원명
				, a.납입방법 as 납입주기, a.보험가입금액
				, a.원보험료 as 영수보험료
				, (CASE WHEN a.납입방법 = '월납' THEN  a.월납P  ELSE 0 END) 월납P
				, (case when 접수상태 = '정산' then a.정산_월납P else a.월납P end) as 월납환산P
				, a.환산보험료 as 환산성적 
				, CASE WHEN a.보험사코드 = 'ISR114' 
				    THEN FLOOR(CASE WHEN a.납입방법 = '월납' THEN a.환산보험료 ELSE 0 END / 12 * ISNULL(PT.K_RATE, 0))
				    ELSE FLOOR(CASE WHEN a.납입방법 = '월납' THEN a.환산보험료 ELSE 0 END * ISNULL(PT.K_RATE, 0))
				  END as K성적

				, a.계약일자, a.계약자명, E.NM_CODE as 보종코드, a.상품명
				, a.계약자주민번호, a.계약자연락처, a.계약자주소
				, a.주피보험자, a.주피보험자주민번호, a.주피보험자연락처, a.주피보험자주소
				, F.CD_CODE 자동이체은행명, a.자동이체계좌번호, a.자동이체예금주, a.이체일
				, c.순서3, 10 as 순서4, 1 as 건수
		from	계약_장기신계약업로드_시점별조직V as a (nolock)

				inner join F_ORG_TopDown(@점포코드) as c
				--inner join F_ORG_TopDown(@점포코드) as c
				on a.직상점포코드 = c.점포코드
				 
				left outer join FAV5_ISRBOJONG_KRATE as PT (nolock)
				on LEFT(a.계약일자, 6) = PT.DT_REORG
				and a.보험사코드 = PT.ISRCORPCD
				and a.보종코드 = PT.BOJONG_CODE

				left outer join FAV4_CONTRACT_PAYTYPE as F4 (nolock)
				on a.보험사코드 =  F4.ISRCORPCD
				and a.증권번호 = F4.CONTACTNO

				left outer join SY_HRCODE E on E.CL_CODE ='IS22' and E.CD_CODE = a.보종코드
				left outer join SY_HRCODE F on F.CL_CODE ='IS46' and a.자동이체은행명 = F.NM_CODE

		where	a.계약일자 between @계약시작일 and @계약종료일
		and		isnull(a.납입방법,'') like @납입주기 + '%'
		and		isnull(a.보험사코드,'') like @보험사코드 + '%'
		and		isnull(a.모집인사원코드,'') like @모집인사원코드 + '%'
		order by 순서3
	end
END

 
