

-- ==================================================
-- Author:		임준용
-- Create date: 2016-10-21
-- Description:	자동차_배서 - 등록,수정,삭제,조회

-- select * from  자동차배서

-- sp_help 자동차_배서
-- select * from 자동차_배서

-- ==================================================
CREATE PROCEDURE [dbo].[P_자동차_계약마스터_배서]
	@구분               varchar(5) = '' -- U:[등록,수정], S:조회, D:삭제
	,@계약번호          varchar(18) = ''
	,@보험사코드		varchar(10)	= ''
	,@영수일자	        Varchar(10) = ''
	,@SEQ       	    Varchar(18) = ''
	,@증권번호			varchar(20)	= ''
	,@배서구분	        Varchar(20) = ''
	,@보험료	        Varchar(18) = ''
	,@환급금액	        Varchar(18) = ''
	,@차량대체          Varchar(1) = ''
	,@운전자변경        Varchar(1) = ''
	,@담보변경          Varchar(1) = ''
	,@기타              Varchar(1) = ''
	,@등록자	        Varchar(15) = ''
AS
BEGIN
	SET NOCOUNT ON;

    declare
        @n계약번호  numeric(18,0)
        ,@nSEQ      int
        ,@n보험료   numeric(18,0)
        ,@n환급금액 numeric(18,0)

    -- 값 변환 - XP 그리드 체크박스 = TRUE : 1 ,FALSE : 0
    set @차량대체   = case when @차량대체 in('Y','1') then 'Y' else 'N' end
    set @운전자변경 = case when @운전자변경 in('Y','1') then 'Y' else 'N' end
    set @담보변경   = case when @담보변경 in('Y','1') then 'Y' else 'N' end
    set @기타       = case when @기타 in('Y','1') then 'Y' else 'N' end

    -- 형변환
	begin try
		if @계약번호	= '' set @n계약번호	= -1	else set @n계약번호	= CONVERT(numeric(18,0), @계약번호)
		if @SEQ			= '' set @nSEQ		= -1	else set @nSEQ		= CONVERT(int, @SEQ)
		if @보험료		= '' set @n보험료	= 0		else set @n보험료	= CONVERT(numeric(18,0), @보험료)
		if @환급금액	= '' set @n환급금액	= 0		else set @n환급금액	= CONVERT(int, @환급금액)
	end try
	begin catch
		Raiserror('"보험료, 환급금액" 은 숫자만 입력가능합니다.',16, 1, '', '', '')
		return
	end catch

	if @구분 = 'S' -- 조히
	begin
		select	계약번호, 보험사코드, 영수일자, SEQ, 증권번호, 배서구분, 보험료, 환급금액
				,case when 차량대체 = 'Y' then '1' else '0' end as 차량대체
				,case when 운전자변경 = 'Y' then '1' else '0' end as 운전자변경
				,case when 담보변경 = 'Y' then '1' else '0' end as 담보변경
				,case when 기타 = 'Y' then '1' else '0' end as 기타
		from    자동차_배서 (nolock)
		where   계약번호	= @n계약번호
		-- and		보험사코드	= @보험사코드
        order by 영수일자 desc
	end

	-- 등록, 수정
	if @구분 = 'U'
	begin
		-- 계약등록 검사
		if not exists(select 'X' from 자동차_계약마스터 where 계약번호 = @n계약번호) begin
			Raiserror('계약등록 후 배서저장이 가능합니다.', 16, 1, '', '', '')
			return
		end

		update	a
        set     증권번호	= @증권번호
		,		배서구분	= @배서구분
		,		보험료		= @n보험료
		,		환급금액	= @n환급금액
		,		차량대체	= @차량대체
		,		운전자변경	= @운전자변경
		,		담보변경	= @담보변경
		,		기타		= @기타
		from	자동차_배서 as a
        where   계약번호	= @n계약번호
        and     보험사코드	= @보험사코드
		and		영수일자	= @영수일자
		and		SEQ			= @nSEQ

		if @@ROWCOUNT = 0 begin
            -- SEQ 생성
            set @nSEQ = (select isnull(max(SEQ), 0) + 1 from 자동차_배서 where 계약번호 = @n계약번호 and 보험사코드 = @보험사코드 and 영수일자 = @영수일자)
            
            select  @보험사코드 = 보험사코드
                    ,@증권번호 = 증권번호
            from    자동차_계약마스터 (nolock)
            where   계약번호 = @계약번호

            insert into 자동차_배서(
                계약번호, SEQ, 보험사코드, 증권번호, 배서구분, 보험료, 환급금액, 영수일자, 차량대체, 운전자변경, 담보변경, 기타, 등록자
            ) values (
                @계약번호, @nSEQ, @보험사코드, @증권번호, @배서구분, @n보험료, @n환급금액, @영수일자, @차량대체, @운전자변경, @담보변경, @기타, @등록자
            )
		end -- End of if : insert
	end -- End of if : 등록, 수정


	if @구분 = 'D' -- 삭제
	begin
		delete	a
		from	자동차_배서 as a
		where	계약번호	= @계약번호
		and		보험사코드	= @보험사코드
		and		영수일자	= @영수일자
		and		SEQ			= @nSEQ
	end
END

