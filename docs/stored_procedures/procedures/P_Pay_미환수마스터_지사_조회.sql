-- =============================================
-- Author:		오종민
-- Create date: 2017.08.03
-- Description:	FC 미환수관리 - 조회

/*
	select * from Pay_미환수마스터V where 사원코드 = '130411' order by 미환수일자 desc
	select * from Pay_미환수마스터 where 사원코드 = '130411' order by 미환수일자 desc
	EXEC P_Pay_미환수마스터_조회 'm',null,'0000000023','20171018'
*/
-- =============================================
CREATE PROCEDURE [dbo].[P_Pay_미환수마스터_지사_조회](
	@구분			varchar(1)		= 'm'
	, @시작일자		varchar(8)		= ''
	, @종료일자		varchar(8)		= ''
	, @점포코드		varchar(10)		= ''
	, @사원코드		varchar(10)		= ''
	, @업적년월		varchar(10)		= '' 
)
AS
BEGIN
	SET NOCOUNT ON;

	select @사원코드 = isnull(@사원코드, '')

	if @구분 = 'm' --- Master 조회
	begin

		select a.업적년월, b.본부명, b.지사명, a.사원코드, b.사원명, a.실지급액
		from	수수료지급_지사집계 as a (nolock)
				inner join 사원점포변경이력_시점별V b (nolock) on a.사원코드 = b.사원코드 and a.업적년월 between b.시작년월 and b.종료년월
				inner join F_ORG_TopDown(@점포코드) as c on b.직상점포코드 = c.점포코드
		where	업적년월 <= LEFT(@종료일자,6)
		and		업적년월 >= LEFT(@시작일자,6)
		and		a.사원코드 like @사원코드 + '%'
		and		a.실지급액 < 0
		order by a.업적년월 desc

	end -- end of if @구분 : m

	if @구분 = 't' --- Master 상세 조회
	begin
		select 업적년월, 본부, 본부명, 지사, 지사명, 사원코드, 사원명, 항목코드, 항목구분명, 수당항목명, 금액
		from Pay_예외처리_지급V
		where 업적년월 = @업적년월
		and 사원코드 = @사원코드
		order by 항목구분명
	end -- end of if @구분 : t
END
