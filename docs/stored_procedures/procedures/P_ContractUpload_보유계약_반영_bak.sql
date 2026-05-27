-- =============================================
-- Author:		오종민
-- Create date: 2016.08.17
-- Description:	장기 보유계약 업로드(선택한 것만 올림) 반영

-- exec P_ContractUpload_보유계약_반영 '20180313', 'ISR202', '기존방식', '130842'
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractUpload_보유계약_반영_bak](
	@작업일자		varchar(8)	= ''
	, @보험사코드	varchar(15)	= ''
	, @반영구분		varchar(30)	= ''
	, @등록사원코드	varchar(10)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
		@n모집인코드반영여부		varchar(1)
		, @n수금인코드반영여부		varchar(1)
		, @n관리인코드반영여부		varchar(1)
		, @n보험료반영여부			varchar(1)
		, @n환산보험료반영여부		varchar(1)
		, @n계약일반영여부			varchar(1)
		, @n최종월도반영여부		varchar(1)
		, @n최종회차반영여부		varchar(1)
		, @n계약상태반영여부		varchar(1)
		, @n소멸일자반영여부		varchar(1)
		, @n계약자반영여부			varchar(1)
		, @n주피보험자반영여부		varchar(1)
		, @n상품명반영여부			varchar(1)
		, @n납입방법반영여부		varchar(1)
		, @n보험가입금액반영여부	varchar(1)
		, @n1차년도환산반영여부		varchar(1)
		, @n2차년도환산반영여부		varchar(1)
		, @n3차년도환산반영여부		varchar(1)
		, @n납입기간반영여부		varchar(1)
		, @n만기기간반영여부		varchar(1)

	select @작업일자	= convert(varchar(8), getdate(), 112)
	select @보험사코드	= isnull(@보험사코드, '')


	-- 업로드한 데이터 중에 각 항목 반영 여부에 대한 값 불러오기
	select	업로드구분, 계약구분, 컬럼명, 반영여부
	into	#계약_보유계약업로드반영여부
	from	계약_보유계약업로드반영여부
	where	업로드구분	= '보유계약(선택)'
	and		계약구분	= '장기'
	and		보험사코드	= @보험사코드
	order by 순서

	-- 업로드한 데이터 중에 각 항목 반영 여부 값 설정
	select	@n모집인코드반영여부	= 반영여부 from #계약_보유계약업로드반영여부 where 컬럼명 = '모집인코드'
	select	@n수금인코드반영여부	= 반영여부 from #계약_보유계약업로드반영여부 where 컬럼명 = '수금인코드'
	select	@n관리인코드반영여부	= 반영여부 from #계약_보유계약업로드반영여부 where 컬럼명 = '관리인코드'
	select	@n보험료반영여부		= 반영여부 from #계약_보유계약업로드반영여부 where 컬럼명 = '보험료'
	select	@n환산보험료반영여부	= 반영여부 from #계약_보유계약업로드반영여부 where 컬럼명 = '환산보험료'
	select	@n계약일반영여부		= 반영여부 from #계약_보유계약업로드반영여부 where 컬럼명 = '계약일'
	select	@n최종월도반영여부		= 반영여부 from #계약_보유계약업로드반영여부 where 컬럼명 = '최종납입월도'
	select	@n최종회차반영여부		= 반영여부 from #계약_보유계약업로드반영여부 where 컬럼명 = '최종납입회차'
	select	@n계약상태반영여부		= 반영여부 from #계약_보유계약업로드반영여부 where 컬럼명 = '계약상태'
	select	@n소멸일자반영여부		= 반영여부 from #계약_보유계약업로드반영여부 where 컬럼명 = '소멸일자'
	select	@n계약자반영여부		= 반영여부 from #계약_보유계약업로드반영여부 where 컬럼명 = '계약자'
	select	@n주피보험자반영여부	= 반영여부 from #계약_보유계약업로드반영여부 where 컬럼명 = '주피보험자'
	select	@n상품명반영여부		= 반영여부 from #계약_보유계약업로드반영여부 where 컬럼명 = '상품명'
	select	@n납입방법반영여부		= 반영여부 from #계약_보유계약업로드반영여부 where 컬럼명 = '납입방법'
	select	@n보험가입금액반영여부	= 반영여부 from #계약_보유계약업로드반영여부 where 컬럼명 = '보험가입금액'
	select	@n1차년도환산반영여부	= 반영여부 from #계약_보유계약업로드반영여부 where 컬럼명 = '1차년도환산'
	select	@n2차년도환산반영여부	= 반영여부 from #계약_보유계약업로드반영여부 where 컬럼명 = '2차년도환산'
	select	@n3차년도환산반영여부	= 반영여부 from #계약_보유계약업로드반영여부 where 컬럼명 = '3차년도환산'
	select	@n납입기간반영여부		= 반영여부 from #계약_보유계약업로드반영여부 where 컬럼명 = '납입기간'
	select	@n만기기간반영여부		= 반영여부 from #계약_보유계약업로드반영여부 where 컬럼명 = '만기기간'

	
	-- 계약 업로드 데이터(모집인사원코드, 모집인사원명) 일괄 업데이트 1
	update	a
	set		모집인사원코드	= isnull(jc1.사원코드, '')
	,		모집인사원명	= isnull(sw1.사원명, '')
	from	계약_보유계약업로드 as a (nolock)

			inner join 사원_사용인코드 as jc1 (nolock)
			on a.보험사코드 = jc1.보험사코드
			and a.모집인사용인코드 = jc1.사용인코드

			inner join 사원마스터 as sw1 (nolock)
			on sw1.사원코드 = jc1.사원코드
	where	a.작업일자		= @작업일자
	and		a.보험사코드	= @보험사코드
	and		a.수정사원코드	= @등록사원코드
	and		isnull(모집인사용인코드, '') <> ''

	-- 계약 업로드 데이터(수금인사원코드, 수금인사원명) 일괄 업데이트 2
	update	a
	set		수금인사원코드	= isnull(jc2.사원코드, '')
	,		수금인사원명	= isnull(sw2.사원명, '')
	from	계약_보유계약업로드 as a (nolock)

			inner join 사원_사용인코드 as jc2 (nolock)
			on a.보험사코드 = jc2.보험사코드
			and a.수금인사용인코드 = jc2.사용인코드

			inner join 사원마스터 as sw2 (nolock)
			on sw2.사원코드 = jc2.사원코드
	where	a.작업일자		= @작업일자
	and		a.보험사코드	= @보험사코드
	and		a.수정사원코드	= @등록사원코드
	and		isnull(수금인사용인코드, '') <> ''

	-- 계약 업로드 데이터(관리인사원코드, 관리인사원명) 일괄 업데이트 2
	update	a
	set		관리인사원코드	= isnull(jc2.사원코드, '')
	,		관리인사원명	= isnull(sw2.사원명, '')
	from	계약_보유계약업로드 as a (nolock)

			inner join 사원_사용인코드 as jc2 (nolock)
			on a.보험사코드 = jc2.보험사코드
			and a.관리인사용인코드 = jc2.사용인코드

			inner join 사원마스터 as sw2 (nolock)
			on sw2.사원코드 = jc2.사원코드
	where	a.작업일자		= @작업일자
	and		a.보험사코드	= @보험사코드
	and		a.수정사원코드	= @등록사원코드
	and		isnull(관리인사용인코드, '') <> ''

	-- 계약 업로드 데이터(납입방법, 보종코드, 납기코드, 납기명) 일괄 업데이트 3
	update	a
	set		납입방법		= isnull(b.계약상태, '')
	,		보종코드		= isnull(p2.보종코드, '')
	,		납기코드		= isnull(s1.CD_CODE, '')
	,		납기명			= isnull(s1.NM_CODE, '')
	from	계약_보유계약업로드 as a (nolock)

			inner join 계약_계약상태값관리 as b (nolock)
			on a.보험사코드 = b.보험사코드
			and a.납입방법 = b.원수사계약상태
			and b.구분 = '납방'

			inner join SY_HRCODE as s1 (nolock)
			on s1.NM_CODE = replace(a.납입기간, '년납', '') + '년납'
			and s1.CL_CODE = 'IS37'

			inner join 상품보종마스터 as p2 (nolock)
			on a.보험사코드 = p2.보험사코드
			and REPLACE(REPLACE(RTRIM(LTRIM(p2.상품명)), ' ', ''), ',', '') = REPLACE(REPLACE(RTRIM(LTRIM(a.상품명)), ' ', ''), ',', '')
	where	a.작업일자		= @작업일자
	and		a.보험사코드	= @보험사코드
	and		a.수정사원코드	= @등록사원코드


	-- 계약 업로드 데이터 수집
	select	a.작업일자, a.보험사코드, 증권번호
			, 모집인사용인코드, 모집인사원코드, 수금인사용인코드, 수금인사원코드, 관리인사용인코드, 관리인사원코드
			, 보험료, 환산보험료, 계약일자, 최종납입월도, 최종납입회차
			, isnull(b.계약상태, '') as 계약상태, a.계약상태 as 계약상태_원수사, isnull(b.계약상세, '') as 계약상세상태
			, 소멸일자, 계약자명, 주피보험자, 보종코드, 상품명, 납입방법
			, 보험가입금액, 환산P_1차년도, 환산P_2차년도, 환산P_3차년도
			, 납기코드, 납입기간, 납기명, 만기기간
			, 계약반영여부, 계약미반영사유, 'Y' as 모집인FP코드매칭여부, 'Y' as 수금인FP코드매칭여부, 'Y' as 관리인FP코드매칭여부
	into	#보유계약업로드
	from	계약_보유계약업로드 as a (nolock)

			left outer join 계약_계약상태값관리 as b (nolock)
			on a.보험사코드 = b.보험사코드
			and a.계약상태 = b.원수사계약상태
			and b.구분 = '계약'
	where	a.작업일자		= @작업일자
	and		a.보험사코드	= @보험사코드
	and		a.수정사원코드	= @등록사원코드

	CREATE NONCLUSTERED INDEX idx_01 on #보유계약업로드(증권번호, 보험사코드);


	-- 모집인FP코드가 입력되어있고, 해당 FP코드가 존재하지 않는 코드일 경우
	update	a
	set		모집인FP코드매칭여부 = 'N'
	from	#보유계약업로드 as a
	where	isnull(모집인사용인코드, '') <> ''
	and		isnull(모집인사원코드, '') = ''

	-- 수금인FP코드가 입력되어있고, 해당 FP코드가 존재하지 않는 코드일 경우
	update	a
	set		수금인FP코드매칭여부 = 'N'
	from	#보유계약업로드 as a
	where	isnull(수금인사용인코드, '') <> ''
	and		isnull(수금인사원코드, '') = ''

	-- 관리인FP코드가 입력되어있고, 해당 FP코드가 존재하지 않는 코드일 경우
	update	a
	set		관리인FP코드매칭여부 = 'N'
	from	#보유계약업로드 as a
	where	isnull(관리인사용인코드, '') <> ''
	and		isnull(관리인사원코드, '') = ''


	-- 기존 계약이 있을 경우는 Update
	update	a
	set		모집사용인코드		= case	when @n모집인코드반영여부 = '1'
										then
											case	when @반영구분 = '기존방식'
													then
														case	when isnull(b.모집인사용인코드, '') = ''
																then
																	a.모집사용인코드
																else
																	b.모집인사용인코드
																end
													else
														isnull(b.모집인사용인코드, '')
													end
										else
											a.모집사용인코드
										end
	,		모집사원코드		= case	when @n모집인코드반영여부 = '1'
										then
											case	when @반영구분 = '기존방식'
													then
														case	when isnull(b.모집인사원코드, '') = ''
																then
																	a.모집사원코드
																else
																	b.모집인사원코드
																end
													else
														isnull(b.모집인사원코드, '')
													end
										else
											a.모집사원코드
										end

	,		수금사용인코드		= case	when @n수금인코드반영여부 = '1'
										then
											case	when @반영구분 = '기존방식'
													then
														case	when isnull(b.수금인사원코드, '') = ''
																then
																	a.수금사용인코드
																else
																	b.수금인사용인코드
																end
													else
														isnull(b.수금인사용인코드, '')
													end
										else
											a.수금사용인코드
										end
	,		수금사원코드		= case	when @n수금인코드반영여부 = '1'
										then
											case	when @반영구분 = '기존방식'
													then
														case	when isnull(b.수금인사원코드, '') = ''
																then
																	a.수금사원코드
																else
																	b.수금인사원코드
																end
													else
														isnull(b.수금인사원코드, '')
													end
										else
											a.수금사원코드
										end

	,		관리인사용인코드	= case	when @n관리인코드반영여부 = '1'
										then
											case	when @반영구분 = '기존방식'
													then
														case	when isnull(b.관리인사원코드, '') = ''
																then
																	a.관리인사용인코드
																else
																	b.관리인사용인코드
																end
													else
														isnull(b.관리인사용인코드, '')
													end
										else
											a.관리인사용인코드
										end
	,		관리사원코드		= case	when @n관리인코드반영여부 = '1'
										then
											case	when @반영구분 = '기존방식'
													then
														case	when isnull(b.관리인사원코드, '') = ''
																then
																	a.관리사원코드
																else
																	b.관리인사원코드
																end
													else
														isnull(b.관리인사원코드, '')
													end
										else
											a.관리사원코드
										end

	,		원보험료			= case	when @n보험료반영여부 = '1'
										then
											case	when @반영구분 = '기존방식'
													then
														case	when isnull(b.보험료, 0) <= 0
																then
																	a.원보험료
																else
																	b.보험료
																end
													else
														isnull(b.보험료, 0)
													end
										else
											a.원보험료
										end

	,		총환산P				= case	when @n환산보험료반영여부 = '1'
										then
											case	when @반영구분 = '기존방식'
													then
														case	when isnull(b.환산보험료, 0) <= 0
																then
																	a.총환산P
																else
																	b.환산보험료
																end
													else
														isnull(b.환산보험료, 0)
													end
										else
											a.총환산P
										end

	,		계약일자			= case	when @n계약일반영여부 = '1'
										then
											case	when @반영구분 = '기존방식'
													then
														case	when isnull(b.계약일자, '') = ''
																then
																	a.계약일자
																else
																	b.계약일자
																end
													else
														isnull(b.계약일자, '')
													end
										else
											a.계약일자
										end

	,		보험개시일자		= case	when @n계약일반영여부 = '1'
										then
											case	when @반영구분 = '기존방식'
													then
														case	when isnull(b.계약일자, '') = ''
																then
																	a.보험개시일자
																else
																	b.계약일자
																end
													else
														isnull(b.계약일자, '')
													end
										else
											a.보험개시일자
										end

	,		최종납입월도		= case	when @n최종월도반영여부 = '1'
										then
											case	when @반영구분 = '기존방식'
													then
														case	when isnull(b.최종납입월도, '') = ''
																then
																	a.최종납입월도
																else
																	b.최종납입월도
																end
													else
														isnull(b.최종납입월도, '')
													end
										else
											a.최종납입월도
										end

	,		최종납입회차		= case	when @n최종회차반영여부 = '1'
										then
											case	when @반영구분 = '기존방식'
													then
														case	when isnull(b.최종납입회차, '') = ''
																then
																	a.최종납입회차
																else
																	b.최종납입회차
																end
													else
														isnull(b.최종납입회차, '')
													end
										else
											a.최종납입회차
										end

	,		계약상태			= case	when @n계약상태반영여부 = '1'
										then
											case	when @반영구분 = '기존방식'
													then
														case	when isnull(b.계약상태, '') = ''
																then
																	a.계약상태
																else
																	b.계약상태
																end
													else
														isnull(b.계약상태, '')
													end
										else
											a.계약상태
										end
	,		계약상태_원수사		= case	when @n계약상태반영여부 = '1'
										then
											case	when @반영구분 = '기존방식'
													then
														case	when isnull(b.계약상태_원수사, '') = ''
																then
																	a.계약상태_원수사
																else
																	b.계약상태_원수사
																end
													else
														isnull(b.계약상태_원수사, '')
													end
										else
											a.계약상태_원수사
										end
	,		계약상세상태		= case	when @n계약상태반영여부 = '1'
										then
											case	when @반영구분 = '기존방식'
													then
														case	when isnull(b.계약상세상태, '') = ''
																then
																	a.계약상세상태
																else
																	b.계약상세상태
																end
													else
														isnull(b.계약상세상태, '')
													end
										else
											a.계약상세상태
										end

	,		소멸일자			= case	when @n소멸일자반영여부 = '1'
										then
											case	when @반영구분 = '기존방식'
													then
														case	when isnull(b.소멸일자, '') = ''
																then
																	a.소멸일자
																else
																	b.소멸일자
																end
													else
														isnull(b.소멸일자, '')
													end
										else
											a.소멸일자
										end

	,		계약자명			= case	when @n계약자반영여부 = '1'
										then
											case	when @반영구분 = '기존방식'
													then
														case	when isnull(a.계약자명, '') = ''
																then
																	b.계약자명
																else
																	case	when isnull(b.계약자명, '') <> '' and charindex('*', b.계약자명) = 0
																			then
																				b.계약자명
																			else
																				a.계약자명
																			end
																end
													else
														b.계약자명
													end
										else
											a.계약자명
										end

	,		주피보험자명		= case	when @n주피보험자반영여부 = '1'
										then
											case	when @반영구분 = '기존방식'
													then
														case	when isnull(a.주피보험자명, '') = ''
																then
																	b.주피보험자
																else
																	case	when isnull(b.주피보험자, '') <> '' and charindex('*', b.주피보험자) = 0
																			then
																				b.주피보험자
																			else
																				a.주피보험자명
																			end
																end
													else
														b.주피보험자
													end
										else
											a.주피보험자명
										end

	,		상품명				= case	when @n상품명반영여부 = '1'
										then
											case	when @반영구분 = '기존방식'
													then
														case	when isnull(b.상품명, '') = ''
																then
																	a.상품명
																else
																	b.상품명
																end
													else
														isnull(b.상품명, '')
													end
										else
											a.상품명
										end

	,		납입주기			= case	when @n납입방법반영여부 = '1'
										then
											case	when @반영구분 = '기존방식'
													then
														case	when isnull(b.납입방법, '') = ''
																then
																	a.납입주기
																else
																	b.납입방법
																end
												else
													isnull(b.납입방법, '')
												end
											else
												a.납입주기
											end

	,		보험가입금액		= case	when @n보험가입금액반영여부 = '1'
										then
											case	when @반영구분 = '기존방식'
													then
														case	when isnull(b.보험가입금액, 0) <= 0
																then
																	a.보험가입금액
																else
																	b.보험가입금액
																end
													else
														isnull(b.보험가입금액, 0)
													end
										else
											a.보험가입금액
										end

	,		환산P_1차년도		= case	when @n1차년도환산반영여부 = '1'
										then
											case	when @반영구분 = '기존방식'
													then
														case	when isnull(b.환산P_1차년도, 0) <= 0
																then
																	a.환산P_1차년도
																else
																	b.환산P_1차년도
																end
													else
														isnull(b.환산P_1차년도, 0)
													end
										else
											a.환산P_1차년도
										end

	,		환산P_2차년도		= case	when @n2차년도환산반영여부 = '1'
										then
											case	when @반영구분 = '기존방식'
													then
														case	when isnull(b.환산P_2차년도, 0) <= 0
																then
																	a.환산P_2차년도
																else
																	b.환산P_2차년도
																end
													else
														isnull(b.환산P_2차년도, 0)
													end
										else
											a.환산P_2차년도
										end

	,		환산P_3차년도		= case	when @n3차년도환산반영여부 = '1'
										then
											case	when @반영구분 = '기존방식'
													then
														case	when isnull(b.환산P_3차년도, 0) <= 0
																then
																	a.환산P_3차년도
																else
																	b.환산P_3차년도
																end
													else
														isnull(b.환산P_3차년도, 0)
													end
										else
											a.환산P_3차년도
										end

	,		납기코드			= case	when @n납입기간반영여부 = '1'
										then
											case	when @반영구분 = '기존방식'
													then
														case	when isnull(b.납기코드, '') = ''
																then
																	a.납기코드
																else
																	b.납기코드
																end
													else
														isnull(b.납기코드, '')
													end
										else
											a.납기코드
										end
	,		납기명				= case	when @n납입기간반영여부 = '1'
										then
											case	when @반영구분 = '기존방식'
													then
														case	when isnull(b.납기명, '') = ''
																then
																	a.납기명
																else
																	b.납기명
																end
													else
														isnull(b.납기명, '')
													end
										else
											a.납기명
										end

	,		보험기간			= case	when @n만기기간반영여부 = '1'
										then
											case	when @반영구분 = '기존방식'
													then
														case	when isnull(b.만기기간, '') = ''
																then
																	a.보험기간
																else
																	b.만기기간
																end
													else
														isnull(b.만기기간, '')
													end
										else
											a.보험기간
										end

	,		수정사원코드	= @등록사원코드
	,		수정일자		= getdate()
	from	계약마스터 as a (nolock)
			inner join #보유계약업로드 as b
			on	a.보험사코드 = b.보험사코드
			and	a.증권번호 = b.증권번호


	-- 기존 보유계약과 매칭완료된 건은 계약반영여부를 'Y'로 처리
	update	a
	set		계약반영여부 = 'Y'
	from	#보유계약업로드 as a
			inner join 계약마스터 as b (nolock)
			on	a.보험사코드 = b.보험사코드
			and	a.증권번호 = b.증권번호

	-- 보유계약이 없는 경우 사유 입력
	update	a
	set		계약미반영사유 = '[보유계약 미존재]'
	from	#보유계약업로드 a
	where	계약반영여부 = 'N'


	-- 계약반영여부와 미반영사유 업로드 테이블에 업데이트
	update	a
	set		계약반영여부 = b.계약반영여부
	,		계약미반영사유 = b.계약미반영사유
	from	계약_보유계약업로드 as a (nolock)
			inner join #보유계약업로드 as b
			on	a.보험사코드 = b.보험사코드
			and	a.증권번호 = b.증권번호
	where	a.작업일자 = @작업일자
END

