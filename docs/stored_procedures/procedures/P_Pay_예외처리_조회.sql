-- =============================================
-- Author:		오종민
-- Create date: 2017.07.17
-- Description:	Pay_예외처리 조회

/*
select * from Pay_예외처리_수입 where 예외처리구분 = '수입' and 업적년월 = '201707' and 수금사원 = '130416'
select * from 사원마스터v where 사원코드 = '130416'
select * from F_ORG_TopDown('0000000227')
*/

-- exec P_Pay_예외처리_조회 '201704', '', '', '', '', '0000000001'
-- =============================================
CREATE PROCEDURE [dbo].[P_Pay_예외처리_조회](
	@업적년월		        varchar(8)		= ''
	, @수금사원코드	        varchar(10)		= ''
	, @처리사원코드	        varchar(10)		= ''
	, @보험사코드	        varchar(10)		= ''
	, @지급_공제항목		varchar(100)	= ''
	, @점포코드		        varchar(10)		= ''
	, @예외처리구분			varchar(10)		= ''
)
AS
BEGIN
	SET NOCOUNT ON;

--	declare 

	select @수금사원코드 = isnull(@수금사원코드, '')
	select @처리사원코드 = isnull(@처리사원코드, '')

/*
	if @공제구분 <> ''
	begin
		select	@n지급_공제항목 = NM_CODE
		from	SY_HRCODE (nolock)
		where	CL_CODE = 'IS320'
		and		CD_CODE = @공제구분
	end
	else
	begin
		select	@n지급_공제항목 = @공제구분
	end
*/

	select	지사장코드 as 지사장사원코드, sw.사원명 as 수금사원명, 수금사원 as 수금사원코드, 지급액, 공제액
			, upper(과표여부) as 과표여부, upper(기지급공제여부) as 기지급공제여부, upper(원천세공제여부) as 원천세공제여부
			, 지급_공제항목, a.비고
			, upper(해당사원직접반영) as 해당사원직접반영, upper(분담금반영여부) as 분담금반영여부, upper(시책여부) as 시책여부
			, 증권번호, insu.NM_CODE as 보험사명, 업적년월, 일련번호, 예외처리구분, 엑셀등록여부, swm.사원명 as 지사장사원명, 보험사코드
			, 본부코드, sw.본부명, 지사코드, sw.지사명, 지점코드, sw.지점명, 팀코드, sw.팀명
	from	F_ORG_TopDown(@점포코드)			as org
			inner join 사원마스터v				as sw (nolock)		on	org.점포코드 = sw.직상점포코드
			left outer join Pay_예외처리_수입	as a (nolock)		on	a.수금사원 = sw.사원코드
			left outer join 사원마스터			as swm (nolock)		on	a.지사장코드 = swm.사원코드
			left outer join SY_HRCODE			as insu (nolock)	on	insu.CL_CODE = 'IS01' and insu.CD_CODE = a.보험사코드
	where	업적년월					= @업적년월
	and		예외처리구분				= @예외처리구분
	and		수금사원					like @수금사원코드 + '%'
	and		a.등록사원코드				like @처리사원코드 + '%'
	and		isnull(보험사코드, '')		like @보험사코드 + '%'
	and		isnull(지급_공제항목, '')	like isnull(@지급_공제항목,'') + '%'
	order by 업적년월 desc
END
 