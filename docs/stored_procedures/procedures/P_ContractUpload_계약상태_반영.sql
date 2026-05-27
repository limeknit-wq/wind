-- =============================================
-- Author:		오종민
-- Create date: 2016.03.17
-- Description:	계약상태업로드 반영

/*
select * from 계약_계약상태업로드 where 작업일자 like '201603%'

select	a.계약반영여부, a.계약미반영사유, b.*
from	계약_계약상태업로드 a
		inner join 계약마스터v b on a.보험사코드 = b.보험사코드 and a.증권번호 = b.증권번호
where	작업일자 like '201603%'
*/
-- exec P_ContractUpload_계약상태_반영 '20160316', '120006', 'ISR206'
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractUpload_계약상태_반영](
	@작업일자		varchar(8) = ''
	, @보험사코드	varchar(15) = ''
	, @등록사원코드	varchar(10) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

	select @작업일자 = convert(varchar(8), getdate(), 112)

	 

	-- 계약 업로드 데이터(관리사원코드, 모집사원코드, 수금사원코드) 일괄 업데이트
	/*
	update	a
	set		관리사원코드	= isnull(jc1.사원코드, '')
			, 모집사원코드	= isnull(jc2.사원코드, '')
			, 수금사원코드	= isnull(jc3.사원코드, '')
	from	계약_계약상태업로드 as a

			left outer join 사원_사용인코드 as jc1 (nolock)
			on jc1.보험사코드 = a.보험사코드
			and jc1.사용인코드 = a.관리사용인코드

			left outer join 사원_사용인코드 as jc2 (nolock)
			on jc2.보험사코드 = a.보험사코드
			and jc2.사용인코드 = a.모집사용인코드

			left outer join 사원_사용인코드 as jc3 (nolock)
			on jc3.보험사코드 = a.보험사코드
			and jc3.사용인코드 = a.수금사용인코드
	where	작업일자		= @작업일자
	and		a.보험사코드	= @보험사코드
	and		a.수정사원코드	= @등록사원코드
	*/

	-- 대상 데이터 생성
	select	a.작업일자, a.보험사코드, 증권번호
			, a.계약상태 as 계약상태_원수사, isnull(b.계약상태, '') as 계약상태, isnull(b.계약상세, '') as 계약상세상태
			, 계약반영여부, 계약미반영사유
	into	#계약상태업로드
	from	계약_계약상태업로드 as a
			left outer join 계약_계약상태값관리 as b
			on a.보험사코드 = b.보험사코드
			and a.계약상태 = b.원수사계약상태
			and b.구분 = '계약'
	where	작업일자		= @작업일자
	and		a.보험사코드	= @보험사코드
	and		a.수정사원코드	= @등록사원코드

	CREATE NONCLUSTERED INDEX idx_01 on #계약상태업로드(증권번호, 보험사코드);


	-- 계약상태 Update
	update	a
	set		  계약상태		= b.계약상태
			, 계약상세상태	= b.계약상세상태
			, 수정사원코드	= @등록사원코드
			, 수정일자		= getdate()
	from	계약마스터 as a (nolock)
			inner join #계약상태업로드 b
			on a.보험사코드 = b.보험사코드
			and	a.증권번호 = b.증권번호



  /*
	 insert into 계약상태이력(보험사코드, 증권번호, 시작일자, 종료일자, 계약상태, 계약상세상태, 변경구분, 비고, 등록사원코드, 수정사원코드)
		select	보험사코드, 증권번호, @작업일자, '99991231', 계약상태, 계약상세상태, '계약상태변경', '', @등록사원코드, @등록사원코드
		from	#계약상태업로드 (nolock)
		*/
/*
	-- 계약상태이력 Update
	declare
		@n보험사코드		nvarchar(10)
		, @n증권번호		nvarchar(20)
		, @n시작일자		nvarchar(10)
		, @n종료일자		nvarchar(10)
		, @n계약상태		nvarchar(20)
		, @n계약상세상태	nvarchar(50)

	declare Cursor_계약상태이력 cursor for
	select	보험사코드, 증권번호, @작업일자 as 시작일자, '' as 종료일자, 계약상태, 계약상세상태
	from	#계약상태업로드

	open Cursor_계약상태이력;

	fetch Cursor_계약상태이력 into @n보험사코드, @n증권번호, @n시작일자, @n종료일자, @n계약상태, @n계약상세상태;

	while @@FETCH_STATUS <> -1
	begin
		exec P_계약상태이력 @n보험사코드, @n증권번호, @n시작일자, @n종료일자, @n계약상태, @n계약상세상태, '계약상태변경', '', @등록사원코드

		fetch Cursor_계약상태이력 into @n보험사코드, @n증권번호, @n시작일자, @n종료일자, @n계약상태, @n계약상세상태;
	end

	close Cursor_계약상태이력;
	deallocate Cursor_계약상태이력;
	*/

	-- 매칭된 계약은 반영여부 'Y' 처리
	update	a
	set		계약반영여부 = 'Y'
	from	#계약상태업로드 a
			inner join 계약마스터 b
			on a.보험사코드 = b.보험사코드
			and	a.증권번호 = b.증권번호

	-- 계약에 반영되지 않은 건은 사유 사항 업데이트
	update	a
	set		계약미반영사유 = '증권번호 또는 보험사코드 비매칭'
	from	#계약상태업로드 a
	where	a.계약반영여부 = 'N'


	-- 계약_계약상태업로드 테이블에 반영여부 및 계약미반영사유 Update 처리
	update	a
	set		a.계약반영여부 = b.계약반영여부
			, a.계약미반영사유 = b.계약미반영사유
	from	계약_계약상태업로드 as a (nolock)
			inner join #계약상태업로드 b
			on a.작업일자 = b.작업일자
			and a.보험사코드 = b.보험사코드
			and	a.증권번호 = b.증권번호
END

