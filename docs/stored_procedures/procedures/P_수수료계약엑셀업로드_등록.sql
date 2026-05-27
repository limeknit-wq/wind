

 -- 신전산 MegaNet 반영 완료

-- =============================================
-- Author:		오종민
-- Create date: 2015.10.22
-- Description:	수수료계약 엑셀업로드 등록

-- select * from 수수료계약업로드 where 적용월 = '201912'

--P_수수료계약엑셀업로드_등록 'AI',N'0000000005',N'201912',N'ISR101',NULL,N'M000000',N'432532523',N'20150920',N'4',N'35400',N'756000',N'재물',N'5',NULL,NULL,NULL,NULL,NULL,NULL,N'admin'
-- (=============================================
CREATE PROCEDURE [dbo].[P_수수료계약엑셀업로드_등록]
(
	@구분			varchar(4)	= 'I'
	,@본부코드		varchar(10)	= ''
	,@마감월		varchar(8)	= ''
	,@보험사코드	varchar(50)	= ''
	,@수수료직급	varchar(20)	= ''
	,@사원코드		varchar(15)	= ''
	,@증권번호		varchar(50)	= ''
	,@계약일자		varchar(10)	= ''
	,@회차			varchar(30)	= ''
	,@보험료		varchar(30)	= ''
	,@환산보험료	varchar(30)	= ''
	,@상품보종		varchar(30)	= ''
    ,@환수수수료	varchar(30)	= ''
    ,@수납구분		varchar(30)	= ''
	,@계약구분		varchar(10)	= ''
    ,@납입방법		varchar(20)	= ''
    ,@납기	    	varchar(30)	= ''

    ,@상품명       varchar(250)	= ''
    ,@계약자       varchar(100)	= ''

	,@등록자		varchar(15) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
		@n마감월      varchar(6) = ''
		,@n보험사코드 varchar(20) = ''
		,@n보험료     numeric(18,0) = 0
		,@n환산보험료 numeric(18,0) = 0
		,@n환수수수료 numeric(18,0) = 0
		,@n회차       int = 0
		,@n납기		  int = 0
		,@nMsg        varchar(100) = ''
        ,@n계약일자   varchar(8) = ''

    select @n마감월 = left(replace(replace(@마감월,'-',''),'.',''), 6);

    set @n계약일자 = replace(replace(@계약일자,'-',''),'.','');

	begin TRY
		IF @보험료 = ''		SET @n보험료 = 0			ELSE SET @n보험료			= CONVERT(numeric(18,0), @보험료)
		IF @환산보험료 = ''	SET @n환산보험료 = 0		ELSE SET @n환산보험료		= CONVERT(numeric(18,0), @환산보험료)
		IF @환수수수료 = ''	SET @n환수수수료 = 0		ELSE SET @n환수수수료		= CONVERT(numeric(18,0), @환수수수료)
		IF @회차 = ''	SET @n회차 = 0		ELSE SET @n회차		= CONVERT(int, @회차)
		IF @납기 = ''	SET @n납기 = 0		ELSE SET @n납기		= CONVERT(int, @납기)
	end TRY
	begin CATCH
	    SELECT @nMsg  = '수수료 계약업로드 등록에 실패 하였습니다.'
		Raiserror(@nMsg,16, 1, '', '', '')
		RETURN
	end CATCH --end of try~catch


	select	@본부코드 = 사업단
	from	사원마스터v (nolock)
	where	사원코드 = @등록자

	if @구분 = 'I'
	begin
		insert into 수수료계약업로드(
            적용월, 본부코드, 수수료직급, 수금사원, 보험사, 증권번호
            , 계약일자, 분급회차
            , 보험료, 환산보험료
            , 지급구분, 상품종류, 환수수수료, 수납구분
            , 계약구분,납입방법,납기,상품명,계약자
            ,등록자
        )
        values (
            @n마감월, @본부코드, @수수료직급, @사원코드, @보험사코드, @증권번호
            ,@n계약일자, @n회차
            , @n보험료, @n환산보험료
            , @본부코드, @상품보종, @n환수수수료, @수납구분, @계약구분,@납입방법, @n납기 ,@상품명,@계약자
            ,@등록자
        )
	end -- end of if @구분 = 'I'

	if @구분 = 'AI'
	begin
		-- 보험사 전체 대상으로 insert 했을 때는 보험사명으로 보험사코드를 찾음
		select @n보험사코드 = CD_CODE from SY_HRCODE (NOLOCK) where LTRIM(RTRIM(NM_CODE)) = @보험사코드 AND CL_CODE = 'IS01' AND CD_CODE <> '*'

		-- 찾는 보험사코드가 없을 경우 보험사명을 넣어줌
		if @n보험사코드 = ''
		begin
			select @n보험사코드 = @보험사코드
		end
        
		insert into 수수료계약업로드(
            적용월,본부코드, 수수료직급, 수금사원, 보험사, 증권번호
            , 계약일자, 분급회차
            , 보험료, 환산보험료
            , 지급구분, 상품종류, 환수수수료, 수납구분
            , 계약구분,납입방법,납기,상품명,계약자
            ,등록자
        )
		values (
            @n마감월, @본부코드, @수수료직급, @사원코드, @n보험사코드, @증권번호
            ,@n계약일자, @n회차
            , @n보험료, @n환산보험료
            , @본부코드, @상품보종, @n환수수수료, @수납구분, @계약구분,@납입방법, @n납기 ,@상품명,@계약자
            ,@등록자
        )
	   
    end -- end of if @구분 = 'AI'

	if @구분 = 'D'
	begin
		delete a
		  from 수수료계약업로드 a
		 where 본부코드 = @본부코드
		   and 적용월 = @n마감월
		   and 보험사 = @보험사코드
	end -- end of if @구분 = 'D'

	if @구분 = 'AD'
	begin
		delete a
		  from 수수료계약업로드 a
		 where 본부코드 = @본부코드
		   and 적용월 = @n마감월
	end -- end of if @구분 = 'D'
END


--select * from 수수료계약업로드
