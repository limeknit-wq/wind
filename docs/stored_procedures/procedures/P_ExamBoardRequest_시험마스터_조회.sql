-- =============================================
-- Author:		오종민
-- Create date: 2017.12.04
-- Description:	시험마스터 조회
-- SELECT  * FROM 사원_시험마스터
-- exec P_ExamBoardRequest_시험마스터_조회 '201711', '201712', ''
-- =============================================
CREATE PROCEDURE [dbo].[P_ExamBoardRequest_시험마스터_조회](
	  @시험시작년월	varchar(6)	= ''
	, @시험종료년월	varchar(6)	= ''
	, @시험명		varchar(80)	= ''
	, @점포코드     varchar(10) = ''
	, @보험사코드   varchar(10) = ''
)
 

AS
BEGIN
	SET NOCOUNT ON;

	select @시험명 = isnull(@시험명, '')
	 
	set @점포코드 = isnull(@점포코드,'')

	select	일련번호, 시험년월, 시험명, 점포코드, 접수보험사, 시험일자, 신청시작일자, 신청종료일자, 정원, 비고
	from	사원_시험마스터 (nolock)
	where	시험년월 between @시험시작년월 and @시험종료년월
 	--and     점포코드 like @점포코드+'%'
	and		시험명 like '%' + @시험명 + '%'
	and     접수보험사 like @보험사코드 +'%'
	order by 일련번호 desc
END
