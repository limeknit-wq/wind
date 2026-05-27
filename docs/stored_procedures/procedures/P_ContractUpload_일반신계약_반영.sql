-- =============================================
-- Author:		오종민
-- Create date: 2016.03.17
-- Description:	일반신계약업로드 이관

/*
select * from 계약_일반계약업로드 where 업로드구분 = '신계약' and 작업일자 like '201603%'

select	a.계약반영여부, a.계약미반영사유, b.*
from	계약_일반계약업로드 a
		inner join 계약마스터v b on a.보험사코드 = b.보험사코드 and a.증권번호 = b.증권번호
where	업로드구분 = '신계약'
and		작업일자 like '201603%'
*/
-- select * from 계약_일반계약업로드
-- select * from 계약마스터 where 계약구분 = '일반'
-- exec P_ContractUpload_일반신계약_반영 '201611', 'ISR206', '214050'
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractUpload_일반신계약_반영](
	@작업일자		varchar(8)	= ''
	, @보험사코드	varchar(15)	= ''
	, @등록사원코드	varchar(10)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	select @작업일자	= isnull(@작업일자, '')
	select @보험사코드	= isnull(@보험사코드, '')

	/*
	DECLARE
		@작업월말일 VARCHAR(8)
	
	SET @작업월말일 = CONVERT(NVARCHAR, DATEADD(MM,   1, CONVERT(DATETIME, @작업일자 + '01')), 112);
	SET @작업월말일 = CONVERT(NVARCHAR, DATEADD(DD,   -1, CONVERT(DATETIME, @작업월말일)), 112);
	SET @작업일자 = CONVERT(varchar(8), DATEADD(MM,   -2, CONVERT(DATETIME, @작업일자 + '01')), 112);
	*/

	-- 계약 업로드 데이터 일괄 업데이트
	update	a
	set		모집인사원코드	= isnull(b.사원코드, '')
	,		납입주기		= isnull(c.계약상태, a.납입주기)
	,		보종코드		= '일반'
	from	계약_일반계약업로드 as a (nolock)

			left outer join 사원_사용인코드 as b (nolock)
			on a.보험사코드 = b.보험사코드
			and a.모집인사용인코드 = b.사용인코드

			left outer join 계약_계약상태값관리 as c (nolock)
			on a.보험사코드 = c.보험사코드
			and a.납입주기 = c.원수사계약상태
			and c.구분 = '납방'
	where	a.보험사코드	= @보험사코드
	and		a.영수일자		like left(@작업일자, 6) + '%'
	and		a.수정사원코드	= @등록사원코드


	-- 계약 업로드 데이터 수집 (동일한 증권번호에 영수일자, 각각 다른 보험료가 오는 경우가 있어 이 때 합산함.)
	select	보험사코드, 증권번호, 모집인사용인코드, 모집인사원코드
			, 상품명, 상품코드, 원보험료 as 보험료, 계약일자, 영수일자, 계약자명, 보종코드, 납입주기 as 납입방법, 배서구분, 회차,보험만기일
	into	#일반신계약업로드
	from	계약_일반계약업로드 (nolock)
	where	보험사코드		= @보험사코드
	and		영수일자		like left(@작업일자, 6) + '%'
	and		수정사원코드	= @등록사원코드

	CREATE NONCLUSTERED INDEX idx_01 on #일반신계약업로드(증권번호, 보험사코드);

	-- 계약 업로드 데이터에서 보험료를 합산하기 위해 Grouping
	-- 영수일자는 제일 작은 날짜.. 최종납입일은 제일 마지막 날짜로 지정함..
	select	보험사코드, 증권번호, convert(varchar(20), '') as 모집인사용인코드, convert(varchar(10), '') as 모집인사원코드
			, convert(varchar(100), '') as 상품명, convert(varchar(20), '') as 상품코드, 0 as 보험료
			, convert(varchar(8), '') as 계약일자, min(영수일자) as 영수일자, max(영수일자) as 최종납입일
			, convert(varchar(50), '') as 계약자명
			, convert(varchar(50), '') as 보종코드, convert(varchar(10), '') as 납입방법, convert(varchar(50), '') as 배서구분, max(회차) as 회차, convert(varchar(10),'') as 보험만기일
	into	#일반신계약업로드_GRP
	from	#일반신계약업로드
	group by 보험사코드, 증권번호

	CREATE NONCLUSTERED INDEX idx_02 on #일반신계약업로드_GRP(증권번호, 보험사코드, 영수일자);

	-- Grouping 정보에서 빈 데이터 채워넣기..
	-- 마지막 영수일자=최종납입일 값으로 업데이트
	update	a
	set		모집인사용인코드	= b.모집인사용인코드
	,		모집인사원코드		= b.모집인사원코드
	,		상품명				= b.상품명
	,		상품코드			= b.상품코드
	,		계약일자			= b.계약일자
	,		계약자명			= b.계약자명
	,		보종코드			= b.보종코드
	,		납입방법			= b.납입방법
	,		배서구분			= b.배서구분
	,		회차				= isnull(b.회차, '')
	,		보험만기일			= b.보험만기일
	,		보험료				= b.보험료
	from	#일반신계약업로드_GRP as a
			inner join #일반신계약업로드 as b
			on a.보험사코드 = b.보험사코드
			and a.증권번호 = b.증권번호
			and a.최종납입일 = b.영수일자
			--and b.영수일자 = (	select	min(영수일자)
			--					from	#일반신계약업로드
			--					where	보험사코드 = b.보험사코드
			--					and		증권번호 = b.증권번호
			--					group by 보험사코드, 증권번호	)


	-- 기존 계약이 있을 경우는 Update
	update	a
	set		a.계약구분			= '일반'
	,		a.계약일자			= case	when isnull(b.계약일자, '') = ''
										then
											a.계약일자
										else
											b.계약일자
										end
	,		a.보험개시일자		= case	when isnull(b.계약일자, '') = ''
										then
											a.보험개시일자
										else
											b.계약일자
										end
	,		a.보종코드			= case	when isnull(b.보종코드, '') = ''
										then
											a.보종코드
										else
											b.보종코드
										end
	,		a.상품코드			= case	when isnull(b.상품코드, '') = ''	
										then
											a.상품코드
										else
											b.상품코드
										end
	,		a.상품명			= case	when isnull(b.상품명, '') = ''
										then
											a.상품명
										else
											b.상품명
										end
	,		a.납입주기			= case	when isnull(b.납입방법, '') = ''
										then
											a.납입주기
										else
											b.납입방법
										end
	,		a.최종납입회차		= case	when isnull(b.회차, '') = ''
										then
											a.최종납입회차
										else
											b.회차
										end
	,		a.원보험료			= case	when isnull(b.보험료, 0) = 0
										then
											a.원보험료
										else
											b.보험료
										end
	,		a.계약자명			= case	when isnull(a.계약자명, '') = ''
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
	,		a.배서구분			= case	when isnull(b.배서구분, '') = ''
										then
											a.배서구분
										else
											b.배서구분
										end
	,		a.최종납입일		= case	when isnull(b.영수일자, '') = ''	
										then
											a.최종납입일
										else
											b.최종납입일
										end

	,		a.모집사용인코드	= case	when isnull(b.모집인사용인코드, '') = ''
										then
											a.모집사용인코드
										else
											b.모집인사용인코드
										end
	,		a.모집사원코드		= case	when isnull(b.모집인사원코드, '') = ''
										then
											a.모집사원코드
										else
											b.모집인사원코드
										end

			-- 모집사원코드가 본사코드인 경우 수금인, 관리인 업데이트
			-- 모집사원코드가 있는 경우, 본사코드인 경우
	,		a.수금사용인코드	= case	when isnull(b.모집인사원코드, '') in ('203739', '')
										then
											b.모집인사용인코드
										else
											case	when isnull(b.모집인사원코드, '') <> ''
													then
														b.모집인사용인코드
													else
														a.수금사용인코드
													end
												
										end
	,		a.수금사원코드		= case	when isnull(b.모집인사원코드, '') in ('203739', '')
										then
											b.모집인사원코드
										else
											case	when isnull(b.모집인사원코드, '') <> ''
													then	
														b.모집인사원코드
													else
														a.수금사원코드
													end
										end

	,		a.관리인사용인코드	= case	when isnull(b.모집인사용인코드, '') in ('203739', '')
										then
											b.모집인사용인코드
										else
											case	when isnull(b.모집인사원코드, '') <> ''
													then
														b.모집인사용인코드
													else
														a.관리인사용인코드
													end
										end
	,		a.관리사원코드		= case	when isnull(b.모집인사원코드, '') in ('203739', '')
										then
											b.모집인사원코드
										else
											case	when isnull(b.모집인사원코드, '') <> ''
													then
														b.모집인사원코드
													else
														a.관리사원코드
													end
										end

    ,		a.보험종기일자		= case	when isnull(b.보험만기일, '') = ''
										then
											a.보험종기일자
										else
											b.보험만기일
										end

	,		a.수정사원코드		= @등록사원코드
	,		a.수정일자			= getdate()
	from	계약마스터 as a (nolock)
			inner join #일반신계약업로드_GRP as b
			on a.보험사코드 = b.보험사코드
			and	a.증권번호 = b.증권번호


    -- 기존 계약에 있는건은 'C' 로 임시 변경...
	update	c 
	set		계약반영여부 = 'Y'
	from	#일반신계약업로드_GRP as a
			inner join 계약마스터 as b (nolock)
			on a.보험사코드 = b.보험사코드
			and a.증권번호 = b.증권번호

			inner join 계약_일반계약업로드 as c (nolock)
			on c.보험사코드 = a.보험사코드
			and c.증권번호 = a.증권번호
			and c.영수일자 = a.영수일자

	-- 기존 계약과 매칭완료된 건은 삭제
	delete	a
	from	#일반신계약업로드_GRP as a
			inner join 계약마스터 as b (nolock)
			on a.보험사코드 = b.보험사코드
			and	a.증권번호 = b.증권번호


	-- 기존 계약이 없는 경우 Insert
	insert into 계약마스터(보험사코드, 증권번호, 계약일자, 보험개시일자, 계약구분, 보종코드
			, 상품코드, 상품명, 납입주기, 최종납입회차, 초회보험료, 원보험료, 실보험료, 계약자명, 배서구분
			, 월납P, 월납환산P, 환산P_1차년도, 환산P_2차년도, 환산P_3차년도, 총환산P, 특약가입금액, 재물담보금액
			, 모집사용인코드, 모집사원코드, 수금사용인코드, 수금사원코드, 관리인사용인코드, 관리사원코드
			, 비고, 최종납입일, 보험종기일자 
			, 등록사원코드, 수정사원코드)
	select	보험사코드, 증권번호, 계약일자, 계약일자, '일반', 보종코드
			, 상품코드, 상품명, 납입방법, 회차, 0, isnull(보험료, 0), isnull(보험료, 0), 계약자명, 배서구분
			, 0, 0, 0, 0, 0, 0, 0, 0
			, 모집인사용인코드, 모집인사원코드, 모집인사용인코드, 모집인사원코드, 모집인사용인코드, 모집인사원코드
			, '계약업로드', 최종납입일, 보험만기일
			, @등록사원코드, @등록사원코드
	from	#일반신계약업로드_GRP

	-- 업로드 사항 업데이트
	update	a
	set		계약반영여부 = 'Y'
	from	계약_일반계약업로드 as a (nolock)
			inner join #일반신계약업로드 as b
			on a.보험사코드 = b.보험사코드
			and a.증권번호 = b.증권번호
			and a.영수일자 = b.영수일자

	--FP정산타입 V4
	/*
	INSERT INTO FAV4_CONTRACT_PAYTYPE
			(	ISRCORPCD
			,	CONTACTNO
			,	CD_PAYTYPE
			
			,	NO_REGIST
			,	DT_REGIST
			,	NO_MODIFY
			,	DT_MODIFY
			)
	SELECT  보험사코드,
			증권번호,
			'',
			@등록사원코드,
			GETDATE(),
			@등록사원코드,
			GETDATE()
	FROM #일반신계약업로드_GRP A
	WHERE A.보험사코드 = @보험사코드
	  AND A.증권번호 NOT IN ( SELECT CONTACTNO FROM FAV4_CONTRACT_PAYTYPE where ISRCORPCD = A.보험사코드 and CONTACTNO = A.증권번호 )
	;
	*/


		--FP정산타입 V5
			INSERT INTO FAV5_CONTRACT_PAYTYPE
					(	ISRCORPCD
					,	CONTACTNO
					,	CD_PAYTYPE
					
					,	NO_REGIST
					,	DT_REGIST
					,	NO_MODIFY
					,	DT_MODIFY
					)
			SELECT  보험사코드,
					증권번호,
					'',
					@등록사원코드,
					GETDATE(),
					@등록사원코드,
					GETDATE()
			FROM #일반신계약업로드_GRP A
			WHERE A.보험사코드 = @보험사코드
			  AND A.증권번호 NOT IN ( SELECT CONTACTNO FROM FAV5_CONTRACT_PAYTYPE where ISRCORPCD = A.보험사코드 and CONTACTNO = A.증권번호  )
			;
END

