-- =============================================
-- Author:		오종민
-- Create date: 2017.09.19
-- Description:	장기신계약업로드 이관(지사)

-- exec P_ContractUpload_장기신계약_지사_반영 '201710', '151007'
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractUpload_장기신계약_지사_반영](
	@작업일자		varchar(8)	= ''
	, @등록사원코드	varchar(10) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

	-- 계약 업로드 데이터 일괄 업데이트
	update	a
	set		모집인사용인코드	= isnull(b.사용인코드, '')
	,		납입방법			= isnull(c.계약상태, a.납입방법)
	from	계약_장기신계약업로드 as a (nolock)

			left outer join 사원_사용인코드 as b (nolock)
			on a.보험사코드 = b.보험사코드
			and a.모집인사원코드 = b.사원코드

			left outer join 계약_계약상태값관리 as c (nolock)
			on a.보험사코드 = c.보험사코드
			and a.납입방법 = c.원수사계약상태
			and c.구분 = '납방'
	where	a.계약일자		like @작업일자 + '%'
	and		a.수정사원코드	= @등록사원코드
	and		a.업로드구분	= '지사'
	and		a.접수상태		= '접수'

	-- 보종 및 상품명 Update
	/*
	update	a
	set		보종코드		= isnull(p2.보종코드, '없음')
	from	계약_장기신계약업로드 as a (nolock)

			left outer join 상품보종마스터 as p2 (nolock)
			on a.보험사코드 = p2.보험사코드
			and REPLACE(REPLACE(RTRIM(LTRIM(p2.상품명)), ' ', ''), ',', '') = REPLACE(REPLACE(RTRIM(LTRIM(a.상품명)), ' ', ''), ',', '')
			/*and p2.보종코드 like (	case	when a.보험사코드 like 'ISR1%' then '생'
											when a.보험사코드 like 'ISR2%' then '손'
											else '' end	) + '%' -- 보험사에 맞는 보종코드만 가져오도록 조건 추가*/
	where	a.계약일자		like @작업일자 + '%'
	and		a.수정사원코드	= @등록사원코드
	and		a.업로드구분	= '지사'
	and		a.접수상태		= '접수'
	and     p2.보종코드 is not null
	*/

	-- 보종코드 없는 경우 상품 및 코드 등록
	insert into 상품보종마스터(보험사코드, 상품명, 보종코드, 등록사원코드, 등록일자, 수정사원코드, 수정일자)
	select	a.보험사코드, a.상품명, '없음', @등록사원코드, getdate(), @등록사원코드, getdate()
	from	계약_장기신계약업로드 as a (nolock)
			left outer join 상품보종마스터 as p2 (nolock)
			on a.보험사코드 = p2.보험사코드
			and REPLACE(REPLACE(RTRIM(LTRIM(p2.상품명)), ' ', ''), ',', '') = REPLACE(REPLACE(RTRIM(LTRIM(a.상품명)), ' ', ''), ',', '')
	where	p2.보종코드 is null
	and		isnull(a.상품명,'') <> ''
	and		a.계약일자		like @작업일자 + '%'
	and		a.수정사원코드	= @등록사원코드
	and		a.업로드구분	= '지사'
	and		REPLACE(REPLACE(RTRIM(LTRIM(isnull(p2.상품명,''))), ' ', ''), ',', '') <> REPLACE(REPLACE(RTRIM(LTRIM(a.상품명)), ' ', ''), ',', '')
	group by a.보험사코드, a.상품명


	-- 계약 업로드 데이터 수집
    select	작업일자, 보험사코드, 증권번호, 계약일자, 보종코드, 납입방법, 상품명
			, 원보험료, 0 as 월납P, isnull(월납환산P, 0) as 월납환산P, 환산보험료, 보험가입금액
			, 정산_보험료, 0 as 정산_월납P, isnull(정산_월납환산P, 0) as 정산_월납환산P, 정산_환산성적, 정산_보험가입금액
			, 모집인사용인코드, 모집인사원코드
			, 계약자명, 계약자주민번호, 계약자연락처, 계약자주소
			, 주피보험자, 주피보험자주민번호, 주피보험자연락처, 주피보험자주소
			, 자동이체은행명, 자동이체계좌번호, 자동이체예금주, 접수상태
			, 비고
	into	#장기신계약업로드
	from	계약_장기신계약업로드 (nolock)
	where	접수상태		= '접수'
	and		업로드구분		= '지사'
	and		계약일자		like @작업일자 + '%'
	and		수정사원코드	= @등록사원코드
	and		보험사코드 <> ''

	CREATE NONCLUSTERED INDEX idx_01 on #장기신계약업로드(증권번호, 보험사코드);

	-- 금액 업데이트
	update	a
	set		월납P		= case	when 납입방법 = '월납' then 원보험료 else 0 end
	,		월납환산P	= case	when 월납환산P = 0
								then
									case	납입방법	when '월납'		then 원보험료
														when '2월납'	then floor(원보험료 / 2)
														when '3월납'	then floor(원보험료 / 3)
														when '4월납'	then floor(원보험료 / 4)
														when '6월납'	then floor(원보험료 / 6)
														when '8월납'	then floor(원보험료 / 8)
														when '36회납'	then floor(원보험료 / 36)
														when '연납'		then floor(원보험료 / 12)
														when '년납'		then floor(원보험료 / 12)	--	2016.12.13 년납 추가
														when '일시납'	then floor(원보험료 / 100)
														else 0 end
								else
									월납환산P
								end
	from	#장기신계약업로드 as a


	-- 기존 계약이 있을 경우는 Update
	/*
	update	a
	set		a.계약구분				= '장기'
			, a.계약일자			= case	when isnull(b.계약일자, '')		= ''			then a.계약일자			else b.계약일자		end
			, a.보험개시일자		= case	when isnull(b.계약일자, '')		= ''			then a.보험개시일자		else b.계약일자		end
			, a.보종코드			= case	when isnull(b.보종코드, '')		in ('', '없음')	then a.보종코드			else b.보종코드		end
			, a.상품명				= case	when isnull(b.상품명, '')		= ''			then a.상품명			else b.상품명		end
			, a.납입주기			= case	when isnull(b.납입방법, '')		= ''			then a.납입주기			else b.납입방법		end

			, a.보험가입금액		= case	when isnull(b.보험가입금액, 0)	= 0				then a.보험가입금액		else b.보험가입금액	end
			, a.원보험료			= case	when isnull(b.원보험료, 0)		= 0				then a.원보험료			else b.원보험료		end
			, a.월납P				= case	when isnull(b.월납P, 0)			= 0				then a.월납P			else b.월납P		end
			, a.월납환산P			= case	when isnull(b.월납환산P, 0)		= 0				then a.월납환산P		else b.월납환산P	end
			, a.환산P_1차년도		= case	when isnull(b.환산보험료, 0)	= 0				then a.환산P_1차년도	else b.환산보험료	end
			, a.총환산P				= case	when isnull(b.환산보험료, 0)	= 0				then a.총환산P			else b.환산보험료	end

			, a.모집사용인코드		= case	when isnull(b.모집인사용인코드, '') = ''
											then
												a.모집사용인코드
											else
												b.모집인사용인코드
											end
			, a.모집사원코드		= case	when isnull(b.모집인사원코드, '') = ''	
											then
												a.모집사원코드
											else
												b.모집인사원코드
											end
			--모집사원코드가 본사코드인 경우 수금인, 관리인 업데이트
			--모집사원코드가 있는 경우, 본사코드인 경우
		   , a.수금사용인코드		= case	when isnull(b.모집인사원코드, '') = '203739'
											then
												b.모집인사용인코드
											else
												case	when isnull(b.모집인사원코드, '') <> ''
														then	b.모집인사용인코드
														else	a.수금사용인코드
														end
												
											end
			, a.수금사원코드		= case	when isnull(b.모집인사원코드, '') = '203739'
											then
												b.모집인사원코드
											else
												case	when isnull(b.모집인사원코드, '') <> ''
														then	b.모집인사원코드
														else	a.수금사원코드
														end												
											end
		   , a.관리인사용인코드		= case	when isnull(b.모집인사용인코드, '') = '203739'
											then
												b.모집인사용인코드
											else
												case	when isnull(b.모집인사원코드, '') <> ''
														then	b.모집인사용인코드
														else	a.관리인사용인코드
														end	
												
											end
			, a.관리사원코드		= case	when isnull(b.모집인사원코드, '') = '203739'
											then
												b.모집인사원코드
											else
												case	when isnull(b.모집인사원코드, '') <> ''
														then	b.모집인사원코드
														else	a.관리사원코드
														end	
												
											end

			, a.계약자명			= case	when isnull(a.계약자명, '') = ''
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
			, a.계약자주민번호		= case	when isnull(b.계약자주민번호, '') = ''		then a.계약자주민번호		else b.계약자주민번호		end
			, a.계약자전화번호		= case	when isnull(b.계약자연락처, '') = ''		then a.계약자전화번호		else b.계약자연락처			end
			, a.계약자주소1			= case	when isnull(b.계약자주소, '') = ''			then a.계약자주소1			else b.계약자주소			end

			, a.주피보험자명		= case	when isnull(a.주피보험자명, '') = ''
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
			, a.주피보험자주민번호	= case	when isnull(b.주피보험자주민번호, '') = ''	then a.주피보험자주민번호	else b.주피보험자주민번호	end
			, a.주피보험자전화번호	= case	when isnull(b.주피보험자연락처, '') = ''	then a.주피보험자전화번호	else b.주피보험자연락처		end
			, a.주피보험자주소		= case	when isnull(b.주피보험자주소, '') = ''		then a.주피보험자주소		else b.주피보험자주소		end

			, a.은행명				= case	when isnull(b.자동이체은행명, '') = ''		then a.은행명				else b.자동이체은행명		end
			, a.계좌번호			= case	when isnull(b.자동이체계좌번호, '') = ''	then a.계좌번호				else b.자동이체계좌번호		end
			, a.예금주				= case	when isnull(b.자동이체예금주, '') = ''		then a.예금주				else b.자동이체예금주		end
			, a.접수상태			= case	when isnull(b.접수상태, '') = ''			then a.접수상태				else isnull(s1.CD_CODE, '')	end

			, a.비고				= b.비고

			, a.수정사원코드		= @등록사원코드
			, a.수정일자			= getdate()
	from	계약마스터 as a (nolock)
			inner join #장기신계약업로드 as b
			on a.보험사코드 = b.보험사코드
			and	replace(a.증권번호, '-', '') = replace(b.증권번호, '-', '')

			left outer join SY_HRCODE as s1
			on s1.NM_CODE = b.접수상태
			and s1.CL_CODE = 'IS88'
	*/


	-- 실제 정보에 업데이트
	update	a
	set		월납P		= isnull(b.월납P, 0)
	,		월납환산P	= isnull(b.월납환산P, 0)
	from	계약_장기신계약업로드 as a (nolock)
			inner join #장기신계약업로드 as b
			on a.보험사코드 = b.보험사코드
			and replace(a.증권번호, '-', '') = replace(b.증권번호, '-', '')


	-- 기존 계약과 매칭완료된 건은 삭제
	delete	a
	from	#장기신계약업로드 as a
			inner join 계약마스터 as b (nolock)
			on a.보험사코드 = b.보험사코드
			and	replace(a.증권번호, '-', '') = replace(b.증권번호, '-', '')


	-- 기존 계약이 없는 경우 Insert
	insert into 계약마스터(보험사코드, 증권번호, 계약일자, 보험개시일자, 계약구분, 보종코드
			, 상품명, 납입주기, 보험가입금액, 원보험료, 실보험료
			, 월납P, 월납환산P, 환산P_1차년도, 총환산P
			, 환산P_2차년도, 환산P_3차년도, 초회보험료, 특약가입금액, 재물담보금액
			, 모집사용인코드, 모집사원코드
			, 수금사용인코드, 수금사원코드
			, 관리인사용인코드, 관리사원코드
			, 계약자명, 계약자주민번호, 계약자전화번호, 계약자주소1
			, 주피보험자명, 주피보험자주민번호, 주피보험자전화번호, 주피보험자주소
			, 은행명, 계좌번호, 예금주, 접수상태, 비고
			, 최종납입월도, 최종납입일,최종납입회차
			, 등록사원코드, 수정사원코드)
	select	보험사코드, 증권번호, 계약일자, 계약일자, '장기', 보종코드
			, 상품명, 납입방법, 보험가입금액, 원보험료, 원보험료
			, isnull(월납P, 0), isnull(월납환산P, 0), isnull(환산보험료, 0), isnull(환산보험료, 0)
			, 0 as 환산P_2차년도, 0 as 환산P_3차년도, 0 as 초회보험료, 0 as 특약가입금액, 0 as 재물담보금액
			, 모집인사용인코드, 모집인사원코드
			, 모집인사용인코드, 모집인사원코드
			, 모집인사용인코드, 모집인사원코드
			, 계약자명, 계약자주민번호, 계약자연락처, 계약자주소
			, 주피보험자, 주피보험자주민번호, 주피보험자연락처, 주피보험자주소
			, 자동이체은행명, 자동이체계좌번호, 자동이체예금주, isnull(s1.CD_CODE, ''), 비고
			, left(계약일자,6), 계약일자, 1
			, @등록사원코드, @등록사원코드
	from	#장기신계약업로드 as a
			left outer join SY_HRCODE as s1
			on s1.NM_CODE = a.접수상태
			and s1.CL_CODE = 'IS88'

	-- 업로드 사항 업데이트
	update	a
	set		계약반영여부 = 'Y'
	from	계약_장기신계약업로드 as a (nolock)
	where	계약일자		like @작업일자 + '%'
	and		수정사원코드	= @등록사원코드
END
