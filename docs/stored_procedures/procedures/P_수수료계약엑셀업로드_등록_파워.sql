

 -- 신전산 MegaNet 반영 완료

-- =============================================
-- Author:		오종민
-- Create date: 2015.10.22
-- Description:	수수료계약 엑셀업로드 등록

-- P_수수료계약엑셀업로드_등록_파워 'AI', '0000001', '201610', '교보생명', '지급', '130001', '101', '20161111', '1', '92000', '92000', '장기', '92000', '', '', '', '', '130001' 
-- (=============================================
CREATE PROCEDURE [dbo].[P_수수료계약엑셀업로드_등록_파워]
(
	@구분			varchar(4)		= 'I'
	,@본부코드		varchar(10)		= ''
	,@마감월		varchar(8)		= ''
	,@보험사코드	varchar(50)		= ''
	,@수수료직급	varchar(20)		= ''
	,@사원코드		varchar(15)		= ''
	,@증권번호		varchar(50)		= ''
	,@계약일자		varchar(10)		= ''
	,@회차			varchar(30)		= ''
	,@보험료		varchar(30)		= ''
	,@환산보험료	varchar(30)		= ''
	,@상품보종		varchar(30)		= ''
    ,@환수수수료	varchar(30)		= ''
    ,@수납구분		varchar(30)		= ''
	,@계약구분		varchar(10)		= ''
    ,@납입방법		varchar(20)		= ''
    ,@납기	    	varchar(30)		= ''
	,@등록자		varchar(15)		= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
		@n마감월		varchar(6) = ''
		,@n보험사코드	varchar(20) = ''
		,@n보험료	numeric(18,0) = 0
		,@n환산보험료 numeric(18,0) = 0
		,@n환수수수료 numeric(18,0) = 0
		,@n회차	int = 0
		,@nMsg	varchar(100) = ''

	select @n마감월 = left(@마감월, 6)

	begin TRY
		IF @보험료 = ''		SET @n보험료 = 0			ELSE SET @n보험료			= CONVERT(numeric(18,0), @보험료)
		IF @환산보험료 = ''	SET @n환산보험료 = 0		ELSE SET @n환산보험료		= CONVERT(numeric(18,0), @환산보험료)
		IF @환수수수료 = ''	SET @n환수수수료 = 0		ELSE SET @n환수수수료		= CONVERT(numeric(18,0), @환수수수료)
		IF @회차 = ''	SET @n회차 = 0		ELSE SET @n회차		= CONVERT(int, @회차)
	end TRY
	begin CATCH
	    SELECT @nMsg  = '수수료 계약업로드 등록에 실패 하였습니다.'
		Raiserror(@nMsg,16, 1, '', '', '')
		RETURN
	end CATCH --end of try~catch

	if @구분 = 'I'
	begin
        update  a
        set     --적용월 = @n마감월
                a.수수료직급 = @수수료직급
                ,a.수금사원 = @사원코드
                --,보험사 = @보험사코드
                --,증권번호 = @증권번호
                ,a.계약일자 = replace(@계약일자,'-','')
                ,a.분급회차 = @n회차
                ,a.보험료 = @n보험료
                ,a.환산보험료 = @n환산보험료
                --,a.지급구분 = @본부코드
                ,a.상품종류 = @상품보종
                ,a.환수수수료 = @n환수수수료
                ,a.수납구분 = @수납구분
                ,a.계약구분 = @계약구분
                ,a.납입방법 = @납입방법
                ,a.납기 = @납기
                --,등록자 = @등록자
        from    수수료계약업로드 a
        where   a.적용월 = @n마감월
        and     a.보험사 = @보험사코드
        and     a.증권번호 = @증권번호

        if @@ROWCOUNT = 0
        begin
            insert into 수수료계약업로드(적용월, 본부코드, 수수료직급, 수금사원, 보험사, 증권번호, 계약일자, 분급회차, 보험료, 환산보험료, 지급구분, 상품종류, 환수수수료, 수납구분, 계약구분,납입방법,납기,등록자)
            values (@n마감월, @본부코드, @수수료직급, @사원코드, @보험사코드, @증권번호, replace(@계약일자,'-',''), @n회차, @n보험료, @n환산보험료, @본부코드, @상품보종, @n환수수수료, @수납구분, @계약구분,@납입방법,@납기,@등록자)
        end
	end -- end of if @구분 = 'I'

	if @구분 = 'AI'
	begin
		-- 보험사 전체 대상으로 insert 했을 때는 보험사명으로 보험사코드를 찾음
		select @n보험사코드 = CD_CODE from SY_HRCODE (nolock) where LTRIM(RTRIM(NM_CODE)) = @보험사코드 AND CL_CODE = 'IS01' and CD_CODE <> '*'

		-- 찾는 보험사코드가 없을 경우 보험사명을 넣어줌
		if @n보험사코드 = ''
		begin
			select @n보험사코드 = @보험사코드
		end
        
        update  a
        set     --적용월 = @n마감월
                a.수수료직급 = @수수료직급
                ,a.수금사원 = @사원코드
                --,보험사 = @보험사코드
                --,증권번호 = @증권번호
                ,a.계약일자 = replace(@계약일자,'-','')
                ,a.분급회차 = @n회차
                ,a.보험료 = @n보험료
                ,a.환산보험료 = @n환산보험료
                --,a.지급구분 = @본부코드
                ,a.상품종류 = @상품보종
                ,a.환수수수료 = @n환수수수료
                ,a.수납구분 = @수납구분
                ,a.계약구분 = @계약구분
                ,a.납입방법 = @납입방법
                ,a.납기 = @납기
                --,등록자 = @등록자
        from    수수료계약업로드 a
        where   a.적용월 = @n마감월
        and     a.보험사 = @n보험사코드
        and     a.증권번호 = @증권번호

        if @@ROWCOUNT = 0
        begin
            insert into 수수료계약업로드(적용월, 본부코드, 수수료직급, 수금사원, 보험사, 증권번호, 계약일자, 분급회차, 보험료, 환산보험료, 지급구분, 상품종류, 환수수수료, 수납구분, 계약구분,납입방법,납기,등록자)
		    values (@n마감월, @본부코드, @수수료직급, @사원코드, @n보험사코드, @증권번호,replace(@계약일자,'-',''), @n회차, @n보험료, @n환산보험료, @본부코드, @상품보종, @n환수수수료, @수납구분, @계약구분,@납입방법,@납기,@등록자)
        end
    end -- end of if @구분 = 'AI'

	if @구분 = 'D'
	begin
		delete a
		  from 수수료계약업로드 a
		 where 본부코드 = @본부코드  --지급구분 = @본부코드
		   and 적용월 = @n마감월
		   and 보험사 = @보험사코드
	end -- end of if @구분 = 'D'

	if @구분 = 'AD'
	begin
		delete a
		  from 수수료계약업로드 a
		 where 본부코드 = @본부코드  --지급구분 = @본부코드
		   and 적용월 = @n마감월
	end -- end of if @구분 = 'D'
END


