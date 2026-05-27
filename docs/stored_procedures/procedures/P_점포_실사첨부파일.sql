-- =============================================
-- Author:		
-- Create date: 2016.06.13
-- Description:	점포 실사파일 조회, 저장 및 삭제 처리

-- select * from 점포_실사첨부파일
-- =============================================
CREATE PROCEDURE [dbo].[P_점포_실사첨부파일](
	@MOD			nvarchar(2) = ''
	, @점포코드	    nvarchar(10)
	, @일련번호		bigint = 0
	, @첨부서류명   nvarchar(100) = ''
	, @파일명		nvarchar(100) = ''
	, @바이너리파일	varbinary(max) = null
	, @파일사이즈	bigint = 0
	, @파일경로		nvarchar(200) = ''
	, @등록사원코드	nvarchar(10) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

	if @MOD = 'i'
	begin
		insert into 점포_실사첨부파일(점포코드, 첨부서류명, 파일명, 바이너리파일, 파일사이즈, 파일경로, 등록사원코드, 등록일자, 수정사원코드, 수정일자)
		select	@점포코드, @첨부서류명, @파일명, @바이너리파일, @파일사이즈, @파일경로, @등록사원코드, GETDATE(), @등록사원코드, GETDATE()
	end -- end of if 구분 : i

	if @MOD = 's'
	begin
		select	일련번호 as SEQ, 파일명 as FILE_NAME, 파일경로 as FILE_URL, 파일사이즈 as FILE_SIZE, 바이너리파일 as BINFILE, 0 as CHK
		from	점포_실사첨부파일
		where	점포코드 = @점포코드
	end -- end of if 구분 : s
END

