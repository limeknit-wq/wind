-- =============================================
-- Author:		
-- Create date: 2016.05.09
-- Description:	사원 파일 조회, 저장 및 삭제 처리

-- select * from 사원_첨부파일
-- =============================================
CREATE PROCEDURE [dbo].[P_사원_첨부파일](
	@MOD			nvarchar(2) = 'i'
	, @사원코드	    nvarchar(10) = ''
	, @구분	        nvarchar(50) = ''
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
		insert into 사원_첨부파일(사원코드, 구분, 첨부서류명, 파일명, 바이너리파일, 파일사이즈, 파일경로, 등록사원코드, 등록일자, 수정사원코드, 수정일자)
		select	@사원코드, @구분, @첨부서류명, @파일명, @바이너리파일, @파일사이즈, @파일경로, @등록사원코드, GETDATE(), @등록사원코드, GETDATE()
	end -- end of if 구분 : i

	if @MOD = 's'
	begin
		select	일련번호 as SEQ, 파일명 as FILE_NAME, 파일경로 as FILE_URL, 파일사이즈 as FILE_SIZE,  0 as CHK , 구분,일련번호
		from	사원_파일업로드 (nolock)
		where	사원코드 = @사원코드
		  and   구분 = CASE WHEN @구분 = 'SawonReqPgm' THEN 구분 ELSE @구분 END
	
	end -- end of if 구분 : s
END


