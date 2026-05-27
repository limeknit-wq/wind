-- =============================================
-- Author:		오종민
-- Create date: 2016.03.24
-- Description:	계약_청약서 조회, 저장 및 삭제 처리

-- select * from 계약_청약서
-- 수정일 : 2019.07.23
-- 수정사항 : 구분 f 추가. 첨부파일 grid 더블클릭시 파일 open 처리.
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractReg_p01_계약_청약서](
	@구분			varchar(2) = 'i'
	, @보험사코드	varchar(10) = ''
	, @증권번호		varchar(20) = ''
	, @일련번호		varchar(50) = ''
	, @청약서명		varchar(100) = ''
	, @파일명		varchar(100) = ''
	, @바이너리파일	varbinary(max) = null
	, @파일사이즈	bigint = 0
	, @파일경로		varchar(200) = ''
	, @등록사원코드	varchar(10) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

	if @구분 = 'i'
	begin
		insert into 계약_청약서(보험사코드, 증권번호, 청약서명, 파일명, 바이너리파일, 파일사이즈, 파일경로, 등록사원코드, 수정사원코드)
		select	@보험사코드, @증권번호, @청약서명, @파일명, @바이너리파일, @파일사이즈, @파일경로, @등록사원코드, @등록사원코드
	end -- end of if 구분 : i

	if @구분 = 'd'
	begin
		delete	a
		from	계약_청약서 a
		where	일련번호 = @일련번호
	end -- end of if 구분 : d

	if @구분 = 's'
	begin
		select	0 as chk, 일련번호 as SEQ, 파일명 as FILE_NAME, 파일경로 as FILE_URL, 파일사이즈 as FILE_SIZE, 바이너리파일 as BINFILE
		from	계약_청약서
		where	보험사코드 = @보험사코드
		and		증권번호 = @증권번호
	end -- end of if 구분 : s

	if @구분 = 'f'
	begin
		select	0 as chk, 일련번호 as SEQ, 파일명 as FILE_NAME, 파일경로 as FILE_URL, 파일사이즈 as FILE_SIZE, 바이너리파일 as BINFILE
		from	계약_청약서
		where	일련번호 = CONVERT(NUMERIC,@일련번호)
	end -- end of if 구분 : f
END

